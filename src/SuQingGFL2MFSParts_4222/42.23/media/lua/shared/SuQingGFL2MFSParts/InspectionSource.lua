local Parts = require "SuQingGFL2MFSParts/Parts"
local mfs = "ModernFirearmsSystem"

local function readSource(path)
    local reader = getModFileReader(mfs, path, false)
    if not reader then return nil end
    local lines = {}
    local ok, reason = pcall(function()
        while true do
            local line = reader:readLine()
            if line == nil then break end
            lines[#lines + 1] = line
        end
    end)
    reader:close()
    if not ok then error(reason) end
    return table.concat(lines, "\n")
end

local function matches(text, expectedHash, expectedLength)
    local hash, size = 0, 0
    for i = 1, #text do
        local byte = text:byte(i)
        if byte > 0 and byte < 128 then
            hash = (hash * 131 + byte) % 1000000007
            size = size + 1
        end
    end
    return hash == expectedHash and size == expectedLength
end

return function(section, path, expectedHash, expectedLength, edits)
    local source = readSource(path)
    if not source then
        print("[SuQingGFL2MFSParts] cannot read MFS inspection source " .. path)
        return
    end
    local adapted = not isClient() and not isServer() and matches(source, expectedHash, expectedLength)
    local text = source
    if adapted then
        for _, edit in ipairs(edits) do
            local first, last = text:find(edit[1], 1, true)
            if not first or text:find(edit[1], last + 1, true) then
                adapted = false
                break
            end
            text = text:sub(1, first - 1) .. edit[2] .. text:sub(last + 1)
        end
    end
    local scope = getModInfoByID(mfs) or getModInfoByID(string.char(92) .. mfs)
    local origin = scope and scope:getVersionDir() or mfs
    local preamble = 'local SQGFLParts = require "SuQingGFL2MFSParts/Parts"\n'
    local chunk, reason = loadstring(adapted and (preamble .. text) or source, "@" .. origin .. "/" .. path)
    if not chunk then error(reason) end
    chunk()
    Parts.inspection[section] = adapted
end
