require "TimedActions/ISClothingExtraAction"

SuQingClothingWeight = SuQingClothingWeight or {}
local ClothingWeight = SuQingClothingWeight

local RECORD = "SuQingClothingWeightV1"
-- InventoryItem weights are Java floats. Treat a stored 0.8 as eligible.
local MIN_WEIGHT = 0.8

local function readWeight(item)
    local data = item:hasModData() and item:getModData()[RECORD]
    if type(data) == "number" and data > 0 and data < math.huge then
        return data
    end
end

local function writeWeight(item, weight)
    item:setActualWeight(weight)
    item:setWeight(weight)
    item:setCustomWeight(true)
    item:getModData()[RECORD] = weight
    local container = item:getContainer()
    if container then container:setDrawDirty(true) end
end

function ClothingWeight.CanLighten(item)
    if not item or not item:IsClothing() or readWeight(item) then return false end
    local weight = item:getActualWeight()
    return weight >= MIN_WEIGHT and weight < math.huge
end

function ClothingWeight.OnCreate(recipeData)
    local kept = recipeData:getAllKeepInputItems()
    if kept:size() ~= 1 then return end
    local item = kept:get(0)
    if ClothingWeight.CanLighten(item) then
        writeWeight(item, item:getActualWeight() * 0.5)
    end
end

if not ClothingWeight.copyHookInstalled then
    local createItemNew = ISClothingExtraAction.createItemNew
    function ISClothingExtraAction:createItemNew(item, newItem)
        local result = createItemNew(self, item, newItem)
        if result and result:IsClothing() then
            local stored = readWeight(item)
            if stored then
                if item:getFullType() == result:getFullType() then
                    writeWeight(result, stored)
                else
                    -- Hood, sleeve and tailoring variants may have a different post-TrueWeight base.
                    local base = result:getActualWeight()
                    if base > 0 and base < math.huge then
                        writeWeight(result, base * 0.5)
                    end
                end
            end
        end
        return result
    end
    ClothingWeight.copyHookInstalled = true
end
