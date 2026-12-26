-- Kahlua integration. The runner supplies unmodified installed sources and sequence.
local modules, events = {}, {}
function require(name)
    if not sources[name] then return nil end
    if modules[name]==nil then
        modules[name] = assert(loadstring(sources[name],name))() or true
    end
    return modules[name]
end
function getActivatedMods()
    return {contains=function(_,id)return id=="ModernFirearmsSystem" or id=="GFL2Exilium" end}
end
function isClient() return sequence=="client" end
function isServer() return sequence=="server" end
function instanceof() return false end
function getPlayer() return nil end
ISInsertMagazine={} ISLoadBulletsInMagazine={} ISUnloadBulletsFromMagazine={}
local sourceKey="ZZ_GFL2ModernFirearmsSharedCompat"
function getModFileReader(id,path)
    if id~="GFL2Exilium" or path~="media/lua/shared/"..sourceKey..".lua" then return nil end
    local text,pos=sources[sourceKey],1
    if sequence=="changed" then text=text.." " end
    return { readLine=function()
        if pos>#text then return nil end
        local e=text:find("\n",pos,true) or #text+1
        local line=text:sub(pos,e-1)
        pos=e+1
        return line
    end, close=function()end }
end
Events=setmetatable({}, {__index=function(t,k)
    local r={};events[k]=r
    local e={Add=function(f) r[#r+1]=f end}
    t[k]=e
    return e
end})
local function fire(name,...)
    for _,f in ipairs(events[name] or {}) do f(...) end
end
require("Gun_Vars/EFK_Part_Stat_Set")
local raw=AWCWF_ApplyPartStats
local count=0
AWCWF_ApplyPartStats=function(p,w) count=count+1 return raw(p,w) end
local data={}
local function weapon(id)
    return {getFullType=function()return id end, IsWeapon=function()return true end,
        isRanged=function()return true end, getAllWeaponParts=function()return {size=function()return 0 end}end,
        getCriticalChance=function()return 31 end,getCriticalDamageMultiplier=function()return 2.5 end,
        setCriticalChance=function(self,n)self.crit=n end,setCriticalDamageMultiplier=function(self,n)self.factor=n end,
        getModData=function()return data end}
end
function instanceItem(id) return weapon(id) end
local core=require("SuQingMFSFirearmUpgrade/Core")
if sequence=="clientFirst" then core.installCriticalHook() end
local guard=require(sourceKey)
require("ZZ_GFL2ModernFirearmsCompat")
local before=AWCWF_ApplyPartStats
core.installCriticalHook()
local installed=AWCWF_ApplyPartStats
if sequence=="guardFirst" then assert(installed~=before,"upgrade hook inactive") end
if sequence=="changed" then assert(installed==before,"unverified file accepted") end
local ordinary,signature=weapon("Base.Glock17"),weapon("GFL2.NightRoaming")
assert(guard.isGfl2SignatureFirearm(signature) and not guard.isGfl2SignatureFirearm(ordinary))
fire("OnGameBoot")
fire("OnInitGlobalModData")
fire("OnGameStart")
fire("OnCreatePlayer",0,nil)
for i=1,1200 do
    fire("OnTick")
    fire("OnEquipPrimary",nil,nil)
    fire("OnWeaponSwing",nil,ordinary)
    core.installCriticalHook()
    guard.installSharedGuards()
    AWCWF_ApplyPartStats(nil,ordinary)
    AWCWF_ApplyPartStats(nil,signature)
    assert(count==i,"upstream calls "..tostring(count))
end
assert(ordinary.crit==31 and ordinary.factor==2.5)
assert(signature.crit==nil and signature.factor==nil)
if sequence=="guardFirst" then
    assert(AWCWF_ApplyPartStats==installed)
    local calls=0
    MFSDamageSandbox={Apply=function()calls=calls+1 end}
    for i=1,50 do
        guard.installSharedGuards()
        MFSDamageSandbox.Apply(signature)
        MFSDamageSandbox.Apply(ordinary)
        AWCWF_ApplyPartStats(nil,ordinary)
    end
    assert(calls==50 and count==1250)
end
return "PASS GFL2 0.8.7/MFS "..sequence.." 1200 lifecycle cycles, ordinary once, signature protected"
