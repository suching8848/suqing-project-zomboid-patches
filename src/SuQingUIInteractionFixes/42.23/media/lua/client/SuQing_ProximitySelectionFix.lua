-- Preserve Proximity Inventory selections across CleanUI's row rebuilds.
-- No container contents, renderer, transfer actions or selection gestures are replaced.
if isServer() then return end
require "ISUI/ISInventoryPane"

SuQingUIInteractionFixes = SuQingUIInteractionFixes or {}
local M = SuQingUIInteractionFixes.proximitySelection or {}
SuQingUIInteractionFixes.proximitySelection = M
if M.loaded then return end
M.loaded = true
M.version = "1.0.9"
M.enabled = true
M.stats = { captured = 0, restored = 0, invalidated = 0 }

local states = setmetatable({}, { __mode = "k" })
local function hasEntries(values)
    for _ in pairs(values or {}) do return true end
    return false
end
local function sourceListed(pane, container)
    local page = pane.parent
    for _, button in ipairs((page and page.backpacks) or {}) do
        if button.inventory == container then return true end
    end
    return false
end

local function stateFor(pane)
    local inventory = pane and pane.inventory
    if not M.enabled or (pane and pane.doController) or not inventory or not inventory.getType
        or inventory:getType() ~= "proxInv" then
        if pane then states[pane] = nil end
        return nil
    end
    local s = states[pane]
    if not s or s.inventory ~= inventory then
        s = { inventory = inventory, refreshDepth = 0, renderDepth = 0, inputDepth = 0 }
        states[pane] = s
    end
    return s
end

local function identity(value)
    if value == nil then return nil end
    if instanceof(value, "InventoryItem") then return value, false end
    if type(value) == "table" and value.items and value.name ~= nil
        and value.type ~= "separator" then return value.name, true end
    return nil
end

local function capture(pane)
    local saved = { inventory = pane.inventory, items = {}, groups = {} }
    for row, value in pairs(pane.selected or {}) do
        local key, group = identity(value)
        if key ~= nil then
            if group then
                saved.groups[key] = true
            else
                saved.items[key] = true
                if M.expandedSelection then
                    local header, isGroup = identity(pane.items and pane.items[row])
                    if isGroup then
                        saved.headers = saved.headers or {}
                        saved.headers[header] = value
                    end
                end
            end
        end
    end
    if pane.firstSelect and pane.items then
        saved.anchor, saved.anchorGroup = identity(pane.items[pane.firstSelect])
    end
    M.stats.captured = M.stats.captured + 1
    return saved
end

-- A refresh may restore wrong row numbers, but user input and explicit clearing
-- must win over a pending snapshot. Track exactly what the last refresh left.
local function rememberExpected(pane, saved)
    saved.expectedTable = pane.selected
    saved.expectedAnchor = pane.firstSelect
    saved.expected = {}
    for row, value in pairs(pane.selected or {}) do saved.expected[row] = value end
end

local function unchangedSinceRefresh(pane, saved)
    if pane.inventory ~= saved.inventory or pane.selected ~= saved.expectedTable
        or pane.firstSelect ~= saved.expectedAnchor then return false end
    for row, value in pairs(pane.selected or {}) do
        if saved.expected[row] ~= value then return false end
    end
    for row, value in pairs(saved.expected or {}) do
        if not pane.selected or pane.selected[row] ~= value then return false end
    end
    return true
end

local function pendingFor(pane, s)
    local saved = s.pending
    if saved and not unchangedSinceRefresh(pane, saved) then
        s.pending = nil
        M.stats.invalidated = M.stats.invalidated + 1
        return nil
    end
    return saved
end

local function selectedValue(pane, saved, row, restoring)
    if type(row) ~= "number" then return nil end
    local rows = pane.items
    local value = rows and rows[row]
    local key, group = identity(value)
    if key == nil then return nil end
    if group then
        if saved.groups[key] then return value end
        if M.expandedSelection then
            local displayItem = value.cleanUIDisplayItem or value.firstItem or value.items[1]
            if saved.items[displayItem] and (restoring or (saved.headers and saved.headers[key] == displayItem)) then
                return displayItem
            end
        end
    elseif saved.items[key] then
        return value
    elseif restoring and M.expandedSelection and hasEntries(saved.groups) then
        -- CleanUI 42.22 restores visible child rows of a selected stack.
        -- Find the owning header in the rendered row map, up to a separator.
        for prior = row - 1, 1, -1 do
            local parent, isGroup = identity(rows[prior])
            if parent == nil then break end
            if isGroup then
                if saved.groups[parent] then return value end
                break
            end
        end
    end
    return nil
