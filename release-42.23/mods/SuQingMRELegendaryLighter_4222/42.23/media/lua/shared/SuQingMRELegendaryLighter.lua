-- B42.22.2. Only the reviewed MRE singles and their pack variants are in scope.
-- InventoryItem receives the script's ArrayList by reference. Appending to it
-- preserves other providers and any instances already created with that list.
local LIGHTER = "LUL.LegendaryLighter"
local PREFIX = "[SuQingMRELegendaryLighter_4222] "
local singles = {
    "81cigarette", "Camel_cigarettes", "Gaoxiba_cigarettes", "double_happiness",
    "lucky_strike", "yulan_cigarettes",
    "cig_555_classic", "cig_camel_lights", "cig_camel_unfiltered_soft",
    "cig_gongzi", "cig_greek_golden_dragon", "cig_huanghelou_1916",
    "cig_kentuckys_best_gold", "cig_kentuckys_best_red", "cig_kosmos_soviet",
    "cig_maoshi_13", "cig_maoshi_2", "cig_marlboro_blend_no27",
    "cig_marlboro_gold_box", "cig_marlboro_menthol_blue", "cig_marlboro_menthol_gold",
    "cig_marlboro_menthol_soft_100s", "cig_marlboro_midnight_menthol",
    "cig_marlboro_red_box", "cig_marlboro_skyline_menthol_100s",
    "cig_marlboro_southern_cut", "cig_marlboro_special_select_100s_gold",
    "cig_marlboro_special_select_100s_red", "cig_marylong_soft",
    "cig_nanjing_jinling_menthol", "cig_nanjing_pipa", "cig_nanjing_xuanwu",
    "cig_nanjing_yuhuashi", "cig_nanjing_zijin", "cig_panda_classic",
    "cig_parliament_white_100s", "cig_peace_gold_top", "cig_peace_silver_top",
    "cig_seven_stars_soft", "cig_soft_hehua", "cig_suyan_duocai_zhongzhi",
    "cig_the_peace_tin",
}

local function sourceItem(id, owner, tag)
    local script = ScriptManager.instance:getItem(id)
    if not script or script:getModID() ~= owner or not script:hasTag(tag) then return nil end
    local item = instanceItem(id)
    if item and item:getFullType() == id then return item end
end

local function extend(id)
    local smoke = sourceItem(id, "MREfood4213", ItemTag.SMOKABLE)
    if not smoke or smoke:getEatType() ~= "Cigarettes" then return "skipped" end
    local types = smoke:getRequireInHandOrInventory()
    if not types then return "skipped" end
    local n = types:size()
    local eligible = false
    for i = 0, n - 1 do
        local entry = types:get(i)
        if entry == LIGHTER then return "present" end
        if entry == "Base.Lighter" then eligible = true end
    end
    if not eligible then return "skipped" end
    types:add(LIGHTER)
    if types:size() ~= n + 1 or types:get(n) ~= LIGHTER then
        error("unexpected requirement list after append")
    end
    return "added"
end

local last
local function apply()
    local ok, lighter = pcall(sourceItem, LIGHTER, "LULB42", ItemTag.LIGHTER)
    if not ok or not lighter then
        print(PREFIX .. "inactive: " .. (ok and "lighter missing or changed" or tostring(lighter)))
        return
    end
    local tally = { added = 0, present = 0, skipped = 0, failed = 0 }
    local firstIssue
    for _, name in ipairs(singles) do
        for _, suffix in ipairs({ "", "_Pack" }) do
            local id = "MR." .. name .. suffix
            local success, result = pcall(extend, id)
            local state = success and result or "failed"
            tally[state] = tally[state] + 1
            if not firstIssue and (not success or result == "skipped") then
                firstIssue = id .. " " .. tostring(result)
            end
        end
    end
    local message = "added=" .. tally.added .. " present=" .. tally.present
        .. " skipped=" .. tally.skipped .. " failed=" .. tally.failed
        .. (firstIssue and " first=" .. firstIssue or "")
    if message ~= last then print(PREFIX .. message) end
    last = message
end

-- Shared initialization covers the host and clients. A repeated event only checks
-- membership. No inventory UI, timed action, save, networking or fuel hook.
Events.OnGameBoot.Add(apply)
Events.OnInitGlobalModData.Add(apply)
Events.OnGameStart.Add(apply)
