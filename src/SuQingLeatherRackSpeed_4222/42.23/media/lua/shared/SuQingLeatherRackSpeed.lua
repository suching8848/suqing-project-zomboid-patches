SuQingLeatherRackSpeed = {}
local speed = SuQingLeatherRackSpeed
local supportedVersion = "42.23.0"
local stateKey = "SuQingLeatherRackSpeed_Tick"
local patched = {}
local rates = { leather = 2, plant = 1 }

-- Only reviewed drying recipes without their own start/update callbacks.
-- The dual-tag recipe appears once. Optional mods are not required.
local batches = {
    { group = "leather", duration = 604800, names = {
        "DryLargeLeather", "DryMediumLeather", "DrySmallLeather",
    } },
    { group = "plant", duration = 172800, names = {
        "DryCorn", "DrySunflower", "DryWheat",
        "DryFlax", "DryTobacco", "DryRye",
        "DryHemp", "DryBarley",
    } },
    { group = "plant", duration = 86400, names = {
        "DryBasil", "DryChamomile", "DryChives",
        "DryCilantro", "DryMarigold", "dry_mint",
        "DryOregano", "DryParsley", "DryRosemary",
        "DrySage", "DryThyme", "DryBlackSage",
        "DryComfrey", "DryCommonMallow", "DryBroadleafPlantain",
        "DryWildGarlic", "DryJalapenos", "DryHabaneros",
        "DryGreenpeas", "DrySoybeans", "DryRoses",
        "DryLavender", "DryPoppyPods", "DryHops",
        "DryGrass",
    } },
    { group = "plant", duration = 86400, names = {
        "Drying dried yangmei", "Drying Saucearomamalt", "Drying Wheatgrainsmalt",
        "Drying Fragrantmalt",
    } },
    { group = "plant", duration = 172800, names = {
        "Drying Paddy", "Drying Sorghum",
    } },
    { group = "plant", duration = 43200, names = {
        "Drying Shallow wheatmalt", "Drying Shallow barleymalt", "Drying Dark wheatmalt",
        "Drying Dark barleymalt",
    } },
    { group = "plant", duration = 68000, names = {
        "Drying Yeast Blackmalt",
    } },
    { group = "plant", duration = 86400, names = {
        "VFX_DryThistles",
    } },
    { group = "plant", duration = 50, names = {
        "DryWeed",
    } },
}

local function factor(recipe)
    local entry = recipe and patched[recipe:getName()]
    if entry and entry.recipe == recipe then
        return rates[entry.group]
    end
    return 1
end

local function startTracking(data)
    local previousNative = data:getElapsedTime()
    local accumulated = previousNative
    local recipe = data:getRecipe()
    local finishAt = recipe:getTime()

    -- The native dryer keeps its own clock and never adds this Lua bonus to it.
    -- A function in recipe modData is skipped by vanilla serialization.
    data:getModData()[stateKey] = function(nativeProgress)
        if nativeProgress < previousNative then
            -- An engine reset establishes a fresh baseline.
            accumulated = nativeProgress
        else
            accumulated = math.min(finishAt, accumulated + (nativeProgress - previousNative) * factor(recipe))
        end
        previousNative = nativeProgress
        return accumulated
    end
end

function speed.OnStart(data)
    startTracking(data)
end

function speed.OnUpdate(data)
    local advance = data:getModData()[stateKey]
    if not advance then
        -- A loaded batch already includes its saved bonus. Keep the first native tick as-is.
        startTracking(data)
        return
    end

    local nativeProgress = data:getElapsedTime()
    local effectiveProgress = advance(nativeProgress)
    if effectiveProgress > nativeProgress then
        data:setElapsedTime(effectiveProgress)
    end
end

function speed.isPatched(recipe)
    return factor(recipe) > 1
end

function speed.getDryingRate(entity, recipe)
    local temperature = math.max(0, math.min(40, CraftUtil.getEntityTemperature(entity)))
    local rate = temperature / 20
    if rate < 1 then
        rate = rate * rate
    end
    return rate * factor(recipe)
end

local function option(value, fallback)
    local n = tonumber(value)
    if n and n >= 1 and n <= 10 and n == math.floor(n) then
        return n
    end
    return fallback
end

local function install()
    if isClient() or isServer() or getCore():getVersionNumber() ~= supportedVersion then
        return
    end

    local config = SandboxVars and SandboxVars.SuQingRackSpeed or {}
    rates.leather = option(config.LeatherMultiplier, 2)
    rates.plant = option(config.PlantMultiplier, 1)
    local manager = getScriptManager()
    local counts = { leather = 0, plant = 0 }
    for _, batch in ipairs(batches) do
        for _, name in ipairs(batch.names) do
            local recipe = manager:getCraftRecipe(name)
            if recipe and recipe:getTime() == batch.duration and recipe:getName() == name then
                if rates[batch.group] > 1 then
                    local old = patched[name]
                    if not old or old.recipe ~= recipe then
                        -- Register in place. Do not replace inputs, time or the saved script version.
                        recipe:Load(name, "craftRecipe " .. name .. " { "
                            .. "OnStart = SuQingLeatherRackSpeed.OnStart, "
                            .. "OnUpdate = SuQingLeatherRackSpeed.OnUpdate, }")
                        patched[name] = { recipe = recipe, group = batch.group }
                    end
                    counts[batch.group] = counts[batch.group] + 1
                end
            else
                patched[name] = nil
            end
        end
    end
    local report = "leather " .. rates.leather .. "x (" .. counts.leather
        .. "), grain/herb " .. rates.plant .. "x (" .. counts.plant .. ")"
    if speed.reported ~= report then
        print("[SuQingLeatherRackSpeed] " .. report)
        speed.reported = report
    end
end

Events.OnInitGlobalModData.Add(install)
Events.OnGameStart.Add(install)
