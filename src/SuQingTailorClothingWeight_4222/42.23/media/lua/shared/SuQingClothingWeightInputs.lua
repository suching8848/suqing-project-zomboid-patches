local MOD_ID = "SuQingTailorClothingWeight_4222"
local RECIPE_ID = "Base.SQ_ClothingWeightReduction"
local SEED_ITEM = "Base.Jacket_Padded"

SuQingClothingWeight = SuQingClothingWeight or {}
local ClothingWeight = SuQingClothingWeight

function ClothingWeight.IsWeightRecipe(recipe)
    return recipe and recipe:getScriptObjectFullType() == RECIPE_ID and recipe:getModID() == MOD_ID
end

local function registerClothingInputs()
    local scripts = getScriptManager()
    local recipe = scripts:getCraftRecipe(RECIPE_ID)
    if not ClothingWeight.IsWeightRecipe(recipe) then return end

    local inputs = recipe:getInputs()
    if inputs:size() ~= 1 then return end
    local input = inputs:get(0)
    local names = input:getItems()
    if input:isAcceptsAnyItem() or not input:isKeep() or names:size() ~= 1 or names:get(0) ~= SEED_ITEM then return end

    -- The native world dictionary pass resolves this recipe's explicit item names.
    local items = scripts:getAllItems()
    local clothing = ItemType.CLOTHING
    local watch = ItemType.ALARM_CLOCK_CLOTHING
    for i = 0, items:size() - 1 do
        local item = items:get(i)
        local itemType = item:getItemType()
        if itemType == clothing or itemType == watch then
            local name = item:getFullName()
            if name ~= SEED_ITEM then names:add(name) end
        end
    end
    print("[SuQingClothingWeight] indexed " .. names:size() .. " clothing types")
end

Events.OnGameBoot.Add(registerClothingInputs)
