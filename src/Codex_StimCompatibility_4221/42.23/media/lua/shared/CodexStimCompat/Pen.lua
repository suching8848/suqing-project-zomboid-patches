-- B42.22.2. Only the separate Adrenapen is extended.
SQStimPen = SQStimPen or {}
local pen = SQStimPen
pen.kind = "AdrenalineShot.AdrenalineShot"
pen.channel = "SQAdrenapen110"
pen.duration = 240

function pen.find(container, id, depth)
    if not container or depth > 16 then return nil end
    local items = container:getItems()
    for i = 0, items:size() - 1 do
        local obj = items:get(i)
        if obj and obj:getID() == id then
            if obj:getFullType() == pen.kind then return obj, container end
            return nil
        end
        if obj and instanceof(obj, "InventoryContainer") then
            local found, parent = pen.find(obj:getInventory(), id, depth + 1)
            if found then return found, parent end
        end
    end
    return nil
end

function pen.clock()
    return getGameTime():getWorldAgeHours() * 60
end

-- Retain upstream tolerance, onset, effects, and all rejection paths.
-- Only newly accepted, standard ten-minute entries qualify.
function pen.connect()
    local effect = AdrenalineEffect
    if not effect or not effect.activate or effect.__sqPen110 then return end
    local activate = effect.activate
    effect.activate = function(player)
        local ok = activate(player)
        if not ok then return ok end
        local d = player:getModData().AdrenalineShot
        if d and d.waiting and d.expiresAt and d.effectStartsAt
            and math.abs(d.expiresAt - d.effectStartsAt - 10) < 0.001 then
            d.expiresAt = d.effectStartsAt + pen.duration
            if player.transmitModData then player:transmitModData() end
        end
        return ok
    end
    effect.__sqPen110 = true
end
Events.OnGameStart.Add(pen.connect)
if Events.OnServerStarted then Events.OnServerStarted.Add(pen.connect) end
