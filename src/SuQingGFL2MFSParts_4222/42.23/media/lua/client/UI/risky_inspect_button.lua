require("SuQingGFL2MFSParts/InspectionSource")("button",
    "media/lua/client/UI/risky_inspect_button.lua", 545152208, 25138, {
    { [[            local held = getPlayer():getPrimaryHandItem()
            if not held or not held.getWeaponSprite then return end
            local modelscript = "Base." .. held:getWeaponSprite()]],
      [[            local held = getPlayer():getPrimaryHandItem()
            if not held or not held.getWeaponSprite or SQGFLParts.isStatOnlyPart(held, self.slotItem) then return end
            local modelscript = "Base." .. held:getWeaponSprite()]] },
})
