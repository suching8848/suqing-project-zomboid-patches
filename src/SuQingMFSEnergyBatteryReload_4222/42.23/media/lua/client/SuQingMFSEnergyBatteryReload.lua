require "TimedActions/ISLoadBulletsInMagazine"
require "TimedActions/ISInventoryTransferAction"
require "ISUI/ISFirearmRadialMenu"

local DEVICE = "Base.cat_AutoReload"
local BATTERY = "Base.Battery"
local MAGAZINE = "Base.MaoMaoDianLanZhuZuiMag"
local RIFLE = "Base.MaoMaoDianLanZhuZui"
local ENERGY = "Base.MaoMaoEnergyBullet"
local CAPACITY = 100

local function owns(player, item)
    return item and item:getContainer() and player:getInventory():contains(item, true)
end

local function visitDevices(player, visit)
    local worn = player:getWornItem(ItemBodyLocation.LEFT_MIDDLE_FINGER)
    if owns(player, worn) and worn:getFullType() == DEVICE then
        local match = visit(worn:getInventory())
        if match then return match end
    end
    local devices = player:getInventory():getItemsFromFullType(DEVICE)
    for i = 0, devices:size() - 1 do
        local device = devices:get(i)
        if device ~= worn then
            local match = visit(device:getInventory())
            if match then return match end
        end
    end
end

local function findBattery(player)
    return visitDevices(player, function(container)
        local items = container:getItemsFromFullType(BATTERY)
        for i = 0, items:size() - 1 do
            local battery = items:get(i)
            if battery:getContainer() == container and battery:getCurrentUses() > 0 then return battery end
        end
    end)
end

local function findSpace(player, battery)
    return visitDevices(player, function(container)
        if container ~= battery:getContainer() and container:isItemAllowed(battery)
                and container:hasRoomFor(player, battery) then
            return container
        end
    end)
end

local function canFill(player, magazine)
    if isClient() or isServer() or not owns(player, magazine) or magazine:getFullType() ~= MAGAZINE then
        return false
    end
    local ammo = magazine:getAmmoType()
    return ammo and ammo:getItemKey() == ENERGY and magazine:getMaxAmmo() == CAPACITY
        and magazine:getCurrentAmmoCount() < CAPACITY
end

local FillAction = ISLoadBulletsInMagazine:derive("SuQingEnergyMagazineBatteryFill")

function FillAction:isValid()
    return ISLoadBulletsInMagazine.isValid(self) and canFill(self.character, self.magazine)
        and findBattery(self.character) ~= nil
end

function FillAction:start()
    if not self:isValid() then
        self:forceStop()
        return
    end
    -- The native start method requires loose ammo; use the same animation setup with the battery.
    self.ammoCountStart = self.magazine:getCurrentAmmoCount()
    self.ammoCount = CAPACITY - self.ammoCountStart
    self.magazine:setJobDelta(0)
    self:setOverrideHandModels(nil, "GunMagazine")
    self:setActionAnim(CharacterActionAnims.InsertBullets)
    self:initVars()
    self.loadedThisLoop = false
    self.updateLoadBulletsTime = 0
    self.character:setVariable("UpdateLoadBulletsTime", 0)
end

function FillAction:isLoadFinished()
    return not self:isValid()
end

local function fillFromBattery(player, target)
    local battery = findBattery(player)
    if not battery then return false end

    local source, before = battery:getContainer(), target:getCurrentAmmoCount()
    local ok, reason = pcall(function()
        source:Remove(battery)
        if source:contains(battery) or battery:getContainer() then error("battery was not removed") end
        target:setCurrentAmmoCount(CAPACITY)
        if target:getCurrentAmmoCount() ~= CAPACITY then error("magazine did not reach capacity") end
    end)
    if not ok then
        local restored, restoreError = pcall(function()
            if target:getCurrentAmmoCount() ~= before then target:setCurrentAmmoCount(before) end
            if not battery:getContainer() and not source:contains(battery) then source:AddItem(battery) end
            if target:getCurrentAmmoCount() ~= before or not source:contains(battery) then
                error("could not restore the original battery or ammo count")
            end
        end)
        print("[SuQingMFSEnergyBatteryReload] fill failed: " .. tostring(reason))
        if not restored then
            print("[SuQingMFSEnergyBatteryReload] rollback failed: " .. tostring(restoreError))
        end
        return false
    end
    target:getContainer():setDrawDirty(true)
    return true
