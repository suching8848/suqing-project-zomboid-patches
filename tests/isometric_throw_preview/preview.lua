local draws, squares = {}, {}
local barrier, view, hand, drag, category = 0, "third", nil, nil, "Clear"
local aimX, aimY, time, pickedObject = 105, 100, 0, nil
local hasPick = true
local player, cell, sprite, update = {}, {}, {}, {}
local gameStart = {}
local installLogCount = 0

function sprite:RenderGhostTileColor(x, y, z, r, g, b)
    local color = g == 0.22 and "red" or r == 0.22 and "green" or "yellow"
    draws[#draws + 1] = { x = x, y = y, z = z, color = color }
end

function cell:getGridSquare(x, y, z)
    if z ~= 0 then return nil end
    local key = x .. "," .. y
    if not squares[key] then
        squares[key] = {
            getX = function() return x end,
            getY = function() return y end,
            getZ = function() return z end,
            TreatAsSolidFloor = function() return true end,
            testCollideAdjacentAdvanced = function(_, dx)
                return barrier > 0 and x < barrier and x + dx >= barrier
            end,
        }
    end
    return squares[key]
end

function cell:setDrag(value) drag = value end
function player:getX() return 100.5 end
function player:getY() return 100.5 end
function player:getZ() return 0 end
function player:getPrimaryHandItem() return hand end
function player:getPlayerNum() return 0 end
function player:getPerkLevel() return 5 end
function player:isAiming() return true end
function player:getForwardDirection()
    return { getX = function() return 1 end, getY = function() return 0 end }
end

local function item(fullType, range, explosion, fire, smoke)
    return {
        getFullType = function() return fullType end,
        getPhysicsObject = function() return "Base.PipeBomb" end,
        getSwingAnim = function() return "Throw" end,
        getMaxRange = function() return range end,
        getTriggerExplosionTimer = function() return 0 end,
        getExplosionRange = function() return explosion end,
        getFireRange = function() return fire end,
        getSmokeRange = function() return smoke end,
        getID = function() return 198247 end,
    }
end

function getCell() return cell end
function isClient() return false end
function isServer() return false end
function instanceof(value, class) return value ~= nil and class == "HandWeapon" end
function getTimestampMs() return time end
function getCore() return { getGameAndBuildVersion = function() return "42.22.2" end } end
function getPerformance() return { getFramerate = function() return 60 end } end
function getGameTime() return { getThirtyFPSMultiplier = function() return 0.5 end } end
function getActivatedMods() return { contains = function() return true end } end
function getMouseX() return aimX end
function getMouseY() return aimY end
function update.Add(callback) update[1] = callback end
function print(message)
    if message == "[SQThrowPreview] 0.1.1 installed MFS isometric cursor" then
        installLogCount = installLogCount + 1
    end
end
function gameStart.Add(callback)
    assert(not gameStart[1], "duplicate GameStart callback")
    gameStart[1] = callback
end
function gameStart.Remove(callback)
    assert(gameStart[1] == callback, "removes the previous hook")
    gameStart[1] = nil
end
Events = { OnPlayerUpdate = update, OnGameStart = gameStart }
Mouse = {
    setCursorVisible = function() end,
    getX = function() return aimX end,
    getY = function() return aimY end,
}
UIManager = {
    getPickedTile = function() return { getX = Mouse.getX, getY = Mouse.getY } end,
    getPicked = function() if hasPick then return true end end,
    getLastPicked = function() return pickedObject end,
}
IsoUtils = { XToIso = function(x) return x end, YToIso = function(_, y) return y end }
IsoSprite = { new = function() return sprite end }
function sprite:LoadFramesNoDirPageSimple() end
Perks = {}
Viewpoint = { View = { next = function() return view end } }
NonPvpZone = { getNonPvpZone = function() end }
LosUtil = { lineClear = function(_, x, y, z, tx)
    if tx > x then return category end
    return "Clear"
end }

ISBuildingObject = { derive = function()
    return {
        init = function() end,
        setSprite = function() end,
        setNorthSprite = function() end,
        getFloorCursorSprite = function() return sprite end,
    }
end }

local function mark(color)
    for i = 1, #draws do
        if draws[i].color == color then return draws[i] end
    end
end

local function drawn(x, y, color)
    for i = 1, #draws do
        local d = draws[i]
        if d.x == x and d.y == y and d.color == color then return true end
    end
    return false
end

local function render()
    draws = {}
    time = time + 120
    update[1](player)
    drag:render(aimX, aimY, 0, cell:getGridSquare(aimX, aimY, 0))
    return mark("green")
end

function runPreviewTests()
    local originalRender = ISThorowitemToCursor.render
    assert(not ISThorowitemToCursor.sqThrowPreviewRender, "server cursor loaded after the client patch")
    gameStart[1]()
    assert(ISThorowitemToCursor.render ~= originalRender, "installs when the world starts")
    local installedRender = ISThorowitemToCursor.render
    gameStart[1]()
    assert(ISThorowitemToCursor.render == installedRender and installLogCount == 1, "does not wrap or log twice")

    hand = item("Base.BombSmall", 10, 4, 0, 0)
    aimX = 125
    local land = assert(render())
    assert(land.x < 113 and land.x >= 108 and drawn(125, 100, "red"), "out-of-range aim and projected landing")
    assert(drawn(land.x + 4, land.y, "yellow"), "small blast at radius")
    assert(not drawn(land.x + 4, land.y + 1, "yellow"), "no square outside circle")
    pickedObject = { getSquare = function() return cell:getGridSquare(104, 100, 0) end }
    assert(assert(render()).x < 107, "picked object's actual square takes priority")
    pickedObject = nil
    hasPick, aimX = false, 103
    assert(assert(render()).x >= 108, "no picked object uses facing and range")
    hasPick, aimX = true, 125

    category = "ClearThroughClosedDoor"
    land = assert(render())
    assert(not drawn(land.x + 1, land.y, "yellow") and drawn(land.x - 1, land.y, "yellow"), "closed door filters coverage")
    category = "ClearThroughWindow"
    land = assert(render())
    assert(drawn(land.x + 1, land.y, "yellow"), "vanilla permits visible window path")
    category = "Clear"
    barrier = 103
    land = assert(render())
    assert(land.x < barrier, "static obstruction intercepts projectile")
    barrier = 0

    hand = item("Base.BombBig", 14, 7, 0, 0)
    land = assert(render())
    assert(drawn(land.x + 7, land.y, "yellow"), "large grenade uses its own radius")

    hand = item("Base.Molotov", 8, 0, 4, 0)
    land = assert(render())
    assert(drawn(land.x + 4, land.y, "yellow"), "fire-only range")
    hand = item("Base.SmokeBomb", 10, 0, 0, 5)
    land = assert(render())
    assert(drawn(land.x + 5, land.y, "yellow"), "smoke-only range")

    hand = item("Base.TW_Knife", 10, 0, 0, 0)
    aimX = 140
    land = assert(render())
    assert(land.x == 130 and not mark("yellow"), "Primitive thrown weapon range and no explosive footprint")

    view = "isometric" -- Upcoming mode when the Viewpoint first-person view is current.
    hand = item("Base.BombSmall", 10, 4, 0, 0)
    aimX = 105
    render()
    assert(#draws == 5, "original MFS renderer runs in 3D")
    return "PASS isometric preview with original MFS cursor, clipping, collisions and coverage"
end
