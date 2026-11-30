local M, P = SQMusic, SQMusic.Playback
local data, player = SQMusicBocchiData, FIXTURE_PLAYER
fire("OnGameStart")
equal(#data.albums, 8, "all source releases")
equal(#data.tracks, 51, "all source track positions and singles")
check(SQMusicBocchi.register(), "registration can be repeated")

local counts = { 2, 2, 4, 4, 4, 6, 7, 14 }
local actualCounts, singles = {}, {}
local albums, registeredSingles = {}, {}
for _, album in ipairs(data.albums) do
    actualCounts[#actualCounts + 1] = #album.tracks
    check(nativeAssertUTF8(M.artistName(album.id, "CN"), "CN:" .. album.labelKey), "Chinese album title bytes")
    check(nativeAssertUTF8(M.artistName(album.id, "EN"), "EN:" .. album.labelKey), "English album title bytes")
    for _, kind in ipairs({ "cassette", "vinyl" }) do
        local item = instanceItem(album[kind])
        local state = M.state(item)
        check(state and deepEqual(state.tracks, album.tracks), "original ordered tracks on " .. album[kind])
        equal(TCMusic.getMediaFullType(item:getType()), album[kind], "True Music resolves extension album")
        check(deepEqual(nativeRoundTrip(state), state), "album state survives serialization")
        albums[album[kind]] = true
        if #album.tracks == 14 and kind == "cassette" then albums.main = album end
    end
end
table.sort(actualCounts)
check(deepEqual(actualCounts, counts), "the eight release sizes are exact")
for _, track in ipairs(data.tracks) do
    check(nativeAssertUTF8(M.trackTitle(track.id, "CN"), "CN:" .. track.labelKey), "Chinese track title bytes")
    check(nativeAssertUTF8(M.trackTitle(track.id, "EN"), "EN:" .. track.labelKey), "English track title bytes")
    if track.single then
        singles[#singles + 1] = track
        registeredSingles[track.cassette], registeredSingles[track.vinyl] = true, true
    end
end
equal(#singles, 8, "all original single items")

local function action(device, mode, item)
    return ISTCBoomboxAction:new(mode, player, device, item)
end

local function insert(device, item)
    player:getInventory():AddItem(item)
    local step = action(device, "AddMedia", item)
    check(step:isValidAddMedia(), "upstream accepts " .. item:getFullType())
    step:performAddMedia()
    check(not M.owned(player, item), "upstream takes one item")
end

local cassette = fixtureDevice("Tsarcraft.TCWalkman", player)
local main = albums.main
check(main, "found the 14-track cassette")
resetAudio()
insert(cassette, instanceItem(main.cassette))
check(P.play(cassette, player), "cassette album uses the real Walkman path")
equal(AUDIO.private[#AUDIO.private].name, M.Catalog.byItem[M.Catalog.tracks[main.tracks[1]].cassette].privateSound)
check(P.select(cassette, 7), "select last A-side track")
check(P.step(cassette, 1), "step from A-side into B-side")
equal(P.getState(cassette).index, 8, "first B-side track")
equal(AUDIO.private[#AUDIO.private].name, M.Catalog.byItem[M.Catalog.tracks[main.tracks[8]].cassette].privateSound)
local expected = M.copy(P.getState(cassette))
P.stop(cassette)
cassette:getModData().tcmusic = nativeRoundTrip(cassette:getModData().tcmusic)
local before = player:getInventory():getItems():size()
action(cassette, "RemoveMedia"):performRemoveMedia()
equal(player:getInventory():getItems():size(), before + 1, "return precisely one cassette")
local restored = player:getInventory():getItems():get(before)
equal(restored:getFullType(), main.cassette, "eject the same album item type")
check(deepEqual(M.state(restored), expected), "ejection keeps position and song list")
assertPrivate("private album")

for _, track in ipairs(singles) do
    insert(cassette, instanceItem(track.cassette))
    check(P.play(cassette, player), "single uses the real Walkman path")
    equal(AUDIO.private[#AUDIO.private].name, track.privateSound, "private single alias")
    action(cassette, "RemoveMedia"):performRemoveMedia()
end
assertPrivate("private singles")

local recordPlayer = fixtureWorldDevice(10, 20, 0)
function recordPlayer:getSprite() return { getName = function() return "tsarcraft_music_01_63" end } end
insert(recordPlayer, instanceItem(main.vinyl))
resetAudio()
check(P.play(recordPlayer, player), "record player accepts the vinyl album")
for tick = 1, 125 do fire("OnTick") end
equal(#AUDIO.world, 1, "vinyl plays through a world emitter")
equal(AUDIO.world[1].name, M.Catalog.byItem[M.Catalog.tracks[main.tracks[1]].vinyl].sound)
equal(#AUDIO.private, 0, "world record player does not use a private sound")
P.stop(recordPlayer)

local originalCassette, originalVinyl
for fullType, entry in pairs(M.Catalog.byItem) do
    if entry.available ~= false and not registeredSingles[fullType] and not fullType:find("SQBocchi", 1, true) then
        if entry.kind == "cassette" then originalCassette = fullType end
        if entry.kind == "vinyl" then originalVinyl = fullType end
    end
end
check(originalCassette and originalVinyl, "original music still registered")
local music = { originalCassette, 0.6, originalVinyl, 0.8 }
local unrelated = { "Base.Plank", 5 }
ProceduralDistributions = { list = { MusicStoreCDs = { items = music }, HardwareTest = { items = unrelated } } }
VehicleDistributions = { GloveBox = { items = { originalCassette, 0.2 } } }
fire("OnPreDistributionMerge")
local musicCount, vehicleCount = #music, #VehicleDistributions.GloveBox.items
fire("OnPostDistributionMerge")
fire("OnGameStart")
equal(#music, musicCount, "music pool insertion is idempotent")
equal(#VehicleDistributions.GloveBox.items, vehicleCount, "vehicle insertion is idempotent")
equal(#unrelated, 2, "unrelated loot unchanged")
equal(music[1], originalCassette)
near(music[2], 0.6)
equal(music[3], originalVinyl)
near(music[4], 0.8)
local seen, newAlbums, newSingles = {}, 0, 0
local cassetteWeight, vinylWeight = 0, 0
for index = 1, #music, 2 do
    local fullType, weight = music[index], music[index + 1]
    check(not seen[fullType], "no duplicate drop for " .. fullType)
    seen[fullType] = true
    if albums[fullType] then newAlbums = newAlbums + 1 end
    if registeredSingles[fullType] then
        newSingles = newSingles + 1
        if fullType:find("Cassette", 1, true) then cassetteWeight = cassetteWeight + weight
        else vinylWeight = vinylWeight + weight end
    elseif fullType:find("SQBocchi", 1, true) then
        check(albums[fullType], "source-only carrier does not spawn")
    end
end
equal(newAlbums, 16, "all cassette and vinyl albums enter inherited music pools")
equal(newSingles, 16, "all cassette and vinyl singles enter targeted music pools")
near(cassetteWeight, 0.7)
near(vinylWeight, 0.8)
return true
