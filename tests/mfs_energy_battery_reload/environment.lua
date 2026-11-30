function require() end
local event = function()
    local listeners = {}
    return {
        Add = function(fn) listeners[#listeners + 1] = fn end,
        fire = function(...) for _, fn in ipairs(listeners) do fn(...) end end,
    }
end
Events = {OnFillInventoryObjectContextMenu = event(), OnGameStart = event(),
    OnKeyStartPressed = event(), OnKeyKeepPressed = event(), OnKeyPressed = event()}
ISBaseObject = {}
function ISBaseObject:new() return setmetatable({}, {__index = self}) end
function ISBaseObject:derive(name)
    local class = setmetatable({}, {__index = self})
    class.Type = name
    return class
end
ISBaseTimedAction = ISBaseObject:derive("ISBaseTimedAction")
function ISBaseTimedAction:new(character)
    local action = ISBaseObject.new(self)
    action.character = character
    return action
end
function ISBaseTimedAction:stop() self.canceled = true end
function ISBaseTimedAction:perform() self.performed = true end
function ISBaseTimedAction:setActionAnim(anim) self.anim = anim end
function ISBaseTimedAction:setOverrideHandModels(left,right) self.left,self.right=left,right end
function ISBaseTimedAction:forceStop() self:stop() end
function ISBaseTimedAction:forceComplete() self.completed=true end
CharacterActionAnims = {InsertBullets = "InsertBullets"}
ISInventoryTransferAction = {}
function ISInventoryTransferAction:new(character, item, source, target)
    return {item = item, source = source, target = target}
end
ISTimedActionQueue = {items = {}, queues = {}}
function ISTimedActionQueue.add(action) table.insert(ISTimedActionQueue.items, action) end
ISReloadWeaponAction = {}
function ISReloadWeaponAction.canRack() return false end
function ISReloadWeaponAction.setReloadSpeed(character) character.reloadSpeed = true end
function isMultiplayer() return false end
Perks = {Reloading = "Reloading"}
function ZombRand() return 0 end
function addXp(character, _, xp) character.xp=(character.xp or 0)+xp end
ISInventoryPaneContextMenu = {}
function ISInventoryPaneContextMenu.transferIfNeeded(player, item)
    local inv = player:getInventory()
    if item:getContainer() ~= inv then
        item:getContainer():Remove(item)
        inv:AddItem(item)
        player.transferred = item
    end
end
function ISReloadWeaponAction.BeginAutomaticReload() ISTimedActionQueue.normalReload = true end
ISInventoryPane = {getActualItems = function(selection) return selection end}
ItemBodyLocation = {LEFT_MIDDLE_FINGER = "finger"}
KeybindId = {RELOAD_WEAPON = "ReloadWeapon", SHARPEN_WEAPON = "Sharpen"}
JoypadState = {players = {}}
TEST_CLOCK, TEST_CLIENT, TEST_SERVER = 0, false, false
function isClient() return TEST_CLIENT end
function isServer() return TEST_SERVER end
function instanceof(item, class) return item and item.class == class end
function getTimestampMs() return TEST_CLOCK end
local core = {
    isKey = function(_, action, key) return action == "ReloadWeapon" and key == 19 end,
    getOptionReloadRadialInstant = function() return false end,
    getOptionRadialMenuKeyToggle = function() return false end,
}
function getCore() return core end
function getCell() return {getDrag = function() return nil end} end
UIManager = {getSpeedControls = function() return nil end}
function getSpecificPlayer(num) return num == 0 and TEST_PLAYER or nil end
function getText(key, a, b) return a and (key .. " " .. tostring(a) .. "/" .. tostring(b)) or key end
function getTexture(name) return name end
function getPlayerScreenLeft() return 0 end
function getPlayerScreenTop() return 0 end
function getPlayerScreenWidth() return 400 end
function getPlayerScreenHeight() return 400 end
local wheel = {
    slices = {},
    clear = function(self) self.slices = {} end,
    addSlice = function(self, text, texture, command, ...) table.insert(self.slices, {text=text, callback=command,args={...}}) end,
    isReallyVisible = function(self) return self.visible end,
    addToUIManager = function(self) self.visible = true end,
    removeFromUIManager = function(self) self.visible = false end,
    getWidth = function() return 200 end, getHeight = function() return 200 end,
    setX = function() end, setY = function() end,
}
function getPlayerRadialMenu() return wheel end
