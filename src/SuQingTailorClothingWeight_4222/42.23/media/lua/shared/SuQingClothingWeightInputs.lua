local MOD_ID = "SuQingTailorClothingWeight_4222"
local RECIPE_ID = "Base.SQ_ClothingWeightReduction"
local SEED_ITEM = "Base.Jacket_Padded"

SuQingClothingWeight = SuQingClothingWeight or {}
local ClothingWeight = SuQingClothingWeight

-- 42.23 may tag a script reached through a local NTFS junction with the
-- last mod in the roster. Validate this particular recipe before indexing it.
-- Accept the unmodified definition only. The source includes the exact Lua
-- callbacks, flags and seed. Never accept the id alone or an extra override.
local expectedBody = "craftRecipeSQ_ClothingWeightReduction{Icon=Item_Needle,timedAction=SewingCloth,time=180,Tags=TerziMasasiGelismis,category=TM_GarmentUpgrades,Tooltip=Tooltip_SQ_ClothingWeightReduction,AllowBatchCraft=False,OnTest=SuQingClothingWeight.CanLighten,OnCreate=SuQingClothingWeight.OnCreate,inputs{item1[Base.Jacket_Padded]mode:keepflags[IsNotWorn;AllowFavorite;AllowDestroyedItem;ItemCount],}outputs{}}"
local verifiedRecipe
local function matchesLocalRecipe(recipe)
    local bodies = recipe:getLoadedScriptBodies()
    if not bodies or bodies:size() ~= 2 or bodies:get(0) ~= recipe:getModID()
            or string.gsub(bodies:get(1), "%s+", "") ~= expectedBody then return false end
    if getScriptManager():getCraftRecipe(RECIPE_ID) ~= recipe
            or recipe:getCategory() ~= "TM_GarmentUpgrades" or recipe:getTime() ~= 180
            or recipe:getOutputs():size() ~= 0 or recipe:getInputs():size() ~= 1 then return false end
    local tags = recipe:getTags()
    if not tags or tags:size() ~= 1 or tags:get(0) ~= "TerziMasasiGelismis" then return false end
    local input = recipe:getInputs():get(0)
    local names = input:getItems()
    return input:isKeep() and not input:isAcceptsAnyItem() and names:size() == 1 and names:get(0) == SEED_ITEM
end

function ClothingWeight.IsWeightRecipe(recipe)
    if not recipe or recipe:getScriptObjectFullType() ~= RECIPE_ID then return false end
    if recipe:getModID() == MOD_ID or verifiedRecipe == recipe then return true end
    if matchesLocalRecipe(recipe) then
        verifiedRecipe = recipe
        return true
    end
    return false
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
        if itemType == clothing or itemType == watch
                or (itemType == ItemType.CONTAINER and ClothingWeight.IsReapBag(item)) then
            local name = item:getFullName()
            if name ~= SEED_ITEM then names:add(name) end
        end
    end
    print("[SuQingClothingWeight] indexed " .. names:size() .. " eligible item types")
end

Events.OnGameBoot.Add(registerClothingInputs)
