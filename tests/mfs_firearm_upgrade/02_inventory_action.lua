local player, inventory, gun, sameModel = MFSUpgradeFixture.new(2, 1)
local fixture = MFSUpgradeFixture
local core = require("SuQingMFSFirearmUpgrade/Core")
local prefix = "UI_SuQingMFSFirearmUpgrade_"

function player:isTimedActionInstant() return false end
function player:Say(text) self.lastMessage = text end
function player:setMetabolicTarget(target) self.metabolicTarget = target end
function gun:setJobType(text) self.jobType = text end
function gun:setJobDelta(delta) self.jobDelta = delta end
function gun:getContainer()
    local container = self.container
    if container then
        container.setDrawDirty = function(target, dirty) target.drawDirty = dirty end
    end
    return container
end

function getText(key, ...)
    local args = { ... }
    local text = assert(MFSUpgradeTranslations[key], "untranslated key: " .. tostring(key))
    return (text:gsub("%%(%d+)", function(index) return assert(args[tonumber(index)], key) end))
end
local menuPlayer = player
function getSpecificPlayer(index) if index == 0 then return menuPlayer end end
function getItemNameFromFullType(fullType) return fullType end

local fill
local sightUpdate
Events = {
    OnFillInventoryObjectContextMenu = { Add = function(listener) fill = listener end },
    OnPlayerUpdate = { Add = function(listener) sightUpdate = listener end },
    OnEquipPrimary = { Add = function(listener) assert(listener == sightUpdate) end },
    OnPlayerDeath = { Add = function(listener) assert(listener == sightUpdate) end },
}
ISInventoryPane = { getActualItems = function(items) return items end }
local accessible = {}
ISInventoryPaneContextMenu = {
    getContainers = function(character)
        assert(character == menuPlayer)
        return fixture.list(accessible)
    end,
}

ISToolTip = {
    new = function()
        return { initialise = function(self) self.initialised = true end }
    end,
}
ISTimedActionQueue = {
    add = function(action)
        assert(action:isValidStart())
        ISTimedActionQueue.last = action
    end,
}
ISBaseTimedAction = {
    derive = function(self)
        return setmetatable({}, { __index = self })
    end,
    new = function(self, character)
        return setmetatable({ character = character }, { __index = self })
    end,
    isValidStart = function(self) return self:isValid() end,
    setActionAnim = function(self, name) self.animation = name end,
    getJobDelta = function() return 0.25 end,
    perform = function(self) self.performed = true end,
    stop = function(self) self.stopped = true end,
}
Metabolics = { UsingTools = "tools" }

