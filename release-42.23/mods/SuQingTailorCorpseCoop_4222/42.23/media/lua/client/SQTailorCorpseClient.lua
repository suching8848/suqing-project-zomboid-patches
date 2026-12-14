-- Record at most 48 local deaths per session and match the resulting body by
-- character ID and tile. These observations never write inventory or visuals.
local pending, seen = {}, 0
local watching, active, admitted = {}, 0, 0
local visualBuffer, visualError

local function appearance(object)
    visualBuffer = visualBuffer or ItemVisuals.new()
    object:getItemVisuals(visualBuffer)
    local types = {}
    for i = 0, visualBuffer:size() - 1 do
        types[#types + 1] = tostring(visualBuffer:get(i):getItemType())
    end
    table.sort(types)
    return " visuals=" .. #types .. " types=" .. table.concat(types, ",")
end

local function readAppearance(object)
    local ok, result = pcall(appearance, object)
    if ok then return result end
    if not visualError then
        visualError = true
        print("[SQTailorCorpse] visual read unavailable: " .. tostring(result))
    end
    return " visuals=unknown"
end

local function stop(id)
    if watching[id] then watching[id] = nil; active = active - 1 end
end

local function sample(z, watch, stage)
    local status = " source=" .. (z:isUsingWornItems() and "worn" or "outfit")
        .. " worn=" .. z:getWornItems():size() .. readAppearance(z)
        .. " alpha=" .. math.floor(z:getAlpha(0) * 10 + 0.5) / 10
        .. " state=" .. tostring(z:getCurrentStateName()) .. " ragdoll=" .. tostring(z:isRagdollFall())
    if status ~= watch.last and watch.printed < 10 then
        watch.last, watch.printed = status, watch.printed + 1
        print("[SQTailorCorpse] client stage=" .. stage .. " id=" .. watch.id
            .. " xy=" .. math.floor(z:getX()) .. "," .. math.floor(z:getY()) .. "," .. math.floor(z:getZ()) .. status)
    end
end

local function arm(z, stage)
    if not z then return end
    local id = z:getOnlineID()
    if not id or id < 0 then return end
    local watch = watching[id]
    if watch and watch.z ~= z then stop(id); watch = nil end
    if not watch then
        if active >= 4 or admitted >= 32 then return end
        watch = {id=id, z=z, printed=0}
        watching[id] = watch
        active, admitted = active + 1, admitted + 1
    end
    watch.ticks = 180
    sample(z, watch, stage)
end

-- Select a nearby zombie before impact. OnHitZombie also registers the actual
-- victim when another zombie is closer or the attack hits multiple targets.
Events.OnWeaponSwing.Add(function(player)
    if not isClient() or player ~= getPlayer() or not player or admitted >= 32 then return end
    local x, y, floor = player:getX(), player:getY(), math.floor(player:getZ())
    local best, nearest = 9, nil
    for i = math.floor(x) - 3, math.floor(x) + 3 do
        for j = math.floor(y) - 3, math.floor(y) + 3 do
            local square = getCell():getGridSquare(i, j, floor)
            local moving = square and square:getMovingObjects()
            if moving then
                for k = 0, moving:size() - 1 do
                    local z = moving:get(k)
                    if instanceof(z, "IsoZombie") and not z:isDead() then
                        local dx, dy = z:getX() - x, z:getY() - y
                        local dist = dx * dx + dy * dy
                        if dist < best then best, nearest = dist, z end
                    end
                end
            end
        end
    end
    arm(nearest, "swing")
end)

Events.OnHitZombie.Add(function(z, player)
    if isClient() and player and player == getPlayer() then arm(z, "hit") end
end)

Events.OnTick.Add(function()
    if active == 0 then return end
    for id, watch in pairs(watching) do
        watch.ticks = watch.ticks - 1
        if watch.ticks <= 0 or watch.z:getOnlineID() ~= id or not watch.z:getSquare() then
            stop(id)
        else
            sample(watch.z, watch, "fall")
        end
    end
end)
local function record(stage, id, object, bag)
    local worn = object:getWornItems()
    local missing = 0
    if not worn or not bag then return end
    local items = bag:getItems()
    for i = 0, worn:size() - 1 do
        if not items:contains(worn:getItemByIndex(i)) then missing = missing + 1 end
    end
    print("[SQTailorCorpse] client stage=" .. stage .. " id=" .. tostring(id)
        .. " xy=" .. math.floor(object:getX()) .. "," .. math.floor(object:getY()) .. "," .. math.floor(object:getZ())
        .. " worn=" .. worn:size() .. " inventory=" .. items:size() .. " missing=" .. missing .. readAppearance(object))
end

Events.OnZombieDead.Add(function(z)
    if not isClient() or seen >= 48 or not z then return end
    local id = z:getOnlineID()
    if not id or id < 0 then return end
    seen = seen + 1
    pending[id] = {x = z:getX(), y = z:getY(), z = math.floor(z:getZ())}
    record("death", id, z, z:getInventory())
    stop(id)
end)

Events.OnDeadBodySpawn.Add(function(body)
    if not isClient() or not body or not body:isZombie() then return end
    local id = body:getCharacterOnlineID()
    local p = pending[id]
    if not p or p.z ~= math.floor(body:getZ()) or math.abs(p.x - body:getX()) > 2
        or math.abs(p.y - body:getY()) > 2 then return end
    pending[id] = nil
    record("body", id, body, body:getContainer())
end)
