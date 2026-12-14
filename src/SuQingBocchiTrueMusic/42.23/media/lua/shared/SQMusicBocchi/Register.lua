-- Extend the installed music catalog in place. Core and Loot cache this table.
local coreLoaded, coreError = pcall(require, "SQMusic/Core")
local dataLoaded, dataError = pcall(require, "SQMusicBocchi/Data")

SQMusicBocchi = SQMusicBocchi or {}
local M = SQMusicBocchi
local artistId = "SQMusicBocchiKessokuBand"
local mediaKinds = { "cassette", "vinyl" }
local tokens = { cassette = "tsarcraft_music_01_62", vinyl = "tsarcraft_music_01_63" }

local function reject(reason)
    if M.lastError ~= reason then
        print("[SQMusicBocchi] Catalog registration failed: " .. reason)
        M.lastError = reason
    end
    return false
end

local function nonempty(value)
    return type(value) == "string" and value ~= ""
end

local function itemType(fullType, moduleName)
    return nonempty(fullType) and string.match(fullType, "^" .. moduleName .. "%.([%a_][%w_]*)$")
end

local function reserveItem(pending, catalog, row, kind, moduleName)
    local fullType = row[kind]
    local shortType = itemType(fullType, moduleName)
    if not shortType then return "invalid " .. kind .. " item in " .. row.id end
    if pending.carriers[shortType] or catalog.byItem[fullType] or catalog.albumsByType[fullType] then
        return "duplicate item " .. fullType
    end
    local token = tokens[kind]
    if GlobalMusic[shortType] ~= nil and GlobalMusic[shortType] ~= token then
        return "conflicting True Music carrier " .. shortType
    end
    pending.carriers[shortType] = token
    return nil
end

local function addTrack(pending, catalog, row)
    if type(row) ~= "table" or not nonempty(row.id) or not nonempty(row.titleEN)
        or not nonempty(row.publicSound) or not nonempty(row.privateSound) then
        return "invalid track data"
    end
    if pending.tracks[row.id] or catalog.tracks[row.id] then
        return "duplicate track " .. row.id
    end
    pending.tracks[row.id] = {
        id = row.id,
        artist = artistId,
        cassette = row.cassette,
        vinyl = row.vinyl,
        title = row.title or row.titleEN,
        titleEN = row.titleEN,
        titleCN = row.titleCN or row.titleEN,
        titleDisplayCN = row.titleCN or row.title or row.titleEN,
        talk = row.talk == true,
        available = true,
    }
    for _, kind in ipairs(mediaKinds) do
        local failed = reserveItem(pending, catalog, row, kind, "Tsarcraft")
        if failed then return failed end
        pending.byItem[row[kind]] = {
            id = row.id,
            artist = artistId,
            kind = kind,
            sound = row.publicSound,
            privateSound = row.privateSound,
            title = row.title or row.titleEN,
            available = true,
        }
    end
    return nil
end

local function addAlbum(pending, catalog, row)
    if type(row) ~= "table" or not nonempty(row.id) or not nonempty(row.titleEN)
        or type(row.tracks) ~= "table" or #row.tracks < 2 then
        return "invalid album data"
    end
    if pending.artists[row.id] or catalog.artists[row.id] then
        return "duplicate album " .. row.id
    end

    local orderedTracks = {}
    for _, trackId in ipairs(row.tracks) do
        if not pending.tracks[trackId] then
            return "unknown track " .. tostring(trackId) .. " in " .. row.id
        end
        orderedTracks[#orderedTracks + 1] = trackId
    end
    -- The existing premade initializer looks up a track list by state.artist.
    -- Keep the release key here and the actual band credit on every track.
    pending.artists[row.id] = {
        name = row.title or row.titleEN,
        nameEN = row.titleEN,
        nameCN = row.titleCN or row.titleEN,
        nameDisplayCN = row.titleCN or row.title or row.titleEN,
        tracks = orderedTracks,
    }
    pending.releases[row.id] = true
    for _, kind in ipairs(mediaKinds) do
        local failed = reserveItem(pending, catalog, row, kind, "SQMusic")
        if failed then return failed end
        pending.albumsByType[row[kind]] = { artist = row.id, kind = kind }
    end
    return nil
end

local function copyEntries(target, source)
    for key, value in pairs(source) do target[key] = value end
end

function M.register()
    if (isClient and isClient()) or (isServer and isServer()) then return false end
    if not coreLoaded then return reject(tostring(coreError)) end
    if not dataLoaded then return reject(tostring(dataError)) end
    local music = SQMusic
    local catalog = music and music.Catalog
    local data = SQMusicBocchiData
    if type(catalog) ~= "table" or type(catalog.tracks) ~= "table"
        or type(catalog.artists) ~= "table" or type(catalog.byItem) ~= "table"
        or type(catalog.albumsByType) ~= "table" or type(GlobalMusic) ~= "table"
        or type(music.valid) ~= "function" or type(music.artistName) ~= "function"
        or type(music.title) ~= "function" or type(music.onCreateAlbum) ~= "function" then
        return reject("True Music or compatible SuQing Music Collections catalog unavailable")
    end
    if M.catalog == catalog and M.carriers == GlobalMusic then return true end
    if type(data) ~= "table" or type(data.tracks) ~= "table" or #data.tracks == 0
        or type(data.albums) ~= "table" or #data.albums == 0 then
        return reject("generated track or album data unavailable")
    end
    if catalog.artists[artistId] then return reject("duplicate artist " .. artistId) end

    local pending = { tracks = {}, artists = {}, byItem = {}, albumsByType = {}, carriers = {}, releases = {} }
    local band = {
        name = "\231\181\144\230\157\159\227\131\144\227\131\179\227\131\137",
        nameEN = "Kessoku Band",
        nameCN = "\231\187\147\230\157\159\228\185\144\233\152\159",
        tracks = {},
    }
    pending.artists[artistId] = band
    for _, row in ipairs(data.tracks) do
        local failed = addTrack(pending, catalog, row)
        if failed then return reject(failed) end
        band.tracks[#band.tracks + 1] = row.id
    end
    for _, row in ipairs(data.albums) do
        local failed = addAlbum(pending, catalog, row)
        if failed then return reject(failed) end
    end

    copyEntries(catalog.tracks, pending.tracks)
    copyEntries(catalog.artists, pending.artists)
    copyEntries(catalog.byItem, pending.byItem)
    copyEntries(catalog.albumsByType, pending.albumsByType)
    copyEntries(GlobalMusic, pending.carriers)

    -- Core normally uses the common track artist as the album title. Substitute
    -- the release title for this pack's premades while retaining the band credit.
    local originalTitle = music.title
    music.title = function(state)
        if music.valid(state) and state.origin == "premade" and pending.releases[state.artist] then
            return music.artistName(state.artist) .. " - " .. getText("UI_SQM_TrackCount", tostring(#state.tracks))
        end
        return originalTitle(state)
    end
    M.catalog, M.carriers, M.data, M.lastError = catalog, GlobalMusic, data, nil
    return true
end

M.register()
return M
