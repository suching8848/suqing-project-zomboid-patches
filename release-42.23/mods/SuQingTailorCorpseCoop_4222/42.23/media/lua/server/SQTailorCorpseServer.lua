-- The upstream callback looks up TM_ClothingMapFix.fixZombie on every death.
-- Keep its own event registration and run its original conversion exactly once.
if not isServer() then return end

local prefix = "[SQTailorCorpse] "
local sourcePath = "media/lua/shared/TerziMasasi_ClothingMapFix.lua"
local originalMode, bypassMode, repairMode = 2, 3, 4
local alternate = false
local printed = {}
local installed

local function pinnedSource()
    for _, path in ipairs({sourcePath, "42/" .. sourcePath}) do
        local reader = getModFileReader("TerziMasasi", path, false)
        if reader then
            local a, b, bytes = 1, 0, 0
            local ok = pcall(function()
                while true do
                    local line = reader:readLine()
                    if line == nil then break end
                    for i = 1, #line do
                        a = (a + string.byte(line, i)) % 65521
                        b = (b + a) % 65521
                    end
                    a = (a + 10) % 65521
                    b = (b + a) % 65521
                    bytes = bytes + #line + 1
                end
            end)
            reader:close()
            return ok and bytes == 11709 and b * 65536 + a == 3480684580
        end
    end
    return false
end

local function sample(kind, limit)
    local n = printed[kind] or 0
    if n >= limit then return false end
    printed[kind] = n + 1
    return true
end

local function orphanCount(worn, items)
    local n = 0
    for i = 0, worn:size() - 1 do
        if not items:contains(worn:getItemByIndex(i)) then n = n + 1 end
    end
    return n
end

-- The pinned upstream script queues replacements in inventory order and appends
-- each newly created item. Include loose variants to distinguish identical types.
local function mappedWorn(worn, items, map)
    local matched, example = 0, "-"
    for i = 0, worn:size() - 1 do
        local item = worn:getItemByIndex(i)
        local target = map[item:getFullType()]
        if target and items:contains(item) then
            matched = matched + 1
            if matched == 1 then
                example = tostring(worn:getLocation(item)) .. ":" .. item:getFullType() .. ">" .. target
            end
        end
    end
    return matched, example
end

local visuals
local function mappedVisuals(zombie, map)
    -- The zero-argument getter can overwrite the zombie's live appearance list.
    visuals = visuals or ItemVisuals.new()
    zombie:getItemVisuals(visuals)
    local count, example = 0, "-"
    for i = 0, visuals:size() - 1 do
        local kind = visuals:get(i):getItemType()
        if map[kind] then
            count = count + 1
            if count == 1 then example = kind .. ">" .. map[kind] end
        end
    end
    return count, example
end

