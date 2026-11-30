local PREFIX = "UI_SuQingPortableVirusDetector_"
local DETECTOR = "Gunpart.HeartbeatSensorPlus"
local WATCH = "Base.WristWatch_Left_DigitalBlack"
local assertions = 0
local nextID = 0

local function check(value, message)
    assert(value, message)
    assertions = assertions + 1
end

local function newItem(kind, fullType, tag, location)
    nextID = nextID + 1
    return {
        id = nextID,
        getID = function(self) return self.id end,
        kind = kind,
        tags = { [tag or "none"] = true },
        getFullType = function() return fullType end,
        getBodyLocation = function() return location end,
        getContainer = function(self) return self.container end,
        hasTag = function(self, key) return self.tags[key] == true end,
        isBroken = function(self) return self.broken == true end,
        hasModData = function(self)
            for _ in pairs(self.data or {}) do return true end
            return false
        end,
        getModData = function(self)
            self.data = self.data or {}
            return self.data
        end,
        setJobDelta = function(self, delta) self.jobDelta = delta end,
    }
end

local function newContainer()
    local items = {}
    return {
        contains = function(self, item, recurse)
            if items[item] then return true end
            return recurse and self.nested and self.nested:contains(item) or false
        end,
        AddItem = function(self, item) items[item] = true; item.container = self end,
        Remove = function(self, item)
            items[item] = nil
            item.container = nil
            if self.failAfterRemoving then error("debit interrupted") end
        end,
        getFirstTypeRecurse = function(self, fullType)
            for item in pairs(items) do
                if item:getFullType() == fullType then return item end
            end
            return self.nested and self.nested:getFirstTypeRecurse(fullType)
        end,
        getFirstEvalRecurse = function(self, predicate)
            for item in pairs(items) do if predicate(item) then return item end end
            return self.nested and self.nested:getFirstEvalRecurse(predicate)
        end,
        getFirstTagEvalRecurse = function(self, tag, predicate)
            for item in pairs(items) do
                if item:hasTag(tag) and predicate(item) then return item end
            end
            return self.nested and self.nested:getFirstTagEvalRecurse(tag, predicate)
        end,
        setDrawDirty = function(self, dirty) self.dirty = dirty end,
    }
end

local handlers = {}
local function event(name)
    return { Add = function(callback) handlers[name] = callback end,
        Remove = function(callback) if handlers[name] == callback then handlers[name] = nil end end }
end

Events = { OnFillInventoryObjectContextMenu = event("fill"),
    OnGameStart = event("load"), OnMainMenuEnter = event("exit"),
    OnPlayerUpdate = event("update"), OnSave = event("save") }
ItemTag = { DIGITAL = "digital", SCREWDRIVER = "screwdriver" }
ItemBodyLocation = { LEFT_WRIST = "leftWrist", RIGHT_WRIST = "rightWrist" }
ISInventoryPane = {}
assert(loadstring(SOURCES.Selection, "inventory selection"))()
ISToolTip = { new = function() return { initialise = function() end } end }
UIFont = { NewSmall = "small" }
local panel, queued, scans, now, network = nil, nil, 0, 1000, false
local function derive(base)
    local class = { __index = nil }
    class.__index = class
    return setmetatable(class, { __index = base })
