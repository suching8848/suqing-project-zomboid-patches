require("SuQingGFL2MFSParts/InspectionSource")("core",
    "media/lua/client/UI/risky_inspect_core.lua", 826555258, 42475, {
    { [[local function getpartmodel(weapon, scene)
    for i, v in pairs(partlist) do
        local part = weapon:getWeaponPart(v)]],
      [[local function getpartmodel(weapon, scene)
    for i, v in pairs(partlist) do
        local part = SQGFLParts.visualPart(weapon, v)]] },
    { [[    for i, v in pairs(partlist) do
        if weapon:getWeaponPart(v) then
            local item = ScriptManager.instance:getItem(weapon:getWeaponPart(v):getFullType())]],
      [[    for i, v in pairs(partlist) do
        if SQGFLParts.visualPart(weapon, v) then
            local item = ScriptManager.instance:getItem(weapon:getWeaponPart(v):getFullType())]] },
    { [[    for uy, ur in pairs(partlist) do
        if weapon:getWeaponPart(ur) then]],
      [[    for uy, ur in pairs(partlist) do
        if SQGFLParts.visualPart(weapon, ur) then]] },
})
