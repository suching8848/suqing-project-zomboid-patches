local core = require("SuQingMFSFirearmUpgrade/Core")
local fixture = MFSUpgradeFixture
local close = fixture.close
local rifleType = "GFL2.NightRoaming"
local powderType = "Base.GunPowder"
local stateKey = "SuQingMFSFirearmUpgrade"
local prefix = "UI_SuQingMFSFirearmUpgrade_Error_"

local function newRifle()
    local gun = fixture.newWeapon(rifleType, "Base.308Bullets")
    gun.baseMin, gun.baseMax = 2.4, 3.4
    gun.baseRange, gun.baseSoundRadius, gun.baseWearRoll = 92, 52, 2000
    gun.min, gun.max, gun.range, gun.soundRadius = gun.baseMin, gun.baseMax, gun.baseRange, gun.baseSoundRadius
    gun.hitChance, gun.critChance, gun.critMultiplier, gun.wearRoll = 62, 40, 5.5, gun.baseWearRoll
    function gun:getWeaponPart() return nil end
    return gun
end

local originalInstanceItem = instanceItem
function instanceItem(fullType)
    if fullType == rifleType then return newRifle() end
    return originalInstanceItem(fullType)
end

local function setup(uses)
    local player, inventory = fixture.new(30, 21)
    local rifle = inventory:AddItem(newRifle())
    -- Existing attachment deltas belong outside the bare-gun multipliers.
    rifle:setMinDamage(rifle.baseMin + 0.2)
    rifle:setMaxDamage(rifle.baseMax + 0.4)
    rifle:setMaxRange(rifle.baseRange + 4)
    rifle:setHitChance(68)
    local powder = { fullType = powderType, class = "DrainableComboItem", uses = uses }
    function powder:getFullType() return self.fullType end
    function powder:getContainer() return self.container end
    function powder:getCurrentUses() return math.floor(self.uses) end
    function powder:getCurrentUsesFloat() return self.uses end
    function powder:setCurrentUsesFloat(value) self.uses = value end
    function powder:Use()
        self.uses = self.uses - 1
        if self.uses < 1 then self.container:Remove(self) end
    end
    inventory.bag:AddItem(powder)
    return player, inventory, rifle, powder
end

local function upgradeToFive(player, gun)
    for level = 0, 4 do
        assert(core.commit(player, gun, "upgrade", level))
    end
end

local function applySpecial(player, gun, level)
    local quote, reason = core.getQuote(player, gun, "gfl2")
    assert(quote and not reason and quote.nextLevel == level)
    assert(quote.tools.screwdriver and not quote.tools.hammer)
    assert(#quote.materials == 1 and quote.materials[1].type == powderType)
    assert(quote.materials[1].count == 1 and quote.materials[1].drainable)
    assert(core.commit(player, gun, "gfl2", level))
    assert(core.getState(gun) == level and core.isGfl2Upgraded(gun))
    local blocked, repeated = core.getQuote(player, gun, "gfl2")
    assert(not blocked and repeated == prefix .. "Gfl2Already")
end

for _, specialFirst in ipairs({false, true}) do
    local player, inventory, gun, powder = setup(2.25)
    if specialFirst then
        applySpecial(player, gun, 0)
        close(gun.min, 5)
        close(gun.max, 7.2)
        close(gun.range, 119)
        close(gun.hitChance, 118)
        close(gun.soundRadius, 26)
        close(gun.critChance, 40)
        close(gun.wearRoll, 2000)
        assert(fixture.count(inventory, fixture.metal) == 30 and fixture.count(inventory, fixture.polymer) == 21)
        upgradeToFive(player, gun)
    else
        upgradeToFive(player, gun)
        applySpecial(player, gun, 5)
    end
    close(gun.min, 7.4)
    close(gun.max, 10.6)
    close(gun.range, 176.5)
    close(gun.hitChance, 118)
    close(gun.soundRadius, 13)
    close(gun.critChance, 140)
    close(gun.critMultiplier, 11)
    close(gun.wearRoll, 4000)
    close(powder:getCurrentUsesFloat(), 1.25)
    assert(fixture.count(inventory, fixture.metal) == 0 and fixture.count(inventory, fixture.polymer) == 0)
    assert(fixture.count(inventory, "Base.Screwdriver") == 1)

    -- The game stores damage, range and hit as absolute fields. The sync hook
    -- reconstructs transient fields on a new instance without adding the bonus again.
    local reloaded = newRifle()
    reloaded.min, reloaded.max, reloaded.range, reloaded.hitChance = gun.min, gun.max, gun.range, gun.hitChance
    reloaded:getModData()[stateKey] = gun:getModData()[stateKey]
    AWCWF_ApplyPartStats(player, reloaded)
    AWCWF_ApplyPartStats(player, reloaded)
    close(reloaded.soundRadius, 13)
    close(reloaded.wearRoll, 4000)
    close(reloaded.critChance, 140)
    close(reloaded.hitChance, 118)
    close(reloaded.range, 176.5)
    close(reloaded.min, 7.4)
    local reset = assert(core.getQuote(player, gun, "reset"))
    close(reset.noiseRadius, 52)
    close(reset.hitChance, 68)
    assert(core.commit(player, gun, "reset", 5))
    assert(core.getState(gun) == 0 and not core.isGfl2Upgraded(gun))
    close(gun.min, 2.6)
    close(gun.max, 3.8)
    close(gun.range, 96)
    close(gun.hitChance, 68)
    close(gun.soundRadius, 52)
    close(powder:getCurrentUsesFloat(), 1.25)
end

do
    local player, inventory, gun, powder = setup(1)
    local screwdriver = inventory:getFirstTagEvalRecurse(ItemTag.SCREWDRIVER, function() return true end)
    local hammer = inventory:getFirstTagEvalRecurse(ItemTag.HAMMER, function() return true end)
    hammer:getContainer():Remove(hammer)
    screwdriver.broken = true
    local _, reason = core.getQuote(player, gun, "gfl2")
    assert(reason == prefix .. "Screwdriver")
    screwdriver.broken = false
    gun.loaded = 1
    _, reason = core.getQuote(player, gun, "gfl2")
    assert(reason == prefix .. "Unload")
    gun.loaded = 0

    gun.failSetter = true
    assert(not core.commit(player, gun, "gfl2", 0))
    assert(powder:getContainer() == inventory.bag and powder:getCurrentUses() == 1)
    assert(not core.isGfl2Upgraded(gun) and gun:getModData()[stateKey] == nil)
    close(gun.min, 2.6)
    close(gun.max, 3.8)
    close(gun.range, 96)
    close(gun.hitChance, 68)
    close(gun.soundRadius, 52)

    local originalSilencers = AWCWF_SilencerSet
    AWCWF_SilencerSet = { Canon = { TestSuppressor = { SoundRadiusModifier = 0.75 } } }
    function gun:getWeaponPart(slot)
        if slot == "Canon" then return { getType = function() return "TestSuppressor" end } end
    end
    applySpecial(player, gun, 0)
    assert(not powder:getContainer())
    close(gun.soundRadius, 20)
    assert(core.commit(player, gun, "reset", 0))
    close(gun.soundRadius, 39)
    _, reason = core.getQuote(player, gun, "gfl2")
    assert(reason == prefix .. "GunPowder")
    AWCWF_SilencerSet = originalSilencers

    _, reason = core.getQuote(player, fixture.newWeapon(), "gfl2")
    assert(reason == prefix .. "Unsupported")
    gun.melee = true
    assert(not core.isGfl2Firearm(gun))
end

instanceItem = originalInstanceItem

