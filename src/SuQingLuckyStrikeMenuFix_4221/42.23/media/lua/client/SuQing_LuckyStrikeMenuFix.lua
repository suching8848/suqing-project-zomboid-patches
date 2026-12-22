-- Keep the historical module ID and CN names. Repair mixed Food / non-Food
-- stacks from any pack at the CleanUI menu boundary on local players only.
-- Never replace item definitions, Food methods, transfers or upstream files.
if isServer() then return end
require "ISUI/ISInventoryPaneContextMenu"

SuQingLuckyStrikeMenuFix = SuQingLuckyStrikeMenuFix or {}
local M = SuQingLuckyStrikeMenuFix
if M.loaded then return end
M.loaded = true
M.version = "0.2.2"
M.normalizedMenus = 0

-- Checked against the first executable statements of CleanUI 2.10.10 and 2.11.0 on 42.23.
local reviewedVersions = { ["2.10.10"] = true, ["2.11.0"] = true }
local reviewedBranches = { ["42.23.0"] = "/42.23" }

local function normalized(path)
    if type(path) ~= "string" then return nil end
    return (path:gsub("\\", "/"):gsub("^@", ""):gsub("/+$", ""):lower())
end

-- CleanUI classifies a stack by items[1], then applies Food operations to
-- every actual member. This slot is a duplicate header in a normal stack,
-- and the first real object in an optimized stack. Compare either with the
-- remaining members without allocating an expanded table for ordinary rows.
local function mixedPair(items)
    if type(items) ~= "table" then return end
    for _, row in ipairs(items) do
        if type(row) == "table" and not instanceof(row, "InventoryItem") then
            local members = row.items
            if type(members) == "table" and #members > 1 then
                local header = members[1]
                if instanceof(header, "InventoryItem") then
                    local food = instanceof(header, "Food")
                    for i = 2, #members do
                        local member = members[i]
                        if member and member ~= header and instanceof(member, "Food") ~= food
                            and instanceof(member, "InventoryItem") then
                            return header, member
                        end
                    end
                end
            end
        end
    end
end

local function reviewedClosure(fn, expectedPath, firstLine)
    if type(fn) ~= "function" then return false end
    local ok, path = pcall(getFilenameOfClosure, fn)
    if not ok or normalized(path) ~= expectedPath then return false end
    local lineOk, line = pcall(getFirstLineOfClosure, fn)
    return lineOk and line == firstLine
end

local function install()
    if M.installed then return end
    local reason, cleanVersion
    if type(getModInfoByID) ~= "function" or type(getCore) ~= "function"
        or type(getFilenameOfClosure) ~= "function" or type(getFirstLineOfClosure) ~= "function" then
        reason = "source or metadata APIs unavailable"
    else
        local ok, info, gameVersion = pcall(function()
            return getModInfoByID("CleanUI") or getModInfoByID("\\CleanUI"), getCore():getVersionNumber()
        end)
        if not ok or not info or not info.getModVersion or not info.getVersionDir then
            reason = "CleanUI metadata unavailable"
        elseif not reviewedBranches[gameVersion] then
            reason = "unsupported game version"
        else
            cleanVersion = tostring(info:getModVersion())
            local dir = normalized(info:getVersionDir())
            if not reviewedVersions[cleanVersion] then
                reason = "unreviewed CleanUI version " .. cleanVersion
            elseif not dir or dir:sub(-6) ~= reviewedBranches[gameVersion] then
                reason = "unreviewed CleanUI branch"
            elseif not ISInventoryPane or not ISInventoryPaneContextMenu
                or not reviewedClosure(ISInventoryPaneContextMenu.createMenu,
                    dir .. "/media/lua/client/isui/isinventorypanecontextmenu.lua", 327)
                or not reviewedClosure(ISInventoryPane.getActualItems,
                    dir .. "/media/lua/client/isui/isinventorypane.lua", 4102) then
                reason = "unreviewed context-menu or stack-expansion owner"
            end
        end
    end
    if reason then
        M.inactiveReason = reason
        print("[SuQing MixedStacks] menu guard inactive: " .. reason .. "; CN name fix remains available")
        return
    end

    local original = ISInventoryPaneContextMenu.createMenu
    local expand = ISInventoryPane.getActualItems
    ISInventoryPaneContextMenu.createMenu = function(player, isInPlayerInventory, items, ...)
        -- A later owner of the expansion function may have different group rules.
        if ISInventoryPane.getActualItems ~= expand then
            return original(player, isInPlayerInventory, items, ...)
        end
        local header, other = mixedPair(items)
        if header then
            -- Flatten the complete selected set once so a selected group plus
            -- explicit children remains deduplicated by the original helper.
            -- All real members reach the original menu; no objects are edited.
            items = expand(items)
            M.normalizedMenus = M.normalizedMenus + 1
            if M.normalizedMenus <= 3 then
                print("[SuQing MixedStacks] normalized " .. tostring(header:getFullType())
                    .. " + " .. tostring(other:getFullType()))
            end
        end
        return original(player, isInPlayerInventory, items, ...)
    end
    M.installed = true
    M.inactiveReason = nil
    print("[SuQing MixedStacks] " .. M.version .. " ready; CleanUI=" .. cleanVersion .. "; Food mixed-stack menu guard")
end

Events.OnGameStart.Add(install)
