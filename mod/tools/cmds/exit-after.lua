-- The first placement can already trigger travel. Only move the original car if
-- it survived the delay and is still the active car. Capture plain numbers.
return function(ms, car, x, y, z, yaw)
    local ref = CoopNative_RefPath((car:GetFullName():gsub("^%S+ ", "")))
    assert(ref, "no live car at exit")
    Dev.after(ms, function()
        local current = CoopNative_Get(ref)
        if not current then return end
        local manager = FindFirstOf("BP_CarManager_C")
        if not (manager and manager:IsValid()) then return end
        local own = manager.NewCarActor
        if not (own and own:IsValid() and own:GetAddress() == current:GetAddress()) then return end
        current:K2_SetActorLocationAndRotation({ X = x, Y = y, Z = z },
            { Pitch = 0, Yaw = yaw, Roll = 0 }, false, {}, true)
    end)
end
