-- Real upstream Lua modules with world objects and game events represented in memory.
local F = Fixture
local loaded, closurePaths, state = {}, {}, {}
local function noop() end
local function hasValues(values)
    for _ in pairs(values) do return true end
    return false
end
F.messages = {}
function print(message)
    F.messages[#F.messages + 1] = tostring(message)
end

function require(name)
    name = name:gsub("%.lua$", "")
    if loaded[name] ~= nil then return loaded[name] end
    local path = assert(F.modules[name], "unknown test module: " .. name)
    -- The single-player front end loads client scripts before server Lua is available.
    if F.clientStartup and path:find("/media/lua/server/", 1, true) then return nil end
    local chunk = assert(loadstring(F.sources[path], "@" .. path))
    local result = chunk()
    loaded[name] = result == nil and true or result
    local visited = {}
    local function record(target)
        if type(target) ~= "table" or visited[target] then return end
        visited[target] = true
        for _, value in pairs(target) do
            if type(value) == "function" and not closurePaths[value] then closurePaths[value] = path end
            if type(value) == "table" then record(value) end
        end
    end
    record(result)
    if name:sub(1, 9) == "LiveWire/" then record(LiveWire) end
    if name:sub(1, 14) == "SuQingPortals/" then record(SuQingPortals) end
    if name == "ImmersiveSolarArrays/PowerBank/PowerBankSystem_Commands" then
        record(loaded["ImmersiveSolarArrays/PowerBank/PowerBankSystem_Server"].Commands)
    end
    return loaded[name]
end

for name in pairs(F.compile) do
    local path = F.modules[name]
    assert(loadstring(F.sources[path], "@" .. path))
end

function F.list(values)
    return { size = function() return #values end, get = function(_, i) return values[i + 1] end,
        contains = function(_, value)
            for _, member in ipairs(values) do if member == value then return true end end
            return false
        end }
end

Events = setmetatable({}, { __index = function(events, name)
    local callbacks = {}
    local event = {
        Add = function(fn) callbacks[#callbacks + 1] = fn end,
        Remove = function(fn)
            for i = #callbacks, 1, -1 do if callbacks[i] == fn then table.remove(callbacks, i) end end
        end,
        trigger = function(...)
            local copy = {}
            for i = 1, #callbacks do copy[i] = callbacks[i] end
            for i = 1, #copy do copy[i](...) end
        end,
    }
    events[name] = event
    return event
end })

function isClient() return false end
function isServer() return false end
function isMultiplayer() return false end
function getCore()
    return {
        getVersionNumber = function() return F.gameVersion:match("^%d+%.%d+") end,
        getGameAndBuildVersion = function() return F.gameVersion end,
    }
end
function getSandboxOptions()
    return {
        getOptionByName = noop,
        getElecShutModifier = function() return F.elecShutDays or 10 end,
        getTimeSinceApo = function() return F.timeSinceApo or 1 end,
    }
end
function getFilenameOfClosure(fn) return closurePaths[fn] end
function getText(key) return key end
function getActivatedMods()
    local mods = {}
    for id in pairs(F.mods) do mods[#mods + 1] = id end
    return F.list(mods)
end
function getModInfoByID(id)
    local entry = F.mods[id:gsub("^\\", "")]
    if not entry then return nil end
    return { getModVersion = function() return entry.version end,
        getVersionDir = function() return entry.directory end }
end
function getModFileReader(id, name)
    local body = F.readers[id .. "/" .. name]
    if not body then return nil end
    local i = 0
    return { read = function()
        i = i + 1
        return string.byte(body, i) or -1
    end, close = noop }
end

local function key(x, y, z) return tostring(x) .. ":" .. tostring(y) .. ":" .. tostring(z) end
local squares = {}
local cell = { getGridSquare = function(_, x, y, z) return squares[key(x, y, z)] end,
    addToProcessIsoObjectRemove = noop,
    getProcessIsoObjects = function() return F.list(F.generators) end }
function getCell() return cell end
function getSquare(x, y, z) return cell:getGridSquare(x, y, z) end
function instanceof(object, name) return type(object) == "table" and object.class == name end
function sendItemStats() end
function addSound() end
function getSpecificPlayer() return F.player end
function getNumActivePlayers() return 1 end
function ZombRand(min, max) return max and min or 0 end
function ZombRandFloat() return 1 end
IsoPlayer = { getPlayers = function() return F.list({}) end }
IsoUtils = { DistanceToSquared = function(x, y, z, tx, ty, tz)
    return (tx - x) ^ 2 + (ty - y) ^ 2 + (tz - z) ^ 2
end }
IsoGenerator = { isPoweringSquare = function(x, y, z, tx, ty, tz)
    return (tx - x) ^ 2 + (ty - y) ^ 2 <= 400 and math.abs(tz - z) <= 3
end }
ModData = { getOrCreate = function(name)
    state[name] = state[name] or {}
    return state[name]
end, get = function(name) return state[name] end, transmit = noop }
SandboxVars = { GeneratorFuelConsumption = 0.1, ISA = { ChargeFreq = 1, DrainCalc = 2,
    solarPanelEfficiency = 40, batteryDegradeChance = 0 } }

local season = { getDawn = function() return 6 end, getDusk = function() return 18 end }
local climate = { getSeason = function() return season end, getCloudIntensity = function() return F.cloud end,
    getFogIntensity = function() return F.fog end, getDayLightStrength = function() return F.light end,
    getTemperature = function() return F.temperature end, getWindspeedKph = function() return 0 end,
    getRainIntensity = function() return 0 end, isSnowing = function() return false end,
    getSnowIntensity = function() return 0 end, getIsThunderStorming = function() return false end }
function getClimateManager() return climate end
local gameTime = { getWorldAgeHours = function() return F.time end,
    getTimeOfDay = function() return F.time % 24 end, getMonth = function() return 6 end }
function getGameTime() return gameTime end
F.time, F.cloud, F.fog, F.light, F.temperature = 36, 0, 0, 1, 20
F.generators = {}

local function derive(base)
    return setmetatable({}, { __index = base })
end
ISBaseObject = { derive = derive }
SGlobalObject = { derive = derive, getIsoObject = function(self)
    return self.luaSystem:getIsoObjectOnSquare(self:getSquare())
end, getSquare = function(self) return cell:getGridSquare(self.x, self.y, self.z) end }
SGlobalObjectSystem = { derive = derive, RegisterSystemClass = noop }
loaded["Map/SGlobalObject"], loaded["Map/SGlobalObjectSystem"] = true, true

function F.square(x, y, z)
    local square = { x = x, y = y, z = z, objects = {}, electricity = true,
        getX = function(self) return self.x end, getY = function(self) return self.y end,
        getZ = function(self) return self.z end, getBuilding = noop, isOutside = function() return false end,
        getRoom = function(self) return self.room end, hasGridPower = function(self) return self.nativeGrid end,
        isNoPower = function(self) return self.noPower == true end,
        haveElectricity = function(self) return self.electricity end, getGenerator = function(self) return self.generator end,
        getObjects = function(self) return F.list(self.objects) end,
        getSpecialObjects = function(self) return F.list(self.objects) end }
    squares[key(x, y, z)] = square
    return square
end

function F.setLoaded(square, isLoaded)
    squares[key(square.x, square.y, square.z)] = isLoaded and square or nil
end

local methods = { getSquare = function(self) return self.square end,
    getX = function(self) return self.square.x end, getY = function(self) return self.square.y end,
    getZ = function(self) return self.square.z end, getModData = function(self) return self.md end,
    getTextureName = function(self) return self.sprite end, getSpriteName = function(self) return self.sprite end,
    getSprite = function(self) return { getName = function() return self.sprite end } end,
    getObjectIndex = function() return 0 end, getContainer = function(self) return self.container end,
    getFuel = function(self) return self.fuel end, setFuel = function(self, fuel) self.fuel = fuel end,
    getCondition = function(self) return self.condition end, getCell = getCell,
    isActivated = function(self) return self.active end, isConnected = function(self) return self.connected end,
    setActivated = function(self, state) self.active = state; self.activationCalls = self.activationCalls + 1 end,
    getTotalPowerUsing = function(self) return self.load end,
    getAttachedAnimSprite = noop, addAttachedAnimSpriteByName = noop, setSurroundingElectricity = noop,
    transmitModData = noop, hasModData = function(self) return hasValues(self.md) end }

function F.object(square, class, sprite)
    local object = setmetatable({ square = square, class = class, sprite = sprite, md = {},
        active = false, connected = true, condition = 100, load = 0, activationCalls = 0 }, { __index = methods })
    square.objects[#square.objects + 1] = object
    if class == "IsoGenerator" then
        square.generator = object
        object.fuel = 10
        F.generators[#F.generators + 1] = object
    end
    return object
end

local nextItem = 1
function F.battery(fullType, isaAh, percent, condition)
    local step = 1000
    local item = { class = "DrainableComboItem", id = nextItem, fullType = fullType, condition = condition,
        md = { ISA_maxCapacity = isaAh }, uses = math.floor(percent * step + 0.5),
        getModData = function(self) return self.md end, getFullType = function(self) return self.fullType end,
        hasModData = function(self) return hasValues(self.md) end, syncItemFields = noop,
        getID = function(self) return self.id end, getContainer = function(self) return self.container end,
        getCondition = function(self) return self.condition end, setCondition = function(self, n) self.condition = n end,
        setConditionNoSound = function(self, n) self.condition = n end, getConditionMax = function() return 100 end,
        getUseDelta = function() return 1 / step end, getCurrentUses = function(self) return self.uses end,
        setCurrentUses = function(self, n) self.uses = n end,
        getCurrentUsesFloat = function(self) return self.uses / step end,
        setCurrentUsesFloat = function(self, p) self.uses = math.floor(p * step + 0.5) end }
    nextItem = nextItem + 1
    return item
end

-- The current Java DrainableComboItem rounds the setter argument and each
-- arithmetic result to binary32. Conversion ties round to even, while
-- Math.round(float) subsequently chooses the nearest integer, ties upward.
local function float32(value)
    if value == 0 then return 0 end
    local magnitude, quantum = value, 2 ^ -23
    while magnitude < 1 do
        magnitude, quantum = magnitude * 2, quantum / 2
    end
    while magnitude >= 2 do
        magnitude, quantum = magnitude / 2, quantum * 2
    end
    local units = value / quantum
    local lower = math.floor(units)
    local tail = units - lower
    if tail > 0.5 or tail == 0.5 and lower % 2 == 1 then lower = lower + 1 end
    return lower * quantum
end

function F.floatBattery(fullType, isaAh, percent, condition)
    local delta = float32(0.00001)
    local item = F.battery(fullType, isaAh, 0, condition)
    item.getUseDelta = function() return delta end
    item.getMaxUses = function() return math.floor(float32(1 / delta)) end
    item.getCurrentUsesFloat = function(self) return float32(self.uses * delta) end
    item.setCurrentUsesFloat = function(self, fraction)
        fraction = float32(math.max(0, math.min(1, fraction)))
        self.uses = math.floor(float32(fraction / delta) + 0.5)
    end
    item:setCurrentUsesFloat(percent)
    return item
end

function instanceItem(model) return F.battery(model, nil, 0, 100) end
function copyTable(values)
    local copy = {}
    for k, v in pairs(values) do copy[k] = v end
    return copy
end
Perks = { Electricity = {} }
Actions = { addOrDropItem = function(_, item) F.delivered = item end }

function F.recipe(input, output)
    return { getAllConsumedItems = function() return F.list({input}) end,
        getFirstCreatedItem = function() return output end }
end

function F.container(object, items)
    local container = { items = items, getItems = function(self) return F.list(self.items) end,
        setDrawDirty = noop, setDirty = noop, contains = function(self, item) return F.list(self.items):contains(item) end }
    for _, item in ipairs(items) do item.container = container end
    object.container = container
    return container
end

function F.setupISA()
    local ISA = require("ImmersiveSolarArrays/Utilities")
    ISA.WorldUtil = { getType = function(o) return o and o.isaType end,
        getValidBackupArea = function() return { radius = 3, levels = 1, distance = 9 } end,
        findTypeOnSquare = function(square, name)
            for _, obj in ipairs(square.objects) do if obj.isaType == name then return obj end end
        end }
    local system = require("ImmersiveSolarArrays/PowerBank/PowerBankSystem_Server")
    local Bank = require("ImmersiveSolarArrays/PowerBank/PowerBankObject_Server")
    local banks = {}
    system.instance = setmetatable({ system = { setObjectModDataKeys = noop,
        getObjectCount = function() return #banks end, getObjectByIndex = function(_, i)
            return { getModData = function() return banks[i + 1] end }
        end }, getLuaObjectAt = function(_, x, y, z)
            for _, pb in ipairs(banks) do if pb.x == x and pb.y == y and pb.z == z then return pb end end
        end, getLuaObjectOnSquare = function(self, square) return self:getLuaObjectAt(square.x, square.y, square.z) end },
        { __index = system })
    system.instance:initSystem()
    function F.bank(square, items, panels)
        local o = F.object(square, "IsoGenerator", "solarmod_tileset_01_0")
        o.isaType = "PowerBank"
        F.container(o, items)
        local pb = setmetatable({ object = o, x = square.x, y = square.y, z = square.z,
            luaSystem = system.instance }, { __index = Bank })
        pb:initNew()
        pb.npanels = panels or 0
        pb:calculateBatteryStats(o:getContainer())
        banks[#banks + 1] = pb
        return pb, o
    end
    return system, Bank
end

function F.setupLW()
    require("LiveWire/LW_Core")
    require("LiveWire/LW_Defs")
    require("LiveWire/LW_Physics")
    require("LiveWire/LW_Batteries")
    require("LiveWire/LW_Backup")
    require("LiveWire/LW_Registry")
    require("LiveWire/LW_Simulation")
    if Fixture.modules["LiveWire/LW_Consumers"] then require("LiveWire/LW_Consumers") end
    if LiveWire.VERSION ~= "1.7.2" then
        require("LiveWire/LW_Coupling")
        require("LiveWire/LW_Coverage")
    end
    require("LiveWire/LW_Install")
    require("LiveWire/LW_Marks")
    require("LiveWire/LW_Computer")
    loaded["LiveWire/LW_Appliances"], loaded["LiveWire/LW_Anchor"] = true, true
    require("LiveWire/LW_Circuits")
    loaded["LiveWire/LW_Maintenance"], loaded["LiveWire/LW_DeviceView"] = true, true
    require("LiveWire/LW_Protocol")
    require("LiveWire/LW_Commands")
    if Fixture.modules["LiveWire/LW_LinkedConsumers"] then require("LiveWire/LW_LinkedConsumers") end
    local LW = LiveWire
    local settings = { BatteryCapacityMultiplier = 1, BatteryWearMultiplier = 0,
        DeviceWearMultiplier = 0, SimulateUnloaded = true, InverterNoiseRadius = 0,
        SolarMultiplier = 1, WindMultiplier = 1, HydroMultiplier = 1,
        BackupStartPercent = 20, BackupStopPercent = 90, LinkRange = 25, LinkVerticalRange = 2 }
    F.liveWireSettings = settings
    LW.Config = { get = function(k) return settings[k] end, tileRange = function() return 20 end,
        verticalRange = function() return 3 end }
    LW.Migration = { run = function() return true end }
    local objects = {}
    LW.Devices = { find = function(dev) return objects[dev.id] end, refreshStates = noop,
        syncMark = noop, validate = noop }
    LW.Anchor = { appliedState = {}, set = function(id, _, state) LW.Anchor.appliedState[id] = state end }
    LW.Alarm = { check = noop }
    local function measure() return F.demand or 0, {} end
    LW.Demand = { measure = measure, measureGrid = measure, ready = function() return true end, reset = noop }
    LW.notifyNear = noop
    LW.Registry.init()
    function F.device(grid, model, square, items)
        local def = assert(LW.Defs.devices[model])
        local object = F.object(square, "IsoObject", "batman_livewire_01_" .. def.tile)
        local dev = LW.Registry.addDevice({ x = square.x, y = square.y, z = square.z,
            role = def.role, model = model, cond = 100, eff = 1, state = "on" })
        LW.Marks.set(object, { id = dev.id, model = model })
        objects[dev.id] = object
        if items then F.container(object, items) end
        if grid then LW.Registry.link(dev, grid) end
        return dev, object
    end
    return LW
end

-- Use the actual 2.1.0 load registry and measurer for the registered-appliance
-- regression. The caller supplies the already enumerated list of loaded objects.
function F.useRegisteredDemand(inv, objects)
    local lw = LiveWire
    for _, module in ipairs({
        "TimedActions/ISToggleClothingWasher", "TimedActions/ISToggleClothingDryer",
        "TimedActions/ISToggleComboWasherDryer", "TimedActions/ISSetComboWasherDryerMode",
        "TimedActions/ISToggleStoveAction", "TimedActions/ISActivateCarBatteryChargerAction",
        "TimedActions/ISTakeFuel", "Vehicles/TimedActions/ISRefuelFromGasPump",
        "Fluids/ISFluidTransferAction", "TimedActions/ISTakeWaterAction", "RadioCom/ISRadioAction",
    }) do
        loaded[module] = true
        _G[module:match("[^/]+$")] = {}
    end
    require "LiveWire/LW_API"
    require "LiveWire/LW_Consumption"
    loaded["LiveWire/LW_Appliances"] = nil
    require "LiveWire/LW_Appliances"
    require "LiveWire/LW_Demand"
    ItemContainer = { isObjectPowered = function(o, includeLocal)
        local square = o:getSquare()
        return square:hasGridPower() or (includeLocal and square:haveElectricity())
    end }
    lw.Demand.inventories[inv.id] = { builtAt = F.time, objects = objects }
end

function F.advance(hours)
    F.time = F.time + hours
    Events.EveryTenMinutes.trigger()
end

F.player = { x = 101, y = 100, z = 0,
    getX = function(self) return self.x end, getY = function(self) return self.y end,
    getZ = function(self) return self.z end, isDead = function() return false end,
    getVehicle = noop, getPerkLevel = function() return 5 end,
    Say = function(self, message) self.message = message end }
ISWorldObjectContextMenu = { fetchVars = {}, setTest = function() return true end }

local function contextOptions(square)
    local options = {}
    local context = { addOption = function(_, label, target, callback, param1, param2)
        options[label] = function() return callback(target, param1, param2) end
    end }
    ISWorldObjectContextMenu.fetchVars.clickedSquare = square
    Events.OnFillWorldObjectContextMenu.trigger(0, context, square.objects, false)
    return options
end

function F.hasContextOptions(square)
    return hasValues(contextOptions(square))
end

function F.click(square, name)
    local options = contextOptions(square)
    local option = options["ContextMenu_SQLWISA_" .. name]
    if not option then return nil end
    option()
    return F.player.message
end