end
local function ignore() end
ISButton = { new = function(_, x, y, w, h, title, target, onclick)
    return { initialise = ignore, target = target, onclick = onclick }
end }
local screenWidth, screenHeight = 1280, 720
function getTextManager() return {
    getFontHeight = function() return 14 end, MeasureStringX = function(_, _, text)
        local labels = string.gsub(text, PREFIX, "")
        return #labels * 7
    end
} end
ISPanel = {
    derive = derive,
    new = function(class, x, y, width, height)
        return setmetatable({ x = x, y = y, width = width, height = height, visible = true, text = {} }, class)
    end,
    initialise = ignore,
    setX = function(self, x) self.x = math.max(0, math.min(x, screenWidth - self.width)) end,
    setY = function(self, y) self.y = math.max(0, math.min(y, screenHeight - self.height)) end,
    getX = function(self) return self.x end, getY = function(self) return self.y end,
    isMouseOver = function(self) return self.mx ~= nil end,
    getMouseX = function(self) return self.mx end, getMouseY = function(self) return self.my end,
    onMouseUp = ignore, onMouseUpOutside = ignore, addChild = ignore,
    addToUIManager = function(self) panel = self end,
    removeFromUIManager = function(self) if panel == self then panel = nil end end,
    setVisible = function(self, visible) self.visible = visible end,
    drawRect = ignore,
    drawTextureScaled = function(self, texture) self.drawnGrid = texture end,
    drawTextRight = function(self, text) self.text[#self.text + 1] = text end,
    drawRectBorder = ignore,
    drawTextCentre = function(self, text) self.text[#self.text + 1] = text end,
    drawText = function(self, text) self.text[#self.text + 1] = text end,
}
ISBaseTimedAction = { derive = derive, stop = ignore,
    new = function(class, character) return setmetatable({ character = character }, class) end }
ISTimedActionQueue = { add = function(action) queued = action end }
function getText(key, ...)
    check(TRANSLATIONS[key], "missing translation " .. key)
    local args = {...}
    if #args > 0 then return key .. "|" .. table.concat(args, "|") end
    return key
end
function instanceof(item, name) return item.kind == name or (name == "InventoryItem" and item.kind ~= nil) end
function isClient() return network end
function isServer() return false end
function getTimestampMs() return now end
function getTexture(path) return path end
function getTimestamp() return math.floor(now / 1000) end

local inventory = newContainer()
local bag, ground = newContainer(), newContainer()
inventory.nested = bag
local player = {
    data = {},
    getModData = function(self) return self.data end,
    getCurrentSquare = function(self) return not self.loading and {} or nil end,
    getInventory = function() return inventory end,
    getX = function(self) return self.x or 10 end,
    getY = function() return 20 end,
    getZ = function() return 2 end,
    isTimedActionInstant = function() return false end,
    isDead = function(self) return self.dead end,
    Say = function(self, line) self.line = line end,
}
local currentPlayer = player
function getSpecificPlayer() return currentPlayer end

local function zombie(x, y, z, dead)
    return { getX = function() return x end, getY = function() return y end,
        getZ = function() return z end, isDead = function() return dead end }
end
local zombies = {
    zombie(40, 20, 3), zombie(10, 22, 2), zombie(11, 19, 1),
    zombie(60, 20, 2), zombie(14, 24, 2, true), zombie(50, 60, 2),
}
function getCell()
    return { getZombieList = function()
        scans = scans + 1
        return { size = function() return #zombies end, get = function(_, i) return zombies[i + 1] end }
    end }
end

local loaded = {}
function require(name)
    if loaded[name] then return loaded[name] end
    local source = SOURCES[name]
    if not source then return end
    loaded[name] = assert(loadstring(source, name))()
    return loaded[name]
end
local Core = require("SuQingPortableVirusDetector/Core")
local Memory = require("SuQingPortableVirusDetector/Memory")
assert(loadstring(SOURCES.Menu, "Menu"))()
player.loading = true
handlers.load()
check(handlers.update and not player.data.SuQingPortableVirusRadar, "first entry waits for the player's world square")
player.loading = false
handlers.update(player)
local state = Memory.forPlayer(player)
check(not handlers.update and #state.entries == 1 and state.entries[1].enabled == false, "old save starts off and records once")
handlers.load()
check(#state.entries == 1, "repeated start events do not duplicate history")

local function menu(...)
    local options = {}
    handlers.fill(0, { addOption = function(_, label, item, callback, ...)
        local option = { label = label, item = item, callback = callback, args = { ... } }
        options[#options + 1] = option
        return option
    end }, { ... })
    return options[1], #options
end
local function use(option)
    check(option and not option.notAvailable, "menu option is actionable")
    option.callback(option.item, unpack(option.args))
end

local watch = newItem("AlarmClockClothing", WATCH, "digital", "leftWrist")
local classic = newItem("AlarmClockClothing", "Base.WristWatch_Left_ClassicBlack", nil, "leftWrist")
local handheldClock = newItem("AlarmClock", "Base.AlarmClock2", "digital")
local tool = newItem("HandWeapon", "Base.Screwdriver", "screwdriver")
local basic = newItem("WeaponPart", "Gunpart.HeartbeatSensor")
local detector = newItem("WeaponPart", DETECTOR)
for _, item in ipairs({ watch, classic, handheldClock, tool, basic }) do inventory:AddItem(item) end
check(not menu(classic) and not menu(handheldClock), "analog watches and clocks have no option")
check(not menu(watch, classic), "multiple selected items have no option")
check(menu({ items = { watch, watch } }, watch) ~= nil, "dummy stack row is deduplicated")
check(not menu({ items = { watch, watch, classic } }), "multiple actual items in a stack have no option")
check(menu(watch).toolTip.description == PREFIX .. "NeedDetector", "basic sensor does not qualify")
ground:AddItem(detector)
check(not Core.canInstall(player, watch, detector, tool), "ground detector is not a supply")
ground:Remove(detector)
bag:AddItem(detector)
tool.broken = true
check(menu(watch).toolTip.description == PREFIX .. "NeedScrewdriver", "broken tool does not qualify")
tool.broken = false
local install = menu(watch)
check(install.label == PREFIX .. "Install", "install action on a digital watch")
use(install)
check(queued:isValid() and queued.maxTime == 60, "timed action validates nested supplies")
queued:stop()
check(bag:contains(detector) and not Core.isInstalled(watch), "cancel resets progress and keeps parts")
use(install)
inventory:Remove(tool)
check(not queued:complete() and bag:contains(detector), "lost tool blocks debit at completion")
inventory:AddItem(tool)
use(install)
bag.failAfterRemoving = true
check(not queued:complete() and bag:contains(detector) and not Core.isInstalled(watch),
    "failed debit restores the same detector and leaves watch unmodified")
bag.failAfterRemoving = false
use(install)
check(queued:complete() and Core.isInstalled(watch), "install marks the original watch")
check(not bag:contains(detector) and inventory:contains(tool) and inventory:contains(watch),
    "only the virus detector is consumed")
check(inventory.dirty and bag.dirty, "both changed UI containers refresh")
local secondDetector = newItem("WeaponPart", DETECTOR)
bag:AddItem(secondDetector)
check(not Core.install(player, watch, secondDetector, tool) and bag:contains(secondDetector),
    "repeat completion cannot debit another detector")
check(not panel and scans == 0, "installed watch starts with radar off")

local enable = menu(watch)
check(enable.label == PREFIX .. "RadarOn", "installed watch offers radar")
local gunPanel = {}
HeartbeatSensor = { instance = gunPanel }
use(enable)
check(panel and #panel.contacts == 3 and scans == 1, "one scan excludes dead, distant and boundary contacts")
check(panel.contacts[1].x == 30 and panel.contacts[1].level == "above", "above contact relative position")
check(panel.contacts[2].y == 2 and panel.contacts[2].level == "same", "same floor")
check(panel.nearest == panel.contacts[3] and panel.nearest.dz == -1, "closest horizontal contact across levels")
check(panel.nearestText == PREFIX .. "Nearest|1.4|" .. PREFIX .. "NE|" .. PREFIX .. "DownFloors|1", "distance, bearing, floor offset")
check(panel.moveWithMouse, "portable panel can be moved")
panel:render()
check(panel.drawnGrid == "media/ui/SuQingPortableVirusDetector/RangeGrid.png", "range grid uses the shared texture")
check(panel.text[1] == PREFIX .. "Title" and panel.text[#panel.text] == "X 10    Y 20    Z 2", "title and entry coordinates rendered")
panel:update()
now = 1499
panel:update()
check(scans == 1, "scan throttle prevents per-frame scans")
now = 1500
panel.mx, panel.my = panel.width / 2 + 30 * 80 / 50, panel.gridY
panel:update()
check(scans == 2, "next scan after 500 ms")
check(panel.hovered == panel.contacts[1] and panel.hoverText == PREFIX .. "Pointed|30.0|" .. PREFIX .. "E|" .. PREFIX .. "UpFloors|1",
    "pointing to a different dot reports that target in the same scan")
panel.mx = nil
local previousPanel = panel
local disable = menu(watch)
check(disable.label == PREFIX .. "RadarOff", "right-click label follows radar state")
use(disable)
previousPanel:update()
check(not panel and not previousPanel.visible and scans == 2, "closing stops scans")
check(HeartbeatSensor.instance == gunPanel, "watch radar leaves the MFS panel alone")
use(menu(watch))
inventory:Remove(watch)
ground:AddItem(watch)
now = 2000
panel:update()
check(not panel and not menu(watch), "external storage closes the radar and removes its menu")
ground:Remove(watch)
inventory:AddItem(watch)

local onRight = newItem("AlarmClockClothing", "Base.WristWatch_Right_DigitalBlack", "digital", "rightWrist")
use(menu(watch))
inventory:Remove(watch)
onRight.data = watch.data
bag:AddItem(onRight)
check(Core.isInstalled(onRight), "vanilla wrist replacement can carry the mod data")
now = 3000
panel:update()
check(panel.watch == onRight, "right-wrist replacement keeps the active HUD even in a nested bag")
panel:setX(175)
panel:setY(207)
panel:onMouseUpOutside()
check(state.panelX == 175 and state.panelY == 207, "release after dragging remembers screen coordinates")
panel:setX(191)
handlers.save()
check(state.panelX == 191, "save during drag captures latest position")
handlers.exit()
check(not panel and state.watchId == watch:getID(), "leaving removes UI and retains selected watch")
player.x = -2.25
handlers.load()
check(panel and panel.watch == onRight and panel.x == 191 and panel.y == 207, "reload restores the same watch and HUD position")
check(#state.entries == 2 and state.entries[2].enabled and state.entries[2].x == -3, "new entry records restored switch and tile")
check(panel.prevButton.enable and not panel.nextButton.enable, "latest entry selected")
panel.prevButton.onclick(panel, panel.prevButton)
check(not panel.prevButton.enable and panel.nextButton.enable and panel.entryIndex == 1, "history navigates backward")
panel.nextButton.onclick(panel, panel.nextButton)
check(panel.entryIndex == 2 and panel.entryPosition == "X -3    Y 20    Z 2", "history navigates forward")
use(menu(onRight))
handlers.exit()
handlers.load()
check(not panel and #state.entries == 3 and not state.entries[3].enabled and state.entries[2].enabled,
    "explicit off survives reload without changing older records")
use(menu(onRight))
local spare = newItem("AlarmClockClothing", WATCH, "digital", "leftWrist")
spare:getModData().SuQingPortableVirusDetector = true
inventory:AddItem(spare)
use(menu(spare))
check(panel.watch == spare and state.watchId == spare:getID(), "second watch becomes the sole active one")
handlers.exit()
inventory:Remove(spare)
handlers.load()
check(not panel and state.watchId == nil and not state.entries[4].enabled, "missing selected watch does not activate another")
use(menu(onRight))
local samples = { {0,-4,"N"}, {3,-4,"NE"}, {4,0,"E"}, {3,4,"SE"}, {0,4,"S"},
    {-3,4,"SW"}, {-4,0,"W"}, {-3,-4,"NW"}, {0,0,"Here"} }
player.x = 10
for _, sample in ipairs(samples) do
    zombies = {zombie(10 + sample[1], 20 + sample[2], 4)}
    now = now + 500
    panel:update()
    check(string.find(panel.nearestText, PREFIX .. sample[3] .. "|", 1, true) and panel.nearest.dz == 2, "bearing " .. sample[3])
end
zombies = { zombie(13, 24, 0), zombie(7, 16, 2) }
now = now + 500
panel:update()
check(panel.nearest == panel.contacts[2] and panel.nearest.dz == 0, "same distance prefers closest floor")
zombies = {}
now = now + 500
panel:update()
check(#panel.contacts == 0 and not panel.nearest and panel.nearestText == PREFIX .. "Clear", "empty scan clears stale targets")
handlers.exit()
screenWidth, screenHeight = 600, 410
handlers.load()
check(panel.x + panel.width <= screenWidth and panel.y + panel.height <= screenHeight, "smaller resolution clamps the restored HUD")
player.dead = true
now = now + 500
panel:update()
check(not panel and state.watchId == nil, "death shuts down the active radar")
handlers.exit()
player.dead = false
local other = setmetatable({ data = {} }, { __index = player })
currentPlayer = other
handlers.load()
check(not panel and #Memory.forPlayer(other).entries == 1 and #state.entries == 5, "another character has independent history and settings")
handlers.exit()
network = true
handlers.load()
check(#Memory.forPlayer(other).entries == 1 and not handlers.update, "multiplayer does not write single-player history")
check(not menu(onRight), "multiplayer menu is disabled")
return "PASS " .. assertions .. " checks"
