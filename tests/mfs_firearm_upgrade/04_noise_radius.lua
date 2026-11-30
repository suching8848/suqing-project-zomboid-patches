local fixture = MFSUpgradeFixture
local core = require("SuQingMFSFirearmUpgrade/Core")
local keys = "SuQingMFSFirearmUpgrade"

local stockCallbacks = {}
Hook = { Attack = {
    Add = function(callback) table.insert(stockCallbacks, callback) end,
    Remove = function(callback)
        for index, registered in ipairs(stockCallbacks) do
            if registered == callback then table.remove(stockCallbacks, index); return end
        end
        error("callback was not registered")
    end,
} }
Events = setmetatable({}, { __index = function(table, name)
    local event = { Add = function(_) end }
    table[name] = event
    return event
end })
ISBaseTimedAction = { derive = function() return {} end }
ISTimedActionQueue = { clear = function(_) end }
assert(require("TimedActions/ISReloadWeaponAction"))
local stock = stockCallbacks[1]
assert(type(stock) == "function" and #stockCallbacks == 1)
assert(require("MFS/NoisePanelReadout"))

assert(require("MFS/SilencerSet"))
AWCWF_GunShotProfiles = {}
assert(require("MFS/CustomGunShotSound"))

local player, _, gun = fixture.new(32, 24)
local client, server = false, false
function isClient() return client end
function isServer() return server end
function getPlayer() return player end
local sandbox = 1
function getSandboxOptions()
    return { getOptionByName = function(_, name)
        assert(name == "FirearmNoiseMultiplier")
        return { getValue = function() return sandbox end }
    end }
end

local function equipTestGun(weapon, original)
    local nativeScript = weapon.getScriptItem
    weapon.scriptSound = "PistolShoot"
    weapon.currentSound = weapon.scriptSound
    weapon.soundRadius, weapon.soundVolume = original.radius, original.volume
    weapon.baseSoundRadius, weapon.baseSoundVolume = original.radius, original.volume
    function weapon:isSelectFire() return false end
    function weapon:getFireMode() return "Single" end
    function weapon:isJammed() return false end
    function weapon:haveChamber() return false end
    function weapon:getAmmoPerShoot() return 1 end
    function weapon:getSwingSound() return self.currentSound end
    function weapon:setSwingSound(value) self.currentSound = value end
    function weapon:getWeaponPart(slot)
        return slot == "Canon" and self.suppressor or nil
    end
    function weapon:getScriptItem()
        local script = nativeScript(self)
        script.getSoundRadius = function() return self.baseSoundRadius end
        script.getSoundVolume = function() return self.baseSoundVolume end
        script.getSwingSound = function() return self.scriptSound end
        return script
    end
    player.primary = weapon
    return weapon
end

function player:getPrimaryHandItem() return self.primary end
function player:isAttackStarted() return false end
function player:isDoShove() return false end
function player:isUnlimitedAmmo() return false end
function player:isOutside() return not self.inside end
function player:DoAttack(_) self.attacks = (self.attacks or 0) + 1 end
function player:setRangedWeaponEmpty(value) self.empty = value end
function player:playRangedWeaponShootSound(name)
    self.played = name
end
function player:addWorldSoundUnlessInvisible(radius, volume, stress)
    if self.brokenSound then error("injected world sound failure") end
    if not self.invisible then table.insert(self.noise, {math.floor(radius), volume, stress}) end
end

local function fire(weapon, expected, panelValue)
    local before, volume = weapon.soundRadius, weapon.soundVolume
    assert(MFSUpgradeReadNoisePanel(weapon) == tostring(panelValue or expected), "actual MFS noise panel reads the applied radius")
    player.noise, player.played, player.attacks = {}, nil, 0
    weapon.loaded = 1
    stockCallbacks[1](player, 0, weapon)
    weapon.loaded = 0
    assert(weapon.soundRadius == before and weapon.soundVolume == volume, "firing does not change the MFS sound stats")
    assert(player.played == weapon:getSwingSound(), "stock audio event is passed through unchanged")
    assert(player.attacks == 1 and #player.noise == (player.invisible and 0 or 1), "one stock attack and world event")
    if not player.invisible then
        local noise = player.noise[1]
        assert(noise[1] == expected and noise[2] == volume and noise[3] == true, "only radius is scaled")
    end
end

equipTestGun(gun, MFSUpgradeG17Noise)
local expected = { [0] = 40, 36, 32, 28, 24, 20 }
for level = 0, 5 do
    if level > 0 then
        assert(core.commit(player, gun, "upgrade", level - 1))
    end
    local radius, percent = core.getNoiseRadius(gun)
    assert(radius == expected[level] and percent == 100 - 10 * level)
    assert(gun:getSoundRadius() == expected[level], "commit applies the MFS panel readout")
    for _ = 1, 3 do
        MFS_SyncEquippedWeaponState(player, gun, true)
        MFS_SyncEquippedWeaponState(player, gun, false)
        fire(gun, expected[level])
    end
end
print("MFS official G17: +0/+1/+5 radius 40/36/20, world sound strength " .. gun.soundVolume)

local migrated = equipTestGun(fixture.newWeapon("Base.G17_cat"), MFSUpgradeG17Noise)
local saved = {}
for key, value in pairs(gun.md[keys]) do saved[key] = value end
migrated.md[keys] = saved
MFS_SyncEquippedWeaponState(player, migrated, true)
fire(migrated, 20)
assert(migrated.md[keys] == saved and saved.soundRadius == nil, "uses unchanged saved v2 upgrade data")

migrated.suppressor = {
    getType = function() return "silencer_cat" end,
    getFullType = function() return "Base.silencer_cat" end,
}
MFS_SyncEquippedWeaponState(player, migrated, false)
assert(migrated.soundRadius == 7 and migrated.soundVolume == 25, "real MFS suppressor and upgrade stats")
local _, _, suppressedBase = core.getNoiseRadius(migrated)
assert(suppressedBase == 14, "integer MFS suppressor baseline is used once")
fire(migrated, 7)
player.inside, sandbox = true, 1.25
fire(migrated, 4, 7)
player.inside, sandbox = false, 1
migrated.suppressor = nil
MFS_SyncEquippedWeaponState(player, migrated, false)
fire(migrated, 20)

player.invisible = true
fire(migrated, 20)
player.invisible = false
player.noise, player.played = {}, nil
stockCallbacks[1](player, 0, migrated)
assert(#player.noise == 0 and player.played == nil and player.empty and migrated.soundRadius == 20, "dry fire emits no sound")
player.brokenSound, migrated.loaded = true, 1
assert(not pcall(stockCallbacks[1], player, 0, migrated))
player.brokenSound, migrated.loaded = false, 0
assert(migrated.soundRadius == 20, "an attack error leaves the effective radius intact")
fire(migrated, 20)
client = true
MFS_SyncEquippedWeaponState(player, migrated, true)
fire(migrated, 40)
client, server = false, true
MFS_SyncEquippedWeaponState(player, migrated, true)
fire(migrated, 40)
server = false

local dedicatedPlayer, _, dedicated = fixture.new(45, 35)
dedicated.fullType = "Base.MaoMaoDianLanZhuZui"
dedicated.ammo = "Base.MaoMaoEnergyBullet"
equipTestGun(dedicated, MFSUpgradeMaoMaoNoise)
local dedicatedExpected = { [0] = 15, 14, 12, 11, 9, 8 }
for level = 0, 5 do
    if level > 0 then assert(core.commit(dedicatedPlayer, dedicated, "upgrade", level - 1)) end
    local radius, percent = core.getNoiseRadius(dedicated)
    assert(radius == dedicatedExpected[level] and percent == 100 - level * 10)
    MFS_SyncEquippedWeaponState(player, dedicated, true)
    fire(dedicated, dedicatedExpected[level])
end
assert(core.commit(dedicatedPlayer, dedicated, "maomao", 5))
assert(dedicated.md[keys].maomao and dedicated:getMaxRange() == 800)
local radius, percent = core.getNoiseRadius(dedicated)
assert(radius == 8 and percent == 50, "the special upgrade keeps the ordinary +5 noise radius")
fire(dedicated, 8)
assert(core.commit(dedicatedPlayer, dedicated, "reset", 5))
fire(dedicated, 15)
print("Nekomata DianLanZhuZui: +0/+1/+5 radius 15/14/8, world sound strength " .. dedicated.soundVolume)

player.primary = gun
assert(core.commit(player, gun, "reset", 5))
fire(gun, 40)
assert(gun.md[keys] == nil)
local count = 0
for fullType, data in pairs(MFSUpgradePortedGuns) do
    local port = fixture.newWeapon(fullType, data.ammo)
    equipTestGun(port, data)
    assert(core.isSupported(port) and core.getNoiseRadius(port) == data.radius, fullType)
    fire(port, data.radius)
    local portState = {}
    for key, value in pairs(saved) do portState[key] = value end
    portState.fullType = fullType
    for _, level in ipairs({1, 5}) do
        portState.level = level
        portState.minDelta = portState.baseMinDamage * (level / 10)
        portState.maxDelta = portState.baseMaxDamage * (level / 10)
        port.md[keys] = portState
        MFS_SyncEquippedWeaponState(player, port, true)
        fire(port, math.floor(data.radius * (100 - level * 10) / 100 + 0.5))
    end
    if fullType == "Base.SQAzusaISO9" then
        print("Ported ISO9: +0/+1/+5 radius " .. data.radius .. "/" ..
            math.floor(data.radius * 0.9 + 0.5) .. "/" .. port.soundRadius .. ", world sound strength " .. port.soundVolume)
    end
    count = count + 1
end
assert(count == 19)
assert(#stockCallbacks == 1 and stockCallbacks[1] == stock, "stock Attack is the sole, unmodified world-noise hook")
