-- Register before item/recipe parsing. A late registration leaves cached null tags in place.
SuQingRecipeInputGuard = SuQingRecipeInputGuard or {}
local G = SuQingRecipeInputGuard
G.VERSION = "1.1.0"
G.tagId = "sapphcooking:strawberry"
G.electronics = { tagId = "newmusic:dismantleelectronic" }

local function ensureTag(entry)
    local ok, result = pcall(function()
        local location = ResourceLocation.of(entry.tagId)
        local tag = ItemTag.get(location)
        if tag then
            entry.registration = "existing"
            return tag
        end
        -- A duplicate registration can change the mapping before it throws.
        tag = ItemTag.register(entry.tagId)
        if not tag or ItemTag.get(location) ~= tag then error("tag lookup failed after registration") end
        entry.registration = "registered"
        return tag
    end)
    if ok then
        entry.tag, entry.error = result, nil
        print("[SuQingRecipeInputGuard] " .. entry.registration .. " " .. entry.tagId
            .. " before item and recipe parsing")
    else
        entry.tag, entry.error = nil, tostring(result)
        entry.registration = "registration-failed"
        print("[SuQingRecipeInputGuard] ERROR: " .. entry.tagId .. " early registration failed: " .. entry.error)
    end
end

ensureTag(G)
local mods = getActivatedMods and getActivatedMods()
if mods and mods:contains("NewMusic") then
    ensureTag(G.electronics)
else
    G.electronics.registration = "skipped"
end
return G
