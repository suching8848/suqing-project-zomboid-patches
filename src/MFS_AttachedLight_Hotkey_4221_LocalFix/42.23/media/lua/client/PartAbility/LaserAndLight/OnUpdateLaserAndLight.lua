-- OnUpdateLaserAndLight.lua
--
-- 42.21 里没有 Item:getLaser() / Item:getLight()（调用会直接 "Object tried to call nil"），
-- 激光 / 灯配件一律用 getWeaponPart("Laser") / getWeaponPart("Light") 取。
--
-- 本文件只负责：激光束（Hide_Beam）、电量消耗、悬浮提示。
-- 下挂枪灯的光源由 lua/client/WeaponAbility/WeaponLightgun.lua 控制：
-- 装着灯时按 F 开关，开着就亮（不再要求举枪瞄准），所以这里不再碰
-- setTorchCone / setLightDistance。
-- 原来的「普通 / 聚光 / 关闭」三档和 F 循环切换已移除。

local function HasPowerLaser(item)
    local modData = item:getModData().LaserBatteryReamin
    if not modData then
        modData = 100
        item:getModData().LaserBatteryReamin = modData
    end
    return modData > 0
end

local function GetLaserSet(laser)
    if not laser or not AWCWF_LaserAndGunLightSet then return nil end
    return AWCWF_LaserAndGunLightSet[laser:getType()]
end

local function LocalLaserUpdate(playerObj)
    local MainGun = playerObj:getPrimaryHandItem()
    if not MainGun or not instanceof(MainGun, "HandWeapon") or not MainGun:isRanged() then
        return
    end

    local Laser = MainGun:getWeaponPart("Laser")
    local LaserSet = GetLaserSet(Laser)
    if not LaserSet then return end

    local modData = MainGun:getModData().NowLightSet
    if not modData then
        modData = {
            Type = "LaserAndGunLight",
            IsLaserOn = false,
            IsGunLightOn = false
        }
    end
    local LightSet = modData.Type

    -- 42.21 里配件槽统一走 getWeaponPart，配件名没有生成 getHide_Beam 这种访问器。
    local LaserBeam = MainGun:getWeaponPart("Hide_Beam")
    if not LaserBeam and (LightSet == "LaserAndGunLight" or LightSet == "Laser") and HasPowerLaser(MainGun) then
        MainGun:setWeaponPart("Hide_Beam", instanceItem(LaserSet.Beam))
        modData.IsLaserOn = true
    elseif LaserBeam and (LightSet == "GunLight" or LightSet == "nil") then
        MainGun:setWeaponPart("Hide_Beam", nil)
        modData.IsLaserOn = false
    end
end

Events.OnPlayerUpdate.Add(LocalLaserUpdate)

local callback_ISToolTipInv_render = ISToolTipInv.render
local smallFontHeight = getTextManager():getFontHeight(UIFont.Small) + 5

local function drawText(self, data)
    local tooltipHeight = 5
    local tooltipWidth = self.tooltip:getWidth()
    for _, v in pairs(data) do

        tooltipWidth = math.max(tooltipWidth, getTextManager():MeasureStringX(UIFont.Small, v.desc) + 5)

        tooltipHeight = tooltipHeight + smallFontHeight
    end
    self:drawRect(0, -tooltipHeight, tooltipWidth, tooltipHeight, self.backgroundColor.a, self.backgroundColor.r,
        self.backgroundColor.g, self.backgroundColor.b)
    self:drawRectBorder(0, -tooltipHeight, tooltipWidth, tooltipHeight, self.borderColor.a, self.borderColor.r,
        self.borderColor.g, self.borderColor.b)
    local x = 5
    local y = -tooltipHeight + 5
    for _, v in pairs(data) do
        self:drawText(v.desc, x, y, 1, 1, 0, 1, UIFont.Small)
        y = y + smallFontHeight
    end
end

local function PowerDown()
    local playerObj = getPlayer()
    if not playerObj then
        return
    end
    local MainGun = playerObj:getPrimaryHandItem()
    if not MainGun or not instanceof(MainGun, "HandWeapon") or not MainGun:isRanged() then
        return
    end

    local Laser = MainGun:getWeaponPart("Laser")
    if Laser then
        local modData = MainGun:getModData().LaserBatteryReamin
        if not modData then
            modData = 100
            MainGun:getModData().LaserBatteryReamin = modData
        end
        if modData > 0 and IsLaserOn then
            MainGun:getModData().LaserBatteryReamin = round(modData - 0.1, 1)
        end
    end

    -- 枪灯的电量由引擎按配件脚本里的 UseDelta 自行消耗（和原版 Base.Torch 一致），
    -- 这里只把配件剩余电量同步到 modData，供拆/装电池菜单和提示显示用。
    local Light = MainGun:getWeaponPart("Light")
    if Light and Light.getCurrentUsesFloat then
        local uses = Light:getCurrentUsesFloat()
        if uses ~= nil then
            MainGun:getModData().LightBatteryReamin = math.floor(uses * 100)
        end
    end
end

Events.EveryOneMinute.Add(PowerDown)

-- 原版灯源用 item:getCurrentUsesFloat() 表示剩余电量（0~1），提示里换算成百分比。
local function GetLightUsesPercent(item)
    if item and item.getCurrentUsesFloat then
        local uses = item:getCurrentUsesFloat()
        if uses then return math.floor(uses * 100) .. "%" end
    end
    return "-"
end

function ISToolTipInv:render()
    callback_ISToolTipInv_render(self)
    local item = self.item
    if not item or not self.tooltip then return end
    local data = {}
    if instanceof(item, "WeaponPart") then
        if item:getPartType() == "Laser" then
            local modData = item:getModData().LaserBatteryReamin
            if not modData then
                modData = 100
                item:getModData().LaserBatteryReamin = modData
            end
            table.insert(data, {
                desc = getText("IGUI_Light_BatteryRemaining_Laser") .. modData
            })
        end
        if item:getPartType() == "Light" then
            table.insert(data, {
                desc = getText("IGUI_Light_CurrentLightSet_GunLight") .. GetLightUsesPercent(item)
            })
        end
        drawText(self, data)
    elseif instanceof(item, "HandWeapon") and item:isRanged() then
        local Laser = item:getWeaponPart("Laser")
        local Light = item:getWeaponPart("Light")
        if Laser then
            local modData = item:getModData().LaserBatteryReamin
            if not modData then
                modData = 100
            end
            table.insert(data, {
                desc = getText("IGUI_Light_BatteryRemaining_Laser") .. modData
            })
        end
        if Light then
            table.insert(data, {
                desc = getText("IGUI_Light_BatteryRemaining_GunLight") .. GetLightUsesPercent(Light)
            })
        end
        drawText(self, data)
    end
end