end

local function restore(pane, saved)
    if pane.inventory ~= saved.inventory or type(pane.items) ~= "table" then return end
    local selected = pane.selected or {}
    table.wipe(selected)
    pane.firstSelect = nil
    for row, value in ipairs(pane.items) do
        selected[row] = selectedValue(pane, saved, row, true)
        local key, group = identity(value)
        if saved.anchor ~= nil and group == saved.anchorGroup and key == saved.anchor then
            pane.firstSelect = row
        end
    end
    pane.selected = selected
    M.stats.restored = M.stats.restored + 1
end

local function wrapInput(name)
    local original = ISInventoryPane[name]
    if type(original) ~= "function" then return end
    ISInventoryPane[name] = function(self, ...)
        local s = stateFor(self)
        if not s or s.refreshDepth > 0 or s.renderDepth > 0 or s.inputDepth > 0 then
            return original(self, ...)
        end
        local saved = pendingFor(self, s)
        -- Before a draw, self.items still describes the last displayed frame.
        -- Restore against that frame before the existing input/flush chain runs.
        if saved then restore(self, saved) end
        s.pending = nil
        local generation = self.refreshContainerCount
        s.inputDepth = s.inputDepth + 1
        local ok, a, b, c, d = pcall(original, self, ...)
        s.inputDepth = s.inputDepth - 1
        s.pending = nil
        if not ok then error(a, 0) end
        if self.inventory == s.inventory and (saved or generation ~= self.refreshContainerCount) then
            -- The input used the last displayed rows. Keep its *new* semantics
            -- until the already refreshed list gets drawn, rather than replaying
            -- the selection that existed before the gesture.
            s.pending = capture(self)
            rememberExpected(self, s.pending)
        end
        return a, b, c, d
    end
end

local preserveReadOverlay
local knownClosure

