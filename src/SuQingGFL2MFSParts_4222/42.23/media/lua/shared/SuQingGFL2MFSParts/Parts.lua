local Parts = { inspection = {} }

-- Read the mount lists of MFS firearms with the corresponding action and cartridge family.
local donors = {
    pistol9 = { "Base.G19_cat", "Base.G17_cat" },
    pistol44 = { "Base.Pistol3" },
    smg9 = { "Base.mp5_cat", "Base.KrissVector_cat" },
    smg45 = { "Base.UMP45_cat", "Base.KrissVector_cat" },
    rifle556 = { "Base.M4A1S_cat", "Base.HK416_cat", "Base.SG553_cat" },
    rifle308 = { "Base.ar_10_cat", "Base.M14_Albedo" },
    sniper = { "Base.AWM_cat", "Base.SVD_cat" },
    shotgun = { "Base.M870_cat", "Base.TTI_Benelli_M4_cat", "Base.Saiga12_cat" },
}

local families = {
    ["GFL2.Iaso"] = "pistol9", ["GFL2.SilverWingedPistis"] = "pistol44",
    ["GFL2.CrimsonCovenant"] = "smg9", ["GFL2.UnspokenCalling"] = "smg9", ["GFL2.Lowenjunges"] = "smg9",
    ["GFL2.BansheesWhisper"] = "smg45", ["GFL2.Schlitzohr"] = "smg45",
    ["GFL2.GoldenMelody"] = "rifle556", ["GFL2.Capitoline"] = "rifle556", ["GFL2.Snotra"] = "rifle556",
    ["GFL2.SparklingCenterstage"] = "rifle556", ["GFL2.Chernobog"] = "rifle556", ["GFL2.Daydream"] = "rifle556",
    ["GFL2.Planeta"] = "rifle556", ["GFL2.Skyhowl"] = "rifle556", ["GFL2.HeavyStrings"] = "rifle556",
    ["GFL2.Scylla"] = "rifle556", ["GFL2.AlvaAN94"] = "rifle556", ["GFL2.MaidsRules"] = "rifle556",
    ["GFL2.SavageBeast"] = "rifle556", ["GFL2.ConfessionCompass"] = "rifle556",
    ["GFL2.Guerno"] = "rifle556", ["GFL2.Njord"] = "rifle308",
    ["GFL2.OmenKey"] = "rifle308", ["GFL2.GuardianSilverwing"] = "rifle308", ["GFL2.ThresholdStorm"] = "rifle308",
    ["GFL2.BittersweetCaramel"] = "rifle308", ["GFL2.NightRoaming"] = "sniper", ["GFL2.Sibyl"] = "sniper",
    ["GFL2.TidalNocturne"] = "sniper", ["GFL2.Radiance"] = "sniper",
    ["GFL2.ThornCriterion"] = "shotgun", ["GFL2.GaiaTerminus"] = "shotgun", ["GFL2.Trailblazer"] = "shotgun",
}

-- These MFS parts passed the native attachment and model-mapping checks.
local partNames = {
    "558holo", "AACMini7_Silencer", "AAC_Silencer_2", "AFG_Blk",
    "AK12Stock", "AKSStock", "AR15_slience", "ASh-12_Grip",
    "ATACR", "AmmoShellDish_cat", "AmmoStraps_cat", "COMPM4",
    "CQBR_ACOG_RU", "Carryhandle", "CobraGrip", "CombatOps_Stock_blk",
    "HAMR_cat", "HD511a_cat", "Harris_Open", "Harris_Open1",
    "HeraCQR_Grip", "HeraCQR_Stock", "M82_cat_Silencer", "M82_cat_muzzle",
    "MZ_HCO", "MZ_UH1", "MZ_paoduijing", "MagpulStock",
    "Mk18Stock", "PEScope_cat", "PSO_1_cat", "QG_ATSB",
    "QG_CCB", "QG_CCTB", "QG_CFWSB", "QG_CSB",
    "QG_TAB", "QG_TTAB", "QT_F93", "QT_Gen3",
    "QT_LDT416", "QT_sr", "Recoilpad_cat", "SE-5Grip",
    "SMSUP_cat", "Sling_cat", "Snipex24", "TA11_4X_Scope",
    "TroyM7_Blk", "TshiftGrip", "Unertl8X_cat", "VP09",
    "ViperStock", "VltorEmod_Blk_Stock", "VortexSight", "WB_SST",
    "WB_xie", "WaltherMRS_1", "WaltherMRS_2", "XM157_cat",
    "XY_1911", "XY_Beowulf", "XY_CARVER", "XY_M4MK18",
    "XY_MK18", "XY_OF", "XY_XDZT", "XY_baoguo",
    "XY_fang", "XY_fang1_Silencer", "XY_kac", "XY_pomen",
    "XY_sr_s", "XY_yazhui", "XY_yazhuiX", "ar15Stock",
    "ar15_ddStock", "ipsc1_cat", "kriss_muzzle_d_Silencer", "lee_enfield_scope",
}
local reviewed = {}
for _, name in ipairs(partNames) do reviewed["Gunpart." .. name] = true end

