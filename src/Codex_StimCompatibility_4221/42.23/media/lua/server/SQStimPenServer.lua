-- Validate against the sender's own inventory. No remote target or
-- client-supplied type, duration, stat or container is accepted.
if not isServer() then return end
require "CodexStimCompat/Pen"
local pen = SQStimPen
local receipts = {}
local function handle(module, command, player, args)
    if module ~= pen.channel or command ~= "use" or not player or not args then return end
    local id, seq = args.id, args.seq
    if type(id) ~= "number" or id ~= math.floor(id) or math.abs(id) > 2147483648
        or type(seq) ~= "number" or seq ~= math.floor(seq) or seq < 1 or seq > 2147483647 then return end
    local function reply(ok)
        sendServerCommand(player, pen.channel, "result",
            {id = id, seq = seq, ok = ok, actor = player:getOnlineID()})
    end
    if player:isDead() then reply(false) return end
    local key = player:getOnlineID()
    local now = pen.clock()
    local receipt = receipts[key]
    if receipt and receipt.actor == player and now < receipt.untilTime then
        reply(receipt.id == id and receipt.seq == seq)
        return
    end
    local obj, parent = pen.find(player:getInventory(), id, 0)
    if not obj then reply(false) return end
    parent:Remove(obj)
    if parent:getItems():contains(obj) then reply(false) return end
    receipts[key] = {id = id, seq = seq, actor = player, untilTime = now + 2 + pen.duration}
    sendRemoveItemFromContainer(parent, obj)
    reply(true)
end
Events.OnClientCommand.Add(handle)
if Events.EveryHours then
    Events.EveryHours.Add(function()
        local now = pen.clock()
        for key, receipt in pairs(receipts) do
            if now >= receipt.untilTime then receipts[key] = nil end
        end
    end)
end
print("[SQStim] Adrenapen server ready (2 + 240 game minutes)")