local function snapshot(items, worn, map)
    local existing, groups = {}, {}
    for i = 0, items:size() - 1 do
        local item = items:get(i)
        existing[item] = true
        local from = item:getFullType()
        local target = map[from]
        if target then
            local group = groups[target]
            if not group then
                group = {old = {}, new = {}}
                groups[target] = group
            end
            group.old[#group.old + 1] = {item = item, slot = worn:getLocation(item)}
        end
    end
    return existing, groups
end

local function repairBindings(worn, items, existing, groups)
    for i = 0, items:size() - 1 do
        local item = items:get(i)
        local group = groups[item:getFullType()]
        if group and not existing[item] then group.new[#group.new + 1] = item end
    end
    local rebound, unpaired = 0, 0
    for _, group in pairs(groups) do
        local paired = #group.old == #group.new
        for _, row in ipairs(group.old) do
            if items:contains(row.item) then paired = false end
        end
        for index, row in ipairs(group.old) do
            if row.slot then
                local old = row.item
                -- A different mod may already have changed the slot. Only touch
                -- the original item if it is still the one bound to this location.
                if paired and worn:getLocation(old) == row.slot then
                    local new = group.new[index]
                    local copied, why = pcall(copyClothingItem, old, new)
                    if copied then
                        -- Multi-item body locations append. Remove this particular
                        -- old object, preserving every other layer in that slot.
                        local bound, reason = pcall(function()
                            worn:remove(old)
                            worn:setItem(row.slot, new)
                        end)
                        if bound and worn:getLocation(new) == row.slot then
                            rebound = rebound + 1
                        else
                            if not worn:getLocation(old) and not worn:getLocation(new) then
                                worn:setItem(row.slot, old)
                            end
                            unpaired = unpaired + 1
                            if sample("slot-error", 2) then print(prefix .. "slot bind failed: " .. tostring(reason)) end
                        end
                    else
                        unpaired = unpaired + 1
                        if sample("copy-error", 2) then print(prefix .. "copy failed: " .. tostring(why)) end
                    end
                else
                    unpaired = unpaired + 1
                end
            end
        end
    end
    return rebound, unpaired
end

local function modeForServer()
    -- Keep upstream behavior if server events precede the sandbox table.
    if not SandboxVars then return originalMode end
    return (SandboxVars.SQTailorCorpse or {}).Mode or 1
end

local function install()
    if installed then return end
    local api = TM_ClothingMapFix
    local version = getCore():getVersionNumber()
    local ok, valid = pcall(pinnedSource)
    if version ~= "42.23.0" or not ok or not valid or not api
        or type(api.fixZombie) ~= "function" or type(api._h_OnZombieDead) ~= "function"
        or type(copyClothingItem) ~= "function" then
        print(prefix .. "unsupported build or upstream callback; original conversion active")
        return
    end
    local origin = tostring(getFilenameOfClosure(api.fixZombie) or ""):gsub("\\", "/"):lower()
    if origin:match("([^/]+)$") ~= "terzimasasi_clothingmapfix.lua" then
        print(prefix .. "another callback owns the conversion; original handler retained")
        return
    end
    local original = api.fixZombie
    api.fixZombie = function(z)
        if not z or not api.toVanilla then return original(z) end
        local worn, inventory = z:getWornItems(), z:getInventory()
        if not worn or not inventory then return original(z) end
        local items = inventory:getItems()
        local matched, example = mappedWorn(worn, items, api.toVanilla)
        local inspected, visible, visualExample = pcall(mappedVisuals, z, api.toVanilla)
        if not inspected then visible = -1 end
        if matched == 0 and visible > 0 then example = visualExample end
        local affected = matched > 0 or visible > 0
        local mode = modeForServer()
        if mode == 1 then
            mode = originalMode
            if affected then
                if alternate then mode = bypassMode end
                alternate = not alternate
            end
        end
        if mode ~= bypassMode and mode ~= repairMode then mode = originalMode end
        local label = ({[2] = "original", [3] = "bypass", [4] = "repair"})[mode]
        local report = sample(label .. (affected and "-matched" or "-control"), affected and 20 or 3)
        -- Upstream 1.5.5 normally rebinds the slot itself. Repair only surviving orphaned bindings.
        local correcting = mode == repairMode and matched > 0
        local before = (report or correcting) and orphanCount(worn, items) or 0
        local wornBefore = worn:size()
        local existing, groups
        if correcting then existing, groups = snapshot(items, worn, api.toVanilla) end
        local result, rebound, unpaired = 0, 0, 0
        if mode ~= bypassMode then result = original(z) end
        if correcting and orphanCount(worn, items) > 0 then
            rebound, unpaired = repairBindings(worn, items, existing, groups)
        end
        if report or (unpaired > 0 and sample("unpaired", 3)) then
            print(prefix .. "server mode=" .. label .. " id=" .. tostring(z:getOnlineID())
                .. " xy=" .. math.floor(z:getX()) .. "," .. math.floor(z:getY()) .. "," .. math.floor(z:getZ())
                .. " mappedWorn=" .. matched .. " mappedVisual=" .. visible .. " sample=" .. example .. " changed=" .. tostring(result)
                .. " wornBefore=" .. wornBefore .. " wornAfter=" .. worn:size()
                .. " missingBefore=" .. before .. " missingAfter=" .. orphanCount(worn, items)
                .. " rebound=" .. rebound .. " unpaired=" .. unpaired)
        end
        return result
    end
    installed = true
    print(prefix .. "ready 0.1.2; server mode=" .. tostring(modeForServer()))
end

Events.OnServerStarted.Add(install)
