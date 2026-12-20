-- B42.23 / Simply Put Mags Back 1.1. Supply a temporary destination to
-- the existing resolver. Do not touch saved origins or move inventory ourselves.
if isServer() or SuQingVGEChestRigReturn then return end

local Rig = {}
SuQingVGEChestRigReturn = Rig
local target = "VGE.Bag_ChestRig_Tactical"
local redirects = {}
local warned = false
local reported = false

local function wornRig(player)
    local worn = player:getWornItems()
    for i = 0, worn:size() - 1 do
        local item = worn:get(i):getItem()
        if item:getFullType() == target and item:getModID() == "VanillaGearExpanded"
                and item:IsInventoryContainer() and item:getContainer() == player:getInventory() then
            return item
        end
    end
end

local function release(index)
    local prior = redirects[index]
    if not prior then return end
    for key, change in pairs(prior.changes) do
        -- A normal update by the original mod always takes precedence.
        if prior.cache[key] == change.temporary then
            prior.cache[key] = change.original
        end
    end
    redirects[index] = nil
end

local function missingOrigin(item, original, inventory)
    local id
    if original then
        if original.kind ~= "container" then return false end
        id = original.containerItemId
    elseif item:hasModData() then
        local md = item:getModData()
        if md.MagazineReturnB42_OriginKind ~= "container" then return false end
        id = md.MagazineReturnB42_ContainerItemId
    end
    if type(id) ~= "string" and type(id) ~= "number" then return false end
    id = tonumber(id)
    if not id or id == 0 or id == -1 or id < -2147483648 or id > 2147483647
            or id ~= math.floor(id) then return false end
    -- Native recursive lookup includes carried bags nested inside other bags.
    return inventory:getItemById(id) == nil
end

function Rig.refresh(player)
    if not player or not instanceof(player, "IsoPlayer")
            or (isClient() and not player:isLocalPlayer()) then return end
    local index = player:getPlayerNum()
    release(index)
    local mr = MagazineReturnB42
    if not mr or mr.VERSION ~= "1.1" or type(mr._activeOrigins) ~= "table" then
        if mr and not warned then
            print("[SuQingVGEChestRigReturn] Unsupported source. Keeping original routing.")
            warned = true
        end
        return
    end
    local cache = mr._activeOrigins
    local rig = wornRig(player)
    if not rig then return end
    local inventory = player:getInventory()
    local list = inventory:getItems()
    for i = 0, list:size() - 1 do
        local item = list:get(i)
        local key = tostring(item:getID())
        local original = cache[key]
        if missingOrigin(item, original, inventory) then
            -- Never copy a capacity credit from the old container. The original
            -- mod checks the rig's acceptance, available space and pending moves.
            local temporary = {kind = "container", containerItemId = tostring(rig:getID()),
                               containerType = tostring(rig:getInventory():getType())}
            if not redirects[index] then redirects[index] = {cache = cache, changes = {}} end
            redirects[index].changes[key] = {temporary = temporary, original = original}
            cache[key] = temporary
            if not reported then
                print("[SuQingVGEChestRigReturn] Missing origin. Using worn VGE rig.")
                reported = true
            end
        end
    end
end

local function refreshAll()
    for i = 0, getNumActivePlayers() - 1 do Rig.refresh(getSpecificPlayer(i)) end
end

Events.OnGameStart.Add(refreshAll)
Events.OnCreatePlayer.Add(function(i, player) release(i); Rig.refresh(player) end)
Events.OnClothingUpdated.Add(Rig.refresh)
Events.OnEquipPrimary.Add(Rig.refresh)
Events.OnEquipSecondary.Add(Rig.refresh)
Events.OnRefreshInventoryWindowContainers.Add(function(page, phase)
    if phase == "begin" and page and page.onCharacter then Rig.refresh(getSpecificPlayer(page.player)) end
end)
Events.OnPlayerDeath.Add(function(player)
    if player and (not isClient() or player:isLocalPlayer()) then release(player:getPlayerNum()) end
end)

