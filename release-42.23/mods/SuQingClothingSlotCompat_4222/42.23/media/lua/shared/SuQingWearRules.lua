-- Explicit item IDs keep these decisions identical in every client language.
return {
    anchors = {
        { "chest_rig", "base:webbing", "base:webbing" },
        { "neck_tie", "tdw:styleacca", "base:neck" },
        { "combat_hat", "tdw:styleacca", "base:hat" },
        { "arm_chain", "tdw:styleacca", "base:lefthand" },
        { "wrist_jewelry", "tdw:styleaccc", "base:leftwrist" },
        { "arm_pouch", "tdw:styleaccb", "base:webbing" },
        { "waist_belt", "tdw:styleaccb", "base:belt" },
        { "torso_strap", "tdw:styleaccb", "base:webbing" },
        { "thigh_pouch", "tdw:styleaccb", "base:pants" },
        { "lower_leg", "tdw:styleaccc", "base:pants" },
        { "left_thigh", "tdw:styleaccc", "base:pants" },
        { "thigh_strap", "tdw:styleaccc", "base:pants" },
        { "right_thigh", "tdw:styleaccc", "base:pants" },
        { "knee_pad", "tdw:styleaccc", "base:pants" },
        { "thigh_charm", "tdw:styleaccb", "base:pants" },
        { "chest_chain", "tdw:styleaccb", "base:webbing" },
        { "field_harness", "tdw:styleaccb", "base:belt" },
        { "halo", "base:hat", "base:hat" },
        { "tail", "base:back", "base:back" },
        { "overskirt", "base:pants", "base:pants" },
        { "sleeves", "base:tshirt", "base:tshirt" },
        { "reap_forearm_left", "base:forearm_left", "base:forearm_left" },
        { "reap_forearm_right", "base:forearm_right", "base:forearm_right" },
        { "bracelet_left", "base:leftwrist", "base:leftwrist" },
        { "bracelet_right", "base:rightwrist", "base:rightwrist" },
        { "reap_knee_left", "base:knee_left", "base:knee_left" },
        { "reap_knee_right", "base:knee_right", "base:knee_right" },
        { "ankle_guard", "base:socks", "base:socks" },
        { "costume_hair", "tdw:stylehair", "base:ears" },
        { "costume_face", "tdw:stylehead", "base:ears" },
        { "bust_shape", "base:underweartop", "base:underweartop" },
        { "reap_shoulder_left", "base:shoulderpadleft", "base:shoulderpadleft" },
        { "reap_shoulder_right", "base:shoulderpadright", "base:shoulderpadright" },
        { "reap_hood", "base:jackethat_bulky", "base:jackethat_bulky" },
        { "field_coat", "base:jacketsuit", "base:jacketsuit" },
        { "headset", "base:hat", "base:hat" },
        { "lowered_mask", "tdw:styleacca", "base:neck" },
        { "injector_case", "base:ammostrap", "base:ammostrap" },
        { "choker", "base:gorget", "base:gorget" },
        { "wardrobe_coat", "base:jacketsuit", "base:jacketsuit" },
        { "wardrobe_jacket", "base:jacket_bulky", "base:jacket_bulky" },
        { "wardrobe_hood", "base:jackethat_bulky", "base:jackethat_bulky" },
    },
    outfits = {
        -- Preserve each original layer, including hood, armor and webbing restrictions.
        { target = "wardrobe_coat", base = "base:jacketsuit", allow = {
            ["suqingwear:chest_rig"] = true,
        } },
        { target = "wardrobe_jacket", base = "base:jacket_bulky", allow = {
            ["suqingwear:chest_rig"] = true,
        } },
        { target = "wardrobe_hood", base = "base:jackethat_bulky", allow = {
            ["suqingwear:chest_rig"] = true,
        } },
        { target = "reap_shoulder_left", base = "base:shoulderpadleft", allow = {
            ["base:back"] = true, ["base:torsoextravestbullet"] = true, ["suqingwear:chest_rig"] = true,
        } },
        { target = "reap_shoulder_right", base = "base:shoulderpadright", allow = {
            ["base:back"] = true, ["base:torsoextravestbullet"] = true, ["suqingwear:chest_rig"] = true,
        } },
        { target = "reap_hood", base = "base:jackethat_bulky", allow = {
            ["base:torsoextravestbullet"] = true, ["base:cuirass"] = true, ["suqingwear:chest_rig"] = true,
        } },
        { target = "field_coat", base = "base:jacketsuit", allow = {
            ["base:torsoextravestbullet"] = true, ["suqingwear:chest_rig"] = true,
        } },
        { target = "headset", base = "base:hat", allow = {
            ["base:hat"] = true,
        } },
        { target = "lowered_mask", base = "tdw:styleacca", allow = {
            ["suqingwear:combat_hat"] = true,
        } },
        { target = "injector_case", base = "base:ammostrap", allow = {
            ["base:ammostrap"] = true,
        } },
        { target = "choker", base = "base:gorget", allow = {
            ["base:gorget"] = true,
        } },
    },
    items = {
        { target = "wardrobe_coat", body = "base:jacketsuit", equip = false, relocate = true, tailored = true,
            ids = {
                "Base.2dw_bravadoouter", "Base.2dw_conejacketl", "Base.2dw_conejacketm",
                "Base.2dw_conejackets", "Base.2dw_fr7outer", "Base.2dw_psykhecoat",
                "Base.2dw_reijujackets", "Base.2dw_scriptumjacket", "Base.2dw_scriptumjacketl",
                "Base.2dw_scriptumouter", "Base.2dw_skulljacketl", "Base.2dw_skulljacketm",
                "Base.2dw_skulljackets", "Base.2dw_subcultturejacket", "Base.2dw_subculttureouter",
                "Base.2dw_wintercoatl", "Base.2dw_wintercoatm", "Base.2dw_wintercoats",
                "Base.2dw_wintersuitl", "Base.2dw_wintersuitm", "Base.2dw_wintersuits",
            },
            models = {
                ["Base.2dw_bravadoouter"] = "Xbravadoouter",
                ["Base.2dw_conejacketl"] = "XconejacketL",
                ["Base.2dw_conejacketm"] = "XconejacketM",
                ["Base.2dw_conejackets"] = "XconejacketS",
                ["Base.2dw_fr7outer"] = "Xfr7outer",
                ["Base.2dw_psykhecoat"] = "Xpsykhecoat",
                ["Base.2dw_reijujackets"] = "Xreijujacket",
                ["Base.2dw_scriptumjacket"] = "Xscriptumjacket",
                ["Base.2dw_scriptumjacketl"] = "Xscriptumjacketl",
                ["Base.2dw_scriptumouter"] = "Xscriptumouter",
                ["Base.2dw_skulljacketl"] = "XskulljacketL",
                ["Base.2dw_skulljacketm"] = "XskulljacketM",
                ["Base.2dw_skulljackets"] = "XskulljacketS",
                ["Base.2dw_subcultturejacket"] = "Xsubcultturejacket",
                ["Base.2dw_subculttureouter"] = "Xsubculttureouter",
                ["Base.2dw_wintercoatl"] = "XwintercoatL",
                ["Base.2dw_wintercoatm"] = "XwintercoatM",
                ["Base.2dw_wintercoats"] = "XwintercoatS",
                ["Base.2dw_wintersuitl"] = "XwintersuitL",
                ["Base.2dw_wintersuitm"] = "XwintersuitM",
                ["Base.2dw_wintersuits"] = "XwintersuitS",
            },
        },
        { target = "wardrobe_jacket", body = "base:jacket_bulky", equip = false, relocate = true, tailored = true,
            ids = {
                "Base.2dw_lopearjacketD", "Base.2dw_lopearjacketm",
            },
            models = {
                ["Base.2dw_lopearjacketD"] = "XlopearjacketD",
                ["Base.2dw_lopearjacketm"] = "XlopearjacketD",
            },
        },
        { target = "wardrobe_hood", body = "base:jackethat_bulky", equip = false, relocate = true, tailored = true,
            ids = {
                "Base.2dw_lopearjacket", "Base.2dw_lopearjacketwm", "Base.2dw_nekrosshoodiemu",
                "Base.2dw_nekrosshoodieu",
            },
            models = {
                ["Base.2dw_lopearjacket"] = "Xlopearjacket",
                ["Base.2dw_lopearjacketwm"] = "XlopearjacketM",
                ["Base.2dw_nekrosshoodiemu"] = "Xnekrosshoodiem",
                ["Base.2dw_nekrosshoodieu"] = "Xnekrosshoodie",
            },
        },
        { target = "reap_shoulder_left", body = "base:shoulderpadleft", equip = false, relocate = true,
            ids = { "Base.2dw_reapenforcearmourual" },
            models = {
                ["Base.2dw_reapenforcearmourual"] = "Xreapenforcearmourual",
            },
        },
        { target = "reap_shoulder_right", body = "base:shoulderpadright", equip = false, relocate = true,
            ids = { "Base.2dw_reapenforcearmouruar" },
            models = {
                ["Base.2dw_reapenforcearmouruar"] = "Xreapenforcearmouruar",
            },
        },
        { target = "reap_hood", body = "base:jackethat_bulky", equip = false, relocate = true,
            ids = { "Base.2dw_reapenforcehoodieup", "Base.2dw_reapenforcehoodieupmask" },
            models = {
                ["Base.2dw_reapenforcehoodieup"] = "Xreapenforcehoodieup",
                ["Base.2dw_reapenforcehoodieupmask"] = "Xreapenforcehoodieupmask",
            },
        },
        { target = "field_coat", body = "base:jacketsuit", equip = false, relocate = true,
            ids = { "Base.2dw_nighthawkjacket", "Base.2dw_stregaprobes", "Base.2dw_stregaprobem", "Base.2dw_stregaprobel" },
            models = {
                ["Base.2dw_nighthawkjacket"] = "Xnighthawkjacket",
                ["Base.2dw_stregaprobes"] = "XstregaprobeS",
                ["Base.2dw_stregaprobem"] = "XstregaprobeM",
                ["Base.2dw_stregaprobel"] = "XstregaprobeL",
            },
        },
        { target = "headset", body = "base:hat", equip = false, relocate = true,
            ids = { "Base.2dw_nighthawkearset", "Base.2dw_nighthawkearsetm", "Base.2dw_nighthawkearsetmx", "Base.2dw_nighthawkearsetd", "Base.2dw_nighthawkearsetdm", "Base.2dw_nighthawkearsetdmx" },
            models = {
                ["Base.2dw_nighthawkearset"] = "Xnighthawkearset",
                ["Base.2dw_nighthawkearsetm"] = "Xnighthawkearsetm",
                ["Base.2dw_nighthawkearsetmx"] = "Xnighthawkearsetmx",
                ["Base.2dw_nighthawkearsetd"] = "Xnighthawkearsetd",
                ["Base.2dw_nighthawkearsetdm"] = "Xnighthawkearsetd",
                ["Base.2dw_nighthawkearsetdmx"] = "Xnighthawkearsetd",
            },
        },
        { target = "lowered_mask", body = "tdw:styleacca", equip = false, relocate = true,
            ids = { "Base.2dw_stregasetd", "Base.2dw_stregasetdm", "Base.2dw_stregasetdmx" },
            models = {
                ["Base.2dw_stregasetd"] = "XstregasetD",
                ["Base.2dw_stregasetdm"] = "XstregasetK",
                ["Base.2dw_stregasetdmx"] = "XstregasetK",
            },
        },
        { target = "injector_case", body = "base:ammostrap", equip = "base:ammostrap", relocate = true,
            ids = { "CombatStims.InjectorCase" },
            models = {
                ["CombatStims.InjectorCase"] = "InjectorCase",
            },
        },
        { target = "choker", body = "base:gorget", equip = false, relocate = true,
            ids = { "Base.2dw_nekrosschoker", "Base.2dw_midnightchoker", "Base.2dw_seasidechoker", "Base.2dw_lopearchoker" },
            models = {
                ["Base.2dw_nekrosschoker"] = "Xnekrosschoker",
                ["Base.2dw_midnightchoker"] = "Xmidnightchorker",
                ["Base.2dw_seasidechoker"] = "Xseasidechoker",
                ["Base.2dw_lopearchoker"] = "Xlopearchoker",
            },
        },
        { target = "base:satchel", body = "base:back", equip = "base:back", equipOnly = true, relocate = true,
            ids = { "Base.2dw_huyukanobag", "Base.2dw_seasidebag" },
            models = {
                ["Base.2dw_huyukanobag"] = "Xhuyukanobag",
                ["Base.2dw_seasidebag"] = "Xseasidebag",
            },
        },
        { target = "arm_chain", body = "tdw:styleacca", equip = false, ids = {
            "Base.2dw_seasidearmchain",
        } },
        { target = "arm_pouch", body = "tdw:styleaccb", equip = "tdw:styleaccb", ids = {
            "Base.2dw_reapenforcearmourbow",
        } },
        { target = "base:fannypackback", body = "base:back_cat", equip = "base:back", ids = {
            "Base.Bag_cat55",
        } },
        { target = "base:hat", body = "base:ears", equip = false, ids = {
            "Base.Hat15_nan0",
        } },
        { target = "base:maskeyes", body = "base:hat", equip = false, ids = {
            "Base.head_2B",
        } },
        { target = "chest_chain", body = "tdw:styleaccb", equip = false, ids = {
            "Base.2dw_seasidechestaccs", "Base.2dw_seasidechestaccm", "Base.2dw_seasidechestaccl",
        } },
        { target = "chest_rig", body = "base:webbing", equip = "base:webbing", ids = {
            "Base.Bag_ChestRig", "Base.Bag_ChestRig_Tarp", "Base.Bag_ChestRig_D01",
            "Base.Bag_ChestRig_HK3", "Base.Bag_ChestRig_HD3", "Base.Bag_ChestRig_GIR",
            "Base.Bag_ChestRig_G01", "Base.Bag_ChestRig_DSA", "Base.Bag_ChestRig_DRA",
            "Base.Bag_ChestRig_DAR", "Base.Bag_ChestRig_086", "Base.Bag_ChestRig_085",
            "Base.Bag_ChestRig_083", "Base.Bag_ChestRig_072", "Base.Bag_ChestRig_069",
            "Base.Bag_ChestRig_068", "Base.Bag_ChestRig_066", "Base.Bag_ChestRig_061",
            "Base.Bag_ChestRig_060", "Base.Bag_ChestRig_057", "Base.Bag_ChestRig_056",
            "Base.Bag_ChestRig_050", "Base.Mai_Vest_01", "Base.Bag_ChestRig_nan17",
            "Base.SST02_ChestRig", "VGE.Bag_ChestRig_Tactical",
        } },
        { target = "chest_rig", body = "tdw:styleaccc", equip = "tdw:styleaccc", ids = {
            "Base.2dw_reapenforcebag",
        } },
        { target = "combat_hat", body = "tdw:styleacca", equip = "tdw:styleacca", ids = {
            "Base.2dw_nighthawkehat", "Base.2dw_nighthawkehatm", "Base.2dw_nighthawkehatmx",
        } },
        { target = "field_harness", body = "tdw:styleaccb", equip = "tdw:styleaccb", ids = {
            "Base.2dw_nighthawkbeltl", "Base.2dw_nighthawkbeltm", "Base.2dw_nighthawkbelts",
        } },
        { target = "halo", body = "base:back_cat", equip = "base:back", ids = {
            "Base.Bag_cat54",
        } },
        { target = "knee_pad", body = "tdw:styleaccc", equip = false, ids = {
            "Base.2dw_stregakneepadsm", "Base.2dw_stregakneepadl",
        } },
        { target = "left_thigh", body = "tdw:styleaccc", equip = false, ids = {
            "Base.2dw_lopearlegchain", "Base.2dw_seasidelegchainsm", "Base.2dw_seasidelegchainl",
        } },
        { target = "lower_leg", body = "tdw:styleaccc", equip = false, ids = {
            "Base.2dw_subcultturedowner", "Base.2dw_nekrosslegwear",
        } },
        { target = "neck_tie", body = "tdw:styleacca", equip = false, ids = {
            "Base.2dw_academicribbon", "Base.2dw_academictie", "Base.2dw_subcultturetie",
            "Base.2dw_classicJKties", "Base.2dw_classicJKtiem", "Base.2dw_classicJKtiel",
            "Base.2dw_classicsailorribbons", "Base.2dw_classicsailorribbonm", "Base.2dw_classicsailorribbonl",
            "Base.2dw_winterties", "Base.2dw_wintertiem", "Base.2dw_wintertiel",
        } },
        { target = "overskirt", body = "base:belt", equip = false, ids = {
            "Base.pant03_nan1", "Base.pant03_nan1_L",
        } },
        { target = "right_thigh", body = "tdw:styleaccc", equip = false, ids = {
            "Base.2dw_reijulegbletsm", "Base.2dw_reijulegbletl",
        } },
        { target = "sleeves", body = "base:tshirt", equip = false, ids = {
            "Base.Tshirt_cat58",
        } },
        { target = "tail", body = "base:back", equip = "base:back", ids = {
            "Base.Bag_cat61", "Base.Bag_cat63",
        } },
        { target = "thigh_charm", body = "tdw:styleaccb", equip = false, ids = {
            "Base.2dw_subcultturebear",
        } },
        { target = "thigh_pouch", body = "tdw:styleaccb", equip = "tdw:styleaccb", ids = {
            "Base.2dw_skulllegbagsm", "Base.2dw_skulllegbagl",
        } },
        { target = "thigh_strap", body = "tdw:styleaccc", equip = false, ids = {
            "Base.2dw_psykhelegtie", "Base.2dw_huyukanolegacc",
        } },
        { target = "torso_strap", body = "tdw:styleaccb", equip = false, ids = {
            "Base.2dw_midnightbeltups", "Base.2dw_midnightbeltupm", "Base.2dw_midnightbeltupl",
            "Base.2dw_psykheuptie",
        } },
        { target = "waist_belt", body = "tdw:styleaccb", equip = false, ids = {
            "Base.2dw_fr7belta", "Base.2dw_fr7beltb", "Base.2dw_fr7beltc",
            "Base.2dw_scriptumbelt",
        } },
        { target = "wrist_jewelry", body = "tdw:styleaccc", equip = false, ids = {
            "Base.2dw_skullring",
        } },
        { target = "base:jacket", body = "base:jacketsuit", equip = false, relocate = true, ids = {
            "Base.2dw_academicjacket", "Base.2dw_midnightjackets", "Base.2dw_midnightjacketm",
            "Base.2dw_midnightjacketl", "Base.2dw_comfyouters", "Base.2dw_comfyouterm",
            "Base.2dw_comfyouterl", "Base.2dw_cartonjacket",
        } },
        { target = "base:jacket", body = "base:jackethat_bulky", equip = false, relocate = true, ids = {
            "Base.2dw_reapenforcehoodiedown", "Base.2dw_reapenforcehoodiedownmask", "Base.2dw_nekrosshoodied",
            "Base.2dw_nekrosshoodiemd",
        } },
        { target = "base:jacket_bulky", body = "base:jackethat_bulky", equip = false, relocate = true, ids = {
            "Base.2dw_lopearjacketD", "Base.2dw_lopearjacketm",
        } },
        { target = "base:torso1", body = "base:torsoextra", equip = false, relocate = true, ids = {
            "Base.clothes_cat71", "Base.clothes_cat71_L",
        } },
        { target = "base:cuirass", body = "base:tshirt", equip = false, relocate = true, ids = {
            "Base.2dw_cartonupper",
        } },
        { target = "base:cuirass", body = "tdw:stylevest", equip = false, relocate = true, ids = {
            "Base.2dw_reapenforcearmourneck",
        } },
        { target = "base:torsoextravestbullet", body = "tdw:stylevest", equip = false, relocate = true, ids = {
            "Base.2dw_nighthawkcables", "Base.2dw_nighthawkcablem", "Base.2dw_nighthawkcablel",
        } },
        { target = "ankle_guard", body = "base:socks", equip = false, relocate = true, ids = {
            "Base.2dw_skullankle",
        } },
        { target = "costume_hair", body = "base:ears", equip = false, relocate = true, ids = {
            "Base.hair_cat45", "Base.hair_cat54", "Base.hair_cat55",
            "Base.hair_cat60", "Base.hair_cat64", "Base.hair_cat65",
            "Base.hair_cat66", "Base.hair_cat67", "Base.hair_cat69",
            "Base.hair_cat72", "Base.hair_cat73",
        } },
        { target = "costume_face", body = "base:ears", equip = false, relocate = true, ids = {
            "Base.face5",
        } },
        { target = "base:necklace_long", body = "base:gorget", equip = false, relocate = true, ids = {
            "Base.2dw_psykhecard",
        } },
        { target = "base:necklace", body = "base:gorget", equip = false, relocate = true, ids = {
            "Base.2dw_bravadolace", "Base.2dw_fr7lace", "Base.2dw_skullchains",
            "Base.2dw_skullchainm", "Base.2dw_skullchainl", "Base.2dw_subcultturechain",
        } },
        { target = "bust_shape", body = "base:ammostrap", equip = "base:ammostrap", relocate = true, ids = {
            "Base.RuBag", "Base.RuBag1", "Base.RuBag2",
        } },
        { target = "base:neck_texture", body = "base:neck", equip = false, requiresItem = "Base.2dw_academictie", relocate = true, ids = {
            "Base.Tie_Full", "Base.Tie_Full_Spiffo", "Base.Tie_BowTieFull",
            "Base.TM_Tie_Full_Winter", "Base.TM_Tie_Full_Spiffo_Winter", "Base.TM_Tie_BowTieFull_Winter",
            "Base.neck_cat17", "Base.neck_cat22",
        } },
        { target = "reap_forearm_left", body = "base:forearm_right", equip = false, previous = "suqing_reap_watch:forearm_right", forearmSide = "Left", relocate = true, ids = {
            "Base.2dw_reapenforcearmourlal",
        } },
        { target = "bracelet_left", body = "base:leftwrist", equip = false, requiresItem = "Base.2dw_reapenforcearmourlal", relocate = true, ids = {
            "Base.Bracelet_BangleLeftGold", "Base.Bracelet_BangleLeftSilver", "Base.Bracelet_ChainLeftGold",
            "Base.Bracelet_ChainLeftSilver", "Base.Bracelet_LeftFriendshipTINT",
        } },
        { target = "reap_knee_left", body = "base:thigh_left", equip = false, relocate = true, ids = {
            "Base.2dw_reapenforcearmourkneel",
        } },
        { target = "reap_forearm_right", body = "base:forearm_left", equip = false, previous = "suqing_reap_watch:forearm_left", forearmSide = "Right", relocate = true, ids = {
            "Base.2dw_reapenforcearmourlar",
        } },
        { target = "bracelet_right", body = "base:rightwrist", equip = false, requiresItem = "Base.2dw_reapenforcearmourlar", relocate = true, ids = {
            "Base.Bracelet_BangleRightGold", "Base.Bracelet_BangleRightSilver", "Base.Bracelet_ChainRightGold",
            "Base.Bracelet_ChainRightSilver", "Base.Bracelet_RightFriendshipTINT",
        } },
        { target = "reap_knee_right", body = "base:thigh_right", equip = false, relocate = true, ids = {
            "Base.2dw_reapenforcearmourkneer",
        } },
    },
}
