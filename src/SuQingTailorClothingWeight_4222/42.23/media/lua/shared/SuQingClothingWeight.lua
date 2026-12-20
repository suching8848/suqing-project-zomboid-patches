require "TimedActions/ISClothingExtraAction"

SuQingClothingWeight = SuQingClothingWeight or {}
local ClothingWeight = SuQingClothingWeight

local armorOwners = require "SuQingClothingWeightArmor"
local RECORD = "SuQingClothingWeightV1"
-- InventoryItem weights are Java floats. Treat a stored 0.4 as eligible.
local MIN_WEIGHT = 0.4
local CHANNEL = "SuQingTailorClothingWeight_4222"
local WARDROBE = "4123567854998"
local TAILORED = "SuQingTailorTwoDimension_4222"

-- Exact item names and owners. Do not make either optional mod a requirement.
local reap = {}
local function garment(suffix, lined, waterproof)
    local id = "2dw_" .. suffix
    reap["Base." .. id] = WARDROBE
    if lined then
        local cut = "Base.SQTTDW_" .. id .. "_"
        reap[cut .. "Summer"] = TAILORED
        reap[cut .. "Winter"] = TAILORED
        if waterproof then reap[cut .. "Waterproof"] = TAILORED end
    end
end
for _, suffix in ipairs({"armourual", "armouruar", "armourlal", "armourlar",
        "armourkneel", "armourkneer", "armourneck", "boots", "gloves", "thing"}) do
    garment("reapenforce" .. suffix)
end
for _, suffix in ipairs({"hoodieup", "hoodiedown", "hoodieupmask", "hoodiedownmask"}) do
    garment("reapenforce" .. suffix, true, true)
end
garment("reapenforcepant", true)
garment("reapenforcesuit", true)
garment("2dw_reapenforcesuitcut", true) -- the upstream sleeveless type has a double prefix

function ClothingWeight.IsReapBag(script)
    local name = script:getFullName()
    return (name == "Base.2dw_reapenforcearmourbow" or name == "Base.2dw_reapenforcebag")
        and script:getModID() == WARDROBE
end

-- 42.23 can report the last mod for scripts reached through a directory junction.
-- Only accept the expected local module and its exact relative script path.
local localPaths = {
    [TAILORED] = "/mods/suqingtailortwodimension_4222/42.23/media/scripts/sqttdw_items.txt",
    CodexCBRTIndependent_4221 = "/mods/codexcbrtindependent_4221/42.23/media/scripts/codexcbrt_items.txt",
    TerziMasasi = "/mods/terzimasasi/42/media/scripts/terzimasasi_items_clothing.txt",
}
local function ownedGarment(item, owner)
    if not owner then return false end
    if item:getModID() == owner then return true end
    local suffix = localPaths[owner]
    if not suffix then return false end
    local path = string.lower(tostring(item:getScriptItem():getFileName()))
    path = string.gsub(path, "\\", "/")
    return string.sub(path, -#suffix) == suffix
end

local function isReap(item)
    if item:IsClothing() then
        local owner = reap[item:getFullType()]
        return ownedGarment(item, owner)
    end
    return item:IsInventoryContainer() and ClothingWeight.IsReapBag(item:getScriptItem())
end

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
    if not item or readWeight(item) then return false end
    local weight = item:getActualWeight()
    if not (weight > 0 and weight < math.huge) then return false end
    if item:IsClothing() and (weight >= MIN_WEIGHT or ownedGarment(item, armorOwners[item:getFullType()])) then
        return true
    end
    return isReap(item)
end

function ClothingWeight.OnCreate(recipeData, player)
    local kept = recipeData:getAllKeepInputItems()
    if kept:size() ~= 1 then return end
    local item = kept:get(0)
    if ClothingWeight.CanLighten(item) then
        -- Keep the same instance. For a bag, only the shell is changed.
        local weight = item:getActualWeight() * 0.5
        writeWeight(item, weight)
        -- 42.23 field sync does not restore a non-food item's actual/custom weight.
        -- Only the server sends the result, and only to the owner of this item.
        if isServer() and isReap(item) then
            local root = item:getOutermostContainer()
            local owner = root and root:getParent() or player
            if owner and instanceof(owner, "IsoPlayer") and owner:getInventory():getItemById(item:getID()) == item then
                sendServerCommand(owner, CHANNEL, "reapWeight", {
                    player = owner:getOnlineID(), id = item:getID(), fullType = item:getFullType(), weight = weight
                })
            end
        end
    end
end

if isClient() and not ClothingWeight.reapSyncInstalled then
    local function receiveWeight(module, command, args)
        if module ~= CHANNEL or command ~= "reapWeight" or not args then return end
        local weight = args.weight
        if type(weight) ~= "number" or not (weight > 0 and weight < math.huge)
                or type(args.id) ~= "number" then return end
        for i = 0, getNumActivePlayers() - 1 do
            local player = getSpecificPlayer(i)
            if player and player:getOnlineID() == args.player then
                local item = player:getInventory():getItemById(args.id)
                if item and item:getFullType() == args.fullType and isReap(item) then
                    -- An absolute value makes a repeated notification harmless.
                    writeWeight(item, weight)
                end
                return
            end
        end
    end
    Events.OnServerCommand.Add(receiveWeight)
    ClothingWeight.reapSyncInstalled = true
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
