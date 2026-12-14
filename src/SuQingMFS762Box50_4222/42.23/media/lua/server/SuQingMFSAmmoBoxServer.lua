if not isServer() then return end

local counts = require "SuQingMFSAmmoBoxCounts"
local verified
local installed = false

local function install()
    verified = counts.sync()
    local commands = MoreOptionsServerCommand
    if installed or not commands or not commands.Pack or not commands.Unpack then return end
    local pack, unpack = commands.Pack, commands.Unpack

    -- Let the existing server actions consume inputs and replicate the resulting items.
    -- The box definition and its validated recipe determine the amount on this server.
    commands.Pack = function(player, args)
        local rule = args and verified.pack[args.itemName]
        if rule then
            args = { itemName = args.itemName, giveType = "Base." .. rule.toitem, useNum = rule.inNum }
        end
        return pack(player, args)
    end
    commands.Unpack = function(player, args)
        local rule = args and verified.unpack[args.itemName]
        if rule then
            args = { itemName = args.itemName, giveType = "Base." .. rule.toitem, giveNum = rule.outNum }
        end
        return unpack(player, args)
    end
    installed = true
end

Events.OnServerStarted.Add(install)
