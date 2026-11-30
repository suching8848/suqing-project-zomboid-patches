local Physics = {}

local RANDOM_WORD = 16777216
local RANDOM_MULTIPLIER_HIGH = 1502
local RANDOM_MULTIPLIER_LOW = 15525485
local MAX_PREDICTION_SECONDS = 12
local MIN_HORIZONTAL_SPEED = 0.0001
local LOG_TWO = math.log(2)

local function xorWord(first, second)
    local result = 0
    local weight = 1
    for bit = 1, 24 do
        if first % 2 ~= second % 2 then
            result = result + weight
        end
        first = math.floor(first / 2)
        second = math.floor(second / 2)
        weight = weight * 2
    end
    return result
end

local function gameFloat(value)
    -- Project Zomboid stores world positions as Java floats, including every
    -- substep. Rounding only the final tile can mispredict the boundary tile.
    if value == 0 then return 0 end
    local exponent = math.floor(math.log(math.abs(value)) / LOG_TWO)
    local scale = 2 ^ (exponent - 23)
    local scaled = value / scale
    local integer = math.floor(scaled)
    local fraction = scaled - integer
    if fraction > 0.5 or (fraction == 0.5 and integer % 2 ~= 0) then
        integer = integer + 1
    end
    return integer * scale
end

local function nextRandomWord(high, low)
    local product = low * RANDOM_MULTIPLIER_LOW + 11
    return (high * RANDOM_MULTIPLIER_LOW + low * RANDOM_MULTIPLIER_HIGH
        + math.floor(product / RANDOM_WORD)) % RANDOM_WORD, product % RANDOM_WORD
end

local function initialDeviation(itemID)
    -- Match the two java.util.Random.nextFloat() values seeded by the signed item ID.
    -- Splitting into 24-bit words keeps the 48-bit generator exact in Lua numbers.
    local seed = itemID
    if seed < 0 then seed = seed + RANDOM_WORD * RANDOM_WORD end
    local high = xorWord(math.floor(seed / RANDOM_WORD), RANDOM_MULTIPLIER_HIGH)
    local low = xorWord(seed % RANDOM_WORD, RANDOM_MULTIPLIER_LOW)
    high, low = nextRandomWord(high, low)
    local nextHigh = nextRandomWord(high, low)
    return high / RANDOM_WORD * 0.4 - 0.2, nextHigh / RANDOM_WORD * 0.4 - 0.2
end

local function findTile(cell, ix, iy, iz)
    local square = cell:getGridSquare(ix, iy, iz)
    local level = iz
    while not square and iz > 0 do
        iz = iz - 1
        square = cell:getGridSquare(ix, iy, iz)
    end
    if square then
        return { square = square, x = ix, y = iy, z = iz, level = level }
    end
end

local function coordinates(tile)
    return tile.x, tile.y, tile.z
end

local function tileForStep(cell, tile, x, y, level)
    if x == tile.x and y == tile.y and level == tile.level then
        return tile
    end
    return findTile(cell, x, y, level)
end

local function blocksMovement(tile, nextTile)
    if tile.square == nextTile.square then
        return false
    end
    local dx = nextTile.x - tile.x
    local dy = nextTile.y - tile.y
    local dz = nextTile.z - tile.z
    return tile.square:testCollideAdjacentAdvanced(dx, dy, dz, false), dx ~= 0, dy ~= 0
end

function Physics.predict(cell, player, item, targetX, targetY, fps, timerMultiplier)
    local projectile = item:getPhysicsObject()
    -- IsoBall draws from the game's global RNG. Sampling it would change the real throw.
    if not projectile or projectile == "Base.Ball" or not fps or fps <= 0 then
        return nil
    end

    local timer = item:getTriggerExplosionTimer()
    if timer < 0 or (timer > 0 and (not timerMultiplier or timerMultiplier <= 0)) then
        return nil
    end

    local range = item:getMaxRange()
    local x, y, z = player:getX(), player:getY(), player:getZ() + 0.6
    local tile = findTile(cell, math.floor(x), math.floor(y), math.floor(z))
    if not tile then
        return nil
    end

    local noiseX, noiseY = initialDeviation(item:getID())
    local vx = math.max(-range, math.min(range, targetX - x)) * 0.4 + noiseX
    local vy = math.max(-range, math.min(range, targetY - y)) * 0.4 + noiseY
    local vz = 0
    local dt = 30 / fps
    local drag = 0.9 ^ dt
    local elapsed = 0
    local previousFeeler, probeX, probeY, probeLevel, probeFrom

    -- Use static tile collision only. Moving characters or vehicles can change the
    -- flight between aiming, release and impact.
    for frame = 1, math.ceil(fps * MAX_PREDICTION_SECONDS) do
        local dx = (vx - vx * drag) * 3 * 0.9
        local dy = (vy - vy * drag) * 3 * 0.9
        vx, vy = vx * drag, vy * drag
        if math.abs(vx) < MIN_HORIZONTAL_SPEED then vx = 0 end
        if math.abs(vy) < MIN_HORIZONTAL_SPEED then vy = 0 end

        local oldZ = math.floor(z)
        vz = math.max(vz - 0.005 * dt, -0.02)
        z = z + vz * 0.4 * dt
        if math.floor(z) < oldZ and tile.square:TreatAsSolidFloor() then
            if timer == 0 then
                return coordinates(tile)
            end
            z = oldZ
            vz = -vz * 0.5
        end

        -- The native trigger timer runs after gravity, before XY post-update.
        if timer > 0 then
            elapsed = gameFloat(elapsed + timerMultiplier)
            if elapsed >= timer then
                return coordinates(tile)
            end
        end

        local frameX, frameY = gameFloat(x + dx), gameFloat(y + dy)
        local moveX, moveY = frameX - x, frameY - y
        local distance = math.sqrt(moveX * moveX + moveY * moveY)
        local steps = math.min(8, math.max(1, math.ceil(distance)))
        local level = math.floor(z)
        for stepsLeft = steps, 1, -1 do
            local nextX = gameFloat(x + (frameX - x) / stepsLeft)
            local nextY = gameFloat(y + (frameY - y) / stepsLeft)
            local nextTile = tileForStep(cell, tile, math.floor(nextX), math.floor(nextY), level)
            if not nextTile then
                return nil
            end

            local blocked, blockX, blockY = blocksMovement(tile, nextTile)
            if not blocked and distance > 0 then
                -- IsoMovingObject probes half a tile from the substep origin.
                local feelerX = math.floor(x + 0.5 * moveX / distance)
                local feelerY = math.floor(y + 0.5 * moveY / distance)
                if feelerX ~= probeX or feelerY ~= probeY or level ~= probeLevel or nextTile ~= probeFrom then
                    probeX, probeY, probeLevel, probeFrom = feelerX, feelerY, level, nextTile
                    previousFeeler = tileForStep(cell, nextTile, feelerX, feelerY, level)
                end
                if previousFeeler then
                    blocked, blockX, blockY = blocksMovement(nextTile, previousFeeler)
                end
            end

            if blocked then
                if timer == 0 then
                    return coordinates(tile)
                end
                if blockX then vx = -vx * 0.5 end
                if blockY then vy = -vy * 0.5 end
                break
            end

            x, y, tile = nextX, nextY, nextTile
        end
    end
    return nil
end

SQThrowPreviewPhysics = Physics
return Physics
