if isClient() or isServer() or getCore():getVersionNumber() ~= "42.23.0" then return end

require "SQThrowPreviewPhysics"
require "SQThrowPreviewPrimitive"

local physics = SQThrowPreviewPhysics
local primitive = SQThrowPreviewPrimitive

local function isIsometric()
    if not Viewpoint or not Viewpoint.View then return true end
    if ST3 and ST3.currentView then
        local view = ST3.currentView()
        if view then return view == "isometric" end
    end
    -- Viewpoint.View.next() reads the next mode in its view cycle without changing it.
    return Viewpoint.View.next and tostring(Viewpoint.View.next()) == "third"
end

local function effectRadius(item)
    return math.min(15, math.max(item:getExplosionRange(), item:getFireRange(), item:getSmokeRange()))
end

local function predict(self, cell, player, item, aimX, aimY)
    local now = getTimestampMs()
    local x, y, z = player:getX(), player:getY(), player:getZ()
    local fps = getPerformance():getFramerate()
    local multiplier = getGameTime():getThirtyFPSMultiplier()
    local cache = self.sqThrowLanding
    if cache and cache.cell == cell and cache.item == item and cache.x == x and cache.y == y and cache.z == z
        and cache.aimX == aimX and cache.aimY == aimY and cache.fps == fps and cache.multiplier == multiplier
        and now < cache.expires then
        return cache.landX, cache.landY, cache.landZ
    end

    local landX, landY, landZ = physics.predict(cell, player, item, aimX, aimY, fps, multiplier)
    self.sqThrowLanding = {
        cell = cell, item = item, x = x, y = y, z = z, aimX = aimX, aimY = aimY,
        fps = fps, multiplier = multiplier, expires = now + 100, landX = landX, landY = landY, landZ = landZ,
    }
    return landX, landY, landZ
end

local function coverage(self, cell, x, y, z, radius)
    local now = getTimestampMs()
    local cache = self.sqThrowCoverage
    if cache and cache.cell == cell and cache.x == x and cache.y == y and cache.z == z
        and cache.radius == radius and now < cache.expires then
        return cache.tiles
    end

    -- IsoTrap uses a same-floor circle and excludes walls and closed doors.
    local tiles = {}
    for dx = -radius, radius do
        for dy = -radius, radius do
            local tx, ty = x + dx, y + dy
            if dx * dx + dy * dy <= radius * radius
                and cell:getGridSquare(tx, ty, z) and not NonPvpZone.getNonPvpZone(tx, ty) then
                local line = tostring(LosUtil.lineClear(cell, x, y, z, tx, ty, z, false))
                if line ~= "Blocked" and line ~= "ClearThroughClosedDoor" then
                    tiles[#tiles + 1] = { x = tx, y = ty }
                end
            end
        end
    end
    self.sqThrowCoverage = { cell = cell, x = x, y = y, z = z, radius = radius, expires = now + 100, tiles = tiles }
    return tiles
end

local function renderPreview(self, x, y, z)
    local player = self.character
    local item = player and player:getPrimaryHandItem()
    if not instanceof(item, "HandWeapon") or item:getSwingAnim() ~= "Throw" then return end
    local cell = getCell()
    local handled, landX, landY, landZ, aimX, aimY, aimZ = primitive.target(player, item)
    if not handled then
        if not item:getPhysicsObject() then return end
        -- The UI exposes the picked object separately from the opaque native click record.
        local picked = UIManager.getPicked()
        local pickedObject = picked and UIManager.getLastPicked()
        local pickedSquare
        if pickedObject then
            if instanceof(pickedObject, "IsoMovingObject") then
                pickedSquare = pickedObject:getCurrentSquare()
            else
                pickedSquare = pickedObject:getSquare()
            end
        end
        if pickedSquare then
            aimX, aimY, aimZ = pickedSquare:getX(), pickedSquare:getY(), pickedSquare:getZ()
        else
            local pickedTile = picked and UIManager.getPickedTile()
            aimX = pickedTile and math.floor(pickedTile:getX()) or x
            aimY = pickedTile and math.floor(pickedTile:getY()) or y
            aimZ = math.floor(player:getZ())
        end
        local targetX, targetY = aimX, aimY
        if not picked then
            -- With no picked square, the native throw uses the player's facing and range.
            local facing = player:getForwardDirection()
            local range = item:getMaxRange()
            targetX = math.floor(player:getX() + facing:getX() * range)
            targetY = math.floor(player:getY() + facing:getY() * range)
        end
        if picked or cell:getGridSquare(targetX, targetY, aimZ) or cell:getGridSquare(targetX, targetY, 0) then
            landX, landY, landZ = predict(self, cell, player, item, targetX, targetY)
        end
    end
    local sprite = self:getFloorCursorSprite()
    if aimX and aimY and (aimX ~= landX or aimY ~= landY or aimZ ~= landZ) then
        sprite:RenderGhostTileColor(aimX, aimY, aimZ or z, 1, 0.22, 0.17, 0.55)
    end
    if not landX then return end

    local radius = effectRadius(item)
    if radius > 0 then
        local tiles = coverage(self, cell, landX, landY, landZ, radius)
        for i = 1, #tiles do
            local tile = tiles[i]
            if tile.x ~= landX or tile.y ~= landY then
                sprite:RenderGhostTileColor(tile.x, tile.y, landZ, 1, 0.82, 0.16, 0.38)
            end
        end
    end
    sprite:RenderGhostTileColor(landX, landY, landZ, 0.22, 1, 0.38, 0.9)
end

local function install()
    local cursor = ISThorowitemToCursor
    if not cursor or type(cursor.render) ~= "function" or cursor.sqThrowPreviewRender == cursor.render then return end
    local originalRender = cursor.render
    local function render(self, x, y, z, square)
        if not isIsometric() then return originalRender(self, x, y, z, square) end
        return renderPreview(self, x, y, z)
    end
    cursor.sqThrowPreviewRender = render
    cursor.render = render
    print("[SQThrowPreview] 0.1.1 installed MFS isometric cursor")
end

-- B42 loads MFS's server-side cursor when entering a world, after client scripts.
if SQThrowPreviewInstall then Events.OnGameStart.Remove(SQThrowPreviewInstall) end
SQThrowPreviewInstall = install
Events.OnGameStart.Add(install)
install()
