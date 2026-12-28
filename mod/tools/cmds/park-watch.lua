-- Both peers sample the guest car until the harness collects the result.
JW = nil
local T = CoopPlayers.twinModule()
local car = T.ownCar()
if WATCH_TWIN then
    car = nil
    for _, c in ipairs(FindAllOf("BP_PlayerCarNew_C") or {}) do
        if CoopSync.alive(c) and T.isTwin(c) then car = c break end
    end
end
if not CoopSync.alive(car) then return "no car" end
local path = CoopSync.ref(car)
local l, r = car:K2_GetActorLocation(), car:K2_GetActorRotation()
local x,y,z,p,b,yaw = l.X,l.Y,l.Z,r.Pitch,r.Roll,r.Yaw
local j = { d=0,r=0,n=0,peak=0,p=0,b=0,y=0,errors=0 }
JW = j
local start = os.clock()
local h
h = LoopInGameThreadWithDelay(50, function()
    if JW ~= j then CancelDelayedAction(h) return end
    local t = os.clock() - start
    if t > 120 then j.errors = j.errors + 1 CancelDelayedAction(h) return end
    local c = CoopSync.deref(path)
    if not CoopSync.alive(c) then j.errors = j.errors + 1 return end
    local pos, rot = c:K2_GetActorLocation(), c:K2_GetActorRotation()
    j.n = j.n + 1
    j.d = math.max(j.d, math.sqrt((pos.X-x)^2 + (pos.Y-y)^2 + (pos.Z-z)^2))
    local dp,db,dy = rot.Pitch-p,rot.Roll-b,(rot.Yaw-yaw+180)%360-180
    local turn = math.abs(dp)+math.abs(db)+math.abs(dy)
    if turn > 1 and not j.first then j.first = CoopPlayers.nowMs() end
    if turn > j.r then j.r,j.peak,j.p,j.b,j.y = turn,t,dp,db,dy end
end)
return "watching"
