local installed = false

local function installPickerCompatibility()
    if installed then return end
    local picker = NC_InputSwitch_Panel
    local slot = NC_CraftInput_Slot
    if not picker or not slot or type(picker.addPossibleItems) ~= "function"
        or type(slot.updateAlternativeState) ~= "function" then return end

    local isWeightRecipe = SuQingClothingWeight.IsWeightRecipe
    if type(isWeightRecipe) ~= "function" then return end
    local addPossibleItems = picker.addPossibleItems
    function picker:addPossibleItems(input, ...)
        if input and isWeightRecipe(input:getParentRecipe()) then return end
        return addPossibleItems(self, input, ...)
    end

    local updateAlternativeState = slot.updateAlternativeState
    function slot:updateAlternativeState()
        local input = self.inputScript
        if not input or not isWeightRecipe(input:getParentRecipe()) then
            return updateAlternativeState(self)
        end

        self.alternativeIndicator = nil
        local nodes = self.logic:getInputItemNodesForInput(input)
        for i = 0, nodes:size() - 1 do
            local items = nodes:get(i):getItems()
            for j = 0, items:size() - 1 do
                if items:get(j) ~= self.actualInventoryItem then
                    self.alternativeIndicator = "swap"
                    return
                end
            end
        end
    end
    installed = true
    print("[SuQingClothingWeight] Neat Crafting picker uses available garments")
end

Events.OnGameBoot.Add(installPickerCompatibility)
