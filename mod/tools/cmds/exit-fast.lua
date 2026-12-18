-- Start outside the narrow face. Let vehicle physics carry the guest through.
return function(name)
    local car = FindFirstOf("BP_CarManager_C").NewCarActor
    local pawn = FindFirstOf("PlayerController").Pawn
    assert(pawn:GetAttachParentActor():GetAddress() == car:GetAddress(), "not seated")
    for _, gate in ipairs(FindAllOf("BP_LevelTransition_EnterExit_C") or {}) do
        if gate:IsValid() and gate:GetFName():ToString() == name and gate.ExitActive then
            local b = gate.Collision_Exit
            local c, r = b:K2_GetComponentLocation(), b:K2_GetComponentRotation()
            local e = b:GetScaledBoxExtent()
            local yaw = r.Yaw + (e.Y < e.X and 90 or 0)
            local x, y = math.cos(math.rad(yaw)), math.sin(math.rad(yaw))
            local d = math.min(e.X, e.Y) + 600
            local pos = { X = c.X - d*x, Y = c.Y - d*y, Z = c.Z - 220 }
            car:K2_SetActorLocationAndRotation(pos, { Pitch=0, Yaw=yaw, Roll=0 }, false, {}, true)
            -- Keep trigger overlaps but remove scenery impacts during the speed test.
            car.RootComponent:SetCollisionResponseToAllChannels(1)
            local ref = CoopNative_RefPath((car:GetFullName():gsub("^%S+ ", "")))
            local start = os.clock()
            local function trace()
                local a = CoopNative_Get(ref)
                if not a then return end
                local l, vel = a:K2_GetActorLocation(), a:GetVelocity()
                local dt = os.clock()-start
                local line = string.format("fast test %.3f along=%.0f z=%.0f speed=%.0f", dt,
                    (l.X-pos.X)*x+(l.Y-pos.Y)*y-d, l.Z-pos.Z, vel.X*x+vel.Y*y)
                local f = io.open("C:/PacificDriveCoop/local/instances/fast-trace.txt", "a")
                if f then f:write(line .. "\n") f:close() end
                if dt < 3 then Dev.after(1, trace) end
            end
            Dev.after(100, function()
                local a = CoopNative_Get(ref)
                if not a then return end
                start = os.clock()
                a.RootComponent:SetPhysicsLinearVelocity({ X=5500*x, Y=5500*y, Z=0 }, false, FName("None"))
                Dev.after(1, trace)
            end)
            return string.format("target=%.0f box=%.0f,%.0f,%.0f half=%.0f start=%.0f,%.0f axis=%.2f,%.2f",
                5500, e.X,e.Y,e.Z,d-600, pos.X, pos.Y, x, y)
        end
    end
    return "missing gate"
end
