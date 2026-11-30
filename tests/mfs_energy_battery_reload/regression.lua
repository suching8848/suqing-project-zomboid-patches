local checks = 0
local function check(success, reason)
    assert(success, reason)
    checks = checks + 1
end
local function list(items)
    return {size=function() return #items end, get=function(_, index) return items[index+1] end}
end
local function storage()
    local inv = {items={}, allowed=true, space=true}
    function inv:AddItem(item) self.items[#self.items+1]=item; item.container=self; return item end
    function inv:Remove(item)
        if self.failRemove then return end
        for i, candidate in ipairs(self.items) do
            if candidate == item then table.remove(self.items,i); item.container=nil; return end
        end
    end
    function inv:contains(item, recurse)
        for _, entry in ipairs(self.items) do
            if entry == item or (recurse and entry.inventory and entry.inventory:contains(item,true)) then return true end
        end
        return false
    end
    function inv:getItemsFromFullType(fullType)
        local result={}
        for _, item in ipairs(self.items) do
            if item:getFullType()==fullType then result[#result+1]=item end
        end
        return list(result)
    end
    local function flatten(inv, result)
        for _, entry in ipairs(inv.items) do
            result[#result+1] = entry
            if entry.inventory then flatten(entry.inventory,result) end
        end
    end
    function inv:getBestEvalArgRecurse(evaluate, compare, arg)
        local entries={}; flatten(self,entries)
        local best=nil
        for _, item in ipairs(entries) do
            if evaluate(item,arg) and (not best or compare(item,best)>0) then best=item end
        end
        return best
    end
    function inv:getCountTypeRecurse(fullType) return self:getItemsFromFullType(fullType):size() end
    function inv:isItemAllowed() return self.allowed end
    function inv:hasRoomFor() return self.space end
    function inv:setDrawDirty(value) self.dirty=value end
    return inv
end
local function item(name)
    local o={fullType=name}
    function o:getFullType() return self.fullType end
    function o:getType() return self.fullType:match("[^.]+$") end
    function o:getContainer() return self.container end
    function o:getCurrentUses() return self.uses end
    function o:getInventory() return self.inventory end
    return o
end
local function energy(name,count)
    local o=item(name)
    o.count=count
    function o:getAmmoType() return {getItemKey=function() return "Base.MaoMaoEnergyBullet" end} end
    function o:getMaxAmmo() return 100 end
    function o:getCurrentAmmoCount() return self.count end
    function o:setCurrentAmmoCount(value)
        if self.failWrite then self.failWrite=false; error("fixture write failed") end
        self.count=value
    end
    function o:setJobType(value) self.job=value end
    function o:setJobDelta(value) self.progress=value end
    function o:isRanged() return true end
    function o:getMagazineType() return "Base.MaoMaoDianLanZhuZuiMag" end
    function o:isContainsClip() return self.clip end
    function o:isRoundChambered() return self.chamber end
    function o:getBestMagazine() return nil end
    function o:isSharpenable() return false end
    return o
end
local function battery(uses)
    local b=item("Base.Battery"); b.uses=uses; return b
end
local function options(items)
    local c={options={}}
    function c:addOption(text, player, action, ...)
        self.options[#self.options+1]={text=text, player=player, action=action, args={...}}
    end
    Events.OnFillInventoryObjectContextMenu.fire(0,c,items)
    return c.options
end
local function fillSlice()
    for _, slice in ipairs(getPlayerRadialMenu(0).slices) do
        if slice.text and slice.text:find("IGUI_SuQingEnergyBattery_QuickFill",1,true) then return slice end
    end
end
local function show()
    getPlayerRadialMenu(0).visible=false
    TEST_CLOCK=1000
    Events.OnKeyStartPressed.fire(19)
    TEST_CLOCK=1505
    Events.OnKeyKeepPressed.fire(19)
    return fillSlice()
end
local function run(slice)
    slice.callback(unpack(slice.args))
    return ISTimedActionQueue.items[#ISTimedActionQueue.items]
end

local function cycle(action)
    action:start()
    if action.canceled then return false end
    action:animEvent("InsertBullet")
    action:animEvent("loadFinished")
    if action.loadFinished then action:update() end
    return not action.canceled
end

local inv=storage()
local gun=inv:AddItem(energy("Base.MaoMaoDianLanZhuZui",40))
gun.class,gun.clip,gun.chamber="HandWeapon",true,true
local device=inv:AddItem(item("Base.cat_AutoReload")); device.inventory=storage()
local spare=inv:AddItem(energy("Base.MaoMaoDianLanZhuZuiMag",15))
local ready=inv:AddItem(battery(130))
local flat=device.inventory:AddItem(battery(0))
TEST_PLAYER={
    getInventory=function() return inv end,
    getPrimaryHandItem=function() return gun end,
    getWornItem=function(self) return self.worn end,
    getPlayerNum=function() return 0 end,
    isDead=function() return false end,
    isTimedActionInstant=function() return false end,
    setVariable=function() end,
    getPerkLevel=function() return 0 end,
}
Events.OnGameStart.fire()
check(not show(), "loose battery does not feed the automatic loader")
check(#getPlayerRadialMenu(0).slices==3, "the native wheel retains its original slices")
local store=options({ready})[1]
check(store and store.text=="ContextMenu_SuQingEnergyBattery_Store", "battery storage option visible")
store.action(store.player,unpack(store.args))
local transfer=ISTimedActionQueue.items[#ISTimedActionQueue.items]
check(transfer.item==ready and transfer.target==device.inventory and transfer.source==inv,
    "the storage shortcut uses the native transfer action")
inv:Remove(ready); device.inventory:AddItem(ready)

local bag=inv:AddItem(item("Base.Bag")); bag.inventory=storage()
local fullest=bag.inventory:AddItem(energy("Base.MaoMaoDianLanZhuZuiMag",83))
local slice=show()
check(slice and #getPlayerRadialMenu(0).slices==4, "holding R adds one wrapped native menu slice")
local action=run(slice)
check(action.magazine==fullest and TEST_PLAYER.transferred==fullest and action:isValid(),
    "the fullest eligible spare is selected and brought to main inventory as in vanilla")
action:start()
check(action.anim==CharacterActionAnims.InsertBullets and action.right=="GunMagazine"
    and TEST_PLAYER.reloadSpeed and action.ammoCount==17, "native magazine animation and reload speed")
action:stop()
check(fullest.count==83 and device.inventory:contains(ready), "cancellation leaves both items alone")
action=run(show())
check(cycle(action) and action.completed and fullest.count==100, "one native animation cycle fills the magazine")
check(gun.count==40 and gun.chamber and spare.count==15, "inserted magazine, chamber, and other spare unchanged")
check(not device.inventory:contains(ready) and device.inventory:contains(flat) and TEST_PLAYER.xp==4,
    "one charged battery and the normal one-cycle reload XP")
action:animEvent("InsertBullet")
check(fullest.count==100 and TEST_PLAYER.xp==4 and not show(), "repeated events do not grant rounds or XP")

local charged=device.inventory:AddItem(battery(130))
check(not options({fullest})[1], "full magazines cannot spend a battery")
local opt=options({fullest,spare})[1]
check(opt and opt.args[1]==spare, "right-click stack finds a magazine with room")
local function rightClick()
    opt.action(opt.player,unpack(opt.args))
    return ISTimedActionQueue.items[#ISTimedActionQueue.items]
end
spare.failWrite=true
check(not cycle(rightClick()) and spare.count==15 and device.inventory:contains(charged),
    "failed fill restores the original battery")
device.inventory.failRemove=true
check(not cycle(rightClick()) and spare.count==15 and device.inventory:contains(charged),
    "failed debit cannot grant rounds")
device.inventory.failRemove=false

action=rightClick(); action:start()
device.inventory:Remove(charged); action:animEvent("InsertBullet")
check(spare.count==15, "moving the battery away before the insertion does not grant rounds")
device.inventory:AddItem(charged)
check(cycle(rightClick()) and spare.count==100 and inv.dirty, "context fill marks inventory dirty")

local worn=inv:AddItem(item("Base.cat_AutoReload")); worn.inventory=storage()
TEST_PLAYER.worn=worn
local preferred=worn.inventory:AddItem(battery(10))
check(not show() and gun.count==40 and worn.inventory:contains(preferred),
    "if only the inserted magazine has room, R does not consume a battery")
gun.clip=false
spare.count=0
action=run(show())
check(action.magazine==spare and cycle(action) and spare.count==100
    and not worn.inventory:contains(preferred), "when ejected, a carried magazine can use the worn device")
spare.count=0
device.inventory:AddItem(battery(1))
gun.fullType="Base.OrdinaryRifle"
check(not show() and #getPlayerRadialMenu(0).slices==3, "ordinary firearms preserve the original wheel")
gun.fullType="Base.MaoMaoDianLanZhuZui"
TEST_CLIENT=true
check(not show() and #options({spare})==0, "multiplayer client leaves stock paths alone")
TEST_CLIENT=false
return "PASS " .. checks .. " battery and native reload-wheel checks"
