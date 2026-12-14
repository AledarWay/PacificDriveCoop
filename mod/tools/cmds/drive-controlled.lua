-- Drive the car the player is actually controlling. Brake after the requested
-- distance, leaving room for the second driver on the same road.
return function(limit)
    local car = FindFirstOf("BP_Controller_PlayerCar_C").PlayerCarReference
    local who = CoopPlayers.twinModule().isTwin(car) and "twin" or "own"
    local ref = assert(CoopNative_RefPath((car:GetFullName():gsub("^%S+ ", ""))))
    local p = car:K2_GetActorLocation()
    local x, y, start = p.X, p.Y, os.clock()
    local handle, braking
    handle = LoopInGameThreadWithDelay(1, function()
        local current = CoopNative_Get(ref)
        if not current then CancelDelayedAction(handle) return end
        local dt = os.clock() - start
        if limit and not braking then
            local at = current:K2_GetActorLocation()
            braking = (at.X - x)^2 + (at.Y - y)^2 >= limit^2
        end
        braking = braking or dt > 5
        local t = braking and 0 or 1
        local b = braking and dt <= 8 and 1 or 0
        current.UserThrottleInput, current.RawThrottle = t, t
        current.ThrottleTarget, current.ThrottleCurrent = t, t
        current.UserHandBrakeInput, current.UserBrakeInput = b, b
        current.BrakeTarget, current.BrakeCurrent = b, b
        if limit then
            local vc = current:GetComponentByClass(StaticFindObject("/Script/IWCarPhysics.VehicleControllerComponent"))
            if vc and vc:IsValid() then
                vc.ThrottleInput, vc.BrakeInput, vc.HandbrakeInput = t, b, b
            end
        end
        if dt > 8 then CancelDelayedAction(handle) end
    end)
    return "driving " .. who .. " for up to 5 s" .. (limit and (" or " .. limit .. " cm") or "")
end
