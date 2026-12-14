require "ISUI/ISPanel"
require "ISUI/ISButton"

local Core = require "SuQingPortableVirusDetector/Core"
local Memory = require "SuQingPortableVirusDetector/Memory"
local Panel = ISPanel:derive("SuQingPortableVirusDetectorPanel")
local Radar = {}
local RANGE, INTERVAL_MS = 50, 500
local RADIUS = 80
local FONT = UIFont.NewSmall
local TEXT = "UI_SuQingPortableVirusDetector_"
local LEVELS = { "above", "same", "below" }
local COLORS = { above = { 0.46, 0.66, 1 }, same = { 1, 0.42, 0.36 }, below = { 0.15, 1, 1 } }
local GRID_TEXTURE = "media/ui/SuQingPortableVirusDetector/RangeGrid.png"

local activePanel, sessionPlayer
local function removePanel()
    if activePanel then
        activePanel:setVisible(false)
        activePanel:removeFromUIManager()
        activePanel = nil
    end
end

function Radar.savePosition()
    if activePanel then
        activePanel.state.panelX = activePanel:getX()
        activePanel.state.panelY = activePanel:getY()
    end
end

function Radar.close()
    if activePanel then
        Radar.savePosition()
        activePanel.state.watchId = nil
        removePanel()
    end
end

function Radar.isOpen(watch)
    return activePanel ~= nil and activePanel.watch == watch
end

-- Project Zomboid world axes: +X east and +Y south. Sector edges are at 22.5 degrees.
local function direction(dx, dy)
    if dx == 0 and dy == 0 then return "Here" end
    local ax, ay = math.abs(dx), math.abs(dy)
    if ay <= ax * 0.41421356237 then return dx > 0 and "E" or "W" end
    local ns = dy < 0 and "N" or "S"
    if ax <= ay * 0.41421356237 then return ns end
    return ns .. (dx > 0 and "E" or "W")
end

local function describe(panel, label, contact)
    local dz = contact.dz
    local floorText = dz == 0 and panel.legend.same
        or getText(TEXT .. (dz > 0 and "UpFloors" or "DownFloors"), tostring(math.abs(dz)))
    local distance = math.sqrt(contact.x * contact.x + contact.y * contact.y)
    return getText(TEXT .. label, string.format("%.1f", distance),
        getText(TEXT .. direction(contact.x, contact.y)), floorText)
end

function Panel:scan(cell)
    local x, y, floor = self.character:getX(), self.character:getY(), math.floor(self.character:getZ())
    local zombies = cell and cell:getZombieList()
    local count, nearest, best = 0, nil, RANGE * RANGE
    local mx, my, hovered
    local pickRadiusSq = 7 * 7
    local scale = RADIUS / RANGE
    if not self.moving and self:isMouseOver() then
        local px, py = self:getMouseX() - self.width / 2, self:getMouseY() - self.gridY
        if px * px + py * py <= (RADIUS + 7) ^ 2 then mx, my = px, py end
    end
    for i = 0, (zombies and zombies:size() or 0) - 1 do
        local zombie = zombies:get(i)
        if zombie and not zombie:isDead() then
            local dx, dy = zombie:getX() - x, zombie:getY() - y
            local squared = dx * dx + dy * dy
            if squared < RANGE * RANGE then
                count = count + 1
                local contact = self.contacts[count] or {}
                local dz = math.floor(zombie:getZ()) - floor
                contact.x, contact.y, contact.dz = dx, dy, dz
                contact.level = dz > 0 and "above" or dz < 0 and "below" or "same"
                self.contacts[count] = contact
                if squared < best or (squared == best and math.abs(dz) < math.abs(nearest.dz)) then
                    best, nearest = squared, contact
                end
                if mx then
                    local ox, oy = dx * scale - mx, dy * scale - my
                    local offset = ox * ox + oy * oy
                    if offset < pickRadiusSq or (offset == pickRadiusSq and hovered and math.abs(dz) < math.abs(hovered.dz)) then
                        hovered, pickRadiusSq = contact, offset
                    end
                end
            end
        end
    end
    for i = #self.contacts, count + 1, -1 do self.contacts[i] = nil end
    self.nearest, self.hovered = nearest, hovered
    self.countText = getText(TEXT .. "Count", tostring(count))
    self.nearestText = nearest and describe(self, "Nearest", nearest) or getText(TEXT .. "Clear")
    self.hoverText = hovered and describe(self, "Pointed", hovered) or nil