local function install()
    if M.installed then return end
    if type(getModInfoByID) ~= "function" then return end
    local info = getModInfoByID("CleanUI") or getModInfoByID("\\CleanUI")
    local cleanVersion = info and info.getModVersion and tostring(info:getModVersion())
    local branch = info and info.getVersionDir and info:getVersionDir()
    local branchName = type(branch) == "string" and branch:gsub("\\", "/"):match("/([^/]+)/?$")
    local reviewedRecent = branchName == "42.23" and (cleanVersion == "2.10.10" or cleanVersion == "2.11.0")
    if not reviewedRecent then
        print("[SuQing UI Interaction] proximity selection inactive; unreviewed CleanUI version or branch")
        return
    end
    local active = reviewedRecent and type(getActivatedMods) == "function" and getActivatedMods()
    if active and (active:contains("SMP_SnakeUtilsPack") or active:contains("\\SMP_SnakeUtilsPack")) then
        print("[SuQing UI Interaction] proximity selection inactive; CleanUI Snake Utils renderer takeover")
        return
    end
    if not ISInventoryPane or type(ISInventoryPane.refreshContainer) ~= "function"
        or type(ISInventoryPane.renderdetails) ~= "function" then return end

    if not knownClosure(rawget(ISInventoryPane, "_cleanUIOwnRenderdetails"),
        "CleanUI", cleanVersion, "isui/isinventorypane.lua") then
        print("[SuQing UI Interaction] proximity selection inactive; unreviewed CleanUI base renderer")
        return
    end

    M.expandedSelection = reviewedRecent

    local originalRefresh = ISInventoryPane.refreshContainer
    ISInventoryPane.refreshContainer = function(self, ...)
        local s = stateFor(self)
        if not s then return originalRefresh(self, ...) end
        if s.refreshDepth == 0 and s.renderDepth == 0 and s.inputDepth == 0 then
            s.pending = pendingFor(self, s) or capture(self)
        end
        s.refreshDepth = s.refreshDepth + 1
        local ok, a, b, c, d = pcall(originalRefresh, self, ...)
        s.refreshDepth = s.refreshDepth - 1
        if ok and s.pending and self.inventory == s.inventory then
            rememberExpected(self, s.pending)
        end
        if not ok then s.pending = nil; error(a, 0) end
        return a, b, c, d
    end

    local keepReadOverlay = cleanVersion == "2.10.6" and preserveReadOverlay(active)
    local originalRender = ISInventoryPane.renderdetails
    ISInventoryPane.renderdetails = function(self, doDragged, ...)
        local s = stateFor(self)
        if not s or doDragged ~= false or s.renderDepth > 0 or self.draggingMarquis then
            return originalRender(self, doDragged, ...)
        end
        local saved = pendingFor(self, s) or capture(self)
        local wasPending = s.pending ~= nil
        s.pending = nil
        local generation = self.refreshContainerCount
        local selected = self.selected or {}
        -- Only the reviewed ordinary selection table is adapted. Preserve an
        -- unknown owner's metatable and its behavior verbatim.
        if getmetatable(selected) ~= nil then return originalRender(self, doDragged, ...) end
        local originalValues = {}
        for row, value in pairs(selected) do originalValues[row] = value end
        table.wipe(selected)
        self.selected = selected
        -- CleanUI writes each real row into self.items before asking whether it
        -- is highlighted. Resolve that query from semantic identity while the
        -- native renderer is building the actual row map. Hold numeric writes
        -- from native restoration until the rendered row map is complete.
        setmetatable(selected, {
            __index = function(_, row)
                return selectedValue(self, saved, row, wasPending or self.refreshContainerCount ~= generation)
            end,
            __newindex = function(t, row, value)
                if type(row) ~= "number" then rawset(t, row, value) end
            end,
        })
        s.renderDepth = s.renderDepth + 1
        local ok, a, b, c, d = pcall(originalRender, self, doDragged, ...)
        s.renderDepth = s.renderDepth - 1
        setmetatable(selected, nil)
        table.wipe(selected)
        for row, value in pairs(originalValues) do rawset(selected, row, value) end
        if not ok then error(a, 0) end
        if self.selected == selected and self.inventory == s.inventory
            and (wasPending or self.refreshContainerCount ~= generation) then restore(self, saved) end
        return a, b, c, d
    end

    if keepReadOverlay then
        -- Publish the composed renderer so CleanUI does not overwrite it on rebind.
        ISInventoryPane._cleanUIHasBeenReadWrapper = ISInventoryPane.renderdetails
    end

    local originalUpdate = ISInventoryPane.update
    if type(originalUpdate) == "function" then
        ISInventoryPane.update = function(self, ...)
            local s = stateFor(self)
            if not s then return originalUpdate(self, ...) end
            local pending = pendingFor(self, s)
            if pending then restore(self, pending) end
            s.pending = nil
            local generation = self.refreshContainerCount
            local selected = self.selected
            local candidates = {}
            local virtualItems = self.inventory:getItems()
            for row, value in pairs(selected or {}) do
                if instanceof(value, "InventoryItem") then
                    local container = value:getContainer()
                    if container and container ~= self.inventory and sourceListed(self, container) and virtualItems:contains(value)
                        and container:getItems():contains(value) and self.items[row] == value then
                        candidates[row] = { item = value, container = container }
                    end
                end
            end
            local page = self.parent
            local selectAll = hasEntries(candidates) and isCtrlKeyDown()
                and isKeyDown(Keyboard.KEY_A) and page and page:isVisible()
                and not page.isCollapsed and page:isMouseOver() and hasEntries(selected)
            local ok, a, b, c, d = pcall(originalUpdate, self, ...)
            if not ok then error(a, 0) end
            -- Real item ownership stays in its source container. Only undo the
            -- native validator's false removal from this virtual aggregate view.
            if self.inventory == s.inventory and self.selected == selected and not self.doController then
                for row, value in pairs(candidates) do
                    local item, container = value.item, value.container
                    if selected[row] == nil and self.items[row] == item and item:getContainer() == container and sourceListed(self, container)
                        and self.inventory:getItems():contains(item) and container:getItems():contains(item) then
                        selected[row] = item
                    end
                end
                -- With only physical child rows selected, the faulty prune also
                -- hides eligibility from the native Ctrl+A check later in update.
                if selectAll and hasEntries(selected) then
                    table.wipe(selected)
                    for row, value in ipairs(self.items) do selected[row] = value end
                end
                if pending or generation ~= self.refreshContainerCount then
                    s.pending = capture(self)
                    rememberExpected(self, s.pending)
                end
            end
            return a, b, c, d
        end
    end

    for _, name in ipairs({ "onMouseDown", "onMouseUp", "onMouseDoubleClick",
        "onRightMouseUp", "onMouseDownOutside", "onMouseUpOutside",
        "onKeyPress", "onKeyRelease", "onJoypadDown", "onJoypadDirUp", "onJoypadDirDown",
        "onJoypadDirLeft", "onJoypadDirRight" }) do wrapInput(name) end
    M.installed = true
    print("[SuQing UI Interaction] proximity selection " .. M.version .. " ready; CleanUI=" .. cleanVersion)
