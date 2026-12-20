-- Resolve everything in one frame. Preserve only weak handles across switches.
local P, S = CoopPlayers, CoopSync
local T, N = P.twinModule(), P.nativeModule()
local own, twin, count = P.ownCarActor(), nil, 0
for _, car in ipairs(FindAllOf("BP_PlayerCarNew_C") or {}) do
    if S.alive(car) and car:GetFullName():find(":PersistentLevel.", 1, true)
        and car.RootComponent and car.RootComponent:IsValid() then
        count = count + 1
        if T.isTwin(car) then twin = car end
    end
end
if not own then return "missing=true" end
local function same(a, b)
    return a and a:IsValid() and b and b:IsValid() and a:GetAddress() == b:GetAddress()
end
local function which(a)
    if same(a, own) then return "own" end
    if same(a, twin) then return "twin" end
    return a and a:IsValid() and "unknown" or "none"
end
if CSW_RESET then
    CSW_IDS = { CoopNative_RefPath(S.ref(own)), CoopNative_RefPath(S.ref(twin)) }
    CSW_RESET = false
end
local stable = CSW_IDS and same(CoopNative_Get(CSW_IDS[1]), own)
    and (not twin or same(CoopNative_Get(CSW_IDS[2]), twin)) and same(T.ownCar(), own) and not T.isTwin(own)
local hooks = {}
for i=1,5 do
    local d = T.door(own, i)
    hooks[i] = "0"
    pcall(function()
        for _, b in ipairs(d.PhysicsConstraint.OnConstraintBroken:GetBindings() or {}) do
            if same(b.Object,d) then hooks[i] = "1" end
        end
    end)
end
local gap = -1
pcall(function()
    local d = T.door(own, 1)
    local a, b = d.MainMesh:K2_GetComponentLocation(), d.RootComponent:K2_GetComponentLocation()
    gap = math.sqrt((a.X-b.X)^2 + (a.Y-b.Y)^2 + (a.Z-b.Z)^2)
end)
local pawn = FindFirstOf("PlayerController").Pawn
local m, ctl = N.manager(), N.controller()
local function sim(c) return c and c.RootComponent:IsSimulatingPhysics(FName("None")) and 1 or 0 end
return string.format("count=%d stable=%s seatCar=%s manager=%s input=%s context=%s physics=%d%d gear=%s hinges=%s gap=%.1f aligned=%d %s",
    count, tostring(stable), which(N.carOf(pawn:GetAttachParentActor())), which(m.NewCarActor),
    which(ctl.PlayerCarReference), which(S.deref(N.ctx)), sim(own), sim(twin), tostring(m.MyCarGearBox), table.concat(hooks), gap, T.stats.hingesAligned or 0, P.driveInfo())
