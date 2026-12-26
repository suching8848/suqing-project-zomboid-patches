"""Build the 42.23.0 tooltip from the original MoreItemInformation file. No installation."""
from pathlib import Path
import hashlib,sys
source,target=map(Path,sys.argv[1:])
raw=source.read_bytes()
if hashlib.sha256(raw).hexdigest()!='4f23f4fbc23adcd6499343da937c74a5e2546b90010fa9e34847f89cdb425555':
    raise SystemExit('MoreItemInformation changed. Recheck the input and renderer before rebuilding.')
s=raw.decode('utf-8-sig').replace('\r\n','\n')
def change(before,after):
    global s
    if s.count(before)!=1:raise ValueError(before)
    s=s.replace(before,after)
change('        if getTextManager():MeasureStringX(font, INFO.TextVal[count]) + getTextManager():MeasureStringX(font, INFO.Text[count]) + 7 > width then\n            newWidth = getTextManager():MeasureStringX(font, INFO.TextVal[count]) + getTextManager():MeasureStringX(font, INFO.Text[count]) + 21\n','        local label = tostring(INFO.Text[count] or "")\n        local value = tostring(INFO.TextVal[count] or "")\n        local rowWidth = getTextManager():MeasureStringX(font, value) + getTextManager():MeasureStringX(font, label)\n        if rowWidth + 7 > width then\n            newWidth = rowWidth + 21\n')
change('            self.tooltip:DrawText(font, INFO.Text[count], 7, height - 3, INFO.TextR[count], INFO.TextG[count], INFO.TextB[count], 1)\n            self.tooltip:DrawText(font, INFO.TextVal[count], newWidth - getTextManager():MeasureStringX(font, INFO.TextVal[count]) - 7, height - 3, INFO.TextValR[count], INFO.TextValG[count], INFO.TextValB[count], 1)\n','            local label = tostring(INFO.Text[count] or "")\n            local value = tostring(INFO.TextVal[count] or "")\n            self.tooltip:DrawText(font, label, 7, height - 3, INFO.TextR[count], INFO.TextG[count], INFO.TextB[count], 1)\n            self.tooltip:DrawText(font, value, newWidth - getTextManager():MeasureStringX(font, value) - 7, height - 3, INFO.TextValR[count], INFO.TextValG[count], INFO.TextValB[count], 1)\n')
bridge="""-- SuQingMoreItemInfoText_4222 1.2.2. Keep one owner of the shared INFO rows.
local function sqHasDetails()
    return type(XH_MII) == "table" and type(XH_MII.renderTick) == "number"
        and type(INFO) == "table" and type(INFO.SetItemInfo) == "function"
        and type(ISFS) == "table" and type(ISFS.SetWeaponInfo) == "function"
end

-- SuCombination and XingHe measure before the vanilla draw. Compose their
-- rectangles at the one background pass where the current item is measured.
local armorConfig, members
local function sqArmor(self)
    if not ISToolTipInv._suArmorSetOriginalRender or not self.tooltip or not self.item.getType then return end
    local sys = ArmorSetSystemInstance
    local sets = sys and sys.config and sys.config.armorSets
    if type(sets) ~= "table" then return end
    if armorConfig ~= sets then
        armorConfig, members = sets, {}
        for _, cfg in pairs(sets) do
            if cfg and cfg.items then
                for i=1,#cfg.items do members[cfg.items[i]]=true end
            end
        end
    end
    return members[self.item:getType()]
end

local function sqMeasure(self)
    local t = self.tooltip
    local font = getCore():getOptionTooltipFont()
    if self.__sqMeasured == self.item and self.__sqFont == font then return end
    if not t.setMeasureOnly or not self.item.DoTooltip then return end
    if self.item.getVisual and self.item.getCategory and self.item:getCategory() == "Clothing" and not self.item:getVisual() then return end
    t:setWidth(50)
    t:setMeasureOnly(true)
    local ok = pcall(self.item.DoTooltip, self.item, t)
    t:setMeasureOnly(false)
    if ok then self.__sqMeasured, self.__sqFont = self.item, font end
end

local function sqLayout(self, w, h, pass)
    local before, start, border = pass.before, pass.start, pass.border
    local data = self._armorSetData
    local cfg = data and data.cfg
    if not self._armorSetOldSetHeight or not cfg or not cfg.thresholds or not cfg.effectKeys then return w,h end
    local t, core = self.tooltip, getCore()
    local font, tm = UIFont[core:getOptionTooltipFont()], getTextManager()
    if not font or not tm then return w,h end
    local line = t:getLineSpacing()
    local fresh = XH_MII.lastSnapshot
    local extra = 0
    if fresh and fresh ~= before and fresh.item == self.item and fresh.rows then
        extra = #fresh.rows * line
        if fresh.style == 1 then
            for i=1,#fresh.rows do if fresh.rows[i].bar then extra=extra+8 end end
        end
    end
    -- XingHe 2026-12-22 draws live rows without publishing lastSnapshot.
    -- Only the active detail renderer installs its per-draw position clamp.
    -- A declined item can leave INFO.Text pointing to the previous tooltip.
    if extra == 0 and self.__xhRenderTick == XH_MII.renderTick and self.setY ~= pass.setY then
        if self._armorSetOldDrawRectBorder ~= border then
            -- The inner armor wrapper measured the already expanded tooltip.
            extra = math.max(0, self._armorSetBaseHeight - start)
        elseif type(INFO.Text) == "table" and (not ISFS.Text or #ISFS.Text == 0) then
            extra = #INFO.Text * line
            local opts = XingHeCombinedDisplay and XingHeCombinedDisplay.Options
            local value = XH_MII.optionValue and XH_MII.optionValue("ProgressBarStyle", (opts and opts.ProgressBarStyle) or 2)
            if tonumber(value) == 1 and INFO.Bars then
                for i=1,#INFO.Text do if INFO.Bars[i] then extra=extra+8 end end
            end
        end
    end
    local count = data.count
    local text = {"◆ "..getText("Tooltip_ArmorSetHeader")..getText(cfg.nameKey).." ["..tostring(count).."]"}
    local suffix = getText("Tooltip_ArmorSetPieces")
    for i=1,#cfg.thresholds do
        local n = cfg.thresholds[i]
        text[i+1] = (count>=n and "★ " or "◇ ")..n..suffix..getText(cfg.effectKeys[n])
    end
    local width = math.max(w, t:getWidth())
    for i=1,#text do width=math.max(width,tm:MeasureStringX(font,text[i])+14) end
    local y0 = math.max(start, t:getHeight()) + extra + 4
    local height = y0 + line * #text + 3
    local reverse = extra>0 and self._armorSetOldDrawRectBorder ~= border
        and self._armorSetBaseHeight >= start + extra
    self._armorSetBaseHeight, self._armorSetNewHeight = y0, height
    if reverse then
        -- If the armor wrapper is inner, it calls the class border directly.
        -- Keep XingHe's captured border (including bars) and draw only the set here.
        local details = self._armorSetOldDrawRectBorder
        self.drawRectBorder = function(panel, ...)
            details(panel, ...)
            t:DrawText(font, text[1], 5, y0, 1, 0.84, 0, 1)
            for i=1,#cfg.thresholds do
                local active = count >= cfg.thresholds[i]
                local rg = active and 0 or 0.6
                t:DrawText(font, text[i+1], 5, y0+i*line, rg, active and 1 or 0.6, rg, 1)
            end
        end
    end
    local x = math.max(0,math.min(self:getX(),core:getScreenWidth()-width-8))
    local y = math.max(0,math.min(self:getY(),core:getScreenHeight()-height-8))
    ISToolTipInv.setWidth(self,width)
    ISToolTipInv.setHeight(self,height)
    ISToolTipInv.setX(self,x)
    ISToolTipInv.setY(self,y)
    t:setX(x)
    t:setY(y)
    return width,height
end

local function sqBackground(self, x, y, w, h, ...)
    local pass = self.__sqArmor
    if pass and not pass.used and x==0 and y==0 and w==self.width and h==self.height and self._armorSetOldSetHeight then
        pass.used = true
        local ok, width, height = pcall(sqLayout,self,w,h,pass)
        if ok then w,h=width,height
        elseif not ISToolTipInv.__sqLayoutError then
            ISToolTipInv.__sqLayoutError=true
            print("[SuQingMoreItemInfoText_4222] armor layout fallback "..tostring(width))
        end
    end
    return pass.draw(self,x,y,w,h,...)
end

-- MFS paints WeaponPart cards directly. It never calls DoTooltip, so the
-- height written by XingHe would become the next frame's input. Measure the
-- extra rows from a small fixed inset and merge them with the actual card
-- at its first background draw. Do not cache the item or its screen position.
local partInset = 4
local function sqPartBorder(self, x, y, w, h, ...)
    local p = self.__sqPart
    if p.width and x == 0 and y == 0 then w, h = p.width, p.height end
    return p.border(self, x, y, w, h, ...)
end

local function sqPartBackground(self, x, y, w, h, ...)
    local p = self.__sqPart
    if not p.width and x == 0 and y == 0 and self.drawRectBorder ~= sqPartBorder then
        local t = p.inner
        local extra = math.max(0, t:getHeight() - partInset)
        local core = getCore()
        local sw, sh = core:getScreenWidth(), core:getScreenHeight()
        local mx, my = getMouseX(), getMouseY()
        local gap = 24
        local width = math.max(w, t:getWidth())
        local height = h + extra
        -- Follow MFS's roomier side, including when the detail column is wider.
        local left, right = mx - gap, sw - mx - gap
        local px, py = mx + gap, my + gap
        if left >= width and (left >= right or right < width) then
            px = left - width
        elseif right < width and my - gap >= height and sh - py < height then
            py = my - gap - height
        end
        px = math.max(0, math.min(px, sw - width - 1))
        py = math.max(0, math.min(py, sh - height - 1))
        p.width, p.height = width, height
        p.setWidth(self, width)
        p.setHeight(self, height)
        p.setX(self, px)
        p.setY(self, py)
        -- XingHe draws the rows relative to the inner origin during the
        -- border call. The custom title and part stats use the outer origin.
        t:setX(px)
        t:setY(py + h - partInset)
        w, h = width, height
    end
    return p.draw(self, x, y, w, h, ...)
end

local function sqPartRender(self, previous, ...)
    local t = self.tooltip
    local p = {inner=t, draw=self.drawRect, border=self.drawRectBorder,
        setWidth=self.setWidth, setHeight=self.setHeight, setX=self.setX, setY=self.setY}
    local draw, border = rawget(self, "drawRect"), rawget(self, "drawRectBorder")
    local w, h = t:getWidth(), t:getHeight()
    t:setWidth(1)
    t:setHeight(partInset)
    self.__sqPart, self.drawRect, self.drawRectBorder = p, sqPartBackground, sqPartBorder
    local ok, result = pcall(previous, self, ...)
    self.drawRect, self.drawRectBorder, self.__sqPart = draw, border, nil
    t:setWidth(w)
    t:setHeight(h)
    t:setX(self:getX())
    t:setY(self:getY())
    self.__sqItemDrawing120 = nil
    if not ok then error(result) end
    return result
end

local function sqInstall()
    if not sqHasDetails() or not ISToolTipInv then return end
    -- Both options scripts assign INFO.Options. Resolve the group after both finish.
    if PZAPI and PZAPI.ModOptions and PZAPI.ModOptions.getOptions then
        local ok, opt = pcall(PZAPI.ModOptions.getOptions, PZAPI.ModOptions, "XingHeCombinedDisplay")
        if ok and opt and opt.getOption then INFO.Options = opt end
    end
    if ISToolTipInv.__sqItemRender120 or type(ISToolTipInv.render) ~= "function" then return end
    local previous = ISToolTipInv.render
    local function render(self, ...)
        if not sqHasDetails() or not self.item then return previous(self, ...) end
        -- Only suppress actual recursive entry. Paused UI can redraw without OnTick.
        if self.__sqItemDrawing120 then return end
        self.__sqItemDrawing120 = true
        self.__xhRenderTick = nil
        if self.followMouse and not self.contextMenu and type(AWCWF_Tooltip) == "table"
            and instanceof(self.item, "WeaponPart") and self.tooltip
            and self.tooltip.setHeight and self.tooltip.setWidth
            and not (ISContextMenu and ISContextMenu.instance and ISContextMenu.instance.visibleCheck) then
            self.__sqMeasured = nil
            return sqPartRender(self, previous, ...)
        end
        local pass
        if sqArmor(self) then
            sqMeasure(self)
            pass = {setY=self.setY, before=XH_MII.lastSnapshot, start=self.tooltip:getHeight(), border=self.drawRectBorder,
                    draw=self.drawRect, saved=rawget(self,"drawRect")}
            self.__sqArmor, self.drawRect = pass, sqBackground
        else
            self.__sqMeasured = nil
        end
        local ok, result = pcall(previous, self, ...)
        if pass then
            self.drawRect, self.__sqArmor = pass.saved, nil
        end
        self.__sqItemDrawing120 = nil
        if not ok then error(result) end
        return result
    end
    ISToolTipInv.__sqItemRender120 = render
    ISToolTipInv.render = render
    local clothing = INFO.SetClothingInfo
    if type(clothing) == "function" then
        INFO.SetClothingInfo = function(self, item, ...)
            local first = self.TextVal and #self.TextVal + 1 or 1
            local result = clothing(self, item, ...)
            local values = self.TextVal
            if values then
                for i=first,#values do
                    local v = values[i]
                    if type(v) == "string" and string.sub(v, -2) == "%%" then
                        values[i] = string.sub(v, 1, -2)
                    end
                end
            end
            return result
        end
    end
    print("[SuQingMoreItemInfoText_4222] 1.2.2 XingHe tooltip bridge ready")
end
if Events and Events.OnGameStart and Events.OnGameStart.Add then
    Events.OnGameStart.Add(sqInstall)
end
-- If XingHe was loaded first, leave all its data providers intact.
if sqHasDetails() or ISToolTipInv.__sqMoreLoaded120 then return end
ISToolTipInv.__sqMoreLoaded120 = true

"""
change('INFO = INFO or {}',bridge+'INFO = INFO or {}')
change('if not self.item or not INFO:SetItemInfo(self.item) then','if sqHasDetails() or not self.item or not INFO:SetItemInfo(self.item) then')
target.parent.mkdir(parents=True,exist_ok=True)
target.write_bytes(s.encode('utf-8'))
