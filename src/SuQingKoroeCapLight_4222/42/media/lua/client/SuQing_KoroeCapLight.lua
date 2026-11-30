local MASK_TYPE = "Base.head01_nan0"
local LAMP_TYPE = "LC.LC_HeadLight"
local LAMP_SLOT = "CapLight"

local function addLampSlot()
    local manager = getScriptManager()
    local maskScript = manager:getItem(MASK_TYPE)
    if not maskScript or not manager:getItem(LAMP_TYPE) then
        print("[SuQingKoroeCapLight] Upstream mask or headlight definition unavailable")
        return
    end

    -- The item instance shares the script's current list and exposes it to Lua.
    -- Read it without mutating it so the patch can replace only this script's list.
    local mask = instanceItem(MASK_TYPE)
    if not mask or not mask:IsClothing() then
        print("[SuQingKoroeCapLight] Unexpected mask item type")
        return
    end
    local provided = mask:getAttachmentsProvided()
    local slots = {}
    if provided then
        for index = 0, provided:size() - 1 do
            local slot = provided:get(index)
            if slot == LAMP_SLOT then return end
            slots[#slots + 1] = slot
        end
    end
    slots[#slots + 1] = LAMP_SLOT

    -- Existing items acquire the script's list when the game loads the save.
    maskScript:DoParam("AttachmentsProvided = " .. table.concat(slots, ";"))
    print("[SuQingKoroeCapLight] Added CapLight to " .. MASK_TYPE)
end

Events.OnGameBoot.Add(addLampSlot)
