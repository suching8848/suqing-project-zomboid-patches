require "TimedActions/ISReloadWeaponAction"

if ISReloadWeaponAction.SuQingMFSSingleTriggerInstalled then
    return
end

local originalAttackHook = ISReloadWeaponAction.attackHook
local consumedPress = setmetatable({}, { __mode = "k" })

local portFirearms = {
    ["Base.SQAzusaM4"] = true,
    ["Base.SQYuukaCX9"] = true,
    ["Base.SQMiyakoHorus"] = true,
    ["Base.SQArisRival9"] = true,
    ["Base.SQMikuCronen"] = true,
    ["Base.SQMikuBASB"] = true,
    ["Base.SQPlanaKastov"] = true,
    ["Base.SQAzusaISO9"] = true,
    ["Base.SQFourRhythmG36C"] = true,
}

local function supportsSingleTrigger(weapon)
    local id = weapon:getModID()
    return id == "ModernFirearmsSystem"
        or (id == "SuQingL4D2Firearms" and portFirearms[weapon:getFullType()] == true)
end

local function isBindingDown(key)
    if key >= 10000 then
        return isMouseButtonDown(key - 10000)
    end
    return key > 0 and GameKeyboard.isKeyDownRaw(key)
end

local function isTriggerDown(player)
    if player:getJoypadBind() ~= -1 then
        return player:isAttackButtonDown()
    end

    -- Read the physical buttons so inventory UI cannot count as a release.
    local core = getCore()
    return isBindingDown(core:getKey(KeybindId.ATTACK_CLICK))
        or isBindingDown(core:getAltKey(KeybindId.ATTACK_CLICK))
end

local function clearReleasedPresses()
    for player in pairs(consumedPress) do
        if not isTriggerDown(player) then
            consumedPress[player] = nil
        end
    end
end

local function attackHook(character, chargeDelta, weapon)
    if not isClient() and not isServer()
        and instanceof(character, "IsoPlayer") and character:isLocalPlayer()
        and weapon and weapon:isRanged() and not character:isDoShove()
        and supportsSingleTrigger(weapon) then

        local mode = weapon:getFireMode()
        if (mode == "Single" or mode == "Auto") and isTriggerDown(character) then
            if mode == "Single" and consumedPress[character] then
                return
            end

            -- Match the original hook's early exits. A held Auto press also
            -- counts if the player switches to Single without releasing.
            if not character:isAttackStarted() and character:isAuthorizeMeleeAction() then
                consumedPress[character] = true
            end
        end
    end

    return originalAttackHook(character, chargeDelta, weapon)
end

-- Hook.Attack listeners cannot cancel one another. Wrap the registered handler
-- so suppressed repeats never reach its sound, timed-action or firing logic.
Hook.Attack.Remove(originalAttackHook)
Hook.Attack.Add(attackHook)
ISReloadWeaponAction.attackHook = attackHook
Events.OnTickEvenPaused.Add(clearReleasedPresses)
ISReloadWeaponAction.SuQingMFSSingleTriggerInstalled = true