end

function Panel:update()
    if activePanel ~= self then return end
    local now = getTimestampMs()
    if self.lastScan and now >= self.lastScan and now - self.lastScan < INTERVAL_MS then return end
    if self.character:isDead() then Radar.close(); return end
    if not Core.isCarried(self.character, self.watch) or not Core.isInstalled(self.watch) then
        -- Changing wrists replaces the item. The original watch's mod data follows it.
        self.watch = Memory.findWatch(self.character, self.state)
        if not self.watch then Radar.close(); return end
    end
    self:scan(getCell())
    self.lastScan = now
end

function Panel:onMouseUp(x, y)
    ISPanel.onMouseUp(self, x, y)
    Radar.savePosition()
end

function Panel:onMouseUpOutside(x, y)
    ISPanel.onMouseUpOutside(self, x, y)
    Radar.savePosition()
end

local function marker(panel, x, y, level)
    local c = COLORS[level]
    panel:drawRect(x - 2, y - 2, 5, 5, 1, c[1], c[2], c[3])
    if level ~= "same" then
        local tip = level == "above" and y - 4 or y + 3
        panel:drawRect(x - 1, tip, 3, 2, 1, c[1], c[2], c[3])
    end
end

function Panel:showEntry(index)
    local entries = self.state.entries
    self.entryIndex = math.max(1, math.min(index, #entries))
    local entry = entries[self.entryIndex]
    self.prevButton.enable = self.entryIndex > 1
    self.nextButton.enable = self.entryIndex < #entries
    self.entryTitle = entry and getText(TEXT .. "Entry", tostring(self.entryIndex),
        getText(TEXT .. (entry.enabled and "On" or "Off"))) or ""
    self.entryPosition = entry and string.format("X %d    Y %d    Z %d", entry.x, entry.y, entry.z) or ""
end

local function pageEntry(panel, button)
    panel:showEntry(panel.entryIndex + button.step)
end

function Panel:render()
    local cx, cy = self.width / 2, self.gridY
    local line = self.line
    self:drawText(self.title, 10, 6, 0.88, 0.97, 0.94, 1, FONT)
    self:drawTextRight(self.countText, self.width - 10, 6, 0.73, 0.86, 0.84, 1, FONT)
    self:drawTextCentre(self.north, cx, cy - RADIUS - line, 0.80, 0.89, 0.88, 1, FONT)
    self:drawTextureScaled(self.grid, cx - RADIUS, cy - RADIUS,
        RADIUS * 2 + 1, RADIUS * 2 + 1, 1, 1, 1, 1)
    self:drawText("10", cx + 2, cy + RADIUS * 10 / RANGE, 0.70, 0.79, 0.76, 1, FONT)
    self:drawTextRight("25", cx - RADIUS / 2, cy + 2, 0.70, 0.79, 0.76, 1, FONT)
    self:drawText("50", cx + RADIUS, cy + 2, 0.70, 0.79, 0.76, 1, FONT)
    local scale = RADIUS / RANGE
    for _, contact in ipairs(self.contacts) do
        marker(self, cx + contact.x * scale, cy + contact.y * scale, contact.level)
    end
    if self.nearest then
        local x, y = cx + self.nearest.x * scale, cy + self.nearest.y * scale
        self:drawRectBorder(x - 6, y - 6, 13, 13, 1, 1, 0.88, 0.52)
    end
    if self.hovered then
        local x, y = cx + self.hovered.x * scale, cy + self.hovered.y * scale
        self:drawRectBorder(x - 7, y - 7, 15, 15, 1, 0.60, 0.94, 1)
    end
    self:drawRect(cx - 4, cy - 1, 9, 3, 1, 1, 1, 1)
    self:drawRect(cx - 1, cy - 4, 3, 9, 1, 1, 1, 1)

    local y = cy + RADIUS + 6
    if self.hoverText then
        self:drawTextCentre(self.hoverText, cx, y, 0.60, 0.94, 1, 1, FONT)
    else
        self:drawTextCentre(self.nearestText, cx, y, 1, 0.89, 0.60, 1, FONT)
    end
    y = y + line
    for i, level in ipairs(LEVELS) do
        local x = 15 + (i - 1) * (self.width - 16) / 3
        marker(self, x, y + line / 2, level)
        self:drawText(self.legend[level], x + 7, y, 0.83, 0.88, 0.86, 1, FONT)
    end
    self:drawRect(8, self.historyY - 3, self.width - 16, 1, 0.8, 0.23, 0.38, 0.35)
    self:drawTextCentre(self.entryTitle, cx, self.historyY, 0.84, 0.90, 0.88, 1, FONT)
    self:drawTextCentre(self.entryPosition, cx, self.historyY + line, 0.71, 0.79, 0.77, 1, FONT)
end

function Radar.open(character, watch)
    if not character or character:isDead() or not Core.isInstalled(watch)
            or not Core.isCarried(character, watch) then return false end
    if Radar.isOpen(watch) then return true end
    Radar.close()
    local state = Memory.forPlayer(character)
    local textManager = getTextManager()
    local line = textManager:getFontHeight(FONT) + 3
    local widest = getText(TEXT .. "Nearest", "49.9", getText(TEXT .. "Here"), getText(TEXT .. "DownFloors", "32"))
    local title = getText(TEXT .. "Title")
    local width = math.max(232, textManager:MeasureStringX(FONT, widest) + 20,
        textManager:MeasureStringX(FONT, title .. "    " .. getText(TEXT .. "Count", "9999")) + 20)
    local gridY = 8 + 2 * line + RADIUS
    local historyY = gridY + RADIUS + 12 + 2 * line
    local panel = ISPanel.new(Panel, 0, 0, width, historyY + 2 * line + 6)
    panel.character, panel.watch, panel.state = character, watch, state
    panel.contacts, panel.legend = {}, {}
    panel.grid = getTexture(GRID_TEXTURE)
    panel.title, panel.north = title, getText(TEXT .. "Orientation")
    panel.line, panel.gridY, panel.historyY = line, gridY, historyY
    for _, level in ipairs(LEVELS) do panel.legend[level] = getText(TEXT .. level) end
    panel.moveWithMouse = true
    panel.backgroundColor = { r = 0.04, g = 0.075, b = 0.08, a = 0.94 }
    panel.borderColor = { r = 0.27, g = 0.44, b = 0.43, a = 1 }
    panel:initialise()
    panel:setX(state.panelX or 20)
    panel:setY(state.panelY or 58)
    panel:addToUIManager()
    local function button(x, label, step)
        local b = ISButton:new(x, historyY, line + 6, line, label, panel, pageEntry)
        b:initialise()
        b.step = step
        panel:addChild(b)
        return b
    end
    panel.prevButton = button(8, "<", -1)
    panel.nextButton = button(width - line - 14, ">", 1)
    panel:showEntry(#state.entries)
    Memory.selectWatch(state, watch)
    activePanel = panel
    panel:update()
    return true
end

local function enterWorld(character)
    if not character or character ~= getSpecificPlayer(0) or not character:getCurrentSquare() then return false end
    if sessionPlayer == character then return true end
    sessionPlayer = character
    local state = Memory.forPlayer(character)
    local watch = not character:isDead() and Memory.findWatch(character, state)
    local enabled = watch and Core.isCarried(character, watch) or false
    if not enabled then state.watchId = nil end
    Memory.recordEntry(character, state, enabled)
    if enabled then Radar.open(character, watch) end
    return true
end

local function pendingEntry(character)
    if enterWorld(character) then Events.OnPlayerUpdate.Remove(pendingEntry) end
end

function Radar.onStart()
    if isClient() or isServer() then return end
    if not enterWorld(getSpecificPlayer(0)) then
        Events.OnPlayerUpdate.Remove(pendingEntry)
        Events.OnPlayerUpdate.Add(pendingEntry)
    end
end

function Radar.onLeave()
    Events.OnPlayerUpdate.Remove(pendingEntry)
    removePanel()
    sessionPlayer = nil
end

return Radar
