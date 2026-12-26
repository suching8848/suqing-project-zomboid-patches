-- Actual upstream 0.8.8 results for NightRoaming at calibration 6.
do
    local bare = {multiplier=1,minD=3.15392,maxD=4.36128,rng=100.9008,hit=92,crit=56.672,critM=7.5768,soundRadius=138}
    local muzzle = {multiplier=1,minD=3.5954688,maxD=4.9718592,rng=112.9008,hit=100,crit=65.672,critM=7.8768,soundRadius=29}
    local oldInfo, savedBridge = getModInfoByID, SuQingUpgradeRefreshBridge
    function getModInfoByID() return {getModVersion=function() return "0.8.8" end} end
    local receive, live
    SuQingUpgradeRefreshBridge = {
        enter=function() return true end, leave=function() end,
        listen=function(fn) receive=fn return true end,
        stats=function() return live end,
        publish=function(o,s,t)
            assert(s == o.md[key])
            o:setMinDamage(t.lo)
            o:setMaxDamage(t.hi)
            o:setMaxRange(t.range)
            o:setHitChance(t.hit)
            o:setCriticalChance(t.chance)
            o:setCriticalDamageMultiplier(t.factor)
            o:setSoundRadius(t.radius)
            return true
        end
    }
    boot()
    onStart()
    local weapon = make()
    seed(weapon,5,true)
    local saved = weapon.md[key]
    weapon.md.GFL2BalanceBase,weapon.md.GFL2BalanceMult=9,1
    for i=1,180 do
        if i%2 == 0 then live=bare else live=muzzle end
        weapon.min,weapon.max,weapon.range,weapon.hitChance=live.minD,live.maxD,live.rng,live.hit
        for rep=1,3 do
            assert(receive(weapon,live),"preview callback")
            if rep==2 then AWCWF_ApplyPartStats(player,weapon) end
            f.close(weapon.max,live.maxD+saved.maxDelta)
            f.close(weapon.min,live.minD+saved.minDelta)
            f.close(weapon.range,live.rng+80.5)
            f.close(weapon:getCriticalChance(),live.crit+100)
            f.close(weapon:getCriticalDamageMultiplier(),live.critM*2)
            assert(weapon.hitChance==live.hit+50)
            assert(weapon.soundRadius==math.floor(live.soundRadius*0.25+0.5))
            assert(weapon.md[key]==saved)
        end
    end
    weapon.md.GFL2BalanceMult=0.5
    assert(not receive(weapon,live))
    weapon.md.GFL2BalanceMult=1
    weapon.md[key]=nil
    assert(not receive(weapon,live))
    onMenu()
    assert(not receive(weapon,live))
    SuQingUpgradeRefreshBridge,getModInfoByID=savedBridge,oldInfo
    print("STACK PASS 180 changes, 540 calls, MFS resync, multiplier mismatch, no state, menu")
end