end
knownClosure = function(fn, id, version, relativePath)
    if type(fn) ~= "function" or type(getFilenameOfClosure) ~= "function" then return false end
    local info = getModInfoByID(id) or getModInfoByID("\\" .. id)
    local dir = info and info.getVersionDir and info:getVersionDir()
    if type(dir) ~= "string" or not info.getModVersion or tostring(info:getModVersion()) ~= version then return false end
    -- The 2.11.0 mode switcher can reinstall UI functions. Only adapt the
    -- original pane renderer verified in the 42.23 branch.
    if id == "CleanUI" and version == "2.11.0" then
        if type(getFirstLineOfClosure) ~= "function" then return false end
        local lineOK, line = pcall(getFirstLineOfClosure, fn)
        if not lineOK or line ~= 5766 then return false end
    end
    local ok, source = pcall(getFilenameOfClosure, fn)
    return ok and type(source) == "string"
        and source:gsub("^@", ""):gsub("\\", "/"):lower()
            == dir:gsub("\\", "/"):gsub("/$", ""):lower() .. "/media/lua/client/" .. relativePath
end

-- CleanUI 2.10.6 reinstalls its reading overlay during startup and mode switches.
-- PinyinSafeCompat 1.1 reuses the renderer captured before that overlay was installed.
preserveReadOverlay = function(active)
    local pane = ISInventoryPane
    local installOverlay = CleanUI_HasBeenReadInstall
    local base = rawget(pane, "_cleanUIOwnRenderdetails")
    if not active or not (active:contains("P4HasBeenRead") or active:contains("\\P4HasBeenRead"))
        or type(installOverlay) ~= "function" or type(base) ~= "function" then return false end
    local current = pane.renderdetails
    local previous = rawget(pane, "_cleanUIHasBeenReadWrapper")
    if current == previous then return true end

    if previous and current ~= base then
        local pinyinID = "PinyinSearch_SafeSources_4221_LocalFix"
        local pinyinFile = "pinyinsafecompat.lua"
        local neat = knownClosure(current, "NeatUI_Equipment", "1.0.2", "neatequipment/patches/neq_hideequipped.lua")
        local pinyin = knownClosure(pane.searchContainer, pinyinID, "1.1.1", pinyinFile)
            and (neat or knownClosure(current, pinyinID, "1.1.1", pinyinFile))
        if not pinyin then
            -- The reviewed Neat renderer wraps the current renderer on game start.
            -- The workshop Pinyin mod can replace it, so don't infer that chain.
            return neat and not active:contains(pinyinID) and not active:contains("\\" .. pinyinID)
                and not active:contains("yxjs_PinYinSearch") and not active:contains("\\yxjs_PinYinSearch")
        end
    end

    -- Let CleanUI create its overlay around the live chain (including Neat), then
    -- give it back its own original renderer for future compatibility checks.
    pane._cleanUIOwnRenderdetails = current
    local ok, installed = pcall(installOverlay)
    pane._cleanUIOwnRenderdetails = base
    if ok and installed and pane.renderdetails ~= current and pane.renderdetails == pane._cleanUIHasBeenReadWrapper then
        return true
    end
    pane.renderdetails, pane._cleanUIHasBeenReadWrapper = current, previous
    return false
end

M.install = install
Events.OnGameStart.Add(install)
