-- Micro-benchmark of what one session tick looks up (ms per call). Run it in a zone on both sides, after the sync is
-- running (perf-test.ps1). The tick's parts (session.lua: the labels it reports through Hitch.spent) are:
--   lobby -> mapTick + gateTick: playerMenuOpen (FindAllOf of the menu widget), carInZoneExit (FindAllOf of the exits
--   + the Kismet math library per gate), garageExit (FindAllOf again), the planner / guest-map guards
--   cover -> coverWanted + coverPauseTick (FindFirstOf of the controller, StaticFindObject of GameplayStatics)
--   car -> carWatch (every 20 ticks: FindFirstOf x2 + FindAllOf of the cars)
--   status -> writeStatus (Players.report + a file write)
-- The numbers here are per call, so a part's cost is its calls x this; the cheap route for a world walk is the native
-- fast path (spawnsync.nfind with a tag), not FindAllOf.
local out = {}
local function ms(f, n)
    n = n or 20
    local t0 = os.clock()
    for _ = 1, n do f() end
    return (os.clock() - t0) * 1000 / n
end
local function add(name, v, extra) out[#out + 1] = string.format("%s=%.5f%s", name, v, extra and (" (" .. extra .. ")") or "") end

add("FindAllOf_PlayerMenu_Main", ms(function() return FindAllOf("UMG_PlayerMenu_Main_C") end),
    #(FindAllOf("UMG_PlayerMenu_Main_C") or {}))
add("FindAllOf_EnterExit", ms(function() return FindAllOf("BP_LevelTransition_EnterExit_C") end),
    #(FindAllOf("BP_LevelTransition_EnterExit_C") or {}))
add("FindAllOf_PauseMenu", ms(function() return FindAllOf("PDP_PauseMenu_C") end),
    #(FindAllOf("PDP_PauseMenu_C") or {}))
add("FindAllOf_PlayerCarNew", ms(function() return FindAllOf("BP_PlayerCarNew_C") end),
    #(FindAllOf("BP_PlayerCarNew_C") or {}))
add("FindFirstOf_PlayerController", ms(function() return FindFirstOf("PlayerController") end))
add("FindFirstOf_ProgressionManager", ms(function() return FindFirstOf("BP_ProgressionManager_C") end))
add("FindFirstOf_CarManager", ms(function() return FindFirstOf("BP_CarManager_C") end))
add("FindFirstOf_GameInstance", ms(function() return FindFirstOf("DrivingGameInstance") end))
add("StaticFindObject_GameplayStatics", ms(function() return StaticFindObject("/Script/Engine.Default__GameplayStatics") end))
add("StaticFindObject_missing", ms(function() return StaticFindObject("/Game/No/Such/Object.Such_Object_C") end, 5), "the ~50 ms rule")

-- a widget's visibility check (the map guard's condition) on the menu widget found above
local w = (FindAllOf("UMG_PlayerMenu_Main_C") or {})[1]
if w then
    add("widget_IsInViewport_Visible", ms(function() return w:IsInViewport() and w:IsVisible() end, 1000), "x1000")
    w = nil
end

-- one exit gate's car check (carInExit): the Kismet math call, not the FindAllOf
local e = (FindAllOf("BP_LevelTransition_EnterExit_C") or {})[1]
if e then
    local KML = StaticFindObject("/Script/Engine.Default__KismetMathLibrary")
    local box = e.Collision_Exit
    local car = FindFirstOf("BP_CarManager_C")
    car = car and car.NewCarActor
    if KML and box and car then
        add("carInExit_one_gate", ms(function()
            local l = KML:InverseTransformLocation(box:K2_GetComponentToWorld(), car:K2_GetActorLocation())
            local ext = box:GetUnscaledBoxExtent()
            return math.abs(l.X) <= ext.X and math.abs(l.Y) <= ext.Y and math.abs(l.Z) <= ext.Z
        end, 100), "x100")
    end
    e = nil
end

-- the native fast path for the same class walk (spawnsync.nfind), when the mod's half is loaded
local S = CoopSyncSession
if S then
    local ok, SyncMod = pcall(function() return S.testMods().Sync end)
    if ok and SyncMod and SyncMod.native then
        add("nfind_native", ms(function() return SyncMod.nfind(1, 1) end),
            #(SyncMod.nfind(1, 1) or {}))
        add("FindAllOf_Actor", ms(function() return FindAllOf("Actor") end), #(FindAllOf("Actor") or {}))
    end
end

-- what a frame loop pays per call (2026-11-22): the mod's own hot helpers, and the Lua primitives they are made of
-- (the parts in the F line are these calls times their calls per frame, so a cheap primitive is not worth caching)
local SyncMod = nil
if CoopSyncSession then
    local ok, m = pcall(function() return CoopSyncSession.testMods().Sync end)
    if ok then SyncMod = m end
end
local car = nil
pcall(function() car = FindFirstOf("BP_CarManager_C") car = car and car.NewCarActor end)
if SyncMod and car then
    local ghost = dofile(S.modDir() .. "Scripts/carghost.lua")
    ghost.init(SyncMod)
    local lines
    add("layout_ms", ms(function() lines = ghost.layout(car) end, 1), "x1")
    out[#out + 1] = "layout_lines=" .. #lines
    local p = SyncMod.ref(car)
    add("Sync_deref", ms(function() return SyncMod.deref(p) end, 200), "x200")
    add("Sync_alive", ms(function() return SyncMod.alive(car) end, 200), "x200")
    add("Sync_worldAddr", ms(function() return SyncMod.worldAddr() end, 200), "x200")
    add("Sync_parentOf", ms(function() return SyncMod.parentOf(car) end, 200), "x200")
    p = nil
    add("car_K2_GetActorLocation", ms(function() return car:K2_GetActorLocation() end, 200), "x200")
    add("car_GetFullName", ms(function() return car:GetFullName() end, 200), "x200")
    add("car_GetFName ToString", ms(function() return car:GetFName():ToString() end, 200), "x200")
    add("car_IsValid", ms(function() return car:IsValid() end, 200), "x200")
    add("car_GetAttachParentActor", ms(function() return car:GetAttachParentActor() end, 200), "x200")
    add("FindAllOf_VehicleControllerComponent", ms(function() return FindAllOf("VehicleControllerComponent") end),
        #(FindAllOf("VehicleControllerComponent") or {}))
    add("os_clock", ms(function() return os.clock() end, 2000), "x2000")
    add("string_format", ms(function() return string.format("EX\t%d\t%s\t%s", 1, "a", "b") end, 2000), "x2000")
    -- one line of the apply stream as the parse loop reads it (the shape playersync applies 300 of these per tick):
    -- a new table per line against a table the loop keeps and clears, so a pooled one is a real saving or not
    local line = "P\t1700000000\t100.0\t200.0\t300.0\t0\t90\t0\t0\t0\tH"
    add("parse_line_new_table", ms(function()
        local t = {}
        for v in (line .. "\t"):gmatch("([^\t]*)\t") do t[#t + 1] = v end
        return #t
    end, 2000), "x2000")
    local pool = {}
    add("parse_line_pooled_table", ms(function()
        for i = 1, #pool do pool[i] = nil end
        for v in (line .. "\t"):gmatch("([^\t]*)\t") do pool[#pool + 1] = v end
        return #pool
    end, 2000), "x2000")
    add("tonumber_x2_per_line", ms(function()
        local t = {}
        for v in (line .. "\t"):gmatch("([^\t]*)\t") do t[#t + 1] = v end
        return tonumber(t[3]) + tonumber(t[9])
    end, 2000), "x2000")
end

-- the stream read per frame (the apply loop and the state pass each read the channel once per call). In the native
-- mode it is a memory call; in the file mode it is an open + read + close pair, so the same read with a handle the
-- loop keeps open is the candidate - measured here, both ways. Reading is done at the END of the file: nothing is
-- consumed, the sync's own offsets are untouched. A kept handle is only correct if it still sees the other side's
-- appends (stdio may answer from its buffer), which is why the mod re-opens today; the number here says whether the
-- saving is worth the risk.
local L = CoopSyncLink
if L then
    out[#out + 1] = "link_mode=" .. L.mode
    -- A receive here would consume gameplay packets.
    local c2 = os.getenv("COOPSYNC_CHAN")
    if c2 and c2 ~= "" then
        c2 = c2:gsub("\\", "/"):gsub("/$", "")
        add("channel_read_open_close", ms(function()
            local f = io.open(c2 .. "/control.txt", "rb")
            if not f then return 0 end
            f:seek("end")
            local n = #(f:read("*a") or "")
            f:close()
            return n
        end, 20), "x20")
        local h = io.open(c2 .. "/control.txt", "rb")
        if h then
            add("channel_read_kept_handle", ms(function()
                h:seek("set", 0)
                local n = #(h:read("*a") or "")
                return n
            end, 20), "x20")
            h:close()
        end
        h = nil
    end
end

-- status.txt as the tick writes it (a file write every tick: tmp + remove + rename)
local chan = os.getenv("COOPSYNC_CHAN")
if chan and chan ~= "" then
    chan = chan:gsub("\\", "/"):gsub("/$", "")
    add("status_write", ms(function()
        local f = io.open(chan .. "/perf-status.txt.tmp", "wb")
        if f then f:write("probe\n") f:close() end
        os.remove(chan .. "/perf-status.txt")
        return os.rename(chan .. "/perf-status.txt.tmp", chan .. "/perf-status.txt")
    end, 20), "x20")
    os.remove(chan .. "/perf-status.txt")
    add("control_read", ms(function()
        local f = io.open(chan .. "/control.txt", "rb")
        if f then f:seek("end") f:close() end
    end, 20), "x20")
end
return table.concat(out, " | ")
