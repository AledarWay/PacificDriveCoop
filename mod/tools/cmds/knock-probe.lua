-- knock-test helper. KN_OP:
--   aim    the own car (its player at the wheel: a car nobody drives has its parking brake on; releasing it from Lua
--          - SetParkingBrakeActive / Wake - crashed the game, on either side) put KN_BACK units from the nearest unbroken interactive shrub /
--          tree (BP_Crash_Complex_Foliage_Base_C, class matching KN_LIKE: Shrub by default - a medium oak stops a car
--          unbroken) that is at least KN_MIN away, facing it, moving at it at KN_SPEED;
--          returns that object's "<class> <x>,<y>"
--   state  the breakable of class KN_CLS at KN_X, KN_Y on this side: broken / gone / standing
--   kick   this side's breakable at KN_X, KN_Y kicked (ObjectKicked, as the player's kick ends)
local op = KN_OP
local function ownCar()
    local T = rawget(_G, "CoopPlayers").twinModule()
    for _, x in ipairs(FindAllOf("BP_PlayerCarNew_C") or {}) do
        if x:IsValid() and x:GetFullName():find(":PersistentLevel.", 1, true) and not T.isTwin(x) then return x end
    end
end
local function at(cls, x, y)
    for _, a in ipairs(FindAllOf(cls) or {}) do
        if a:IsValid() then
            local l = a:K2_GetActorLocation()
            if math.abs(l.X - x) < 30 and math.abs(l.Y - y) < 30 then return a end
        end
    end
end
if op == "nearby" then
    -- Interactive foliage is streamed locally. A kick needs a live target
    -- in both worlds. List positions without moving the host's car.
    local p = ownCar():K2_GetActorLocation()
    local choices = {}
    for _, a in ipairs(FindAllOf("BP_Crash_Complex_Foliage_Base_C") or {}) do
        if a:IsValid() and not a.IsBroken then
            local l, cls = a:K2_GetActorLocation(), a:GetClass():GetFName():ToString()
            local dist = (l.X-p.X)^2 + (l.Y-p.Y)^2 + (l.Z-p.Z)^2
            if cls:find("^BP_IF_") then
                choices[#choices+1] = { dist, string.format("%s %.0f,%.0f", cls, l.X, l.Y) }
            end
        end
    end
    table.sort(choices, function(a,b) return a[1] < b[1] end)
    local list = {}
    for i=1,math.min(#choices, 15) do list[i] = choices[i][2] end
    return #list > 0 and table.concat(list, ";") or "no foliage"
elseif op == "aim" then
    local car = ownCar()
    local cl = car:K2_GetActorLocation()
    local best, bd
    -- (a shrub; where none is swapped in by the car - the reference saves' Forest_15 spot - a young pine or a small oak,
    -- which a car also breaks; a medium oak stops it)
    for _, like in ipairs(KN_LIKE and { KN_LIKE } or { "Shrub", "Young", "Small" }) do
        if best then break end
        for _, a in ipairs(FindAllOf("BP_Crash_Complex_Foliage_Base_C") or {}) do
            if a:IsValid() and not a.IsBroken and a:GetClass():GetFName():ToString():find(like) then
                local l = a:K2_GetActorLocation()
                local d = math.sqrt((l.X - cl.X) ^ 2 + (l.Y - cl.Y) ^ 2)
                -- (KN_NEAR = { X, Y }: the nearest to that point instead - the other player's, for a kick its side has swapped in)
                local rank = KN_NEAR and math.sqrt((l.X - KN_NEAR.X) ^ 2 + (l.Y - KN_NEAR.Y) ^ 2) or d
                if d >= (KN_MIN or 0) and math.abs(l.Z - cl.Z) < 400 and (not bd or rank < bd) then best, bd = a, rank end
            end
        end
    end
    if not best then
        -- (why: how many swapped-in ones this side has, the nearest of the class at any height)
        local all, near, nz = 0, nil, nil
        for _, a in ipairs(FindAllOf("BP_Crash_Complex_Foliage_Base_C") or {}) do
            if a:IsValid() then
                all = all + 1
                local l = a:K2_GetActorLocation()
                local d = math.sqrt((l.X - cl.X) ^ 2 + (l.Y - cl.Y) ^ 2)
                if (not near or d < near) then near, nz = d, l.Z - cl.Z end
            end
        end
        return string.format("none (foliage=%d nearest=%s dz=%s car=%.0f,%.0f)", all, tostring(near and math.floor(near)), tostring(nz and math.floor(nz)), cl.X, cl.Y)
    end
    local l = best:K2_GetActorLocation()
    local dx, dy = l.X - cl.X, l.Y - cl.Y
    local n = math.sqrt(dx * dx + dy * dy)
    dx, dy = dx / n, dy / n
    local back, speed = KN_BACK or 1200, KN_SPEED or 1500
    car:K2_SetActorLocationAndRotation({ X = l.X - dx * back, Y = l.Y - dy * back, Z = math.max(cl.Z, l.Z) + 60 },
        { Pitch = 0, Yaw = math.deg(math.atan(dy, dx)), Roll = 0 }, false, {}, true)
    car.RootComponent:SetPhysicsLinearVelocity({ X = dx * speed, Y = dy * speed, Z = 0 }, false, FName("None"))
    if KN_TRACK then
        local handle = CoopNative_RefPath((car:GetFullName():gsub("^%S+ ", "")))
        local x, y, untilT = l.X, l.Y, os.clock() + 3
        KN_NEAREST = nil
        local loop
        loop = LoopInGameThreadWithDelay(30, function()
            local current = handle and CoopNative_Get(handle)
            if not current or os.clock() > untilT then CancelDelayedAction(loop) return end
            local p = current:K2_GetActorLocation()
            KN_NEAREST = math.min(KN_NEAREST or math.huge, math.sqrt((p.X-x)^2 + (p.Y-y)^2))
        end)
    end
    return string.format("%s %.0f,%.0f", best:GetClass():GetFName():ToString(), l.X, l.Y)
elseif op == "late" then
    -- A pending break from the other PC, one 10 cm cell away from
    -- the streamed actor. Exercise the normal setup and queued break paths.
    for _, a in ipairs(FindAllOf("BP_Crash_Complex_Foliage_Base_C") or {}) do
        if CoopSync.alive(a) and not a.IsBroken and CoopSync.clsName(a):find("Shrub") then
            local l, cls = a:K2_GetActorLocation(), CoopSync.clsName(a)
            local x,y,z = math.floor(l.X/10+0.5)+1, math.floor(l.Y/10+0.5), math.floor(l.Z/10+0.5)
            local key = cls .. "@" .. string.format("%d,%d,%d",x,y,z)
            local k = CoopSyncKnock
            if not k.done[key] and not k.pending[key] then
                k.pending[key] = {op="KB",key=key,cls=cls,x=x,y=y,z=z,vec={X=1500,Y=0,Z=0}}
                k.notify("S", a)
                return string.format("%s %.0f,%.0f",cls,l.X,l.Y)
            end
        end
    end
    return "no shrub"
elseif op == "state" then
    local a = at(KN_CLS, KN_X, KN_Y)
    if not a then return "gone" end
    return a.IsBroken and "broken" or "standing"
elseif op == "kick" then
    local a = at(KN_CLS, KN_X, KN_Y)
    if not a then return "none" end
    local l = a:K2_GetActorLocation()
    a:ObjectKicked(a.BaseMesh, { X = l.X, Y = l.Y, Z = l.Z + 50 }, { X = 400, Y = 0, Z = 100 })
    return "kicked"
end
return "op?"
