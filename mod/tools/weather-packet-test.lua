-- From repository root: tools/lua/lua54.exe mod/tools/weather-packet-test.lua
local tick, packet, writes = nil, nil, 0
local function noop() end
local m = setmetatable({
    DataBlock_PickedRandomNorth = {Yaw=90},
    ["Current North As Rotator"] = {Yaw=90},
    ["Get Current Time Of Day"] = function(_, t) t["Returned Time Of Day"] = 0.4 end,
    QuickSetWeatherOverrideAndCurrent = function() writes = writes + 1 end,
    ToDSimulationActor = false,
}, {__index = function() return noop end})
local pawn = {
    IsValid = function() return true end,
    GetFullName = function() return "Pawn /Game/A.A:PersistentLevel.Test" end
}
function FindFirstOf(cls)
    if cls == "PlayerController" then return { Pawn = pawn } end
    return m
end
FindAllOf, CoopSyncHook, FName = noop, noop, tostring
function LoopInGameThreadWithDelay(_, callback) tick = callback return 1 end
local weather = dofile("mod/CoopSync/Scripts/weathersync.lua")
local players = {send = function(tag, payload)
    packet = {tag, "100"}
    for field in payload:gmatch("[^\t]+") do table.insert(packet, field) end
    return true
end}
weather.start(players, "host")
tick()
assert(packet and packet[15] == "-" and packet[16] == "-" and packet[19] == "A")
weather.start(players, "client")
weather.apply(packet)
assert(writes == 1)
for _, x in ipairs({{100,"A"}, {99,"A"}, {110,"B"}, {109,"A"}}) do
    packet[2], packet[19] = tostring(x[1]), x[2]
    weather.apply(packet)
    assert(writes == 1)
end
packet[2] = "111"
weather.apply(packet)
assert(writes == 2)
weather.start(players, "client")
packet[2] = "1"
weather.apply(packet)
assert(writes == 3)
print("PASS missing clouds, duplicate, reordered, wrong world, recovery, new session")
