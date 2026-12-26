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
local matches = Core.matchesScript

local function bind()
    bridge = nil
    if not isClient() and not isServer() and SuQingUpgradeRefreshBridge then
        local ok, enabled = pcall(SuQingUpgradeRefreshBridge.enter)
        if ok and enabled then bridge = SuQingUpgradeRefreshBridge end
    end
end

local function afterJava(item, preview)
    if not bridge then return false end
    return Core.afterGflRefresh(item, nil, nil, bridge, preview) == true
end

local function install()
    if installed or isClient() or isServer() then return end
    local active = getActivatedMods()
    if not active or not active:contains(id) or not active:contains(mfs) then return end
    bind()
    local info = getModInfoByID and getModInfoByID(id)
    if info and info.getModVersion and info:getModVersion() == "0.8.8" then
        if not bridge or not bridge.listen(afterJava) or not Core.bindJavaBalance(bridge) then
            warn("0.8.8 refresh unavailable, retaining original calculations")
            return
        end
        print(tag .. "0.14.3 ready for GFL2 Java refresh")
        return
    end
    if not bridge and not (
        matches(id, "shared/GFL2WeaponBalance.lua", 512324642, 48839)
        and matches(id, "shared/GFL2WeaponAttachments.lua", 602980511, 126562)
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
    if balance.suqingRefresh0142 then installed = true return end
    Core.installCriticalHook()
    local original = balance.applyWeapon
    balance.applyWeapon = function(item, ...)
        -- Call upstream once and preserve its result, even false, and all errors.
        local result = original(item, ...)
        local ok, reason = pcall(Core.afterGflRefresh, item, balance, attachments, bridge)
        if not ok then warn(reason) end
        return result
    end
    balance.suqingRefresh0142 = true
    installed = true
    print(tag .. "0.14.3 active, backend=" .. (bridge and "Java" or "Lua"))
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
        Core.bindJavaBalance(nil)
    end)
end
