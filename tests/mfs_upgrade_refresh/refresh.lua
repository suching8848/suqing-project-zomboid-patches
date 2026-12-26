-- Run in the original fixture. These are the unmodified GFL2 modules, loaded
-- with the same require table as the installed patch and the MFS panel reader.
local core = require("SuQingMFSFirearmUpgrade/Core")
local f = MFSUpgradeFixture
local id, key = "GFL2.NightRoaming", "SuQingMFSFirearmUpgrade"
local originalInstance = instanceItem
local function make()
    local item = f.newWeapon(id)
    item.baseMin, item.baseMax, item.baseRange = 2.4000000953674316, 3.4000000953674316, 92
    item.baseSoundRadius, item.critChance, item.critMultiplier = 138, 56, 6.25
    function item:getWeaponPart() return nil end
    return item
end
function instanceItem(name)
    if name == id then return make() end
    return originalInstance(name)
end
function getActivatedMods()
    return {contains = function(_, name)
        return name == "GFL2Exilium" or name == "ModernFirearmsSystem"
    end}
end
Events = {}
local badSource = true
function getModFileReader(mod, path)
    local texts = {
        ["media/lua/shared/GFL2WeaponBalance.lua"] = sources.GFL2WeaponBalance,
        ["media/lua/shared/GFL2WeaponAttachments.lua"] = sources.GFL2WeaponAttachments,
        ["media/lua/shared/Gun_Vars/EFK_Part_Stat_Set.lua"] = sources.Stats,
        ["media/lua/client/WeaponAbility/CustomGunShotSound.lua"] = sources.MFS,
    }
    local text, pos = assert(texts[path]), 1
    if badSource then text = "different" end
    return {
        readLine = function()
            if pos > #text then return nil end
            local last = text:find("\n", pos, true) or (#text + 1)
            local res = text:sub(pos, last - 1)
            pos = last + 1
            return res
        end,
        close = function() end,
    }
end
local g = require("GFL2WeaponBalance")
local function boot() assert(loadstring(sources.SuQingUpgradeRefresh, "refresh client"))() end
local original = g.applyWeapon
boot()
assert(g.applyWeapon == original, "unverified source must not install")
badSource = false
local player, inventory = f.new(30, 21)
local item = inventory:AddItem(make())
local function panel(obj)
    local function read(k) return getCurrentStatDisplay(obj,"IGUI_WeaponUI_" .. k,0) end
    return read("Sound").." / "..read("CriticalChance").." / "..read("CritDmg")
end
local function seed(obj, level, special)
    local bonus = level / 10
    if special then bonus = bonus + (1 + bonus) end
    obj.md[key] = {version=2, fullType=id, level=level, baseMinDamage=obj.baseMin,
        baseMaxDamage=obj.baseMax, baseMaxRange=obj.baseRange, gfl2=special,
        minDelta=obj.baseMin * bonus, maxDelta=obj.baseMax * bonus}
end
seed(item, 5, true)
local state = item.md[key]
assert(original(item, 6, true))
local before = panel(item)
assert(before == "138 / 56.67% / 7.58x", before)
local rawMin, rawMax, rawRange, rawHit = item.min, item.max, item.range, item.hitChance
assert(not original(item, 6, false))
boot()
local hook = g.applyWeapon
assert(hook ~= original and g.suqingRefresh0142)
boot()
assert(g.applyWeapon == hook)
-- No changed flag, but the old save already contains raw values.
assert(not hook(item, 6, false))
local after = panel(item)
assert(after == "35 / 156% / 12.50x", after)
local function check()
    assert(panel(item) == after and item.md[key] == state)
    f.close(item.min, rawMin + state.minDelta)
    f.close(item.max, rawMax + state.maxDelta)
    f.close(item.range, rawRange + item.baseRange * 0.875)
    assert(item.hitChance == rawHit + 50 and item.md.MFS == "keep")
end
check()
for i=1,180 do
    if i % 3 == 0 then AWCWF_ApplyPartStats(player, item) end
    hook(item, 6, i % 2 == 0)
    check()
end
-- No replacement of unrelated external offsets on an ordinary refresh.
item.range = item.range + 7
hook(item)
f.close(item.range, rawRange + item.baseRange * 0.875 + 7)
hook(item, 6, true)
check()
local originalClient = isClient
isClient = function() return true end
hook(item,6,true)
assert(panel(item) == before and item.max == rawMax)
isClient = originalClient
hook(item)
check()
assert(core.commit(player,item,"reset",5))
assert(not item.md[key])
hook(item,6,true)
assert(item.max == rawMax and item.range == rawRange and item.hitChance == rawHit and panel(item) == before)
for level = 0,5 do
    for branch = 1,2 do
        local special = branch == 1 or nil
        local o = make()
        if level > 0 or special then seed(o, level, special) end
        for cal = 0,6 do
            local st = g.previewStats(id,cal,nil)
            hook(o,cal,true)
            hook(o,cal,false)
            f.close(o.max, st.maxD + (o.md[key] and o.md[key].maxDelta or 0))
            assert(o.hitChance == st.hit + (special and 50 or 0))
            if level > 0 or special then
                assert(o.soundRadius == core.getNoiseRadius(o))
            else assert(o.soundRadius == st.soundRadius) end
        end
    end
end
local invalid = make()
seed(invalid,5,true)
invalid.md[key].version = 77
hook(invalid,6,true)
assert(panel(invalid)==before and invalid.max==rawMax)
assert(not hook(f.newWeapon(),6,true))
-- A failed bridge must finish using the same absolute targets, never add twice.
seed(item,5,true)
original(item,6,true)
local calls = 0
core.afterGflRefresh(item,g,require("GFL2WeaponAttachments"),{
    publish=function(o, saved, target)
        assert(saved == item.md[key])
        calls = calls + 1
        o:setMinDamage(target.lo)
        error("partial bridge failure")
    end})
assert(calls==1 and panel(item)==after)
f.close(item.min,rawMin+item.md[key].minDelta)
f.close(item.max,rawMax+item.md[key].maxDelta)
local onStart, onMenu
Events.OnGameStart = {Add=function(fn) onStart=fn end}
Events.OnMainMenuEnter = {Add=function(fn) onMenu=fn end}
g.applyWeapon, g.suqingRefresh0142 = original, nil
local entered, left, published = 0,0,0
SuQingUpgradeRefreshBridge = {
    enter=function() entered=entered+1 return true end,
    leave=function() left=left+1 end,
    publish=function(o,s,t)
        published=published+1
        assert(s==o.md[key])
        o:setSoundRadius(111)
        return true
    end,
}
boot()
assert(entered==1)
onMenu()
assert(left==1)
g.applyWeapon(item,6,true)
assert(published==0 and panel(item)==after)
onStart()
g.applyWeapon(item,6,true)
assert(entered==2 and published==1 and item.soundRadius==111, "two backends wrote")
print("REFRESH PASS " .. before .. " -> " .. after .. " | 180 mixed calls, 84 tier/calibration cases, reset, guards, fallback")
