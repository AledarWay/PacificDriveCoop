-- Test only. Persist changes before travel discards the current world.
local path = HEALTH_TRACE_PATH
HEALTH_TRACE_PATH = nil
local last, stopped
local function sample()
    local mgr = FindFirstOf("BP_ResourceManager_C")
    if not (mgr and mgr:IsValid()) then return end
    local hp = mgr.PlayerHealth.Current
    local value = string.format("%.2f", hp)
    if hp <= 0 then value = value .. " depleted" end
    if value ~= last then
        local f = assert(io.open(path, last and "a" or "w"))
        f:write(os.date("%H:%M:%S"), " hp=", value, "\n")
        f:close()
        last = value
    end
    stopped = hp <= 0
end
local function tick()
    if pcall(sample) and not stopped then Dev.after(200, tick) end
end
tick()
return last or "missing"
