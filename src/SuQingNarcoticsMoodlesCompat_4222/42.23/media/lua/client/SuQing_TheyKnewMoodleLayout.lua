local theyKnewMoodles = {
    "TheyKnewProtected",
    "TheyKnewRecovering",
    "TheyKnewInfected",
    "TheyKnewNegative",
}

local function installLayoutHook()
    local mods = getActivatedMods()
    if mods:contains("MoodleFramework") or mods:contains("\\MoodleFramework") then return end

    local moodleState = TheyKnew and TheyKnew.moodleState
    local moodleClass = MF and MF.ISMoodle
    if type(moodleState) ~= "function" or not moodleClass
        or type(moodleClass.getXYPosition) ~= "function" or moodleClass.suqingTheyKnewLayout then return end

    local getXYPosition = moodleClass.getXYPosition
    function moodleClass:getXYPosition()
        local x, y = getXYPosition(self)
        local visibleRows = 0
        for _, name in ipairs(theyKnewMoodles) do
            local _, shown, renderer = moodleState(name, self.playerNum)
            if shown and renderer == "built-in" then visibleRows = visibleRows + 1 end
        end

        local offset = visibleRows * (10 + self:getWidth())
        local previousOffset = self.suqingTheyKnewOffset or 0
        if offset ~= previousOffset then
            self.suqingTheyKnewOffset = offset
            -- Shift the current animation with its target so it never crosses an occupied row.
            if self.posY then self.posY = self.posY + offset - previousOffset end
        end
        return x, y + offset
    end
    moodleClass.suqingTheyKnewLayout = true
    print("[SuQingNarcoticsMoodlesCompat] They Knew built-in moodle layout ready")
end

Events.OnGameStart.Add(installLayoutHook)
