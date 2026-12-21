-- From the repository root: tools/lua/lua54.exe mod/tools/loot-lifetime-test.lua
-- Exercise real loot code with a simulated GC boundary. No game required.
local objects, handles = {}, {}
local function liveObject()
    return {
        IsValid = function(self) assert(not self.expired, "stale wrapper accessed") return true end,
        HasAnyInternalFlags = function(self) return self.pending end
    }
end
EInternalObjectFlags = { Unreachable = 1, PendingKill = 2 }
function StaticFindObject(p) return objects[p] end
function CoopNative_HasPath(p) return objects[p] ~= nil end
function CoopNative_RefPath(p)
    handles[#handles+1] = objects[p]
    return #handles
end
function CoopNative_Get(h)
    local o = handles[h]
    if not o.expired and not o.pending then return o end
end
function LoadAsset() end
function FindAllOf() return {} end
local pc = liveObject()
function FindFirstOf() return pc end
local lib = liveObject()
objects["/Script/PenDriverInventory.Default__InventoryBlueprintLibrary"] = lib
function lib:CreateItemInstance(ctx, arch)
    assert(ctx == pc and arch == objects["/Game/Test.Test"])
    local item = liveObject()
    function item:GetFullName() return "Item Test" end
    return item
end
local loot = dofile("mod/CoopSync/Scripts/lootsync.lua")
local path = "/Game/Test.Test"
local function cycle()
    objects[path] = liveObject()
    assert(loot.find(path) == objects[path])
    objects[path].expired = true
    objects[path] = liveObject()
    assert(loot.find(path) == objects[path], "same-path replacement missed")
    objects[path].pending = true
    assert(not loot.find(path), "pending kill asset reused")
    objects[path] = nil
    assert(not loot.find(path))
    objects[path] = liveObject()
    assert(loot.find(path) == objects[path], "late asset blocked by cached miss")
end
cycle()
loot.resetStats()
loot.beginBatch()
assert(loot.newItem(path .. "{test}"))
pc.expired = true
pc = liveObject()
CoopSyncLootPending, CoopSyncTrunkPending = {{}}, {{}}
loot.resetCache()
assert(not loot.inPass() and #CoopSyncLootPending == 0 and #CoopSyncTrunkPending == 0)
local touched = false
function FindAllOf() touched = true return {} end
loot.fillDeferred()
assert(not touched, "old container queue survived travel")
CoopNative_Get, CoopNative_RefPath = nil, nil
cycle()
print("Loot lifetime checks passed")
