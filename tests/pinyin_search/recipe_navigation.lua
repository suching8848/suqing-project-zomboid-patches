-- Standalone Lua 5.1, from the repository root:
-- lua tests/pinyin_search/recipe_navigation.lua
-- In an isolated Kahlua environment, the runner can provide loadCompat instead.
local loadCompat = loadCompat or function()
    dofile("release-42.23/mods/Pinyin_UI_4221_LocalCompat/42.23/media/lua/client/PinyinSafeCompat.lua")
end
local count, nativeCalls, fallbackCalls = 0, 0, 0
local function check(ok, label)
    if not ok then error("Pinyin regression: " .. label) end
    count = count + 1
end
local function list(...)
    local t = {...}
    t.add = function(self, obj) table.insert(self, obj) end
    t.get = function(self, i) return self[i + 1] end
    t.size = function(self) return #self end
    return t
end
local function item(id, name)
    return {getFullName=function() return id end, getDisplayName=function() return name end}
end
local function recipe(input, output)
    local blank, ins, outs = {}, {}, {}
    blank.getPossibleInputItems=function() return nil end
    blank.getPossibleResultItems=function() return nil end
    ins.getPossibleInputItems=function() return input end
    outs.getPossibleResultItems=function() return output end
    return {
        getName=function() return "MakeWoodenBarCastMold" end,
        getTranslationName=function() return "制作木制条状铸模" end,
        getInputs=function() return list(blank,ins) end,
        getOutputs=function() return list(blank,outs) end
    }
end
local function fallback() fallbackCalls=fallbackCalls+1 end
ISHandCraftPanel={filterRecipeList=fallback}
ISBuildPanel={filterRecipeList=fallback}
NC_HandCraftPanel={filterRecipeList=fallback}
NB_BuildingPanel={filterRecipeList=fallback}
ISInventoryPane=nil
local install, language = nil, "CN"
Events={OnGameStart={Add=function(f) install=f end}}
Translator={getLanguage=function() return {name=function() return language end} end}
ArrayList={new=list}
getSpecificPlayer=function() return nil end
getText=function(key) return key end
require=function(key)
    if key=="pinyin" then
        return function(text)
            if text=="木制条状铸模" then return "muzhitiaozhuangzhumo mztzzm" end
            return ""
        end
    end
    return {}
end
loadCompat()
language="EN"
install()
check(NC_HandCraftPanel.filterRecipeList==fallback, "non-Chinese UI untouched")
language="CN"
install()
install()
local wood=item("Base.WoodenBarCastMold","木制条状铸模")
local plank=item("Base.Plank","木板")
local clay=item("Base.ClayBarMoldUnfired","模具")
local longer=item("Base.WoodenBarCastMoldExtra","木制条状铸模")
local modded=item("Other.WoodenBarCastMold","木制条状铸模")
local make=recipe(list(plank),list(plank,wood))
local press=recipe(list(plank,wood),list(clay))
local extra=recipe(list(longer),list(longer,modded))
local exact="!Base.WoodenBarCastMold"
local all=list(make,press,extra)
local logic={
    setRecipes=function(self,v) self.found=v end,
    filterRecipeList=function(self,q,cat)
        nativeCalls=nativeCalls+1
        check(q=="" and cat=="Carpentry", "category forwarded")
    end,
    getAllBuildableRecipes=function() return list(press) end
}
local function run(panel,mode,q,expected,source)
    local p={recipeListPanel={_filterMode=mode},logic=logic,_filterString=q,
        _categoryString="Carpentry",_ncSourceRecipeList=all,craftBench=source}
    logic.found=nil
    local n=nativeCalls
    panel.filterRecipeList(p)
    check(nativeCalls==n+1 and p._filterString==q and not p._pinyinSafeFiltering,"query and recursion guard")
    check(logic.found and #logic.found==#expected,mode.." / "..q)
    for i=1,#expected do check(logic.found[i]==expected[i],"exact item or order") end
end
run(NC_HandCraftPanel,"OutputName",exact,{make})
run(NC_HandCraftPanel,"InputName",exact,{press})
run(NC_HandCraftPanel,"OutputName"," !base.woodenbarcastmold ",{make})
run(NC_HandCraftPanel,"OutputName","!Other.WoodenBarCastMold",{extra})
run(NC_HandCraftPanel,"RecipeName",exact.."-@-OutputName",{make})
run(NC_HandCraftPanel,"OutputName","!Base.WoodenBarCast",{})
run(NC_HandCraftPanel,"OutputName","!",{})
run(NC_HandCraftPanel,"InputName","!",{})
run(NC_HandCraftPanel,"OutputName","Base.WoodenBarCastMold",{make,extra})
run(NC_HandCraftPanel,"InputName","plank",{make,press})
run(NC_HandCraftPanel,"OutputName","木制条状",{make,extra})
run(NC_HandCraftPanel,"OutputName","mztzzm",{make,extra})
run(NC_HandCraftPanel,"InputName","muzhitiao",{press,extra})
run(NC_HandCraftPanel,"RecipeName","制作木制",{make,press,extra})
run(NC_HandCraftPanel,"OutputName","",all)
run(ISHandCraftPanel,"OutputName",exact,{}, {getRecipes=function() return list(press) end})
run(ISHandCraftPanel,"OutputName",exact,{make}, {getRecipes=function() return all end})
run(ISBuildPanel,"InputName",exact,{press})
run(NB_BuildingPanel,"InputName",exact,{press})
NC_HandCraftPanel.filterRecipeList({_filterString="abc",_filterMode="Future",logic=logic,_ncSourceRecipeList=all})
ISHandCraftPanel.filterRecipeList({_filterString="abc",logic=logic})
check(fallbackCalls==2,"unknown mode and missing source")
local group={name="木制条状铸模",items={},_cleanUICategoryKey="Tools"}
local inv={itemslist={group},searchMode="both",searchCategoryText="Food",searchText="mztzzm"}
local highlight=PinyinSafeCompat.applyInventoryPinyinMatches
highlight(inv,false)
check(not group.matchesSearch,"category excludes")
inv.searchCategoryText="Tools"
highlight(inv,false)
check(group.matchesSearch,"inventory pinyin")
inv.searchText=""
highlight(inv,false)
check(group.matchesSearch,"category only")
inv.searchMode="name"
highlight(inv,false)
check(not group.matchesSearch,"clear highlight")
return count
