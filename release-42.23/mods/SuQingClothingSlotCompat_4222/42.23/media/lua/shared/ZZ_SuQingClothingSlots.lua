local rules = require "SuQingWearRules"
local M = {}
SuQingClothingSlots = M

local byItem = {}
local busy = setmetatable({}, {__mode = "k"})
local registered = SuQingWearLocations
local prefix = "suqingwear:"

local function lookup(id)
    return ItemBodyLocation.get(ResourceLocation.of(id))
end

-- Inherit the vanilla armor and visual rules without applying a wrist ban to a watch-compatible guard.
local function inheritArmor(group, slot, base, allowed)
    group:setExclusive(slot, base)
    for index = 0, group:size() - 1 do
        local other = group:getLocationByIndex(index):getId()
        if other ~= base and string.sub(tostring(other), 1, #prefix) ~= prefix then
            if other ~= allowed and group:isExclusive(base, other) then group:setExclusive(slot, other) end
            if group:isHideModel(base, other) then group:setHideModel(slot, other) end
            if group:isHideModel(other, base) then group:setHideModel(other, slot) end
            if group:isAltModel(base, other) then group:setAltModel(slot, other) end
            if group:isAltModel(other, base) then group:setAltModel(other, slot) end
        end
    end
end

local function installLayers(group)
    for _, side in ipairs({"left", "right"}) do
        local forearm = lookup("base:forearm_" .. side)
        local wrist = lookup("base:" .. side .. "wrist")
        local knee = lookup("base:knee_" .. side)
        local guard = registered["reap_forearm_" .. side]
        local bracelet = registered["bracelet_" .. side]
        local longKnee = registered["reap_knee_" .. side]
        inheritArmor(group, guard, forearm, wrist)
        inheritArmor(group, bracelet, wrist)
        inheritArmor(group, longKnee, knee)
        group:setExclusive(guard, bracelet)
        group:setExclusive(longKnee, lookup("base:thigh_" .. side))
        group:setExclusive(longKnee, registered.knee_pad)
        group:setExclusive(registered.knee_pad, knee)
    end
    group:setExclusive(registered.neck_tie, lookup("base:neck_texture"))
    local hair, face = lookup("tdw:stylehair"), lookup("tdw:stylehead")
    if hair and group:getLocation(hair) then group:setExclusive(registered.costume_hair, hair) end
    if face and group:getLocation(face) then group:setExclusive(registered.costume_face, face) end
end

-- Wardrobe defines the defenses on these eight pieces but omits the protected part.
-- Keep all existing coverage, including corrections supplied by other mods.
local neckModels = {
    ["Base.2dw_subcultturechain"] = "Xsubcultturechain",
    ["Base.2dw_fr7lace"] = "Xfr7lace",
    ["Base.2dw_bravadolace"] = "Xbravadolace",
    ["Base.2dw_skullchains"] = "XskullchainS",
    ["Base.2dw_skullchainm"] = "XskullchainM",
    ["Base.2dw_skullchainl"] = "XskullchainL",
    ["Base.2dw_lopearchoker"] = "Xlopearchoker",
    ["Base.2dw_nekrosschoker"] = "Xnekrosschoker",
}

local function ensureNeck(script, id)
    local model = neckModels[id]
    if not model or script:getClothingItem() ~= model or tostring(script:getItemType()) ~= "base:clothing" then
        return false
    end
    local parts = script:getBloodClothingType()
    if not parts or parts:size() == 0 then
        script:DoParam("BloodLocation = Neck")
        parts = script:getBloodClothingType()
    end
    return parts and parts:size() == 1 and tostring(parts:get(0)) == "Neck"
end

local function correctForearm(script, side)
    local coverage = side == "Left" and "ForeArm_L" or "ForeArm_R"
    local swapTo = side == "Left" and "RightForearm" or "LeftForearm"
    local blood = script:getBloodClothingType()
    if not blood or blood:size() ~= 1 or tostring(blood:get(0)) ~= coverage then
        script:DoParam("BloodLocation = " .. coverage)
    end
    script:DoParam("ClothingExtraSubmenu = " .. side .. "Forearm")
    local options = script:getClothingItemExtraOption()
    if not options or options:size() ~= 1 or options:get(0) ~= swapTo then
        script:DoParam("ClothingItemExtraOption = " .. swapTo)
    end
end

-- New layers mirror the original layer in both directions, including model rules.
-- Only the listed exceptions are opened. Never remove an exclusion from vanilla.
local function installOutfitLayers(group)
    local mirror, exceptions, peers = {}, {}, {}
    for _, rule in ipairs(rules.outfits) do
        local source = lookup(rule.base)
        if source and group:getLocation(source) then
            local id = registered[rule.target]
            mirror[id] = source
            exceptions[id] = rule.allow
            peers[id] = rule.peers
        end
    end
    -- Peer exceptions apply to the exact other slot, never its original or siblings.
    local function paired(a, b)
        return peers[a] and peers[a][tostring(b)]
    end
    local function permit(id, source)
        local list = exceptions[id]
        return list and list[tostring(source)]
    end
    for _, rule in ipairs(rules.outfits) do
        local id = registered[rule.target]
        local source = mirror[id]
        if source then
            for i = 0, group:size() - 1 do
                local other = group:getLocationByIndex(i):getId()
                local origin = mirror[other] or other
                if id ~= other then
                    if (source == origin or group:isExclusive(source, origin))
                        and not (rule.pair and registered[rule.pair] == other)
                        and not paired(id, other) and not paired(other, id)
                        and not permit(id, origin) and not permit(other, source)
                        and not group:isExclusive(id, other) then
                        group:setExclusive(id, other)
                    end
                    if group:isHideModel(source, origin) and not group:isHideModel(id, other) then group:setHideModel(id, other) end
                    if group:isHideModel(origin, source) and not group:isHideModel(other, id) then group:setHideModel(other, id) end
                    if group:isAltModel(source, origin) and not group:isAltModel(id, other) then group:setAltModel(id, other) end
                    if group:isAltModel(origin, source) and not group:isAltModel(other, id) then group:setAltModel(other, id) end
                end
            end
        end
    end
end

local function installLocations(group)
    for _, row in ipairs(rules.anchors) do
        group:getOrCreateLocation(registered[row[1]])
    end
    -- Adjacent locations draw in the order of their original clothing layers.
    for i = #rules.anchors, 1, -1 do
        local row = rules.anchors[i]
        local anchor = lookup(row[2])
        if not anchor or not group:getLocation(anchor) then anchor = lookup(row[3]) end
        local slot = registered[row[1]]
        if anchor and group:getLocation(anchor) then
            local pos = group:indexOf(anchor)
            local old = group:indexOf(slot)
            if old < pos then pos = pos - 1 end
            if old ~= pos + 1 then group:moveLocationToIndex(slot, pos + 1) end
        end
    end
    installLayers(group)
    local web, chest = ItemBodyLocation.WEBBING, registered.chest_rig
    for i = 0, group:size() - 1 do
        local other = group:getLocationByIndex(i):getId()
        if other ~= web and string.sub(tostring(other), 1, #prefix) ~= prefix then
            if other ~= ItemBodyLocation.FANNY_PACK_FRONT and other ~= ItemBodyLocation.FANNY_PACK_BACK
                    and group:isExclusive(web, other) then
                group:setExclusive(chest, other)
            end
            if group:isHideModel(web, other) then group:setHideModel(chest, other) end
            if group:isHideModel(other, web) then group:setHideModel(other, chest) end
            if group:isAltModel(web, other) then group:setAltModel(chest, other) end
            if group:isAltModel(other, web) then group:setAltModel(other, chest) end
        end
    end
    group:setExclusive(chest, web)
    group:setExclusive(registered.thigh_strap, registered.left_thigh)
    group:setExclusive(registered.thigh_strap, registered.right_thigh)
    group:setExclusive(registered.waist_belt, registered.field_harness)
    -- The wardrobe's remaining A-slot outfit is its hood and equipment combination.
    local wardrobeA = lookup("tdw:styleacca")
    if wardrobeA and group:getLocation(wardrobeA) then
        group:setExclusive(registered.combat_hat, wardrobeA)
    end
    installOutfitLayers(group)
end

-- Guard the exact variants supported by this release. Two satchels originally
-- provide only CanBeEquipped. A missing BodyLocation is expected for those two.
local function matchesSource(script, row, id, old, target)
    if row.owner and script:getModID() ~= row.owner then return false end
    if not row.models then return true end
    if script:getClothingItem() ~= row.models[id] then return false end
    if row.equip then
        if tostring(script:getItemType()) ~= "base:container" then return false end
        if row.equipOnly and old ~= "" and old ~= "base:none" and old ~= row.body and old ~= target then return false end
    elseif tostring(script:getItemType()) ~= "base:clothing" then return false end
    return true
end

-- The optional tailoring mod follows the original item's final slot. Include
-- matching tailored pieces in the same old-character migration, in either load order.
local finishes = {"_Summer", "_Winter", "_Waterproof"}
local function registerTailored(scripts, index, id, row, slot, slotName)
    local root = "Base.SQTTDW_" .. string.sub(id, 6)
    for _, finish in ipairs(finishes) do
        local key = root .. finish
        local variant = scripts:getItem(key)
        if variant then
            local old = tostring(variant:getBodyLocation())
            if (old == row.body or old == slotName) and matchesSource(variant, row, id, old, slotName) then
                variant:setBodyLocation(slot)
                index[key] = {slot = slot, row = row}
            end
        end
    end
end

function M.install()
    local group = BodyLocations.getGroup("Human")
    if not group:getLocation(ItemBodyLocation.WEBBING) then return end
    installLocations(group)
    local nextItems = {}
    local scripts = getScriptManager()
    for _, row in ipairs(rules.items) do
        local slot = registered[row.target] or lookup(row.target)
        local slotName = tostring(slot)
        for _, id in ipairs(row.ids) do
            local script = scripts:getItem(id)
            if script and (not row.requiresItem or scripts:getItem(row.requiresItem)) then
                local body = script:getBodyLocation()
                local old = body and tostring(body) or ""
                -- Fantasy's unregistered Back_cat body ID falls back to the bag's Back equip field.
                local missingBagBody = row.body == "base:back_cat" and (not body or old == "base:none")
                local equipOnly = row.equipOnly and (old == "" or old == "base:none")
                if (old == row.body or old == row.equip or old == row.previous or old == slotName or missingBagBody or equipOnly)
                    and matchesSource(script, row, id, old, slotName) then
                    if row.forearmSide then correctForearm(script, row.forearmSide) end
                    script:setBodyLocation(slot)
                    if row.pad and script:getTooltip() == "Tooltip_item_NoBackpack" then
                        script:DoParam("Tooltip = Tooltip_SQWearPad")
                    end
                    if row.equip then script:DoParam("CanBeEquipped = " .. slotName) end
                    nextItems[id] = {slot = slot, row = row, neck = ensureNeck(script, id)}
                    if row.tailored then registerTailored(scripts, nextItems, id, row, slot, slotName) end
                end
            end
        end
    end
    byItem = nextItems
end

local function canRebind(worn, item, target)
    local group = worn:getBodyLocationGroup()
    for i = 0, worn:size() - 1 do
        local entry = worn:get(i)
        if entry:getItem() ~= item then
            local other = entry:getLocation()
            if other == target or group:isExclusive(other, target) then return false end
        end
    end
    return true
end

local function migrateWorn(player)
    local worn = player:getWornItems()
    local moves = {}
    for i = 0, worn:size() - 1 do
        local entry = worn:get(i)
        local item = entry:getItem()
        local rule = byItem[item:getFullType()]
        if rule and item:getScriptItem():getBodyLocation() == rule.slot then
            local old = tostring(entry:getLocation())
            if rule.neck then
                local parts = item:getBloodClothingType()
                if not parts or parts:size() == 0 then
                    item:setBloodClothingType(item:getScriptItem():getBloodClothingType())
                end
            end
            if rule.row.forearmSide and item:getBloodClothingType() ~= item:getScriptItem():getBloodClothingType() then
                item:setBloodClothingType(item:getScriptItem():getBloodClothingType())
            end
            if rule.row.equip and instanceof(item, "InventoryContainer") and item:canBeEquipped() ~= rule.slot then
                item:setCanBeEquipped(rule.slot)
            end
            if entry:getLocation() ~= rule.slot and (old == rule.row.body or old == rule.row.equip or old == rule.row.previous) then
                moves[#moves + 1] = {item = item, slot = rule.slot, relocate = rule.row.relocate}
            end
        end
    end
    -- Free obsolete locations first so two swapped bracers can both move.
    -- The items and any bag contents stay in inventory if a corrected layer is already occupied.
    for _, move in ipairs(moves) do
        if move.relocate then player:removeWornItem(move.item, false) end
    end
    for _, move in ipairs(moves) do
        if canRebind(worn, move.item, move.slot) then
            -- WornItems removes this same object from its previous location and syncs through the character.
            player:setWornItem(move.slot, move.item, false)
        end
    end
end

function M.migrate(player)
    if not player or not instanceof(player, "IsoPlayer") or busy[player] then return end
    if isClient() and (not player:isLocalPlayer() or player:getOnlineID() < 0) then return end
    busy[player] = true
    local ok, err = pcall(migrateWorn, player)
    busy[player] = nil
    if not ok then print("[SuQingClothingSlots] " .. tostring(err)) end
end

local function checkPlayers()
    if isServer() then
        local players = getOnlinePlayers()
        if players then
            for i = 0, players:size() - 1 do M.migrate(players:get(i)) end
        end
    else
        for i = 0, getNumActivePlayers() - 1 do M.migrate(getSpecificPlayer(i)) end
    end
end

Events.OnGameBoot.Add(M.install)
Events.OnInitGlobalModData.Add(M.install)
Events.OnServerStarted.Add(M.install)
Events.OnGameStart.Add(function() M.install(); checkPlayers() end)
Events.OnCreatePlayer.Add(function(_, player) M.migrate(player) end)
Events.OnClothingUpdated.Add(M.migrate)
Events.EveryOneMinute.Add(checkPlayers)
M.install()
