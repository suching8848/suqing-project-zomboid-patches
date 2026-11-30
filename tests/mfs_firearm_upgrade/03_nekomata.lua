-- Drive both installed Nekomata mode callbacks and verify old and new upgrade records.
local core = require("SuQingMFSFirearmUpgrade/Core")
local fixture = MFSUpgradeMaoMaoFixture
local player, rifle, close = fixture.tester, fixture.rifle, fixture.close

local callbacks = {}
Events = {}
for _, name in ipairs({ "OnGameStart", "OnCreatePlayer", "OnEquipPrimary", "OnEquipSecondary",
    "OnFillInventoryObjectContextMenu", "OnTick", "OnLoad", "OnServerCommand", "OnWeaponSwingHitPoint" }) do
    local listeners = {}
    Events[name] = {
        Add = function(listener) listeners[#listeners + 1] = listener end,
        Remove = function() end,
    }
    callbacks[name] = function(...)
        for _, listener in ipairs(listeners) do listener(...) end
    end
end
function getNumActivePlayers() return 1 end
function getSpecificPlayer(index) if index == 0 then return player end end
function getText(key) return key end
function getPlayer() return player end
function getCore()
    return {
        isDedicated = function() return false end,
        getScreenWidth = function() return 800 end,
        getScreenHeight = function() return 600 end,
    }
end
function getTexture() return {} end
function getTimestampMs() return 1000 end
function player:getPlayerNum() return 0 end
function player:getOnlineID() return -1 end
function player:getX() return 3 end
function player:getY() return 7 end
function player:getZ() return 0 end
function player:getForwardDirection() return nil end

MainScreen = { instance = { inGame = true } }
ISPanel = {}
function ISPanel:derive() return setmetatable({}, { __index = self }) end
function ISPanel:new() return setmetatable({}, { __index = self }) end
function ISPanel:initialise() end
function ISPanel:addToUIManager() end
function ISPanel:setVisible() end
function ISPanel:noBackground() end
function ISPanel:setRenderThisPlayerOnly() end

local shots = {}
function player:getEmitter()
    return { playSound = function(_, sound) shots[#shots + 1] = sound end }
end
function player:playRangedWeaponShootSound(sound) shots[#shots + 1] = sound end
function player:isRangedWeaponEmpty() return self.emptyShot end
function player:isDoShove() return self.shove end
function player:isDoGrapple() return self.grapple end
function player:isLocalPlayer() return true end
function player:getPrimaryHandItem() return self.held or rifle end
function player:isDead() return self.dead end
function player:getSecondaryHandItem() return nil end
function player:resetEquippedHandsModels() end
function rifle:getID() return 42 end
function rifle:setWeaponSprite(value) self.sprite = value end
function rifle:setPiercingBullets(value) self.piercing = value end
function rifle:setSwingSound(value) self.swingSound = value end

require("MaoMaoWeaponGlow")
require("MaoMaoDianLanZhuZuiFireVFX")
require("SuQingMaoMaoShotSound")
callbacks.OnEquipPrimary(player, rifle)
assert(#shots == 0 and rifle.swingSound == "MaoMaoDianLanZhuZuiSilent")
callbacks.OnWeaponSwingHitPoint(player, rifle)
assert(#shots == 1 and shots[1] == "SuQingMaoMaoNormalShot")
player.emptyShot = true
callbacks.OnWeaponSwingHitPoint(player, rifle)
player.emptyShot, player.shove = false, true
callbacks.OnWeaponSwingHitPoint(player, rifle)
player.shove, player.grapple = false, true
callbacks.OnWeaponSwingHitPoint(player, rifle)
player.grapple = false
callbacks.OnWeaponSwingHitPoint(player, MFSUpgradeFixture.newWeapon("Base.ROSE_cat"))
assert(#shots == 1, "empty actions, shoves and other firearms do not play the added sound")

local saved = rifle:getModData().SuQingMFSFirearmUpgrade
assert(saved.maomao and saved.level == 5 and saved.version == 2 and saved.maomaoOriginalRange)
assert(saved.maomaoHitDelta == 40)
local reloaded = {}
for key, value in pairs(saved) do reloaded[key] = value end
local oldRange = {}
for key, value in pairs(reloaded.maomaoOriginalRange) do oldRange[key] = value end
reloaded.maomaoOriginalRange = oldRange
oldRange.maxSight = nil
reloaded.maomaoHitDelta = nil
rifle:getModData().SuQingMFSFirearmUpgrade = reloaded
rifle:setMaxSightRange(15)
rifle:setMinRange(0.61)
rifle:setCriticalDamageMultiplier(12)
rifle.parts = { {
    getType = function() return "VortexSight" end,
    getHitChance = function() return 7 end,
} }
rifle:setHitChance(57)
core.updateActiveSight(player)
close(rifle:getHitChance(), 97)
assert(reloaded.maomaoHitDelta == 40)
assert(AWCWF_GetPartStatBonus(rifle.parts[1]).CritDmgMultiplier == 0.25)
AWCWF_ApplyPartStats(player, rifle)
AWCWF_ApplyPartStats(player, rifle)
close(rifle:getMinRange(), 0)
close(rifle:getMaxRange(), 800)
close(rifle:getMaxSightRange(), 800)
close(oldRange.maxSight, 15)
close(rifle:getCriticalDamageMultiplier(), 8)
local _, criticalMultiplier = core.getCriticalStats(rifle)
close(criticalMultiplier, 8)
close(rifle:getHitChance(), 97)
rifle.parts = {}
rifle:setHitChance(rifle:getHitChance() - 7)
AWCWF_ApplyPartStats(player, rifle)
close(rifle:getHitChance(), 90)
local context = {
    addOption = function(self, label, item, callback)
        self.label, self.toggle, self.item = label, callback, item
    end,
}
callbacks.OnFillInventoryObjectContextMenu(0, context, { rifle })
assert(context.label == "ContextMenu_MaoMaoOverloadOn")
context.toggle(context.item)
assert(rifle:getModData().MaoMaoGlowEnabled and rifle.piercing)
assert(rifle.sprite == "MaoMaoDianLanZhuZui_Glow")
assert(rifle.swingSound == "MaoMaoDianLanZhuZuiSilent" and #shots == 1)
-- Auto fire still sounds for both shots even inside the VFX debounce interval.
callbacks.OnWeaponSwingHitPoint(player, rifle)
callbacks.OnWeaponSwingHitPoint(player, rifle)
assert(#shots == 3 and shots[2] == "SuQingMaoMaoOverloadShot" and shots[3] == "SuQingMaoMaoOverloadShot")
AWCWF_ApplyPartStats(player, rifle)
close(rifle:getCriticalDamageMultiplier(), 8)
close(rifle:getMinDamage(), 6)
close(rifle:getMaxDamage(), 9.6)

callbacks.OnFillInventoryObjectContextMenu(0, context, { rifle })
assert(context.label == "ContextMenu_MaoMaoOverloadOff")
context.toggle(context.item)
assert(not rifle:getModData().MaoMaoGlowEnabled and not rifle.piercing)
assert(rifle.sprite == "MaoMaoDianLanZhuZui")
assert(core.getState(rifle) == 5 and rifle.swingSound == "MaoMaoDianLanZhuZuiSilent")

local function optic(naturalRange)
    return {
        limit = naturalRange,
        getMaxSightRange = function(self) return self.limit end,
        setMaxSightRange = function(self, value) self.limit = value end,
    }
end
local scope, sights = optic(60), optic(25)
rifle.activeSight = scope
core.updateActiveSight(player)
close(scope.limit, 800)
rifle.activeSight = sights
core.updateActiveSight(player)
close(scope.limit, 60)
close(sights.limit, 800)
player.held = MFSUpgradeFixture.newWeapon("Base.ROSE_cat")
player.held.activeSight = optic(500)
core.updateActiveSight(player)
close(sights.limit, 25)
close(player.held.activeSight.limit, 500)
player.held = rifle
core.updateActiveSight(player)
close(sights.limit, 800)
player.dead = true
core.updateActiveSight(player)
close(sights.limit, 25)
player.dead = false
core.updateActiveSight(player)
close(sights.limit, 800)
rifle.parts = { {
    getType = function() return "NegativeHitPart" end,
    getMaxRange = function() return 0 end,
    getHitChance = function() return -2 end,
} }
rifle:setHitChance(rifle:getHitChance() - 2)
assert(core.commit(player, rifle, "reset", 5))
close(rifle:getHitChance(), 48)
core.updateActiveSight(player)
close(sights.limit, 25)
close(rifle:getMaxSightRange(), 15)
close(rifle:getMinDamage(), 2)
close(rifle:getMaxDamage(), 3.2)
close(rifle:getMinRange(), 0.61)
close(rifle:getMinRangeRanged(), 0.2)
close(rifle:getMaxRange(), 45)
close(rifle:getCriticalDamageMultiplier(), 4)
assert(core.getState(rifle) == 0 and rifle:getModData().SuQingMFSFirearmUpgrade == nil)

-- Migrate the previous upgrade even when it is equipped loaded, keeping its parts.
local legacyGun = fixture.inventory:AddItem(MFSUpgradeFixture.newWeapon("Base.MaoMaoDianLanZhuZui", "Base.MaoMaoEnergyBullet"))
local legacy = {
    version = 2, fullType = "Base.MaoMaoDianLanZhuZui", level = 5, maomao = true,
    baseMinDamage = 2, baseMaxDamage = 3.2, baseMaxRange = 45, minDelta = 2, maxDelta = 3.2,
}
legacyGun:getModData().SuQingMFSFirearmUpgrade = legacy
legacyGun.min, legacyGun.max, legacyGun.range = 4.2, 6.6, 70.5
legacyGun.parts = { {
    getType = function() return "ExampleRangePart" end,
    getMaxRange = function() return 3 end,
    getHitChance = function() return 2 end,
} }
legacyGun:setHitChance(52)
legacyGun.loaded = 1
assert(core.getState(legacyGun) == 5)
legacyGun.failSetter = true
AWCWF_ApplyPartStats(player, legacyGun)
assert(not legacy.maomaoOriginalRange and legacy.maomaoHitDelta == nil)
close(legacyGun:getHitChance(), 52)
close(legacyGun:getMinDamage(), 4.2)
close(legacyGun:getMaxRange(), 70.5)
AWCWF_ApplyPartStats(player, legacyGun)
AWCWF_ApplyPartStats(player, legacyGun)
close(legacyGun:getMinDamage(), 6.2)
close(legacyGun:getMaxDamage(), 9.8)
close(legacyGun:getMinRange(), 0)
close(legacyGun:getMaxRange(), 800)
close(legacyGun:getMaxSightRange(), 800)
close(legacyGun:getCriticalDamageMultiplier(), 8)
assert(legacyGun:getCurrentAmmoCount() == 1 and legacy.maomaoOriginalRange.maxWithoutParts == 45)
close(legacyGun:getHitChance(), 92)
legacyGun.parts, legacyGun.range, legacyGun.loaded = {}, 797, 0
legacyGun:setHitChance(legacyGun:getHitChance() - 2)
AWCWF_ApplyPartStats(player, legacyGun)
close(legacyGun:getMaxRange(), 800)
assert(core.commit(player, legacyGun, "reset", 5))
close(legacyGun:getHitChance(), 50)
close(legacyGun:getMinDamage(), 2.2)
close(legacyGun:getMaxDamage(), 3.4)
close(legacyGun:getMinRange(), 0.61)
close(legacyGun:getMaxRange(), 45)
close(legacyGun:getMaxSightRange(), 15)
