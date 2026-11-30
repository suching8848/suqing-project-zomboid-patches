local checks = 0
local function check(name, condition)
    assert(condition, name)
    checks = checks + 1
end
local function near(name, actual, expected)
    check(name .. ": expected " .. tostring(expected) .. ", got " .. tostring(actual),
        type(actual) == "number" and math.abs(actual - expected) < 1e-7)
end

local unrelatedSquare = F.square(120, 100, 0)
F.clientStartup = true
require "zz_SuQingLiveWireISACompatMenu"
check("client-only startup can fill a menu before server Lua is available",
    not F.hasContextOptions(unrelatedSquare))
F.clientStartup = false

local LW = F.setupLW()
local withConsumerRegistry = LW.Consumers ~= nil
if withConsumerRegistry then
    require "LiveWire/LW_API"
    check("native API registers the test appliance", LW.API.registerConsumer("fixture", {
        sprites = { "fixture_consumer_01" }, category = "fridge", circuit = "equipment",
        link = (LW.VERSION == "2.2.0" or LW.VERSION == "2.2.1" or LW.VERSION == "2.3.0" or LW.VERSION == "2.3.2") and { level = 2 } or nil,
        powerConsumption = function(o) return o.active and 175 or 0 end,
        display = function() return { name = "FixtureLabel" } end,
        summary = function(objects) return { lines = { { "FixtureCount", #objects } } } end,
    }))
end
local system = F.setupISA()
local Gate = require "SuQingLiveWireISACompat/Gate"
local ok, version, wireVersion = Gate.check()
check("pinned real upstream sources pass the compatibility gate: " .. tostring(version),
    ok and version == F.mods.SuQingPortals.version and wireVersion == F.mods.batman_LiveWire.version)
local portals = F.mods.SuQingPortals
F.mods.SuQingPortals = nil
local withoutPortals, noPortalVersion, baseVersion = Gate.check()
check("bridge can run with just the two required mods", withoutPortals and not noPortalVersion and baseVersion == wireVersion)
F.mods.SuQingPortals = portals
local portalWorldPath = "SuQingPortals/media/lua/server/SuQingPortals/World.lua"
local portalWorldSource = F.readers[portalWorldPath]
F.readers[portalWorldPath] = portalWorldSource .. "\n-- unreviewed transaction implementation"
local acceptsPortalWorld, portalWorldMismatch = Gate.check()
check("same-version unreviewed Portal transaction source is rejected",
    acceptsPortalWorld == false and portalWorldMismatch:find("SuQingPortals/World.lua", 1, true))
F.readers[portalWorldPath] = portalWorldSource
local reviewedPortal = portals.version
portals.version = "0.1.6-rc.99"
local acceptsUnknownPortal, unknownPortalReason = Gate.check()
check("an unknown Portal version cannot pass with reviewed source bytes",
    not acceptsUnknownPortal and unknownPortalReason == "unsupported SuQingPortals version: 0.1.6-rc.99")
if reviewedPortal == "0.1.6-rc.17" then
    portals.version = "0.1.6-rc.16"
    local acceptsWrongPortal, wrongPortalReason = Gate.check()
    check("the rc.17 transaction script cannot pass as rc.16",
        not acceptsWrongPortal and wrongPortalReason:find("SuQingPortals/World.lua", 1, true))
end
if reviewedPortal == "0.1.6-rc.18" or reviewedPortal == "0.1.6-rc.19" then
    portals.version = reviewedPortal == "0.1.6-rc.19" and "0.1.6-rc.18" or "0.1.6-rc.17"
    local accepted, mismatch = Gate.check()
    check("new Portal power code is rejected under the old Portal version",
        not accepted and mismatch:find("SuQingPortals/LiveWirePower.lua", 1, true))
end
portals.version = reviewedPortal
local reviewedBuild = F.gameVersion
for _, unsupported in ipairs({ "42.22.0", "42.22.1", "42.22.3", "42.23.0" }) do
    F.gameVersion = unsupported
    local allowed, reason = Gate.check()
    check("unreviewed build stays inactive: " .. unsupported, allowed == false and reason:find("42.22.2", 1, true))
end
local core = getCore
getCore = function() return { getVersionNumber = function() return "42.22" end } end
check("minor version alone cannot activate the bridge", Gate.check() == false)
getCore = core
F.gameVersion = reviewedBuild
F.mods["ISA-Fix"] = { version = "1" }
check("ISA-Fix is rejected", Gate.check() == false)
F.mods["ISA-Fix"] = nil
local isaVersion = F.mods.ISA.version
F.mods.ISA.version = "1.2.17"
check("unreviewed ISA version stays inactive", Gate.check() == false)
F.mods.ISA.version = isaVersion
F.mods.batman_LiveWireExtended = { version = LW.VERSION }
local allowed, reason = Gate.check()
check("LiveWire Extended is rejected before any runtime hooks", allowed == false and reason:find("Extended", 1, true))
F.mods.batman_LiveWireExtended = nil
local reviewedWireVersion = F.mods.batman_LiveWire.version
local wireApi = reviewedWireVersion == "2.3.1" and "2.3.0" or reviewedWireVersion
F.mods.batman_LiveWire.version = "2.0.4"
check("unreviewed LiveWire version stays inactive", Gate.check() == false)
F.mods.batman_LiveWire.version = reviewedWireVersion
local priorWireVersion = {["2.0.2"] = "2.0.1", ["2.0.3"] = "2.0.2", ["2.1.1"] = "2.1.0", ["2.1.2"] = "2.1.1", ["2.1.3"] = "2.1.2", ["2.1.4"] = "2.1.3", ["2.1.5"] = "2.1.4", ["2.1.6"] = "2.1.5", ["2.1.8"] = "2.1.6", ["2.2.0"] = "2.1.8", ["2.2.1"] = "2.2.0", ["2.3.0"] = "2.2.1", ["2.3.2"] = "2.3.1"}
local priorVersion = priorWireVersion[wireApi]
if priorVersion then
    F.mods.batman_LiveWire.version = priorVersion
    local acceptsWrongMetadata, mismatch = Gate.check()
    local firstDifference = { ["2.1.3"] = "LW_API.lua", ["2.1.8"] = "LW_Consumption.lua", ["2.2.0"] = "LW_Consumers.lua" }
    local changedSource = "LiveWire/" .. (firstDifference[reviewedWireVersion] or "LW_Core.lua")
    check(reviewedWireVersion .. " source is rejected when reported as " .. priorVersion,
        acceptsWrongMetadata == false and mismatch:find(changedSource, 1, true))
    F.mods.batman_LiveWire.version = reviewedWireVersion
end
local pinPath = "ISA/media/lua/server/ImmersiveSolarArrays/PowerBank/PowerBankObject_Server.lua"
local pinned = F.readers[pinPath]
F.readers[pinPath] = pinned .. "\n-- modified test seam\n"
check("same-version modified source is rejected", Gate.check() == false)
F.readers[pinPath] = pinned
pinPath = "batman_LiveWire/media/lua/server/LiveWire/LW_Simulation.lua"
pinned = F.readers[pinPath]
F.readers[pinPath] = pinned .. "\n-- modified simulation test seam\n"
check("same-version modified LiveWire simulation is rejected", Gate.check() == false)
F.readers[pinPath] = pinned
if withConsumerRegistry then
    pinPath = "batman_LiveWire/media/lua/shared/LiveWire/LW_Consumers.lua"
    pinned = F.readers[pinPath]
    F.readers[pinPath] = pinned .. "\n-- modified consumer registration test seam\n"
    local acceptsWrongConsumers, mismatch = Gate.check()
    check("requires the reviewed consumer registry",
        acceptsWrongConsumers == false and mismatch:find("LiveWire/LW_Consumers.lua", 1, true))
    F.readers[pinPath] = pinned
end
if wireApi == "2.1.3" or wireApi == "2.1.4" or wireApi == "2.1.5" or wireApi == "2.1.6" or wireApi == "2.1.8" or wireApi == "2.2.0" or wireApi == "2.2.1" or wireApi == "2.3.0" or wireApi == "2.3.2" then
    local reviewedSources = { "shared/LiveWire/LW_API.lua", "server/LiveWire/LW_Sturdy.lua", "shared/LiveWire/LW_Wreckage.lua" }
    if wireApi == "2.1.8" or wireApi == "2.2.0" or wireApi == "2.2.1" or wireApi == "2.3.0" or wireApi == "2.3.2" then
        reviewedSources[#reviewedSources + 1] = "shared/LiveWire/LW_Consumption.lua"
    end
    if wireApi == "2.1.4" or wireApi == "2.1.5" or wireApi == "2.1.6" or wireApi == "2.1.8" or wireApi == "2.2.0" or wireApi == "2.2.1" or wireApi == "2.3.0" or wireApi == "2.3.2" then
        reviewedSources[#reviewedSources + 1] = "shared/LiveWire/LW_Config.lua"
        reviewedSources[#reviewedSources + 1] = "shared/LiveWire/LW_Defs.lua"
    end
    for _, source in ipairs(reviewedSources) do
        local path = "batman_LiveWire/media/lua/" .. source
        local original = assert(F.readers[path])
        F.readers[path] = original .. "\n-- modified source\n"
        local acceptsModifiedSource, mismatch = Gate.check()
        check(reviewedWireVersion .. " validates " .. source, acceptsModifiedSource == false and mismatch:find(source, 1, true))
        F.readers[path] = original
    end
end
if wireApi == "2.0.3" then
    pinPath = "batman_LiveWire/media/lua/server/LiveWire/LW_Devices.lua"
    pinned = F.readers[pinPath]
    F.readers[pinPath] = pinned .. "\n-- modified device test seam\n"
    local acceptsWrongDevices, mismatch = Gate.check()
    check("2.0.3 requires the reviewed device-removal implementation",
        acceptsWrongDevices == false and mismatch:find("LiveWire/LW_Devices.lua", 1, true))
    F.readers[pinPath] = pinned
end
if portals.version == "0.1.6-rc.2" or portals.version == "0.1.6-rc.3" or portals.version == "0.1.6-rc.4"
    or portals.version == "0.1.6-rc.5" or portals.version == "0.1.6-rc.6" or portals.version == "0.1.6-rc.7" or portals.version == "0.1.6-rc.8" then
    pinPath = "SuQingPortals/media/lua/server/SuQingPortals/LiveWirePower.lua"
    pinned = F.readers[pinPath]
    F.readers[pinPath] = pinned .. "\n-- modified portal power test seam\n"
    check("same-version modified portal power adapter is rejected", Gate.check() == false)
    F.readers[pinPath] = pinned
end

local ISA = require "SuQingLiveWireISACompat/ISA"
local Bridge = require "SuQingLiveWireISACompat/LiveWire"
local Coordinator = require "SuQingLiveWireISACompat/Bridge"
local portalPower = require "SuQingPortals/Power"
local fromMod = Gate.fromMod
Gate.fromMod = function(fn, id, path)
    -- Three boundaries are stubbed to avoid native world scanning in the fixture.
    if path:find("LW_Demand.lua", 1, true) or path:find("LW_Config.lua", 1, true)
        or path:find("LW_Devices.lua", 1, true) then return type(fn) == "function" end
    return fromMod(fn, id, path)
end
local legacyBatteries = LW.Batteries
require "zz_SuQingLiveWireISACompat"
check("right-click before world data initialization adds no bridge options",
    not F.hasContextOptions(unrelatedSquare))
F.gameVersion = "42.22.1"
Events.OnInitGlobalModData.trigger(false)
check("unsupported build does not install or allocate persisted bridge data",
    not Coordinator.ready and not Coordinator.installed and not ModData.get("SuQingLiveWireISACompat_4221"))
F.gameVersion = reviewedBuild
local reviewedRuntimeVersion = LW.VERSION
if reviewedWireVersion == "2.3.1" then
    check("actual 2.3.1 package reports its reviewed 2.3.0 runtime", reviewedRuntimeVersion == "2.3.0")
    LW.VERSION = "2.3.1"
    Events.OnInitGlobalModData.trigger(false)
    check("same package version cannot replace the reviewed runtime value", not Coordinator.installed)
end
LW.VERSION = "different runtime"
Events.OnInitGlobalModData.trigger(false)
check("runtime must match the fingerprinted LiveWire metadata", not Coordinator.ready and not Coordinator.installed)
LW.VERSION = reviewedRuntimeVersion
Events.OnInitGlobalModData.trigger(false)
check("normal initialization event installs both real adapters and portal integration: " .. tostring(F.messages[#F.messages]), Coordinator.ready)
check("successful initialization reports the deployed candidate version",
    F.messages[#F.messages]:find("0.1.3-rc.21 ready", 1, true))
check("right-click on an unrelated square after startup adds no bridge options",
    not F.hasContextOptions(unrelatedSquare))

local inv, invObject = F.device(nil, "Inverter", F.square(100, 100, 0))
local grid = LW.Registry.createGrid(inv)
local isaA = F.battery("ISA.DeepCycleBattery", 100, 0.25, 100)
local isaB = F.battery("ISA.DeepCycleBattery", 50, 0.75, 50)
local isaSquare = F.square(102, 100, 0)
local bank, isaObject = F.bank(isaSquare, {isaA, isaB}, 1)
local independent = F.battery("ISA.DeepCycleBattery", 100, 0.2, 100)
local independentBank = F.bank(F.square(150, 100, 0), {independent}, 1)
local native = F.battery("Base.CarBattery1", nil, 0.5, 100)
F.device(grid, "PowerBank", F.square(101, 100, 0), {native})
check("correct primary inverter selected", Bridge.gridForInverter(invObject) == grid)
local initialMonitor = LW.Sim.snapshot(grid).suqingISA
check("unpaired monitor does not publish independent ISA inventory", initialMonitor.status == "unpaired"
    and initialMonitor.batteries == nil and initialMonitor.productionW == nil)
bank.panels = { {x = 102, y = 101, z = 0} }

local isaCapA, isaCapB = 100 * 0.012, 50 * (1 - 0.5 ^ 6) * 0.012
local nativeCap = LW.Batteries.capacity(native:getFullType(), 100)
local function energy(item, capacity) return LW.Batteries.energy(item, capacity) end
local function total()
    return energy(isaA, isaCapA) + energy(isaB, isaCapB) + energy(native, nativeCap)
end
local function stableRefresh()
    check("zero-duration grid refresh succeeds", Bridge.refresh(grid))
end

isaObject.active, bank.on = true, true
check("right-click selects nearby cabinet", F.click(isaSquare, "Select") == "ContextMenu_SQLWISA_Selected")
check("right-click attaches selected cabinet to the inverter", F.click(invObject:getSquare(), "Attach") == "ContextMenu_SQLWISA_Joined")
check("successful join clears selected cabinet", F.click(invObject:getSquare(), "Attach") == nil)
check("the same bank cannot join twice", Coordinator.attach(F.player, isaObject, invObject) == false)
check("unlinked other bank cannot take the same grid", Coordinator.attach(F.player, independentBank:getIsoObject(), invObject) == false)
near("join preserves first battery fraction", isaA:getCurrentUsesFloat(), 0.25)
near("join preserves second battery fraction", isaB:getCurrentUsesFloat(), 0.75)
check("join preserves conditions", isaA:getCondition() == 100 and isaB:getCondition() == 50)
near("displayed stock combines both storage types", grid.stock, total())
near("effective 12 V grid capacity combines cabinets", grid.capacity, isaCapA + isaCapB + nativeCap)
local display = LW.Sim.snapshot(grid)
check("mixed dashboard reports both cabinets and three batteries", display.banks == 2 and #display.batteries == 3)
local info = display.suqingISA
check("paired monitor shows saved cabinet and panel coordinates", info.status == "paired"
    and info.cabinet.x == 102 and info.panelCount == 1 and info.panels[1].y == 101)
check("only ISA battery entries carry the ISA source label", display.batteries[1].origin == nil
    and display.batteries[2].origin == "ISA" and display.batteries[3].origin == "ISA")
near("ISA monitor reports physical cabinet charge", info.chargeKWh, energy(isaA, isaCapA) + energy(isaB, isaCapB))
near("ISA monitor reports effective capacity once", info.capacityKWh, isaCapA + isaCapB)
near("native monitor stock matches the actual bank", info.liveWireChargeKWh, energy(native, nativeCap))
near("native monitor capacity matches the actual bank", info.liveWireCapacityKWh, nativeCap)
check("native rows are grouped by the registered cabinet", #info.liveWireBanks == 1
    and info.liveWireBanks[1].x == 101 and info.liveWireBanks[1].batteries[1].model == native:getFullType())
info.panels[1].y = 999
near("editing a presentation snapshot never edits the ISA panel link", bank.panels[1].y, 101)
near("taking a presentation snapshot never changes charge", total(), grid.stock)
check("cabinet state projection is disabled on joined bank", ISA.projectOff(bank, isaObject) and not isaObject.active)
local link = Coordinator.linkFor(bank, isaObject)
Events.OnInitGlobalModData.trigger(false)
Events.OnGameStart.trigger()
check("association survives repeated world initialization", Coordinator.linkFor(bank, isaObject) == link)
stableRefresh()

local sunlight = ISA.snapshot(bank).watts
near("40% sandbox and 20 C weather gives expected daylight output", sunlight, 498 * 1.03)
F.cloud, F.fog = 1, 1
near("cloud and fog preserve native solar factor", ISA.snapshot(bank).watts, sunlight * 0.75)
F.cloud, F.fog = 0, 0

local beforeA, beforeB, beforeNative = energy(isaA, isaCapA), energy(isaB, isaCapB), energy(native, nativeCap)
local dt = 1 / 6
F.advance(dt)
check("ISA panels charge ISA batteries", energy(isaA, isaCapA) > beforeA and energy(isaB, isaCapB) > beforeB)
check("ISA panels also charge native Live Wire batteries", energy(native, nativeCap) > beforeNative)
near("mixed production is reported once", grid.production, sunlight)
info = LW.Sim.snapshot(grid).suqingISA
near("ISA split matches the last settled solar output", info.productionW, sunlight)
near("ISA-only solar does not appear in native production", info.liveWireProductionW, 0)
near("no backup watts before a backup starts", info.backupProductionW, 0)
near("unlinked ISA bank still uses native ten-minute solar", independent:getCurrentUsesFloat(), 0.271)
check("unlinked and linked banks retain distinct native state", bank.charge < bank.maxcapacity and independentBank.charge > 20)
check("ISA generator stays inactive after native cycle", not isaObject.active)

local source = F.device(grid, "SolarPanel", F.square(103, 100, 0))
bank.npanels = 0
beforeA = energy(isaA, isaCapA)
F.advance(dt)
check("Live Wire generation reaches the ISA batteries", source.pOut > 0 and energy(isaA, isaCapA) > beforeA)
info = LW.Sim.snapshot(grid).suqingISA
near("source split reconciles with reported production", info.productionW + info.liveWireProductionW
    + info.backupProductionW, grid.production)

F.light, F.demand = 0, 400
LW.Registry.unlink(source)
beforeA, beforeNative = energy(isaA, isaCapA), energy(native, nativeCap)
F.advance(dt)
check("house appliances draw from both battery types", energy(isaA, isaCapA) < beforeA and energy(native, nativeCap) < beforeNative)
local before = total()
stableRefresh()
near("zero-duration refresh has no discharge", total(), before)

local newBattery = F.battery("ISA.DeepCycleBattery", 100, 0.4, 100)
local items = isaObject.container.items
local stale = ISA.snapshot(bank)
items[#items + 1] = newBattery
newBattery.container = isaObject.container
check("a replaced inventory invalidates a pending ISA snapshot", ISA.commit(stale) == false)
table.remove(items)
newBattery.container = nil

F.setLoaded(isaSquare, false)
beforeA = energy(isaA, isaCapA)
F.advance(dt)
check("unloaded cabinet is not silently used", ISA.resolve(102, 100, 0) == nil)
info = LW.Sim.snapshot(grid).suqingISA
check("unloaded cabinet keeps its location, not stale measurements", info.status == "unloaded"
    and info.cabinet.x == 102 and info.chargeKWh == nil and info.productionW == nil)
near("unloaded battery retains physical energy", energy(isaA, isaCapA), beforeA)
F.setLoaded(isaSquare, true)
F.advance(dt)
near("first re-observation does not charge or drain the missing interval", energy(isaA, isaCapA), beforeA)
F.advance(dt)
check("later loaded step consumes ISA battery energy again", energy(isaA, isaCapA) < beforeA)

F.demand = 0
local backupSquare = F.square(104, 100, 0)
local generator = F.object(backupSquare, "IsoGenerator", "fixtures_utility_01_7")
local backup = LW.Backup.register(generator, grid)
independentBank.conGenerator = { x = 104, y = 100, z = 0, ison = true }
local projected = generator.activationCalls
independentBank:updateConGenerator()
check("ISA mirrors the managed generator without toggling it", generator.activationCalls == projected
    and independentBank.conGenerator.ison == generator.active)

LW.Batteries.setEnergy(isaA, isaCapA, isaCapA)
LW.Batteries.setEnergy(isaB, isaCapB, isaCapB)
LW.Batteries.setEnergy(native, 0, nativeCap)
stableRefresh()
check("combined stock stops backup from starting when native bank alone is empty", not generator.active)
LW.Batteries.setEnergy(isaA, isaCapA * 0.1, isaCapA)
LW.Batteries.setEnergy(isaB, isaCapB * 0.1, isaCapB)
F.advance(dt)
check("low mixed stock starts the single backup", generator.active and backup.state == "running")
info = LW.Sim.snapshot(grid).suqingISA
near("backup output is separately reported", info.backupProductionW, 1200)
near("backup does not inflate LiveWire renewables", info.liveWireProductionW, 0)
near("backup is charged for one fuel settlement", generator.fuel, 10 - 1.2 * dt / 3)
check("mixed backup output charges both cabinets", energy(isaA, isaCapA) > isaCapA * 0.1 and energy(native, nativeCap) > 0)
generator:setActivated(false)
local beforeFuel = generator.fuel
F.advance(dt)
check("manual shutdown holds", not generator.active and backup.manual)
near("manual shutdown burns no extra fuel", generator.fuel, beforeFuel)

local available, receipt = Bridge.prepareDraw(grid, 0.05)
near("bridge prepares a bounded direct draw", available, 0.05)
before = total()
near("preparation does not spend any energy", total(), before)
check("actual charge finishes once", Bridge.finishDraw(receipt, 0.02))
near("only actual charge is billed", total(), before - 0.02)
check("same receipt cannot debit twice", not Bridge.finishDraw(receipt, 0.02))
near("duplicate attempt has no energy effect", total(), before - 0.02)

available, receipt = Bridge.prepareDraw(grid, 0.03)
check("fixture prepares a second charge", receipt and available == 0.03)
before = total()
local nativeWrite = native.setCurrentUsesFloat
native.setCurrentUsesFloat = function(self, value)
    self.setCurrentUsesFloat = nativeWrite
    error("injected native write failure")
end
check("a failed native debit returns failure", not Bridge.finishDraw(receipt, 0.03))
near("failed native debit restores ISA and Live Wire stocks", total(), before)

local capacity = LW.Sim.snapshot(grid).capacity
local portalSquare = F.square(105, 100, 0)
local portal = F.object(portalSquare, "IsoObject", "portalFixture")
local portalSource = portalPower.provider(portal)
check("real Portals provider selects mixed grid", portalSource and portalSource.kind == "livewire"
    and portalSource.key:match("^sqlwisa:"))
portalSquare.nativeGrid, portalSquare.room = true, {}
check("native utility power retains precedence", portalPower.provider(portal).kind == "grid")
portalSquare.nativeGrid, portalSquare.room = false, nil
if reviewedWireVersion ~= "1.7.2" then
    local nativeCoverage = IsoGenerator.isPoweringSquare
    IsoGenerator.isPoweringSquare = function() return false end
    local viaLiveWire = portalPower.provider(portal)
    check("2.0 portal coverage uses LiveWire rather than vanilla generator radius",
        viaLiveWire and viaLiveWire.key == portalSource.key)
    IsoGenerator.isPoweringSquare = nativeCoverage
    local blocked = LW.CircuitProvider.blocked
    LW.CircuitProvider.blocked = function(object, kind, owner)
        return object == portal and kind == "equipment" and owner == grid
    end
    check("2.0 circuit provider can prevent mixed portal charging", portalPower.provider(portal) == nil)
    LW.CircuitProvider.blocked = blocked
end

local actual = 0.02
local transaction, approved = portalPower.begin(portal, 0.04, portalSource.key)
check("portal charging reserves the actual mixed ledger", transaction and approved >= actual)
before = total()
check("portal rollback before finish cancels reservation", portalPower.rollback(transaction))
near("cancelled portal charge leaves both banks unchanged", total(), before)
check("rolled-back portal receipt cannot debit", not portalPower.finish(transaction, actual))
transaction, approved = portalPower.begin(portal, 0.04, portalSource.key)
check("portal finish succeeds through normal power entry point", transaction and approved >= actual
    and portalPower.finish(transaction, actual))
near("real portal actual charge is debited exactly once", total(), before - actual * 0.30)
check("identical portal finish is idempotent", portalPower.finish(transaction, actual))
check("finished portal charge cannot be rolled back", not portalPower.rollback(transaction))
near("duplicate portal transaction does not affect ledger", total(), before - actual * 0.30)
before = total()

bank.conGenerator = {x = 104, y = 100, z = 0}
F.setLoaded(backupSquare, false)
local detached, detachReason = Coordinator.detach(F.player, isaObject)
check("unloaded shared backup prevents unsafe detachment", detached == false and detachReason == "UnlinkBackup")
F.setLoaded(backupSquare, true)
bank.conGenerator = nil
check("right-click detaches and restores native cabinet", F.click(isaSquare, "Detach") == "ContextMenu_SQLWISA_Detached")
stableRefresh()
check("detached cabinet leaves the mixed grid", LW.Sim.snapshot(grid).capacity < capacity)
info = LW.Sim.snapshot(grid).suqingISA
check("detaching clears the previous source split and cabinet details", info.status == "unpaired"
    and info.cabinet == nil and info.productionW == nil)
near("detach does not change physical stored charge", total(), before)
check("native cabinet projects again after detach", isaObject.active)

local recipeAdapter = require "SuQingLiveWireISACompat/BatteryRecipes"
local onCreate = require("ImmersiveSolarArrays/RecipeCode").OnCreate
local raw = F.battery("Base.CarBattery2", nil, 0.5, 100)
local wired = F.battery("ISA.WiredCarBattery", nil, 0, 100)
recipeAdapter.mark(raw)
onCreate.wireCarBattery(F.recipe(raw, wired), F.player)
local wiredCapacity = ISA.capacityKWh(wired)
near("metered wiring preserves absolute energy", energy(wired, wiredCapacity), 0.3)
check("metered wiring preserves native recipe fields", wired.condition == 99 and wired.md.unwiredType == raw.fullType)
onCreate.unwireCarBattery(F.recipe(wired), F.player)
local recovered = F.delivered
local recoveredCapacity = LW.Batteries.capacity(recovered.fullType, recovered.condition)
near("metered unwiring preserves absolute energy", energy(recovered, recoveredCapacity), 0.3)
check("metered unwiring retains native output identity and wear", recovered.fullType == raw.fullType and recovered.condition == 98)
LW.Batteries.setEnergy(wired, wiredCapacity, wiredCapacity)
onCreate.unwireCarBattery(F.recipe(wired), F.player)
recovered = F.delivered
recoveredCapacity = LW.Batteries.capacity(recovered.fullType, recovered.condition)
near("smaller unwired output is clamped to its capacity", energy(recovered, recoveredCapacity), recoveredCapacity)

raw = F.battery("Base.CarBattery2", nil, 0.5, 100)
wired = F.battery("ISA.WiredCarBattery", nil, 0, 100)
onCreate.wireCarBattery(F.recipe(raw, wired), F.player)
near("unmetered wiring keeps native percent behavior", wired:getCurrentUsesFloat(), 0.5)
onCreate.unwireCarBattery(F.recipe(wired), F.player)
near("unmetered unwiring keeps native percent behavior", F.delivered:getCurrentUsesFloat(), 0.5)

local function checkFloat32RecipeRoundTrip()
    local rawItem = F.floatBattery("Base.CarBattery2", nil, 0, 100)
    local wiredItem = F.floatBattery("ISA.WiredCarBattery", nil, 0, 100)
    local target = 0.2700215951467179
    local rawCapacity = legacyBatteries.capacity(rawItem.fullType, legacyBatteries.condition(rawItem))
    legacyBatteries.setEnergy(rawItem, target, rawCapacity)
    check("float32 raw battery supplies valid energy through the original reader",
        math.abs(legacyBatteries.energy(rawItem, rawCapacity) - target) <= 1e-12)
    recipeAdapter.mark(rawItem)
    onCreate.wireCarBattery(F.recipe(rawItem, wiredItem), F.player)
    local wiredCapacity = ISA.capacityKWh(wiredItem)
    check("fixture uses the expected 90 Ah wired battery and native condition roll",
        wiredItem.md.ISA_maxCapacity == 90 and wiredItem:getCondition() == 99)
    check("float32 metered wiring keeps the exact delivered energy",
        math.abs(ISA.energy(wiredItem, wiredCapacity) - target) <= 1e-12)
    check("float32 metered wiring rounds physical battery energy down",
        wiredItem:getCurrentUsesFloat() * wiredCapacity <= target)
    check("the wired remainder is intentionally beyond the original LiveWire reader's limit",
        target - legacyBatteries.energy(wiredItem, wiredCapacity) > 9e-6)
    check("metered float32 wiring still marks output and records its raw model",
        wiredItem.md.SuQingLiveWireISAMeteredBattery == true and wiredItem.md.unwiredType == rawItem.fullType)

    local oldInstanceItem = instanceItem
    instanceItem = function(model) return F.floatBattery(model, nil, 0, 100) end
    onCreate.unwireCarBattery(F.recipe(wiredItem), F.player)
    instanceItem = oldInstanceItem
    local output = F.delivered
    local outputCapacity = legacyBatteries.capacity(output.fullType, legacyBatteries.condition(output))
    check("float32 metered unwiring feeds the exact input charge into the original raw reader",
        math.abs(legacyBatteries.energy(output, outputCapacity) - target) <= 1e-12)
    check("float32 metered unwiring retains native model and condition",
        output.fullType == rawItem.fullType and output:getCondition() == 98)
end

checkFloat32RecipeRoundTrip()

if reviewedWireVersion ~= "1.7.2" then
    check("modern grouped lookup is unchanged outside simulation",
        #LW.Registry.members(grid).storage == 1 and #LW.Registry.membersByRole(grid, "storage") == 1)
    check("modern backup lookup returns original registered backup",
        LW.Registry.members(grid).backup[1] == backup and Bridge.backups(grid)[1] == backup)
    check("modern grid can link again for public-charge validation", Coordinator.attach(F.player, isaObject, invObject))
    local inverterSquare = invObject:getSquare()
    inverterSquare.room = {}
    F.liveWireSettings.GridCharging = true
    F.demand = 0
    bank.npanels = 0
    LW.Batteries.setEnergy(isaA, isaCapA * 0.2, isaCapA)
    LW.Batteries.setEnergy(isaB, isaCapB * 0.2, isaCapB)
    LW.Batteries.setEnergy(native, nativeCap * 0.2, nativeCap)
    beforeA, beforeNative = energy(isaA, isaCapA), energy(native, nativeCap)
    stableRefresh()
    F.advance(dt)
    check("public grid supplies both battery types with one native grid settlement",
        grid.gridW > 0 and energy(isaA, isaCapA) > beforeA and energy(native, nativeCap) > beforeNative)
    near("public charging does not duplicate synthetic battery energy", grid.stock, total())
    if reviewedWireVersion == "2.3.2" then
        near("new world keeps the vanilla shutoff hour", LW.Sim.gridShutHour(), 240)
        F.timeSinceApo, F.elecShutDays = 2, 35
        near("a one-month head start advances the shutoff by 30 days", LW.Sim.gridShutHour(), 120)
        F.elecShutDays = 10
        near("a world starting after the scheduled cutoff has negative grid hours", LW.Sim.gridShutHour(), -480)
        local oldTotal = total()
        F.advance(dt)
        check("an elapsed cutoff cannot charge mixed native and ISA storage from the public grid",
            (grid.gridW or 0) == 0 and total() <= oldTotal + 1e-8)
        F.elecShutDays, F.timeSinceApo = nil, nil
    end
    local prior = total()
    native.setCurrentUsesFloat = function(self, value)
        self.setCurrentUsesFloat = nativeWrite
        error("injected native write failure during a mixed public-grid step")
    end
    F.advance(dt)
    near("mixed public-grid write failure restores both banks", total(), prior)
    inverterSquare.noPower = true
    F.advance(dt)
    check("public power denied at the inverter site cannot charge either bank", grid.gridW == nil and total() <= prior)
end

if withConsumerRegistry then
    local consumerSquare = F.square(104, 100, 0)
    local load = F.object(consumerSquare, "IsoObject", "fixture_consumer_01")
    load.active = true
    F.useRegisteredDemand(inv, { load })
    local function checkConsumer(expectedWatts, cut)
        stableRefresh()
        local snap = LW.Sim.snapshot(grid)
        local demand = snap.appliances[1]
        near("mixed grid bills only the native registered appliance watts", snap.demand, expectedWatts)
        check("registered appliance family is preserved without duplication",
            #snap.appliances == (expectedWatts > 0 and 1 or 0)
            and (expectedWatts == 0 or (demand.cat == "fridge" and demand.n == 1 and demand.w == expectedWatts)))
        check("mixed snapshot keeps native registered appliance details exactly once",
            #snap.consumers == 1 and snap.consumers[1].info.name == "FixtureLabel"
            and snap.consumers[1].w == expectedWatts and snap.consumers[1].circuitOff == cut)
        check("mixed telemetry and native consumer summary coexist",
            snap.suqingISA.status == "paired" and #snap.consumerSummaries == 1
            and snap.consumerSummaries[1].id == "fixture"
            and snap.consumerSummaries[1].lines[1][2] == 1)
        check("the native billing circuit never changes the registered device's own switch", load.active)
    end
    grid.lightsOff, grid.equipmentOff = true, false
    checkConsumer(175, false)
    grid.lightsOff, grid.equipmentOff = false, true
    checkConsumer(0, true)
    grid.equipmentOff = false
    checkConsumer(175, false)
    if wireApi == "2.2.0" or wireApi == "2.2.1" or wireApi == "2.3.0" or wireApi == "2.3.2" then
        local linked = LW.LinkedConsumers.register(load, grid, 3)
        check("wired appliance belongs to the mixed grid", LW.Circuits.owner(load) == grid)
        stableRefresh()
        local snap = LW.Sim.snapshot(grid)
        near("wired appliance is billed exactly once after leaving area demand", snap.demand, 175)
        near("native settlement records the wired load in its own demand field", grid.linkedW, 175)
        check("wired load keeps its breakdown", #snap.appliances == 1 and snap.appliances[1].n == 1)
        grid.equipmentOff = true
        stableRefresh()
        near("opening the equipment circuit cuts the wired load", grid.linkedW, 0)
        grid.equipmentOff = false
        LW.LinkedConsumers.forget(linked)
        checkConsumer(175, false)
    end
end

if wireApi == "2.1.4" or wireApi == "2.1.5" or wireApi == "2.1.6" or wireApi == "2.1.8" or wireApi == "2.2.0" or wireApi == "2.2.1" or wireApi == "2.3.0" or wireApi == "2.3.2" then
    local measure = function() return F.demand or 0, {} end
    LW.Demand.measure, LW.Demand.measureGrid = measure, measure
    F.light, F.demand = 1, 0
    F.liveWireSettings.GridCharging = false
    F.liveWireSettings.BatteryCapacityMultiplier = 5
    local directInv = F.device(nil, "Inverter", F.square(300, 300, 0))
    local directGrid = LW.Registry.createGrid(directInv)
    local directSquare = F.square(301, 300, 0)
    local wiredA = F.battery("ISA.WiredCarBattery", 50, 0.3, 50)
    local wiredB = F.battery("ISA.WiredCarBattery", 95, 0.3, 50)
    local directNative = F.battery("Base.CarBattery2", nil, 0.3, 100)
    local deep = F.battery("ISA.DeepCycleBattery", 200, 0.3, 100)
    local super = F.battery("ISA.SuperBattery", 400, 0.3, 100)
    local diy = F.battery("ISA.DIYBattery", 1400, 0.3, 100)
    local stockItem = F.battery("Base.Unrelated", 200, 1, 100)
    local invalid = F.battery("ISA.DIYBattery", 0, 1, 100)
    local directBank, directObject = F.device(directGrid, "PowerBank", directSquare,
        {stockItem, wiredA, invalid, wiredB, directNative, deep, super})
    local secondBank = F.device(directGrid, "PowerBank", F.square(302, 300, 0), {super, diy})
    table.remove(directObject.container.items, 7)
    table.insert(directObject.container.items, F.battery("ISA.DeepCycleBattery", 200, 0.8, 100))
    local directSource = F.device(directGrid, "SolarPanel", F.square(303, 300, 0))

    local can = LW.Batteries.snapshot(directBank)
    check("native rack display counts four valid slots, with a fifth valid battery marked extra",
        #can.batteries == 4 and can.extra == 1)
    check("rack displays the actual ISA model IDs and retains native battery order",
        can.batteries[1].model == "ISA.WiredCarBattery" and can.batteries[3].model == "Base.CarBattery2"
            and can.batteries[4].model == "ISA.DeepCycleBattery")
    near("first wired battery uses rated Ah and ISA condition", can.batteries[1].capacity, 0.6 * (1 - 0.5 ^ 6))
    near("same model can have a different saved capacity", can.batteries[2].capacity, 1.14 * (1 - 0.5 ^ 6))
    near("LiveWire sandbox capacity multiplier still applies to native batteries", can.batteries[3].capacity, 3)
    near("ISA uses 12 V conversion without a second capacity multiplier", can.batteries[4].capacity, 2.4)
    local second = LW.Batteries.snapshot(secondBank)
    near("super battery has its own rated capacity", second.batteries[1].capacity, 4.8)
    near("DIY capacity retains its crafted value", second.batteries[2].capacity, 16.8)
    near("an interface-only read does not alter charge", wiredA:getCurrentUsesFloat(), 0.3)

    check("grid with direct ISA batteries refreshes without a paired cabinet", Bridge.refresh(directGrid))
    local snap = LW.Sim.snapshot(directGrid)
    check("Monitor includes direct batteries in the linked LiveWire racks, with no cabinet linked",
        snap.suqingISA.status == "unpaired" and #snap.batteries == 6)
    near("standalone inverter sums the two racks", snap.capacity, can.capacity + second.capacity)

    local wiredCap = can.batteries[1].capacity
    local beforeCharge = energy(wiredA, wiredCap)
    F.advance(dt)
    check("native solar charges a wired ISA battery in the rack", directSource.pOut > 0
        and energy(wiredA, wiredCap) > beforeCharge)
    check("a directly used wired battery is metered for future ISA recipe conversion",
        wiredA.md.SuQingLiveWireISAMeteredBattery == true)
    near("the rack preserves ISA condition and rated Ah", wiredA:getCondition(), 50)
    near("the unrelated item is untouched in a mixed container", stockItem:getCurrentUsesFloat(), 1)

    LW.Registry.unlink(directSource)
    F.demand = 140
    beforeCharge = energy(wiredA, wiredCap)
    F.advance(dt)
    check("native load discharges the ISA battery", energy(wiredA, wiredCap) < beforeCharge)

    local physical = energy(wiredA, wiredCap)
    F.setLoaded(directSquare, false)
    F.advance(dt)
    check("unloaded rack supplies its persisted ISA slots",
        directBank.slots[1].isaAh == 50 and directBank.slots[2].isaAh == 95
            and directBank.slots[1].charge * wiredCap < physical)
    near("offline settlement leaves the unloaded item unchanged until restoration", energy(wiredA, wiredCap), physical)
    local savedSlots = copyTable(directBank.slots)
    local target = savedSlots[1].charge * wiredCap
    F.setLoaded(directSquare, true)
    legacyBatteries.restore(directBank)
    near("rolling back cannot apply numeric-ID writeback to a direct ISA snapshot", energy(wiredA, wiredCap), physical)
    directBank.slots = savedSlots
    LW.Batteries.restore(directBank)
    near("restoration applies the exact saved direct ISA charge", energy(wiredA, wiredCap), target)
    near("restoration preserves the second customized ISA capacity",
        LW.Batteries.snapshot(directBank).batteries[2].capacity, can.batteries[2].capacity)

    wiredA:setCondition(45)
    physical = wiredA:getCurrentUsesFloat()
    LW.Batteries.restore(directBank)
    near("stale slots cannot overwrite a battery that changed condition", wiredA:getCurrentUsesFloat(), physical)
    near("restoration keeps externally changed condition", wiredA:getCondition(), 45)

    table.remove(directObject.container.items, 2)
    wiredA.container = nil
    local ownIsa = F.bank(F.square(310, 300, 0), {wiredA}, 0)
    near("returning the same item to an ISA cabinet preserves its charge",
        ownIsa.charge, wiredA:getCurrentUsesFloat() * ownIsa.maxcapacity)
    check("slot limit follows the next eligible item when a battery is removed",
        #LW.Batteries.snapshot(directBank).batteries == 4 and directBank.extra == 0)
    check("grid refresh removes the departed slot by its persisted identity", Bridge.refresh(directGrid)
        and directBank.slots[1].isaAh == 95)
else
    local unsupportedBank = F.device(nil, "PowerBank", F.square(301, 300, 0),
        {F.battery("ISA.DeepCycleBattery", 200, 0.5, 100)})
    check("older standalone LiveWire rack recognition remains at its reviewed behavior",
        #LW.Batteries.snapshot(unsupportedBank).batteries == 0)
end

local function checkNativeISAPrecision()
    local capacity = 4.8
    local remainderKey = LW.Batteries.ENERGY_KEY
    local overageTarget, remainderTarget = 0.48004799899999995, 0.48004799
    local measure = function() return 0, {} end
    LW.Demand.measure, LW.Demand.measureGrid = measure, measure
    F.demand = 0
    F.liveWireSettings.GridCharging = false
    F.player.x, F.player.y = 501, 500
    local inverter, inverterObject = F.device(nil, "Inverter", F.square(500, 500, 0))
    local linkedGrid = LW.Registry.createGrid(inverter)
    local first = F.floatBattery("ISA.SuperBattery", 400, 0.2, 100)
    local second = F.floatBattery("ISA.SuperBattery", 400, 0.35, 100)
    local cabinet, cabinetObject = F.bank(F.square(501, 500, 0), {first, second}, 0)
    check("charge fixture has the native float32 UseDelta and maximum uses",
        first:getUseDelta() == 9.999999747378752e-6 and first:getMaxUses() == 100000)
    check("float32 ISA cabinet joins through its normal inverter entry point",
        Coordinator.attach(F.player, cabinetObject, inverterObject))

    local function checkEnergy(name, actual, expected)
        check(name .. ": expected " .. tostring(expected) .. ", got " .. tostring(actual),
            type(actual) == "number" and math.abs(actual - expected) <= 1e-12)
    end

    local function commitCharge(name, target)
        local snap = assert(ISA.snapshot(cabinet), "float32 ISA cabinet snapshot unavailable")
        snap.batteries[1].chargeKWh = target
        check(name .. " commits", ISA.commit(snap))
        checkEnergy(name .. " survives a new snapshot", ISA.snapshot(cabinet).batteries[1].chargeKWh, target)
        check(name .. " stores no phantom native energy", first:getCurrentUsesFloat() * capacity <= target + 1e-12)
    end

    commitCharge("former sub-1e-8 float32 overage", overageTarget)
    commitCharge("former rejected float32 remainder", remainderTarget)
    commitCharge("near-full float32 charge", capacity - 3e-9)
    commitCharge("exactly full float32 charge", capacity)
    commitCharge("sub-use charge from empty", 3e-9)
    commitCharge("exactly empty float32 charge", 0)
    commitCharge("float32 remainder before a native mutation", remainderTarget)
    first:setCurrentUses(first:getCurrentUses() + 1)
    checkEnergy("native battery movement invalidates the previous fractional remainder",
        ISA.snapshot(cabinet).batteries[1].chargeKWh, first:getCurrentUsesFloat() * capacity)
    commitCharge("float32 remainder restored after native movement", remainderTarget)
    for i = 1, 4 do
        check("refresh with float32 battery succeeds", Bridge.refresh(linkedGrid))
        checkEnergy("refresh with float32 battery does not create or lose energy",
            ISA.snapshot(cabinet).batteries[1].chargeKWh, remainderTarget)
    end

    local before = assert(ISA.snapshot(cabinet))
    local firstUses, secondUses = first:getCurrentUses(), second:getCurrentUses()
    local firstRemainder, secondRemainder = first:getModData()[remainderKey], second:getModData()[remainderKey]
    local capturedWrite, injected = false, false
    local originalUses, originalFraction = second.setCurrentUses, second.setCurrentUsesFloat
    local function rejectOnce(write, item, value)
        if not injected then
            injected = true
            capturedWrite = first:getCurrentUses() ~= firstUses or first:getModData()[remainderKey] ~= firstRemainder
            write(item, value)
            error("fixture battery setter failed after mutating the second item")
        end
        return write(item, value)
    end
    second.setCurrentUses = function(item, value) return rejectOnce(originalUses, item, value) end
    second.setCurrentUsesFloat = function(item, value) return rejectOnce(originalFraction, item, value) end
    local firstBefore, secondBefore = before.batteries[1].chargeKWh, before.batteries[2].chargeKWh
    before.batteries[1].chargeKWh, before.batteries[2].chargeKWh = 0.71, 1.05
    check("a partial float32 battery write rejects the complete transaction", ISA.commit(before) == false)
    check("second battery failure follows the first battery write", injected and capturedWrite)
    second.setCurrentUses, second.setCurrentUsesFloat = originalUses, originalFraction
    check("rollback restores both native integer uses", first:getCurrentUses() == firstUses
        and second:getCurrentUses() == secondUses)
    check("rollback restores both original remainder values", first:getModData()[remainderKey] == firstRemainder
        and second:getModData()[remainderKey] == secondRemainder)
    local restored = assert(ISA.snapshot(cabinet))
    checkEnergy("first float32 battery reflects the pre-transaction charge", restored.batteries[1].chargeKWh, firstBefore)
    checkEnergy("second float32 battery reflects the pre-transaction charge", restored.batteries[2].chargeKWh, secondBefore)

    first.fullType, second.fullType = "ISA.DIYBattery", "ISA.DIYBattery"
    first.md.ISA_maxCapacity, second.md.ISA_maxCapacity = 3250, 3250
    first:setCondition(100)
    second:setCondition(90)
    first:setCurrentUsesFloat(1)
    second:setCurrentUsesFloat(1)
    local diyRows = assert(ISA.snapshot(cabinet)).batteries
    checkEnergy("g7-style DIY capacity at condition 100", diyRows[1].capacityKWh, 39)
    checkEnergy("g7-style DIY capacity at condition 90", diyRows[2].capacityKWh, 38.999961)
    local diy = { first, second }
    local diyTargets = {}
    for i, item in ipairs(diy) do
        local cap = diyRows[i].capacityKWh
        checkEnergy("g7-style DIY battery starts at its saved full charge", diyRows[i].chargeKWh, cap)
        diyTargets[i] = cap - 3e-9
    end
    local diyWrite = assert(ISA.snapshot(cabinet))
    for i, target in ipairs(diyTargets) do diyWrite.batteries[i].chargeKWh = target end
    check("paired cabinet commits just below full on both g7-style DIY batteries", ISA.commit(diyWrite))
    for i, item in ipairs(diy) do
        local cap = diyRows[i].capacityKWh
        local target = diyTargets[i]
        checkEnergy("paired DIY battery reads back the exact near-full charge",
            ISA.snapshot(cabinet).batteries[i].chargeKWh, target)
        check("paired DIY battery does not round native storage upward", item:getCurrentUsesFloat() * cap <= target)
        local reloaded = F.floatBattery("ISA.DIYBattery", 3250, 0, item:getCondition())
        reloaded:setCurrentUses(item:getCurrentUses())
        reloaded.md[remainderKey] = copyTable(item:getModData()[remainderKey])
        checkEnergy("DIY native uses and saved metadata reconstruct the exact near-full charge", ISA.energy(reloaded, cap), target)
    end

    if wireApi == "2.3.0" or wireApi == "2.3.2" or wireApi == "2.2.1" then
        local directISA = F.floatBattery("ISA.SuperBattery", 400, 0.2, 100)
        local nativeBattery = F.floatBattery("Base.CarBattery1", nil, 0.3, 100)
        local nativeControl = F.floatBattery("Base.CarBattery1", nil, 0.3, 100)
        local rack = F.device(linkedGrid, "PowerBank", F.square(502, 500, 0), {directISA, nativeBattery})
        local rows = LW.Batteries.read(rack)
        local nativeCap = rows[2].warmCapacity
        local nativeTarget = nativeCap * 0.3700012345
        rows[1].charge, rows[1].reserve = remainderTarget, 0
        rows[2].charge, rows[2].reserve = nativeTarget, 0
        legacyBatteries.setEnergy(nativeControl, nativeTarget, nativeCap)
        LW.Batteries.write(rack, rows)
        checkEnergy("direct ISA rack reads the exact float32 remainder", LW.Batteries.read(rack)[1].charge, remainderTarget)
        check("direct ISA rack stores no phantom native energy", directISA:getCurrentUsesFloat() * capacity <= remainderTarget + 1e-12)
        check("ordinary native rack battery retains the upstream write path",
            nativeBattery:getCurrentUses() == nativeControl:getCurrentUses())
        checkEnergy("ordinary native rack battery retains its upstream energy accounting",
            legacyBatteries.energy(nativeBattery, nativeCap), legacyBatteries.energy(nativeControl, nativeCap))
        directISA:setCurrentUsesFloat(0.9)
        LW.Batteries.restore(rack)
        checkEnergy("reloaded direct ISA rack restores the exact float32 remainder",
            LW.Batteries.read(rack)[1].charge, remainderTarget)

        local rackDIY = { F.floatBattery("ISA.DIYBattery", 3250, 1, 100),
            F.floatBattery("ISA.DIYBattery", 3250, 1, 90) }
        local diyRack = F.device(linkedGrid, "PowerBank", F.square(503, 500, 0), rackDIY)
        local rackRows = LW.Batteries.read(diyRack)
        for i, target in ipairs(diyTargets) do rackRows[i].charge, rackRows[i].reserve = target, 0 end
        LW.Batteries.write(diyRack, rackRows)
        local savedSlots = {}
        for i, slot in ipairs(diyRack.slots) do
            savedSlots[i] = copyTable(slot)
            rackDIY[i]:setCurrentUsesFloat(1)
            rackDIY[i].md[remainderKey] = nil
        end
        diyRack.slots = savedSlots
        LW.Batteries.restore(diyRack)
        for i, row in ipairs(LW.Batteries.read(diyRack)) do
            checkEnergy("saved rack slots restore each g7-style DIY near-full charge", row.charge, diyTargets[i])
            check("restored rack DIY battery does not round native storage upward",
                rackDIY[i]:getCurrentUsesFloat() * row.warmCapacity <= diyTargets[i])
        end
    end
end

checkNativeISAPrecision()

return tostring(checks) .. " offline checks passed"
