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
return function(arm, amount)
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
                local pc = d.PhysicsConstraint
                local none = FName("None")
                local handle = CoopNative_RefPath(CoopSync.ref(d))
                d.MainMesh:SetSimulatePhysics(true)
                pc:SetConstrainedComponents(car.Chassis, none, d.MainMesh, none)
                pc:SetLinearBreakable(true, 1)
                d.MainMesh:SetPhysicsLinearVelocity({ X = 0, Y = 0, Z = 150 }, false, none)
                -- Observe the break up to the handback repair, including
                -- the instant before it runs on a slow frame.
                local restore = T.restoreOwnerHinges
                local test = CSW_DAMAGE
                local function observe()
                    local door = CoopNative_Get(handle)
                    if not door then return end
                    local joint = door.PhysicsConstraint
                    test.broken = test.broken or joint:IsBroken()
                    if test.broken then joint:SetLinearBreakable(false, 0) end
                end
                T.restoreOwnerHinges = function(owner)
                    T.restoreOwnerHinges = restore
                    observe()
                    local door = CoopNative_Get(handle)
                    if door then door.PhysicsConstraint:SetLinearBreakable(false, 0) end
                    restore(owner)
                end
                Dev.after(120, observe)
            end
        end
        return "armed"
    end
    local d = CSW_DAMAGE
    local door = T.door(T.ownCar(), 1)
    local twin = CoopNative_Get(CSW_IDS[2])
    return string.format("initial=%s sent=%s received=%s localHit=%s broken=%s joined=%s own=%s twin=%s",
        tostring(d.initial), tostring(d.sent), tostring(d.received), tostring(d.localHit),
        tostring(d.broken), tostring(not door.PhysicsConstraint:IsBroken()),
        tostring(health():HC_GetHealth()), tostring(health(twin):HC_GetHealth()))
end
