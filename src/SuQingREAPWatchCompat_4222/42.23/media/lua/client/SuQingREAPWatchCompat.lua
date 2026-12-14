require "NPCs/BodyLocations"
require "TimedActions/ISWearClothing"
require "TimedActions/ISClothingExtraAction"

local function side(suffix, forearm, wrist, location)
    return {
        itemType = "Base.2dw_reapenforcearmourla" .. suffix,
        model = "Xreapenforcearmourla" .. suffix,
        forearm = forearm,
        wrist = wrist,
        location = ItemBodyLocation.get(ResourceLocation.of("suqing_reap_watch:forearm_" .. location)),
    }
end

local sides = {
    side("r", ItemBodyLocation.FORE_ARM_LEFT, ItemBodyLocation.LEFT_WRIST, "left"),
    side("l", ItemBodyLocation.FORE_ARM_RIGHT, ItemBodyLocation.RIGHT_WRIST, "right"),
}
local installed = false

local function inheritForearmRules(group, entry)
    local original = entry.forearm
    local location = entry.location
    group:getOrCreateLocation(location)
    group:moveLocationToIndex(location, group:indexOf(original) + 1)
    group:setExclusive(original, location)

    for index = 0, group:size() - 1 do
        local other = group:getLocationByIndex(index):getId()
        if other ~= location and other ~= original then
            if other ~= entry.wrist and group:isExclusive(original, other) then
                group:setExclusive(location, other)
            end
            if group:isHideModel(other, original) then
                group:setHideModel(other, location)
            end
            if group:isHideModel(original, other) then
                group:setHideModel(location, other)
            end
            if group:isAltModel(other, original) then
                group:setAltModel(other, location)
            end
            if group:isAltModel(original, other) then
                group:setAltModel(location, other)
            end
        end
    end
end

local function findSide(script)
    if not installed or not script then return nil end
    local location = script:getBodyLocation()
    for _, entry in ipairs(sides) do
        if location == entry.location or location == entry.wrist then
            return entry, location
        end
    end
end

local function isDigitalWatch(item)
    return instanceof(item, "AlarmClockClothing") and item:hasTag(ItemTag.DIGITAL)
end

local function enforceWristConflict(character, entry, incomingLocation)
    local arm = character:getWornItem(entry.location)
    local wrist = character:getWornItem(entry.wrist)
    if arm and wrist and not isDigitalWatch(wrist) then
        local displaced = incomingLocation == entry.wrist and arm or wrist
        character:removeWornItem(displaced)
    end
end

local function install()
    if installed then return end
    local group = BodyLocations.getGroup("Human")
    local scripts = getScriptManager()
    for _, entry in ipairs(sides) do
        local item = scripts:getItem(entry.itemType)
        if not item or not entry.location or not group:getLocation(entry.forearm)
                or item:getBodyLocation() ~= entry.forearm or item:getClothingItem() ~= entry.model then
            print("[SuQing REAP Watch] Expected Wardrobe definitions missing or changed; equipment patch skipped.")
            return
        end
        entry.script = item
    end

    for _, entry in ipairs(sides) do
        inheritForearmRules(group, entry)
        entry.script:setBodyLocation(entry.location)
    end
    installed = true
    print("[SuQing REAP Watch] Both REAP forearm locations configured.")
end

-- The engine applies exclusivity by slot. Restore the original conflict for
-- non-digital wrist items at the two normal equipment completion paths.
local wearComplete = ISWearClothing.complete
function ISWearClothing:complete()
    local item = self.item
    local entry, location = findSide(item)
    local result = wearComplete(self)
    if result and entry and self.character:getWornItem(location) == item then
        enforceWristConflict(self.character, entry, location)
    end
    return result
end

local extraComplete = ISClothingExtraAction.complete
function ISClothingExtraAction:complete()
    local script = self.extra and getScriptManager():getItem(self.extra)
    local entry, location = findSide(script)
    local previous = entry and self.character:getWornItem(location)
    local result = extraComplete(self)
    if result and entry then
        local worn = self.character:getWornItem(location)
        if worn and worn ~= previous and worn:getFullType() == script:getFullName() then
            enforceWristConflict(self.character, entry, location)
        end
    end
    return result
end

Events.OnGameBoot.Add(install)

Events.OnCreatePlayer.Add(function(_, character)
    if not installed then install() end
    if not installed then return end
    -- Older saves can still refer to the original slots by name.
    for _, entry in ipairs(sides) do
        local item = character:getWornItem(entry.forearm)
        if item and item:getFullType() == entry.itemType then
            character:removeWornItem(item, false)
            character:setWornItem(entry.location, item)
            enforceWristConflict(character, entry, entry.location)
        end
    end
end)
