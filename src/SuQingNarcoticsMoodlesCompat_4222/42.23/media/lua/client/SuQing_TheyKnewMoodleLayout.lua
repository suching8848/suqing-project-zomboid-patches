-- SuQingNarcoticsMoodlesCompat_4222 1.1.0, single-player B42.23.0.
-- The clock already docks vanilla and character moodles. Only move the two
-- third-party renderers that still use a fixed 120px origin.
local names = {"TheyKnewProtected","TheyKnewRecovering","TheyKnewInfected","TheyKnewNegative"}
local slots = {}
local dy, rows, rowH = 0, 0, 0
local state, installed
local function visible(o)
    return o and (not o.isVisible or o:isVisible()) and (not o.isEnabled or o:isEnabled())
end

local function clearance()
    local rc = LUOYEClock
    local hud = rc and rc.instance
    if not hud or not hud.fixed or not hud.prefs or hud.prefs.vanilla or not visible(hud)
        or getNumActivePlayers() ~= 1 then return 0 end
    local gap = (rc.Dock and rc.Dock.gap) or 8
    local bottom = hud.y + hud.height
    local speed = UIManager.getSpeedControls and UIManager.getSpeedControls()
    if visible(speed) then
        local sy = speed:getY()
        -- Exclude detached controls on another edge of the screen.
        if sy >= hud.y and sy <= bottom + math.max(24, gap)
            and (not speed.getX or speed:getX() < hud.x + hud.width)
            and (not speed.getWidth or not speed.getX or speed:getX()+speed:getWidth() > hud.x) then
            bottom = math.max(bottom, sy + speed:getHeight())
        end
    end
    return math.max(0, math.ceil(bottom + gap) - getPlayerScreenTop(0) - 120)
end

-- Save the unshifted coordinate on each upstream layout pass. Pause, skin
-- changes and watch removal can change the offset without a game tick.
local function setStockY(self, y)
    self.sqTKBase = y
    return self.sqTKSetY(self, y + dy)
end

local function discover()
    local list = UIManager.getUI()
    for i=0,list:size()-1 do
        local ui = list:get(i)
        local t = ui and ui.getTable and ui:getTable()
        if t and t.Type == "TheyKnewMoodle" and t.playerNum == 0 and t.added
            and t.name and t.getY and t.setY and t.getWidth then
            if not t.sqTKSetY then
                t.sqTKBase, t.sqTKSetY = t:getY(), t.setY
                t.setY = setStockY
            end
            slots[t.name] = t
        end
    end
end

local retry = 0
local function sync()
    dy = clearance()
    rows, rowH = 0, 0
    if not state then return end
    if retry > 0 then retry = retry - 1 end
    local scanned = false
    for i=1,#names do
        local key = names[i]
        local _, shown, renderer = state(key, 0)
        if shown and renderer == "built-in" then
            rows = rows + 1
            local item = slots[key]
            if (not item or not item.added) and not scanned and retry == 0 then
                discover()
                scanned, item = true, slots[key]
                if not item or not item.added then retry = 5 end
            end
            if item and item.added then
                local target = item.sqTKBase + dy
                if item:getY() ~= target then item.sqTKSetY(item, target) end
                rowH = math.max(rowH, item:getWidth() + 10)
            end
        else
            slots[key] = nil
        end
    end
end

local function install()
    local mods = getActivatedMods()
    if installed or mods:contains("MoodleFramework") or mods:contains("\\MoodleFramework") then return end
    state = TheyKnew and TheyKnew.moodleState
    if type(state) ~= "function" then state = nil end
    local cls = MF and MF.ISMoodle
    if not state and not cls then return end
    installed = true
    Events.OnPreUIDraw.Add(sync)
    if cls and type(cls.getXYPosition) == "function" and not cls.suqingTheyKnewLayout then
        local previous = cls.getXYPosition
        function cls:getXYPosition()
            local x, y = previous(self)
            if self.playerNum ~= 0 or self.disable then return x, y end
            local offset = dy + rows * (rowH > 0 and rowH or 10 + self:getWidth())
            local last = self.suqingTheyKnewOffset or 0
            if offset ~= last then
                self.suqingTheyKnewOffset = offset
                if self.posY then self.posY = self.posY + offset - last end
            end
            return x, y + offset
        end
        cls.suqingTheyKnewLayout = true
    end
    print("[SuQingNarcoticsMoodlesCompat_4222] 1.1.0 clock and status layout ready")
end
Events.OnGameStart.Add(install)
