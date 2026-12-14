require "Items/ProceduralDistributions"
require "Vehicles/VehicleDistributions"
require "SQMusicBocchi/Register"

local function addSingles(distribution, itemsToAdd, totalWeight)
    local items = distribution and distribution.items
    if type(items) ~= "table" or #itemsToAdd == 0 then return end

    local present = {}
    for index = 1, #items, 2 do
        present[items[index]] = true
    end
    local weight = totalWeight / #itemsToAdd
    for _, fullType in ipairs(itemsToAdd) do
        if not present[fullType] then
            items[#items + 1] = fullType
            items[#items + 1] = weight
            present[fullType] = true
        end
    end
end

local function addSingleDrops()
    if not SQMusicBocchi.register() then return end
    local manager = getScriptManager and getScriptManager()
    if not manager then return end

    local cassettes, vinyl = {}, {}
    for _, track in ipairs(SQMusicBocchiData.tracks) do
        if track.single then
            if manager:FindItem(track.cassette) then cassettes[#cassettes + 1] = track.cassette end
            if manager:FindItem(track.vinyl) then vinyl[#vinyl + 1] = track.vinyl end
        end
    end

    -- Share one ordinary music item weight across the eight singles in each pool.
    -- SuQing Music Collections already handles the preregistered albums.
    local shop = ProceduralDistributions and ProceduralDistributions.list
    if shop then
        addSingles(shop.CrateCompactDiscs, cassettes, 0.7)
        addSingles(shop.ElectronicStoreMusic, cassettes, 0.7)
        addSingles(shop.MusicStoreCDs, cassettes, 0.7)
        addSingles(shop.MusicStoreCDs, vinyl, 0.8)
        addSingles(shop.MusicStoreSpeaker, cassettes, 0.7)
        addSingles(shop.MusicStoreSpeaker, vinyl, 0.8)
        addSingles(shop.BandPracticeInstruments, vinyl, 0.7)
    end
    addSingles(VehicleDistributions and VehicleDistributions.GloveBox, cassettes, 0.3)
end

if Events then
    if Events.OnPreDistributionMerge then Events.OnPreDistributionMerge.Add(addSingleDrops) end
    if Events.OnPostDistributionMerge then Events.OnPostDistributionMerge.Add(addSingleDrops) end
    if Events.OnGameStart then Events.OnGameStart.Add(addSingleDrops) end
end
