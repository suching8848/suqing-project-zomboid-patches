-- Optional compatibility for the reviewed GFL2 refresh. No OnTick, inventory
-- scan, replacement balance script, or extra upgrade records.
local Core = require "SuQingMFSFirearmUpgrade/Core"
local id = "GFL2Exilium"
local mfs = "ModernFirearmsSystem"
local tag = "[SuQingUpgradeRefresh] "
local installed, bridge, warned
local function warn(reason)
    if not warned then print(tag .. tostring(reason)) end
    warned = true
end

-- Same line-normalized ASCII signature as the existing inspection patch.
local function matches(mod, path, hash, size)
    local stream = getModFileReader(mod, "media/lua/" .. path, false)
    if not stream then return false end
    local h, n = 0, 0
    local ok = pcall(function()
        local first = true
        while true do
            local line = stream:readLine()
            if line == nil then break end
            if not first then
                h, n = (h * 131 + 10) % 1000000007, n + 1
            end
            first = false
            for i = 1, #line do
                local b = line:byte(i)
                if b > 0 and b < 128 then h, n = (h * 131 + b) % 1000000007, n + 1 end
            end
        end
    end)
    stream:close()
    return ok and h == hash and n == size
end

local function bind()
    bridge = nil
    if not isClient() and not isServer() and SuQingUpgradeRefreshBridge then
        local ok, enabled = pcall(SuQingUpgradeRefreshBridge.enter)
        if ok and enabled then bridge = SuQingUpgradeRefreshBridge end
    end
end

local function install()
    if installed or isClient() or isServer() then return end
    local active = getActivatedMods()
    if not active or not active:contains(id) or not active:contains(mfs) then return end
    bind()
    if not bridge and not (
        matches(id, "shared/GFL2WeaponBalance.lua", 293605108, 48354)
        and matches(id, "shared/GFL2WeaponAttachments.lua", 259445032, 76978)
        and matches(mfs, "shared/Gun_Vars/EFK_Part_Stat_Set.lua", 379911849, 6908)
        and matches(mfs, "client/WeaponAbility/CustomGunShotSound.lua", 962462753, 18759)) then
        warn("unverified upstream scripts, refresh hook inactive")
        return
    end
    local balance = require "GFL2WeaponBalance"
    local attachments = require "GFL2WeaponAttachments"
    if type(balance) ~= "table" or type(balance.applyWeapon) ~= "function"
        or type(balance.previewStats) ~= "function" or type(balance.specs) ~= "table"
        or type(attachments) ~= "table" then return end
    if balance.suqingRefresh0141 then installed = true return end
    Core.installCriticalHook()
    local original = balance.applyWeapon
    balance.applyWeapon = function(item, ...)
        -- Call upstream once and preserve its result, even false, and all errors.
        local result = original(item, ...)
        local ok, reason = pcall(Core.afterGflRefresh, item, balance, attachments, bridge)
        if not ok then warn(reason) end
        return result
    end
    balance.suqingRefresh0141 = true
    installed = true
    print(tag .. "0.14.1 active, backend=" .. (bridge and "Java" or "Lua"))
end

local function start()
    local ok, reason = pcall(install)
    if not ok then warn(reason) end
end
start()
-- Startup can run on the loader thread. Rebind only at the world boundary.
if Events.OnGameStart then
    Events.OnGameStart.Add(function()
        if installed then bind() else start() end
    end)
end
if Events.OnMainMenuEnter then
    Events.OnMainMenuEnter.Add(function()
        if bridge then pcall(bridge.leave) end
        bridge = nil
    end)
end
