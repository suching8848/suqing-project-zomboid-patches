local pairsToSync = {
    { "556Bullets", "556Box" },
    { "308Bullets", "308Box" },
    { "Bullets44", "Bullets44Box" },
    { "3030Bullets", "3030Box" },
}

local openRecipeName = "OpenBoxOfBullets50"

local function counts(recipe, source, result)
    if not recipe then return end
    local inputs, outputs = recipe:getInputs(), recipe:getOutputs()
    if inputs:size() ~= 1 or outputs:size() ~= 1 then return end
    local input, output = inputs:get(0), outputs:get(0)
    local mapper = output:getOutputMapper()
    local sources = mapper and mapper:getPatternForResult(result)
    if not sources or not sources:contains(source) or not input:getPossibleInputItems():contains(source) then return end
    return input:getIntAmount(source:getFullName()), output:getIntAmount()
end

-- Each row names a box, the loose item, and the MFS recipe that connects them.
-- Some boxes only have a crafting recipe upstream, without a menu or double-click.
local boxRecipes = {
    { "556Box",         "556Bullets",    openRecipeName },
    { "308Box",         "308Bullets",    openRecipeName },
    { "3030Box",        "3030Bullets",   openRecipeName },
    { "Bullets357Box",  "Bullets357",    openRecipeName },
    { "Bullets38Box",   "Bullets38",     openRecipeName },
    { "Bullets44Box",   "Bullets44",     openRecipeName },
    { "Bullets45Box",   "Bullets45",     openRecipeName },
    { "Bullets9mmBox",  "Bullets9mm",    openRecipeName },
    { "Bullets57Box",   "Bullets57",     "OpenBoxOf57" },
    { "ShotgunShellsBox","ShotgunShells","OpenBoxOfShotgunShells" },
    { "Bullets50Box",   "Bullets50",     "OpenBoxOfBullets10" },
    { "545Box",         "545Bullets",    "OpenBoxOf545" },
    { "58Box",          "A_58bullets",   "OpenBoxOf58" },
    { "Bullets145Box",  "Bullets145",    "OpenBoxOf145" },
    { "Bullets86Box",   "Bullets86",     "OpenBoxOf86" },
}

local function boxYield(recipe, box, loose)
    if not recipe or not box or not loose then return end
    local inputs, outputs = recipe:getInputs(), recipe:getOutputs()
    if inputs:size() ~= 1 or outputs:size() ~= 1 then return end
    local input, output = inputs:get(0), outputs:get(0)
    if not input:getPossibleInputItems():contains(box) or input:getIntAmount(box:getFullName()) ~= 1 then return end
    local mapper = output:getOutputMapper()
    local sources = mapper and mapper:getPatternForResult(loose)
    if sources and sources:size() > 0 then
        if not sources:contains(box) then return end
    else
        -- Direct outputs also have an empty mapper on B42.23. Only accept a 1:1 type match.
        local results = output:getPossibleResultItems()
        if input:getPossibleInputItems():size() ~= 1 or results:size() ~= 1
            or results:get(0) ~= loose then return end
    end
    local amount = output:getIntAmount()
    if amount > 0 then return amount end
end

local function syncOpeningTime(manager, menu, verified)
    local rows = menu and menu.MoreItemUnPack
    local recipes = {}
    for _, spec in ipairs(boxRecipes) do
        local key, target, name = spec[1], spec[2], spec[3]
        local box = manager:getItem("Base." .. key)
        local loose = manager:getItem("Base." .. target)
        local recipe = manager:getCraftRecipe(name)
        local amount = boxYield(recipe, box, loose)
        if amount then
            recipes[recipe] = true
            if not box:getDoubleClickRecipe() then box:setDoubleClickRecipe(name) end
            if rows then
                -- One, All and Custom all enqueue the upstream action, once per box.
                local row = rows[key]
                local selectBox = OpenMoreOptions and OpenMoreOptions.onSelectedUnPack
                if not row and (isServer() or selectBox) then
                    row = { toitem = target, MenuText = "ContextMenu_More_Unpack", inNum = 1,
                        outNum = amount, nTime = 1, func = selectBox }
                    rows[key] = row
                end
                if row and row.toitem == target and row.inNum == 1 and row.outNum == amount
                    and row.MenuText == "ContextMenu_More_Unpack" and type(row.nTime) == "number" then
                    if not row.func and selectBox then row.func = selectBox end
                    if row.nTime > 1 then row.nTime = 1 end
                    verified.unpack[key] = row
                end
            end
        end
    end
    -- The legacy menu has an extra row on builds which still supply this box.
    local legacy = rows and rows["223Box"]
    if legacy and legacy.toitem == "223Bullets" and legacy.inNum == 1 and type(legacy.nTime) == "number"
        and legacy.nTime > 1 then legacy.nTime = 1 end

    -- Double-click and the native context menu share this action on both peers.
    local action = ISHandcraftAction
    if not action or type(action.getDuration) ~= "function" then return end
    action.sqMFSOpenRecipes = recipes
    if action.sqMFSOpenInstalled then return end
    local duration = action.getDuration
    action.getDuration = function(self, ...)
        local ticks = duration(self, ...)
        if type(ticks) == "number" and ticks > 1 and self.craftRecipe and action.sqMFSOpenRecipes[self.craftRecipe] then
            return 1
        end
        return ticks
    end
    action.sqMFSOpenInstalled = true
end

local function sync()
    local verified = { pack = {}, unpack = {} }
    local manager = getScriptManager()
    local open = manager:getCraftRecipe(openRecipeName)
    local pack = manager:getCraftRecipe("place_ammo_in_box")
    local menu = OpenMoreOptionsData
    for _, pair in ipairs(pairsToSync) do
        local looseName, boxName = pair[1], pair[2]
        local loose = manager:getItem("Base." .. looseName)
        local box = manager:getItem("Base." .. boxName)
        if loose and box then
            local boxesUsed, roundsOut = counts(open, box, loose)
            local roundsUsed, boxesOut = counts(pack, loose, box)
            if boxesUsed == 1 and boxesOut == 1 and roundsUsed == roundsOut and roundsOut > 0 then
                -- Both stock Double Click and the batch menu must use the same recipe quantity.
                if box:getDoubleClickRecipe() == "OpenBoxOfBullets20" then
                    box:setDoubleClickRecipe(openRecipeName)
                end
                local packing = menu and menu.MoreItemPack and menu.MoreItemPack[looseName]
                local unpacking = menu and menu.MoreItemUnPack and menu.MoreItemUnPack[boxName]
                if packing and packing.toitem == boxName and packing.outNum == 1
                    and unpacking and unpacking.toitem == looseName and unpacking.inNum == 1 then
                    packing.inNum = roundsOut
                    unpacking.outNum = roundsOut
                    verified.pack[looseName] = packing
                    verified.unpack[boxName] = unpacking
                end
            end
        end
    end
    syncOpeningTime(manager, menu, verified)
    return verified
end

return { sync = sync }
