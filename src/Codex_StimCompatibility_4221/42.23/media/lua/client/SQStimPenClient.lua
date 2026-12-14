require "CodexStimCompat/Pen"
local pen = SQStimPen
local pending, serial = {}, 0

local function tell(player, key)
    HaloTextHelper.addBadText(player, getText("IGUI_SQStim_" .. key))
end

local function request(player, item)
    if not player or player:isDead() or not item then return end
    local actor = player:getOnlineID()
    if pending[actor] or not AdrenalineEffect.canInject(player) then
        tell(player, "Busy")
        return
    end
    if pen.find(player:getInventory(), item:getID(), 0) ~= item then
        tell(player, "Carry")
        return
    end
    local d = player:getModData().AdrenalineShot
    if d and d.doseCount == 4 and (d.lethalDoseAttempts or 0) < 2 then
        tell(player, "Risk")
        return
    end
    serial = (serial % 2147483647) + 1
    local args = {id = item:getID(), seq = serial}
    pending[actor] = {player = player, args = args, sent = getTimestampMs(), tries = 1}
    sendClientCommand(player, pen.channel, "use", args)
end

local function result(module, command, args)
    if module ~= pen.channel or command ~= "result" or not args then return end
    local p = pending[args.actor]
    if not p or args.seq ~= p.args.seq or args.id ~= p.args.id then return end
    pending[args.actor] = nil
    local player = p.player
    if player:isDead() or player:getOnlineID() ~= args.actor then return end
    if not args.ok then tell(player, "Rejected") return end
    -- A container update may have arrived first. Only remove a matching local copy.
    local item, parent = pen.find(player:getInventory(), args.id, 0)
    if item then parent:Remove(item) end
    if not AdrenalineEffect.activate(player) then tell(player, "Busy") end
end

local function poll()
    for actor, p in pairs(pending) do
        if p.player:isDead() or p.player:getOnlineID() ~= actor then
            pending[actor] = nil
        elseif getTimestampMs() - p.sent >= 5000 then
            if p.tries >= 3 then
                pending[actor] = nil
                tell(p.player, "Timeout")
            else
                p.tries = p.tries + 1
                p.sent = getTimestampMs()
                sendClientCommand(p.player, pen.channel, "use", p.args)
            end
        end
    end
end

local function install()
    pen.connect()
    if not AdrenalineEffect or not AdrenalineEffect.__sqPen110 or not ISInjectAdrenaline then
        print("[SQStim] missing Adrenaline Shot client interface")
        return
    end
    if isClient() and not ISInjectAdrenaline.__sqPen110 then
        ISInjectAdrenaline.__sqPen110 = true
        function ISInjectAdrenaline:perform()
            if self.item then self.item:setJobDelta(0) end
            request(self.character, self.item)
            ISBaseTimedAction.perform(self)
        end
        Events.OnServerCommand.Add(result)
        Events.OnTick.Add(poll)
    end
    -- Rescale just the green bar. Never rewrite an active effect while drawing.
    local panel = AdrenalineMoodleUI
    if panel and panel.drawRect and not panel.__sqPen110 then
        local draw = panel.drawRect
        panel.__sqPen110 = true
        function panel:drawRect(x, y, width, height, alpha, r, g, b)
            if x == 2 and y == 35 and height == 3 and alpha == 1 then
                local pl = getPlayer()
                local d = pl and pl:getModData().AdrenalineShot
                if d and d.active and d.expiresAt and d.effectStartsAt then
                    local duration = math.max(1, d.expiresAt - d.effectStartsAt)
                    local fraction = (d.expiresAt - pen.clock()) / duration
                    width = math.floor(36 * math.max(0, math.min(1, fraction)))
                end
            end
            return draw(self, x, y, width, height, alpha, r, g, b)
        end
    end
    print("[SQStim] Adrenapen ready (2 + 240 game minutes)")
end
Events.OnGameStart.Add(install)

Events.OnFillInventoryObjectContextMenu.Add(function(index, context)
    if not context or not context.options then return end
    for _, option in ipairs(context.options) do
        if option.name == "Inject Adrenaline" then
            option.name = getText("IGUI_SQStim_Inject")
        end
    end
end)
