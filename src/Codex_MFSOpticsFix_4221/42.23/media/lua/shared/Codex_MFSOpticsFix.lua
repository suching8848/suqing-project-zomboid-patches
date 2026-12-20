-- Fix only audited MFS non-sight attachments with erroneous base:optics.
-- Script tags are shared by existing/new WeaponPart instances.
local candidates = {
    { "Base.AmmoStraps", "Sling" },
    { "Base.ChokeTubeFull", "Canon" },
    { "Base.ChokeTubeImproved", "Canon" },
    { "Base.GunLight", "Canon" },
    { "Base.Laser", "Canon" },
    { "Base.RecoilPad", "RecoilPad" },
    { "Gunpart.AFG_Blk", "Grip" },
    { "Gunpart.SE-5Grip", "Grip" },
    { "Gunpart.ASh-12_Grip", "Grip" },
    { "Gunpart.AK12Stock", "Stock" },
    { "Gunpart.AKSStock", "Stock" },
    { "Gunpart.AmmoPD", "L_Scope" },
    { "Gunpart.AmmoShellDish_cat", "Sling" },
    { "Gunpart.AmmoStraps_cat", "Sling" },
    { "Gunpart.ArmytekPredator_Bottom", "Light" },
    { "Gunpart.ArmytekPredator_Bottom1", "Light" },
    { "Gunpart.ArmytekPredator_Bottom2", "Light" },
    { "Gunpart.ArmytekPredator_Bottom3", "Light" },
    { "Gunpart.CobraGrip", "Grip" },
    { "Gunpart.CombatOps_Stock_blk", "Stock" },
    { "Gunpart.DBAL77Laser_cat", "Laser" },
    { "Gunpart.DBAL_9021_Bottom", "Laser" },
    { "Gunpart.Flamethrower", "Stool" },
    { "Gunpart.G33_cat", "R_Scope" },
    { "Gunpart.GP25_cat", "Stool" },
    { "Gunpart.Harris_Open", "Stool" },
    { "Gunpart.Harris_Open1", "Stool" },
    { "Gunpart.HeartbeatSensor", "L_Scope" },
    { "Gunpart.HeartbeatSensorPlus", "L_Scope" },
    { "Gunpart.HeraCQR_Grip", "Grip" },
    { "Gunpart.HeraCQR_Stock", "Stock" },
    { "Gunpart.M203_cat", "Stool" },
    { "Gunpart.M320_cat", "Stool" },
    { "Gunpart.M28_cat", "Stool" },
    { "Gunpart.MagpulStock", "Stock" },
    { "Gunpart.Misc_13", "Misc" },
    { "Gunpart.Misc_WTigerTw", "Misc" },
    { "Gunpart.Misc_baizhi", "Misc" },
    { "Gunpart.Misc_cat", "Misc" },
    { "Gunpart.Misc_es", "Misc" },
    { "Gunpart.Misc_maosha", "Misc" },
    { "Gunpart.Misc_nannan", "Misc" },
    { "Gunpart.Misc_subieli", "Misc" },
    { "Gunpart.Misc_zhizi", "Misc" },
    { "Gunpart.Mk18Stock", "Stock" },
    { "Gunpart.PEQ_cat", "Laser" },
    { "Gunpart.QT_F93", "Stock" },
    { "Gunpart.QT_Gen3", "Stock" },
    { "Gunpart.QT_LDT416", "Stock" },
    { "Gunpart.QT_lugerP80", "Stock" },
    { "Gunpart.QT_sr", "Stock" },
    { "Gunpart.Recoilpad_cat", "Recoilpad" },
    { "Gunpart.Sling_cat", "Sling" },
    { "Gunpart.ThermalImaging_cat", "L_Scope" },
    { "Gunpart.TroyM7_Blk", "Stock" },
    { "Gunpart.TshiftGrip", "Grip" },
    { "Gunpart.ViperStock", "Stock" },
    { "Gunpart.VltorEmod_Blk_Stock", "Stock" },
    { "Gunpart.WB_SST", "Grip" },
    { "Gunpart.WB_xie", "Grip" },
    { "Gunpart.ar15Stock", "Stock" },
    { "Gunpart.ar15_ddStock", "Stock" },
    { "Gunpart.leupold", "R_Scope" },
    { "Gunpart.AN94_cat_Skin1", "Skin" },
    { "Gunpart.C96_cat_Skin1", "Skin" },
    { "Gunpart.G18_cat_Skin1", "Skin" },
    { "Gunpart.HK416D_cat_Skin1", "Skin" },
    { "Gunpart.HK416_cat_Skin1", "Skin" },
    { "Gunpart.M1887_cat_Skin1", "Skin" },
    { "Gunpart.M7_cat_Skin1", "Skin" },
    { "Gunpart.M9A4_cat_Skin1", "Skin" },
    { "Gunpart.M9A4_cat_Skin2", "Skin" },
    { "Gunpart.P90_cat_Skin1", "Skin" },
    { "Gunpart.QBU191_cat_Skin1", "Skin" },
    { "Gunpart.QBZ191_cat_Skin1", "Skin" },
    { "Gunpart.UTS15_cat_Skin1", "Skin" },
}
local slots = {}
for _, pair in ipairs(candidates) do slots[pair[1]] = pair[2] end

