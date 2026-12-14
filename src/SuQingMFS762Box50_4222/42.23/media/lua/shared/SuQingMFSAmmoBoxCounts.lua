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
    return verified
end

return { sync = sync }
