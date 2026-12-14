-- SuQing / Xixi High-Risk Loot 1.1.1, B42.23.0. Server authority only.
if not isServer() or isClient() then return end
if SQXixiHighRiskLootActive then return end

local KEY = "SuQing.XixiHighRiskLoot"
local sites = {
    [10301] = { y=10219, sprite="carpentry_01_16", kind="crate", id="raccoon" },
    [12220] = { y=1325, sprite="furniture_shelving_01_27", kind="metal_shelves", id="louisvilleWest" },
    [13556] = { y=1269, sprite="location_shop_generic_01_73", kind="shelves", id="louisvilleEast" },
    [10235] = { y=10389, sprite="furniture_shelving_01_27", kind="metal_shelves", id="raccoonHall" },
    [10172] = { y=10305, sprite="furniture_shelving_01_24", kind="metal_shelves", id="raccoonGarage" },
    [10207] = { y=10084, sprite="location_shop_generic_01_97", kind="displaycase", id="raccoonDisplay" },
    [12991] = { y=1391, sprite="furniture_storage_02_3", kind="metal_shelves", id="louisvilleStation" },
    [13119] = { y=1710, sprite="furniture_shelving_01_16", kind="shelves", id="louisvilleStorage" },
    [4345] = { y=9024, sprite="location_shop_generic_01_100", kind="displaycase", id="havenPawn", haven=true },
    [4331] = { y=8996, sprite="furniture_shelving_01_24", kind="metal_shelves", id="havenStorage", haven=true }
}
local relevant = { crate=true, metal_shelves=true, shelves=true, displaycase=true }
local havenEnabled = false
local pool, state
local busy, warned = {}, {}

local function warn(id, why)
    if warned[id] then return end
    warned[id] = true
    print("[SQXixi] " .. id .. " " .. tostring(why))
end

-- The balance mod owns recipes. Zero disables its random world distribution,
-- independently of mode 5, which keeps weapon crafting disabled.
local function configured()
    local o = SandboxVars and SandboxVars.XixiBalance
    return o and tonumber(o.Mode) == 5 and tonumber(o.LootMultiplier) == 0
end

local function buildPool()
    if pool then return pool end
    if not XixiBalance or not XixiBalance.xixiWeapons or not XixiBalance.isLootOnly
            or not XixiBalance.isLootOnly() then return nil end
    local list = {}
    for name, entry in pairs(XixiBalance.xixiWeapons()) do
        local script = entry.script
        if script and script:getModID() == "Xixi's Weapon Pack"
                and script:getModuleName() == "Base" and script:getName() == name then
            list[#list+1] = "Base." .. name
        end
    end
    if #list < 4 then return nil end
    table.sort(list)
    pool = list
    print("[SQXixi] v1.1.1 pool=" .. tostring(#list) .. " sites=" .. (havenEnabled and "10" or "8"))
    return pool
end

local function initialize()
    pool, busy, warned = nil, {}, {}
    havenEnabled = getActivatedMods():contains("HavenFall")
    state = ModData.getOrCreate(KEY)
    if not configured() then
        warn("inactive", "requires XixiBalance.Mode=5 and LootMultiplier=0. Restart after changes.")
    end
end

local function award(obj, box, site, sync)
    local id = site.id
    local mirror = obj:getModData()
    -- Either saved copy is sufficient. Restore a missing copy without issuing items.
    if state[id] or mirror[KEY] == id then
        if not state[id] then state[id] = 1 end
        if mirror[KEY] ~= id then mirror[KEY] = id end
        return
    end
    local items = buildPool()
    if not items then
        warn("pool", "XixiBalance 2.0 or its weapon registry is unavailable. No claim recorded.")
        return
    end
    -- Draw without replacement in a private bag. Never mutate the shared pool.
    local count = 2 + ZombRand(3)
    local bag = {}
    for i = 1,#items do bag[i] = items[i] end
    for i = 1,count do
        local last = #bag
        local index = 1 + ZombRand(last)
        local name = bag[index]
        bag[index] = bag[last]
        bag[last] = nil
        local item = box:AddItem(name)
        if not item then
            warn(id .. "-add", "AddItem failed. Awarded " .. tostring(i-1) .. ".")
            return
        end
        -- Claim immediately after the first success, before any network callbacks.
        state[id] = i
        mirror[KEY] = id
        -- New stock is part of the engine's initial container response.
        -- A previously explored object instead needs a server delta.
        if sync then sendAddItemToContainer(box, item) end
    end
    print("[SQXixi] " .. id .. " awarded=" .. tostring(state[id]))
end

local function checkObject(obj, box, sync)
    if not state or not obj or not box then return end
    local square = obj:getSquare()
    if not square then return end
    local site = sites[square:getX()]
    if not site or site.y ~= square:getY() or square:getZ() ~= 0 then return end
    if site.haven and not havenEnabled then return end
    if busy[site.id] or not configured() or box:getType() ~= site.kind then return end
    if obj:getSpriteName() ~= site.sprite or obj:getContainer() ~= box then return end
    busy[site.id] = true
    local ok, err = pcall(award, obj, box, site, sync)
    busy[site.id] = nil
    if not ok then warn(site.id .. "-error", err) end
end

local function onFill(roomName, kind, box)
    if not relevant[kind] or not box then return end
    checkObject(box:getParent(), box, false)
end

local function onLoad(obj)
    if not state or not obj then return end
    local square = obj:getSquare()
    if not square or not sites[square:getX()] then return end
    local box = obj:getContainer()
    if box and box:isExplored() then checkObject(obj, box, true) end
end

local function onStarted()
    if not state then initialize() end
    if not configured() then return end
    local ok, items = pcall(buildPool)
    if not ok or not items then warn("startup", "Waiting for Xixi registry.") end
    -- Only check the target squares if they are already resident at startup.
    local cell = getCell()
    if not cell then return end
    for x, site in pairs(sites) do
        local sq = cell:getGridSquare(x, site.y, 0)
        if sq then
            local objects = sq:getObjects()
            for i=0,objects:size()-1 do
                local obj = objects:get(i)
                if obj:getSpriteName() == site.sprite then onLoad(obj) end
            end
        end
    end
end

Events.OnInitGlobalModData.Add(initialize)
Events.OnFillContainer.Add(onFill)
Events.OnServerStarted.Add(onStarted)
local registered = {}
for _, site in pairs(sites) do
    if not registered[site.sprite] then
        MapObjects.OnLoadWithSprite(site.sprite, onLoad, 172)
        registered[site.sprite] = true
    end
end
SQXixiHighRiskLootActive = true

