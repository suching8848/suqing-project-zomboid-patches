local Core = require "SuQingPortableVirusDetector/Core"
local Memory = {}
local PLAYER_KEY = "SuQingPortableVirusRadar"
local WATCH_KEY = "SuQingPortableRadarId"

function Memory.forPlayer(character)
    local data = character:getModData()
    if not data[PLAYER_KEY] then data[PLAYER_KEY] = { entries = {} } end
    return data[PLAYER_KEY]
end

function Memory.selectWatch(state, watch)
    local data = watch:getModData()
    if data[WATCH_KEY] == nil then data[WATCH_KEY] = watch:getID() end
    state.watchId = data[WATCH_KEY]
end

function Memory.findWatch(character, state)
    if state.watchId == nil then return nil end
    return character:getInventory():getFirstEvalRecurse(function(item)
        return Core.isInstalled(item) and item:getModData()[WATCH_KEY] == state.watchId
    end)
end

function Memory.recordEntry(character, state, enabled)
    local entries = state.entries
    entries[#entries + 1] = {
        x = math.floor(character:getX()), y = math.floor(character:getY()),
        z = math.floor(character:getZ()), enabled = enabled, time = getTimestamp(),
    }
end

return Memory