local statSlot = {
    Scope = true, Canon = true, Grip = true, Stock = true, Stool = true, Sling = true,
    RecoilPad = true, Recoilpad = true, Barrel = true, Misc = true,
}

local function belongsToMFS(part)
    return part and reviewed[part:getFullType()] == true and statSlot[part:getPartType()] == true
end

function Parts.isStatOnlyPart(weapon, part)
    return weapon and instanceof(weapon, "HandWeapon") and families[weapon:getFullType()] ~= nil
        and belongsToMFS(part)
end

function Parts.visualPart(weapon, slot)
    local part = weapon:getWeaponPart(slot)
    if not Parts.isStatOnlyPart(weapon, part) then return part end
end

local function hasStats(part)
    local extra = AWCWF_GetPartStatBonus and AWCWF_GetPartStatBonus(part)
    local suppressors = AWCWF_SilencerSet and AWCWF_SilencerSet[part:getPartType()]
    return (extra and ((extra.CriticalChance or 0) ~= 0 or (extra.CritDmgMultiplier or 0) ~= 0
        or (extra.CyclicRateMultiplier or 0) ~= 0)) or (suppressors and suppressors[part:getType()] ~= nil)
        or part:getWeightModifier() ~= 0 or part:getDamage() ~= 0 or part:getHitChance() ~= 0
        or part:getRecoilDelay() ~= 0 or part:getAimingTime() ~= 0 or part:getReloadTime() ~= 0
        or part:getMinRangeRanged() ~= 0 or part:getMaxRange() ~= 0 or part:getSpreadModifier() ~= 0
        or part:getAngle() ~= 0 or part:getMinSightRange() ~= 0 or part:getMaxSightRange() ~= 0
        or part:getLowLightBonus() ~= 0 or part:getClipSize() ~= 0
end

local registered

function Parts.register()
    if registered or isClient() or isServer() then return end
    if not Parts.inspection.core or not Parts.inspection.button then
        print("[SuQingGFL2MFSParts] unreviewed MFS inspection source; registrations skipped")
        return
    end
    local weapons = {}
    for name in pairs(families) do
        local script = ScriptManager.instance:getItem(name)
        if script and not script:getObsolete() and not script:isHidden() then
            weapons[#weapons + 1] = name
        end
    end
    table.sort(weapons)
    local registeredGuns, partCount, pairCount = {}, 0, 0
    for _, name in ipairs(partNames) do
        local id = "Gunpart." .. name
        local script = ScriptManager.instance:getItem(id)
        if script and not script:getObsolete() and not script:isHidden() then
            local part = instanceItem(id)
            if instanceof(part, "WeaponPart") and belongsToMFS(part) and hasStats(part) then
                local mounts, names, present = part:getMountOn(), {}, {}
                for index = 0, mounts:size() - 1 do
                    local name = mounts:get(index)
                    names[#names + 1], present[name] = name, true
                end
                local original = #names
                for _, gun in ipairs(weapons) do
                    if not present[gun] then
                        for _, donor in ipairs(donors[families[gun]]) do
                            if present[donor] then
                                names[#names + 1] = gun
                                present[gun], registeredGuns[gun] = true, true
                                pairCount = pairCount + 1
                                break
                            end
                        end
                    end
                end
                if #names > original then
                    script:DoParam("MountOn", table.concat(names, ";"))
                    partCount = partCount + 1
                end
            end
        end
    end
    registered = true
    local covered = 0
    for _ in pairs(registeredGuns) do covered = covered + 1 end
    print("[SuQingGFL2MFSParts] " .. covered .. " firearms, " .. partCount .. " parts, " .. pairCount .. " mounts")
end

Events.OnGameBoot.Add(Parts.register)
return Parts
