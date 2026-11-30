SQThrowPreviewPrimitive = SQThrowPreviewPrimitive or {}

local thrownWeapons = {
    ["Base.TW_Spear"] = true,
    ["Base.TW_Stone"] = true,
    ["Base.TW_Knife"] = true,
    ["Base.TW_HandAxe"] = true,
}

local stoneBombs = {
    ["Base.SW_StoneBomb"] = true,
    ["Base.SW_StoneBomb_Fire"] = true,
}

local function limitTarget(startX, startY, targetX, targetY, range)
    local dx, dy = targetX - startX, targetY - startY
    local distance = math.sqrt(dx * dx + dy * dy)
    if distance > range then
        local scale = range / distance
        return startX + dx * scale, startY + dy * scale
    end
    return targetX, targetY
end

local function thrownWeaponTarget(player)
    -- PE_ThrowingSystem projects at release height and caps the four throws at 30 tiles.
    -- Moving characters can intercept the projectile before it reaches this target.
    local mouseX, mouseY = Mouse:getX(), Mouse:getY()
    local z = player:getZ()
    local requestedX = IsoUtils.XToIso(mouseX, mouseY, z + 0.5)
    local requestedY = IsoUtils.YToIso(mouseX, mouseY, z + 0.5)
    local x, y = limitTarget(player:getX(), player:getY(), requestedX, requestedY, 30)
    local floorZ = math.floor(z)
    return true, math.floor(x), math.floor(y), floorZ, math.floor(requestedX), math.floor(requestedY), floorZ
end

local function pickBombSquare(cell, player)
    local playerSquare = player:getSquare()
    if not playerSquare then return nil end

    local zoom = getCore():getZoom(0)
    local mouseX, mouseY = getMouseX() * zoom, getMouseY() * zoom
    local z = playerSquare:getZ()
    local x = IsoUtils.XToIso(mouseX, mouseY, z)
    local y = IsoUtils.YToIso(mouseX, mouseY, z)
    local square = cell:getGridSquare(x, y, z)
    if square then return square, 0 end

    -- PE_Explosion looks below the character when the cursor is over a void.
    for floorsDown = 1, 20 do
        local floorZ = player:getZ() - floorsDown
        if floorZ < 0 then break end
        x, y = ISCoordConversion.ToWorld(mouseX, mouseY, floorZ)
        if x and y then
            square = cell:getGridSquare(math.floor(x), math.floor(y), floorZ)
            if square then return square, floorsDown end
        end
    end
    return nil
end

local function hasFence(square)
    local objects = square:getObjects()
    for index = 0, objects:size() - 1 do
        if tostring(objects:get(index)):find("fencing_", 1, true) then return true end
    end
    return false
end

local function blockingSquare(cell, startX, startY, startZ, targetX, targetY)
    local dx, dy = targetX - startX, targetY - startY
    local distance = math.sqrt(dx * dx + dy * dy)
    local steps = math.max(1, math.ceil(distance * 4))
    local lastSquare
    -- The mod checks crossed squares at the release level, including for drops.
    -- Preview sampling estimates obstruction; the actual projectile checks each rendered step.
    for step = 0, steps do
        local progress = step / steps
        local x = math.floor(startX + dx * progress)
        local y = math.floor(startY + dy * progress)
        local square = cell:getGridSquare(x, y, startZ)
        if square and square ~= lastSquare then
            if lastSquare and lastSquare:isBlockedTo(square) then
                if distance * progress <= 1 or not hasFence(lastSquare) then
                    return lastSquare
                end
            end
            lastSquare = square
        end
    end
    return nil
end

local function stoneBombTarget(player)
    local cell = getCell()
    local target, floorsDown = pickBombSquare(cell, player)
    if not target then return true end

    local requestedX, requestedY, requestedZ = target:getX(), target:getY(), target:getZ()
    local direction = player:getForwardDirection():getDirection()
    local startX = player:getX() + math.cos(direction) * 0.1
    local startY = player:getY() + math.sin(direction) * 0.1
    local startZ = math.floor(player:getZ() + 0.5)
    local range = 20 + player:getPerkLevel(Perks.Strength) * 1.5
    if floorsDown >= 3 then
        range = 20 * math.sqrt(2 * floorsDown / 8)
    end

    local targetX, targetY = limitTarget(startX, startY, requestedX + 0.5, requestedY + 0.5, range)
    local obstacle = blockingSquare(cell, startX, startY, startZ, targetX, targetY)
    if obstacle then
        return true, obstacle:getX(), obstacle:getY(), obstacle:getZ(), requestedX, requestedY, requestedZ
    end
    return true, math.floor(targetX), math.floor(targetY), requestedZ, requestedX, requestedY, requestedZ
end

function SQThrowPreviewPrimitive.target(player, item)
    local itemType = item:getFullType()
    if not (thrownWeapons[itemType] or stoneBombs[itemType]) then return false end
    if not getActivatedMods():contains("SuPrimitiveEquipment") then return false end

    if thrownWeapons[itemType] then return thrownWeaponTarget(player) end
    return stoneBombTarget(player)
end
