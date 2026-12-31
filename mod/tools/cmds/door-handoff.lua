-- Inject deterministic damage at the two edges of the handoff. This tests
-- transport and hinge restoration independently of collision speed and angle.
local T = CoopPlayers.twinModule()
local slot = FName("Car.Equip.Body.DoorsFL")
local function health(twin)
    local cont
    if twin then cont = T.twinContainer(twin)
    else cont = FindFirstOf("BP_InventoryManager_C").Inventory_CarEquipped end
    local sl = cont and cont:GetSlot(slot)
    assert(sl and sl:IsValid() and sl.Items:GetArrayNum() > 0, "missing driver door")
    return T._partComps(sl.Items[1]).h
end
local function damage(twin, amount)
    local hc = health(twin)
    local before = hc:HC_GetHealth()
    assert(before > amount, "door health too low")
    hc:SetHealth(before - amount)
    return before - hc:HC_GetHealth()
end
return function(arm, amount, delayLoad)
    if arm then
        CSW_DAMAGE = { initial = health():HC_GetHealth() }
        local read, drive = T.watchState, T.setDriven
        T.watchState = function(car, final)
            if final then
                T.watchState = read
                CSW_DAMAGE.sent = select(2, pcall(damage, car, amount))
            end
            return read(car, final)
        end
        T.setDriven = function(car, on, ...)
            drive(car, on, ...)
            if on and not T.isTwin(car) then
                T.setDriven = drive
                CSW_DAMAGE.received = health():HC_GetHealth()
                CSW_DAMAGE.localHit = damage(nil, 3)
                -- A manual BreakConstraint terminates the joint without a physics
                -- break notification. Load a deliberately weak test joint instead.
                local d = T.door(car, 1)
                local handle = CoopNative_RefPath(CoopSync.ref(d))
                local chassis = CoopNative_RefPath(CoopSync.ref(car.Chassis))
                local restore, test = T.restoreOwnerHinges, CSW_DAMAGE
                local finished = false
                test.loads = 0
                local function observe(reload)
                    if finished then return end
                    local door = CoopNative_Get(handle)
                    if not door then return end
                    local joint, mesh = door.PhysicsConstraint, door.MainMesh
                    test.broken = test.broken or joint:IsBroken()
                    if test.broken then
                        joint:SetLinearBreakable(false, 0)
                    elseif reload then
                        local body = CoopNative_Get(chassis)
                        if not body then return end
                        local none = FName("None")
                        -- Door logic can park the mesh again. Rebuild the live
                        -- constraint and load it relative to the moving chassis.
                        mesh:SetSimulatePhysics(true)
                        joint:SetConstrainedComponents(body, none, mesh, none)
                        joint:SetLinearBreakable(true, 1)
                        mesh:WakeAllRigidBodies()
                        local v = body:GetPhysicsLinearVelocity(none)
                        local dz = test.loads % 2 == 0 and 150 or -150
                        mesh:SetPhysicsLinearVelocity({ X = v.X, Y = v.Y, Z = v.Z + dz }, false, none)
                        test.loads = test.loads + 1
                        test.sim = mesh:IsSimulatingPhysics(none)
                    end
                end
                T.restoreOwnerHinges = function(owner)
                    T.restoreOwnerHinges = restore
                    observe(false)
                    finished = true
                    local door = CoopNative_Get(handle)
                    if door then door.PhysicsConstraint:SetLinearBreakable(false, 0) end
                    restore(owner)
                end
                -- Exercise the delayed path on one peer. Never touch the joint after restoration.
                if not delayLoad then observe(true) end
                for _, ms in ipairs({ 80, 170, 250 }) do
                    Dev.after(ms, function() observe(true) end)
                end
            end
        end
        return "armed"
    end
    local d = CSW_DAMAGE
    local door = T.door(T.ownCar(), 1)
    local twin = CoopNative_Get(CSW_IDS[2])
    return string.format("initial=%s sent=%s received=%s localHit=%s broken=%s loads=%s sim=%s joined=%s own=%s twin=%s",
        tostring(d.initial), tostring(d.sent), tostring(d.received), tostring(d.localHit),
        tostring(d.broken), tostring(d.loads), tostring(d.sim), tostring(not door.PhysicsConstraint:IsBroken()),
        tostring(health():HC_GetHealth()), tostring(health(twin):HC_GetHealth()))
end
