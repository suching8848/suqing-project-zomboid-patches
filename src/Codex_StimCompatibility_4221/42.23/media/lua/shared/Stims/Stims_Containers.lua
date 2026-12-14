-- Replacement for the client-side case filter in TarkovCombatStims 2.3.
-- This file occupies the original virtual path so there is only one filter.
if isServer() then return end
local function case(destination)
    local host = destination and destination.getContainingItem and destination:getContainingItem()
    return host and host:getFullType() == "CombatStims.InjectorCase"
end

local function accepts(object)
    if not object then return false end
    local id = object:getFullType()
    return id == "AdrenalineShot.AdrenalineShot" or (id and string.sub(id, 1, 12) == "CombatStims.")
end

local function notify(player)
    if player and player.setHaloNote then
        player:setHaloNote(getText("IGUI_SQStim_Case"), 255, 90, 90, 200)
    end
end

local function attach()
    local action, pane = ISInventoryTransferAction, ISInventoryPane
    if action and action.isValid and not action.__sqCase110 then
        local validate = action.isValid
        action.__sqCase110 = true
        function action:isValid()
            if not case(self.destContainer) then return validate(self) end
            if accepts(self.item) then return true end
            notify(self.character)
            return false
        end
    end
    if not pane or pane.__sqCase110 then return end
    local transfer, allowed = pane.transferItemsByWeight, pane.canPutIn
    if not transfer or not allowed then return end
    pane.__sqCase110 = true
    function pane:transferItemsByWeight(selection, destination)
        if not selection or not case(destination) then return transfer(self, selection, destination) end
        local compatible = {}
        for _, obj in ipairs(selection) do
            if accepts(obj) then compatible[#compatible + 1] = obj end
        end
        if #selection ~= #compatible then notify(getSpecificPlayer(self.player)) end
        if #compatible > 0 then return transfer(self, compatible, destination) end
    end
    function pane:canPutIn()
        local drag = ISMouseDrag and ISMouseDrag.dragging
        if drag and case(self.inventory) then
            local objects = pane.getActualItems(drag) or {}
            for _, obj in ipairs(objects) do
                if accepts(obj) then return true end
            end
            return false
        end
        return allowed(self)
    end
end
Events.OnGameStart.Add(attach)