end

function FillAction:animEvent(event, parameter)
    if event ~= "InsertBullet" then
        return ISLoadBulletsInMagazine.animEvent(self, event, parameter)
    end
    if self.loadedThisLoop or self:isLoadFinished() then return end
    self.loadedThisLoop = true
    if not fillFromBattery(self.character, self.magazine) then
        self:forceStop()
        return
    end
    local lowSkill = self.character:getPerkLevel(Perks.Reloading) < 5
    if ZombRand(lowSkill and 2 or 5) == 0 then
        addXp(self.character, Perks.Reloading, lowSkill and 4 or 1)
    end
end

local function queueFill(player, magazine)
    if not canFill(player, magazine) or not findBattery(player) then return end
    ISInventoryPaneContextMenu.transferIfNeeded(player, magazine)
    ISTimedActionQueue.add(ISLoadBulletsInMagazine.new(FillAction, player, magazine,
        CAPACITY - magazine:getCurrentAmmoCount()))
end

local function queueStore(player, battery)
    if not owns(player, battery) then return end
    local destination = findSpace(player, battery)
    if destination then
        ISTimedActionQueue.add(ISInventoryTransferAction:new(player, battery, battery:getContainer(), destination))
    end
end

local function fillInventoryMenu(playerNum, context, selection)
    if isClient() or isServer() then return end
    local player = getSpecificPlayer(playerNum)
    if not player then return end
    local items = ISInventoryPane.getActualItems(selection)
    local itemType = items[1] and items[1]:getFullType()
    if itemType ~= BATTERY and itemType ~= MAGAZINE then return end
    for _, item in ipairs(items) do
        if item:getFullType() ~= itemType then return end
    end

    if itemType == BATTERY then
        for _, battery in ipairs(items) do
            if owns(player, battery) and findSpace(player, battery) then
                context:addOption(getText("ContextMenu_SuQingEnergyBattery_Store"), player, queueStore, battery)
                return
            end
        end
    elseif findBattery(player) then
        for _, magazine in ipairs(items) do
            if canFill(player, magazine) then
                context:addOption(getText("ContextMenu_SuQingEnergyBattery_Fill"), player, queueFill, magazine)
                return
            end
        end
    end
end

local function eligibleMagazine(item, player)
    return item:getFullType() == MAGAZINE and canFill(player, item)
end

local function compareAmmo(a, b)
    return a:getCurrentAmmoCount() - b:getCurrentAmmoCount()
end

-- Let the original wheel build all of its usual slices first.
local fillFirearmMenu = ISFirearmRadialMenu.fillMenu
function ISFirearmRadialMenu:fillMenu()
    fillFirearmMenu(self)
    if isClient() or isServer() then return end
    local weapon, player = self:getWeapon(), self.character
    if not weapon or weapon:getFullType() ~= RIFLE or not findBattery(player) then return end

    local magazine = player:getInventory():getBestEvalArgRecurse(eligibleMagazine, compareAmmo, player)
    if not magazine then return end
    local title = getText("IGUI_SuQingEnergyBattery_QuickFill") .. "\\n"
        .. getText("IGUI_FirearmRadial_AmmoCount", magazine:getCurrentAmmoCount(), CAPACITY)
    getPlayerRadialMenu(self.playerNum):addSlice(title, getTexture("media/ui/FirearmRadial_BulletsIntoMagazine.png"),
        queueFill, player, magazine)
end

Events.OnFillInventoryObjectContextMenu.Add(fillInventoryMenu)
