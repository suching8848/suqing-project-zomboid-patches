-- One end of the five-panel exhibition poster is attached to the author's WallSE pillar.
-- B42's native cursor, action and grid lookup normally enumerate solid wall faces only.
local panel = "nekoneko_haibao_nijigen_8"
local exhibition = {}
for i = 8, 12 do
    exhibition["nekoneko_haibao_nijigen_" .. i] = true
end

local function atGalleryCorner(square)
    return square and square:getX() == 12680 and square:getY() == 8654 and square:getZ() == 2
end

local function galleryPillar(square)
    if not atGalleryCorner(square) then return end
    local objects = square:getObjects()
    for i = objects:size() - 1, 0, -1 do
        local host = objects:get(i)
        local sprite = host:getSprite()
        if sprite and sprite:getName() == "nekoneko_walls_55" then
            return host
        end
    end
end

local function endPanelOn(host)
    local children = host and host:getChildSprites()
    if children then
        for i = children:size() - 1, 0, -1 do
            local child = children:get(i)
            local sprite = child:getParentSprite()
            if sprite and sprite:getName() == panel then return child, sprite end
        end
    end
end

local function install()
    if isClient() or isServer() or ISMoveableSpriteProps.suQingNekomataCornerInstalled then return end

    local find = ISMoveableSpriteProps.findOnSquare
    function ISMoveableSpriteProps:findOnSquare(square, name)
        local host, instance = find(self, square, name)
        if host or name ~= panel then return host, instance end
        host = galleryPillar(square)
        instance = endPanelOn(host)
        if instance then return host, instance end
    end

    local getObjects = ISMoveableCursor.getObjectList
    function ISMoveableCursor:getObjectList()
        local list = getObjects(self)
        local host = galleryPillar(self.currentSquare)
        local _, sprite = endPanelOn(host)
        if sprite then
            for _, entry in ipairs(list) do
                if entry.object == host and entry.moveProps.spriteName == panel then return list end
            end
            local props = ISMoveableSpriteProps.new(sprite)
            if props.isMoveable and self:shouldAddObject(host, props) then
                table.insert(list, {object = host, moveProps = props, isWall = true})
            end
        end
        return list
    end

    local newAction = ISMoveablesAction.new
    function ISMoveablesAction:new(character, square, mode, name, object, direction, item, cursor)
        local action = newAction(self, character, square, mode, name, object, direction, item, cursor)
        if mode == "pickup" and name == panel and object and object == galleryPillar(square) then
            local _, sprite = endPanelOn(object)
            if sprite then
                action.moveProps = ISMoveableSpriteProps.new(sprite)
                action.maxTime = action:getDuration()
            end
        end
        return action
    end

    local getWall = ISMoveableSpriteProps.getWallForFacing
    function ISMoveableSpriteProps:getWallForFacing(square, direction, mode)
        local wall = getWall(self, square, direction, mode)
        if wall then return wall end
        if direction == "E" and exhibition[self.spriteName] and (not mode or mode == "Wall") then
            return galleryPillar(square)
        end
    end
    ISMoveableSpriteProps.suQingNekomataCornerInstalled = true
end

Events.OnGameStart.Add(install)
