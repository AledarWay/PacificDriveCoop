-- Getting out of the own car, watched (owner's two-games test 2026-11-11: "out of the back seat by the back door the
-- driver's door opened, I went through the back door and ended up as if out of the driver's door"): every 30 ms for
-- EW_S s (default 6) which of the own car's doors 1-4 are seen open (simulating, visible), and where the player stands against the car.
-- Start it, then the exit; read with `return EW_READ()`:
--   "opened=... end=... door1=... door3=... door4=... attached=... hidden1=... angle1=..."
-- hidden1 / angle1 catch a logically shut driver door whose mesh was hidden or moved by the exit workaround.
-- (car-relative cm; a door's spot is its actor's - the hinge side).
local T = _G.CoopPlayers.twinModule()
local car = T.ownCar()
local function handle(obj) return CoopNative_RefPath(CoopSync.ref(obj)) end
local carId = handle(car)
local mathId = handle(StaticFindObject("/Script/Engine.Default__KismetMathLibrary"))
local pcId = handle(FindFirstOf("PlayerController"))
local ew = { opened = {}, last = nil, att = nil, hidden1 = false, angle1 = 0, samples = 0 }
_G.EW = ew
local d1 = T.door(car, 1)
-- Copy numbers: RelativeRotation can alias the mesh and is not car-relative when detached.
local function rotation(body, door)
    local r, b = door.MainMesh:K2_GetComponentRotation(), body.Chassis:K2_GetComponentRotation()
    return { r.Yaw - b.Yaw, r.Pitch - b.Pitch, r.Roll - b.Roll }
end
local base = rotation(car, d1)
local function rel(car, p) local r = CoopNative_Get(mathId):InverseTransformLocation(car:GetTransform(), p) return string.format("%.0f,%.0f", r.X, r.Y) end
local t0 = os.clock()
local h
h = LoopInGameThreadWithDelay(30, function()
    if os.clock() - t0 > (EW_S or 6) then CancelDelayedAction(h) return end
    pcall(function()
        local car, pc = CoopNative_Get(carId), CoopNative_Get(pcId)
        for n = 1, 4 do if T.doorOpen(car, n) and T.door(car, n).MainMesh:IsVisible() then ew.opened[n] = true end end
        local d = T.door(car, 1)
        if d then
            if not d.MainMesh:IsVisible() then ew.hidden1 = true end
            for i, v in ipairs(rotation(car, d)) do
                ew.angle1 = math.max(ew.angle1, math.abs((v - base[i] + 180) % 360 - 180))
            end
            ew.samples = ew.samples + 1
        end
        local p = pc.Pawn
        ew.last = rel(car, p:K2_GetActorLocation())
        local a = p:GetAttachParentActor()
        ew.att = a ~= nil and a:IsValid()
    end)
end)
_G.EW_READ = function()
    local car = CoopNative_Get(carId)
    local o = {}
    for n = 1, 4 do if ew.opened[n] then o[#o + 1] = tostring(n) end end
    local d = {}
    for _, n in ipairs({ 1, 3, 4 }) do
        local door = T.door(car, n)
        d[#d + 1] = "door" .. n .. "=" .. (door and rel(car, door:K2_GetActorLocation()) or "-")
    end
    return string.format("opened=%s end=%s %s attached=%s hidden1=%s angle1=%.1f samples=%d", #o > 0 and table.concat(o, ",") or "none", tostring(ew.last), table.concat(d, " "), tostring(ew.att), tostring(ew.hidden1), ew.angle1, ew.samples)
end
return "watching"