local function newContext()
    local context = { options = {} }
    function context:addOption(label, target, callback, ...)
        local option = { label = label, target = target, callback = callback, args = { ... } }
        self.options[#self.options + 1] = option
        return option
    end
    context.getNew = newContext
    function context:addSubMenu(option, submenu) option.submenu = submenu end
    return context
end

require("SuQingMFSFirearmUpgradeMenu")
assert(fill and sightUpdate, "inventory and sight callbacks must be registered")

local function options(items)
    local context = newContext()
    fill(0, context, items)
    return context.options
end

local function choose(option)
    assert(not option.notAvailable)
    option.callback(option.target, option.args[1], option.args[2], option.args[3])
    return assert(ISTimedActionQueue.last)
end

assert(#options({ gun, sameModel }) == 0, "multi-selection must not queue upgrades")
local first = options({ gun })
assert(#first == 2 and first[2].label == getText(prefix .. "MenuWithLevel", "0", "5"))
assert(first[1].label == getText(prefix .. "Maintain") and first[1].notAvailable)
assert(first[1].toolTip.description == getText(prefix .. "Error_DryTowel"))
local upgrade = first[2].submenu.options[1]
assert(upgrade.label == getText(prefix .. "Upgrade", "1"))
assert(upgrade.toolTip.initialised)
assert(upgrade.toolTip.description:find("1.70", 1, true) and upgrade.toolTip.description:find("1.87", 1, true))
assert(upgrade.toolTip.description:find("20.0%", 1, true) and upgrade.toolTip.description:find("40.0%", 1, true))
assert(upgrade.toolTip.description:find("×2.20", 1, true))
assert(upgrade.toolTip.description:find("51.00 tiles", 1, true))
assert(upgrade.toolTip.description:find("56.10 tiles", 1, true))
assert(upgrade.toolTip.description:find("1/118 → 1/131", 1, true))
assert(upgrade.toolTip.description:find("170 tiles (100%) → 153 tiles (90%)", 1, true))
assert(upgrade.toolTip.description:find("Audible gunshot volume 100% → 98%", 1, true))
assert(upgrade.toolTip.description:find(fixture.metal, 1, true))
assert(upgrade.toolTip.description:find("Base.Screwdriver", 1, true))

local action = choose(upgrade)
action:start()
action:update()
assert(action.animation == "Craft" and gun.jobDelta == 0.25 and player.metabolicTarget == Metabolics.UsingTools)
action:stop()
assert(action.stopped and gun.jobDelta == 0 and core.getState(gun) == 0)
assert(fixture.count(inventory, fixture.metal) == 2 and fixture.count(inventory, fixture.polymer) == 1)

action = choose(upgrade)
action:start()
assert(action:isValid())
assert(action:complete())
action:perform()
assert(action.performed and gun.jobDelta == 0 and gun:getContainer().drawDirty)
assert(core.getState(gun) == 1)
fixture.close(gun.critChance, 40)
fixture.close(gun.critMultiplier, 2.2)
fixture.close(gun.range, 56.1)
assert(gun.wearRoll == 131 and gun.condition == 19)
assert(gun:getSoundRadius() == 153, "MFS reads the upgraded radius immediately")
assert(player.lastMessage == getText(prefix .. "Upgraded", "1"))
assert(fixture.count(inventory, fixture.metal) == 0 and fixture.count(inventory, fixture.polymer) == 0)

local nextOptions = options({ gun })[2].submenu.options
assert(#nextOptions == 2 and nextOptions[1].notAvailable)
assert(nextOptions[1].toolTip.description:find(getText(prefix .. "Error_Materials"), 1, true))
assert(nextOptions[1].toolTip.description:find(fixture.metal, 1, true))
-- An upstream change to the ammo type must not strand a saved upgrade.
gun.ammo = "Base.GrenadeAmmo"
local specialOptions = options({ gun })[1].submenu.options
assert(#specialOptions == 1, "previously upgraded special weapon should offer reset only")
local reset = specialOptions[1]
assert(reset.label == getText(prefix .. "Reset"))
assert(choose(reset):complete())
assert(core.getState(gun) == 0 and player.lastMessage == getText(prefix .. "ResetDone"))
fixture.close(gun.min, gun.baseMin)
fixture.close(gun.max, gun.baseMax)
fixture.close(gun.critChance, 20)
fixture.close(gun.critMultiplier, 2)
fixture.close(gun.range, gun.baseRange)
assert(gun.wearRoll == 118 and gun.condition == 19)
assert(gun:getSoundRadius() == 170, "clearing an old upgrade restores radius after an ammo-family change")
assert(fixture.count(inventory, fixture.metal) == 0 and fixture.count(inventory, fixture.polymer) == 0)

gun.ammo = 'Base.Bullets9mm'
gun.chambered = true
local loaded = options({ gun })[2].submenu.options[1]
assert(loaded.notAvailable and loaded.toolTip.description:find(getText(prefix .. "Error_Unload"), 1, true))
gun.chambered = false



local function dryTowel(uses)
    local towel = { class = "DrainableComboItem", fullType = "Base.BathTowel", uses = uses }
    function towel:getFullType() return self.fullType end
    function towel:getDisplayName() return self.fullType end
    function towel:getCurrentUses() return self.uses end
    function towel:setCurrentUses(value) self.uses = value end
    function towel:getContainer() return self.container end
    function towel:isWet() return self.wet == true end
    function towel:Use()
        if self.failUse then return end
        self.uses = self.uses - 1
        if self.uses == 0 and not self.failReplacement then
            local bag = self.container
            bag:AddItem({
                fullType = "Base.BathTowelWet",
                getFullType = function(self) return self.fullType end,
            })
            bag:Remove(self)
        end
    end
    return towel
end

local function maintenanceOption()
    local option = options({ gun })[1]
    assert(option.label == getText(prefix .. "Maintain"))
    return option
end

local function maintenanceBlocked(reason)
    local option = maintenanceOption()
    assert(option.notAvailable and option.toolTip.description == getText(prefix .. "Error_" .. reason))
end

local towel = inventory.bag:AddItem(dryTowel(2))
local empty = inventory:AddItem(dryTowel(0))
local wet = inventory:AddItem(dryTowel(3))
wet.wet = true
local option = maintenanceOption()
assert(not option.notAvailable)
assert(option.toolTip.description:find("19/25 → 20/25", 1, true))
assert(option.toolTip.description:find("2 → 1", 1, true))

local wipe = choose(option)
wipe:start()
wipe:stop()
assert(wipe.stopped and gun.condition == 19 and towel.uses == 2)

wipe = choose(maintenanceOption())
inventory.bag:Remove(towel)
assert(not wipe:isValid() and not wipe:complete() and gun.condition == 19 and towel.uses == 2)
inventory.bag:AddItem(towel)

wipe = choose(maintenanceOption())
gun.condition = 18
assert(not wipe:isValid() and not wipe:complete() and gun.condition == 18 and towel.uses == 2)
gun.condition = 19

for _, flag in ipairs({ "loaded", "clip", "chambered", "spent" }) do
    gun[flag] = flag == "loaded" and 1 or true
    maintenanceBlocked("Unload")
    gun[flag] = flag == "loaded" and 0 or false
end
gun.condition = 25
maintenanceBlocked("FullCondition")
gun.condition = 0
maintenanceBlocked("Broken")
gun.condition = 19

towel.failUse = true
assert(not choose(maintenanceOption()):complete())
assert(gun.condition == 19 and towel.uses == 2)
towel.failUse = false
gun.failCondition = true
assert(not choose(maintenanceOption()):complete())
assert(gun.condition == 19 and towel.uses == 2)
gun.failCondition = false

wipe = choose(maintenanceOption())
wipe:start()
assert(gun.jobType == getText(prefix .. "Wiping"))
assert(wipe:complete())
wipe:perform()
assert(wipe.performed and gun.condition == 20 and towel.uses == 1 and sameModel.condition == 19)
assert(player.lastMessage == getText(prefix .. "Maintained", "20", "25"))
assert(not wipe:complete() and gun.condition == 20 and towel.uses == 1)

gun.condition = 24
towel.failReplacement = true
assert(not choose(maintenanceOption()):complete())
assert(gun.condition == 24 and towel.uses == 1 and inventory:contains(towel, true))
assert(fixture.count(inventory, "Base.BathTowelWet") == 0)
towel.failReplacement = false
assert(choose(maintenanceOption()):complete())
assert(gun.condition == 25 and gun.conditionMax == 25 and not inventory:contains(towel, true))
assert(fixture.count(inventory, "Base.BathTowelWet") == 1 and wet.uses == 3 and empty.uses == 0)
assert(core.getState(gun) == 0 and gun.wearRoll == 118)
maintenanceBlocked("FullCondition")
gun.condition = 24
maintenanceBlocked("DryTowel")

local ordinaryPlayer, _, ordinaryGun = fixture.new(30, 21)
menuPlayer = ordinaryPlayer
for level = 0, 4 do
    assert(core.commit(ordinaryPlayer, ordinaryGun, "upgrade", level))
end
local ordinaryOptions = options({ ordinaryGun })[2].submenu.options
assert(#ordinaryOptions == 2 and ordinaryOptions[1].label == getText(prefix .. "AtMaxLevel"))
assert(ordinaryOptions[2].label == getText(prefix .. "Reset"))

-- The cat-specific option uses the normal timed action and costs one +5 upgrade.
local cat = MFSUpgradeMaoMaoFixture
local catRifle = cat.rifle
menuPlayer = cat.tester
menuPlayer.isTimedActionInstant, menuPlayer.Say = player.isTimedActionInstant, player.Say
catRifle.setJobType, catRifle.setJobDelta, catRifle.getContainer = gun.setJobType, gun.setJobDelta, gun.getContainer
local catOptions = options({ catRifle })[2].submenu.options
assert(#catOptions == 3 and catOptions[1].notAvailable)
local maoMao = catOptions[2]
assert(maoMao.label == getText(prefix .. "MaoMao"))
assert(maoMao.toolTip.description:find("10/10", 1, true))
assert(maoMao.toolTip.description:find("8/8", 1, true))
assert(maoMao.toolTip.description:find("6.00–9.60", 1, true))
assert(maoMao.toolTip.description:find("0.00–800.00", 1, true))
assert(maoMao.toolTip.description:find("×8.00", 1, true))
assert(maoMao.toolTip.description:find("50% → 90%", 1, true))
local catAction = choose(maoMao)
assert(catAction.maxTime == 90)
catAction:start()
assert(catRifle.jobType == getText(prefix .. "MaoMaoWorking"))
assert(catAction:complete())
assert(menuPlayer.lastMessage == getText(prefix .. "MaoMaoDone"))
fixture.close(catRifle:getMinDamage(), 6)
fixture.close(catRifle:getMaxDamage(), 9.6)
fixture.close(catRifle:getMinRange(), 0)
fixture.close(catRifle:getMinRangeRanged(), 0)
fixture.close(catRifle:getMaxRange(), 800)
fixture.close(catRifle:getMaxSightRange(), 800)
fixture.close(catRifle:getHitChance(), 90)
assert(not catAction:complete() and menuPlayer.lastMessage == getText(prefix .. "Error_MaoMaoAlready"))
assert(fixture.count(cat.inventory, fixture.metal) == 0 and fixture.count(cat.inventory, fixture.polymer) == 0)
assert(options({ catRifle })[2].submenu.options[2].notAvailable)


-- GFL2 uses the same right-click and timed-action path as other upgrades.
do
    local specialPlayer, specialInventory = fixture.new(0, 0)
    menuPlayer = specialPlayer
    menuPlayer.isTimedActionInstant, menuPlayer.Say = player.isTimedActionInstant, player.Say
    local rifle = specialInventory:AddItem(fixture.newWeapon("GFL2.NightRoaming", "Base.308Bullets"))
    rifle.setJobType, rifle.setJobDelta, rifle.getContainer = gun.setJobType, gun.setJobDelta, gun.getContainer
    local powder = { uses = 2, class = "DrainableComboItem", fullType = "Base.GunPowder" }
    function powder:getFullType() return "Base.GunPowder" end
    function powder:getContainer() return self.container end
    function powder:getCurrentUses() return self.uses end
    function powder:getCurrentUsesFloat() return self.uses end
    function powder:Use() self.uses = self.uses - 1 end
    local powderBox = fixture.newContainer()
    function powderBox:getType() return "crate" end
    powderBox:AddItem(powder)
    accessible = { powderBox }
    local actions = options({rifle})[2].submenu.options
    assert(#actions == 2 and actions[2].label == getText(prefix .. "Gfl2"))
    assert(actions[2].toolTip.description:find("Base.GunPowder", 1, true))
    assert(not actions[2].toolTip.description:find("Base.Hammer", 1, true))
    assert(actions[2].toolTip.description:find("50% → 100%", 1, true))
    assert(not actions[2].notAvailable, actions[2].toolTip.description)
    local action = choose(actions[2])
    assert(action.maxTime == 90)
    action:start()
    assert(rifle.jobType == getText(prefix .. "Gfl2Working"))
    assert(action:complete() and powder.uses == 1)
    assert(specialPlayer.lastMessage == getText(prefix .. "Gfl2Done"))
    local upgraded = options({rifle})[2]
    assert(upgraded.label:find(getText(prefix .. "Gfl2"), 1, true))
    assert(upgraded.submenu.options[2].notAvailable)
    assert(upgraded.submenu.options[3].label == getText(prefix .. "Reset"))
    assert(choose(upgraded.submenu.options[3]):complete())
    assert(not core.isGfl2Upgraded(rifle) and powder.uses == 1)
    assert(powder:getContainer() == powderBox)
    accessible = {}
end


-- Normal right-click action uses the live crafting container list.
do
    local actor, inv, firearm = fixture.new(1, 0)
    actor.Say, actor.isTimedActionInstant = player.Say, player.isTimedActionInstant
    actor.setMetabolicTarget = player.setMetabolicTarget
    firearm.setJobType, firearm.setJobDelta, firearm.getContainer = gun.setJobType, gun.setJobDelta, gun.getContainer
    menuPlayer = actor
    local box, floor, hidden = fixture.newContainer(), fixture.newContainer(), fixture.newContainer()
    function box:getType() return "crate" end
    function floor:getType() return "floor" end
    function hidden:getType() return "bag" end
    local pocket = inv:getAllTypeRecurse(fixture.metal):get(0)
    local metal = box:AddItem(fixture.newItem(fixture.metal))
    local polymer = box:AddItem(fixture.newItem(fixture.polymer))
    floor:AddItem(fixture.newItem(fixture.metal))
    floor:AddItem(fixture.newItem(fixture.polymer))
    hidden:AddItem(fixture.newItem(fixture.metal))
    hidden:AddItem(fixture.newItem(fixture.polymer))
    box.bag = hidden

    accessible = { inv, floor }
    assert(options({firearm})[2].submenu.options[1].notAvailable)
    accessible = { inv, floor, box, box }
    local entry = options({firearm})[2].submenu.options[1]
    assert(entry.toolTip.description:find(getText(prefix .. "Components"), 1, true))
    assert(not entry.notAvailable)
    local work = choose(entry)
    accessible = { inv, floor }
    assert(not work:complete())
    assert(inv:contains(pocket, true) and box:contains(metal) and box:contains(polymer))
    assert(core.getState(firearm) == 0)

    accessible = { inv, box, box }
    box.failRemoval = polymer
    assert(not choose(options({firearm})[2].submenu.options[1]):complete())
    assert(inv:contains(pocket, true) and box:contains(metal) and box:contains(polymer), "rollback restores both origins")
    assert(core.getState(firearm) == 0)
    box.failRemoval = nil
    assert(choose(options({firearm})[2].submenu.options[1]):complete())
    assert(core.getState(firearm) == 1 and not inv:contains(pocket, true))
    assert(not box:contains(metal) and not box:contains(polymer))
    assert(#floor.items == 2 and #hidden.items == 2)
    accessible = {}
    menuPlayer = player
end
