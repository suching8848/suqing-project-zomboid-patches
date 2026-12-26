-- Optional bridge for P4MySoCalledToy 1.8.2, 1.9.0 and 1.9.1. Load immediately BEFORE that mod.
-- The renderer it saves is local. Let the engine load its client module once
-- here, retaining the very same predecessor (including earlier tooltip mods).
if isServer() or not ISToolTipInv or ISToolTipInv._sqToyFluidGuard then return end
if not P4ModelKit or type(P4ModelKit.KIT_TYPES) ~= "table" then return end

local function skip(reason)
    print("[SuQingToyFluidTooltip] Skipped: " .. reason)
end

local id = "P4MySoCalledToy"
local info = getModInfoByID(id) or getModInfoByID("\\" .. id)
local version = info and info.getModVersion and tostring(info:getModVersion())
if version ~= "1.8.2" and version ~= "1.9.0" and version ~= "1.9.1" then
    return skip("unverified My So-Called Toy version " .. tostring(version))
end

local function path(value)
    if type(value) ~= "string" then return "" end
    return (value:gsub("^@", ""):gsub("\\", "/"):gsub("/$", ""):lower())
end
local root = path(info.getVersionDir and info:getVersionDir())
local function belongsTo(fn, file)
    if root == "" or type(fn) ~= "function" or type(getFilenameOfClosure) ~= "function" then return false end
    local ok, name = pcall(getFilenameOfClosure, fn)
    return ok and path(name) == root .. "/media/lua/" .. file
end

local previous = ISToolTipInv.render
local client = "client/p4modelkitclient.lua"
if not belongsTo(P4ModelKit.getProgress, "shared/p4modelkit.lua") then
    return skip("unverified model kit source")
end
if type(previous) ~= "function" or belongsTo(previous, client) then
    return skip("load before P4MySoCalledToy")
end

require "P4ModelKitClient"
local renderKit = ISToolTipInv.render
if renderKit == previous or not belongsTo(renderKit, client) then
    return skip("unverified model kit renderer or load order")
end

function ISToolTipInv:render(...)
    local obj = self.item
    -- FluidContainer and fluid resources support DoTooltip but not getFullType.
    if obj and not instanceof(obj, "InventoryItem") then
        return previous(self, ...)
    end
    return renderKit(self, ...)
end
ISToolTipInv._sqToyFluidGuard = true
print("[SuQingToyFluidTooltip] 1.0.2 ready for My So-Called Toy " .. version)