local optics
local reported = false
local function wrongPart(part)
    return part and instanceof(part, "WeaponPart")
        and slots[part:getFullType()] ~= nil
        and slots[part:getFullType()] == part:getPartType()
        and part:getMinSightRange() == 0 and part:getMaxSightRange() == 0
end

-- Do not trust a previous boot. Some mod/script reloads restore the shared tag.
local function apply()
    local manager = getScriptManager()
    if not manager then return end
    optics = ItemTag.get(ResourceLocation.of("base:optics"))
    if not optics then return end
    local fixed, skipped = 0, 0
    for _, pair in ipairs(candidates) do
        local id = pair[1]
        local script = manager:getItem(id)
        local tags = script and script:getTags()
        if not tags then
            skipped = skipped + 1
        elseif tags:contains(optics) then
            if wrongPart(instanceItem(id)) then tags:remove(optics) end
            if tags:contains(optics) then
                skipped = skipped + 1
                if not reported then print("[MFSCorrectOptics] unchanged " .. id) end
            else
                fixed = fixed + 1
            end
        end
    end
    if fixed > 0 or not reported then
        print("[MFSCorrectOptics] v1.0.3 checked=" .. #candidates .. " fixed=" .. fixed .. " skipped=" .. skipped)
    end
    reported = true
end
apply()
Events.OnGameBoot.Add(apply)
Events.OnInitGlobalModData.Add(apply)

-- The held-weapon check is single-player only. Do not alter network selection.
if isServer() or isClient() then return end

-- A real primary needs its native tag and usable range. Other mods may
-- select a different sight deliberately. Never replace a valid selection.
local function primary(scope)
    if not (scope and scope:getPartType() == "Scope" and scope:getMaxSightRange() > 0) then return nil end
    local script = scope:getScriptItem()
    if script and optics and script:getTags():contains(optics) then return scope end
    return nil
end

local function hasAffectedPart(weapon)
    local parts = weapon:getAllWeaponParts()
    for i=0,parts:size()-1 do
        if wrongPart(parts:get(i)) then return true end
    end
    return false
end

local budget = 18
local function trace(player, weapon, event, old, selected, scope)
    if budget <= 0 then return end
    budget = budget - 1
    local function label(part)
        if not part then return "-" end
        return part:getFullType() .. "(" .. part:getMinSightRange() .. "," .. part:getMaxSightRange() .. ")"
    end
    print("[MFSCorrectOptics/SP] " .. event .. " " .. weapon:getFullType()
        .. " prev=" .. label(old) .. " active=" .. label(selected) .. " scope=" .. label(scope)
        .. " base=" .. weapon:getMinSightRange() .. "," .. weapon:getMaxSightRange()
        .. " hit=" .. weapon:getHitChance() .. " aimDelay=" .. player:getAimingDelay()
        .. " recoil=" .. player:getRecoilDelay())
end

local function check(player, weapon, event)
    if not (weapon and instanceof(weapon,"HandWeapon") and weapon:isRanged()) then return end
    local current = weapon:getActiveSight()
    local scope = weapon:getWeaponPart("Scope")
    local selected = current
    if wrongPart(current) then
        -- The engine caches this pointer when a part is attached. Removing its
        -- tag does not invalidate the pointer on an already assembled weapon.
        local script = current:getScriptItem()
        if script and optics then
            local tags = script:getTags()
            if tags:contains(optics) then tags:remove(optics) end
        end
        selected = primary(scope)
    elseif not current and scope and hasAffectedPart(weapon) then
        -- Clearing the selected attachment leaves activeSight null even
        -- if a valid Scope was attached second.
        selected = primary(scope)
    end
    if selected ~= current then
        weapon:setActiveSight(selected)
        event = "repair-" .. event
    elseif event == "poll" then
        return
    end
    trace(player,weapon,event,current,selected,scope)
end

local function localAlive(player)
    return player and instanceof(player, "IsoPlayer") and player:isLocalPlayer() and not player:isDead()
end
local function equip(player, item)
    if localAlive(player) then check(player,item,"equip") end
end
local function swing(player, weapon)
    if localAlive(player) and player:getPrimaryHandItem() == weapon then check(player,weapon,"swing") end
end
local states = setmetatable({}, {__mode="k"})
local function update(player)
    if not localAlive(player) then return end
    local state = states[player]
    if not player:isAiming() then
        if state then state.weapon = nil end
        return
    end
    if not state then state = {}; states[player] = state end
    local w = player:getPrimaryHandItem()
    if w ~= state.weapon then
        state.weapon = w
        state.ticks = 0
        check(player,w,"aim")
    elseif w then
        state.ticks = state.ticks + 1
        if state.ticks % 12 == 0 then
            check(player,w,state.ticks == 48 and "held" or "poll")
        end
    end
end
Events.OnGameStart.Add(apply)
Events.OnEquipPrimary.Add(equip)
Events.OnWeaponSwing.Add(swing)
Events.OnPlayerUpdate.Add(update)
