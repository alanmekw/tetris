
-- includes utils
require 'utils/util'

-- makes map a class object
Map = Class{}

-- full blocks
FULL_BLOCKS = {
    ['BLUE'] = 1,
    ['GREEN'] = 9,
    ['GREY'] = 10,
    ['ORANGE'] = 11, 
    ['RED'] = 12,
    ['YELLOW'] = 13
}

-- empty blocks
EMPTY_BLOCKS = {
    ['BLUE'] = 3,
    ['GREEN'] = 4,
    ['GREY'] = 5, 
    ['ORANGE'] = 6,
    ['RED'] = 7,
    ['YELLOW'] = 8
}

-- empty
EMPTY_BLOCK1 = 2
EMPTY_BLOCK2 = 14

-- scroll speed of screen
local SCROLL_SPEED = 62

-- previous frame
local previous_frame
previous_frame = 0

-- current direction
local current_direction
current_direction = 0

-- local value to remeber current moving block type
local current_block_type
current_block_type = 0

function Map:init()

    -- music
    self.music = love.audio.newSource('sounds/tetris_theme.mp3', 'static')

    -- score
    self.score = 0

    -- all blocks ids
    self.all_blocks_ids = {}

    -- visbal area height and width
    self.visible_map_height = 14
    self.visible_map_width = 27

    -- table for all block id's
    self.block_ids = {}

    -- resets ids
    for x = 1, self.visible_map_width do
        for y = 1, self.visible_map_height + 1 do
            self.block_ids[tostring(x)..tostring(y)] = 'no_block'
        end
    end

    -- timer for when the block needs to go down
    self.current_frame = 0

    -- table for all blocks
    self.all_blocks = {}
    
    -- all block tables with their first item being the number of that type of block
    self.j_blocks = {}
    self.j_blocks[1] = 1
    self.all_blocks[1] = self.j_blocks

    self.l_blocks = {}
    self.l_blocks[1] = 1
    self.all_blocks[2] = self.l_blocks

    self.s_blocks = {}
    self.s_blocks[1] = 1
    self.all_blocks[3] = self.s_blocks

    self.z_blocks = {}
    self.z_blocks[1] = 1
    self.all_blocks[4] = self.z_blocks

    self.t_blocks = {}
    self.t_blocks[1] = 1
    self.all_blocks[5] = self.t_blocks

    self.i_blocks = {}
    self.i_blocks[1] = 1
    self.all_blocks[6] = self.i_blocks

    self.o_blocks = {}
    self.o_blocks[1] = 1
    self.all_blocks[7] = self.o_blocks

	-- generate spritesheet
	self.blocks = love.graphics.newImage('graphics/blocks.png')
	self.sprites = generateQuads(self.blocks, 16, 16)

	-- defaults to title screen
	self.game_state = "ts"

	-- creates tiles
	self.tile_width = 16
    self.tile_height = 16
    self.map_width = 30
    self.map_height = 28
    self.tiles = {}

    -- camera offsets
    self.camX = 0
    self.camY = -3

    -- map height and width in pixels
    self.map_height_pixels = self.map_height * self.tile_height
    self.map_width_pixels = self.map_width * self.tile_width

    -- sets all tiles to a grey empty block
    for y = 1, self.map_height do
    	for x = 1, self.map_width do
    		self:setTile(x, y, EMPTY_BLOCKS['GREY'])
    	end
    end

    -- music
    self.music:setLooping(true)
    self.music:setVolume(0.1)
    self.music:play()
end

function Map:update()

    -- title screen
	if self.game_state == "ts" then
        self:title_screen()

    -- tutorial screen
    elseif self.game_state == "tutorial" then
        self:tutorial()

    -- game over screen
    elseif self.game_state == "game over" then
        self:game_over()

    elseif self.game_state == "controls" then
        self:controls_screen()

    -- creates playing area then gets a new block
    elseif self.game_state == "play screen" then
        love.graphics.clear(50/255, 50/255, 50/255, 1)
        self.score = 0
        self:playing_screen()
        self.game_state = "new block"

    -- gets a new block
    elseif self.game_state == "new block" then

        -- adds points
        self:add_points(1)

        -- checks for full row of blocks
        self:check_full_row()

        -- saves the current blocks, block type and saves the current_block
        current_block_type = self:get_new_block()
        current_block = self.all_blocks[current_block_type][self.all_blocks[current_block_type][1]]

        -- renders block onto screen with x, y values and starts playing
        self:render_block(self:get_colour())

        -- checks if game over
        self:check_gameover(current_block)

    -- playing
    elseif self.game_state == "playing" then
        self:check_block(current_block)

    -- if about to move left then run move left
    elseif self.game_state == "move left" then
        self:move_left(current_block)
        self.game_state = "playing"

    -- if about to move right then run move right
    elseif self.game_state == "move right" then
        self:move_right(current_block)
        self.game_state = "playing"

    -- if in move down state, move down
    elseif self.game_state == "move down" then
        self:move_down(current_block)
        self.game_state = "playing"
    
    -- change direction
    elseif self.game_state == "change direction" then
        self:spin_block(current_block)
        self.game_state = "playing"

    end

    -- moves block down 1 every second
    if self.game_state ~= "ts" and
        self.game_state ~= "tutorial" and
            self.game_state ~= "game over" and
                self.game_state ~= "pause" and
                    self.game_state ~= "controls" then
        if current_block_type ~= 0 then
            if os.time() ~= current_frame then
                current_frame = os.time()
                self:move_down(current_block)
            end
        end
    end
end

-- updates current blocks id
function Map:change_ids(block, direction)

    for x = 1, block.area["x"] do
        for y = 1, block.area["y"] do
            
            -- tile at place in block
            tile_at = block.structs[direction][(y * block.area["y"]) + (x * block.area["x"])]

            -- updates id
            if tile_at ~= "no_block" then
                index = tostring(block.x + x)..tostring(block.y + y)
                self.block_ids[index] = block.id
            end
        end
    end
end

-- spins block
function Map:spin_block(block)

    -- unrenders block
    self:unrender_block(block)

    -- changes direction
    block:change_direction()

    -- checks for collision 
    if self:collision(block, 'left') == false and self:collision(block, 'right') == false then
        
        -- renders new block
        self:render_block(block.colour)

    else

        -- reverses direction change
        block:change_direction('r')

        -- renders new block
        self:render_block(block.colour)
    end
end

-- moves block down
function Map:move_down(block)

    -- unrenders blocks previous position
    self:unrender_block(block)

    -- adds one to current blocks x value and makes sure it doesn't go past the border
    block.y = math.min(block.y + 1 + block.area["y"],
        self.visible_map_height + 1) - block.area["y"]

    -- renders block
    self:render_block(block.colour)
end

-- moves current block right once
function Map:move_right(block)

    if self:collision(block, 'right') ~= true then

        -- unrenders blocks previous position
        self:unrender_block(block)

        -- adds one to current blocks x value and makes sure it doesn't go past the border
        block.x = math.min(block.x + 1 + block.area["x"],
            math.floor(self.visible_map_width * 0.8)) - block.area["x"]

        -- renders block
        self:render_block(block.colour)
    end
end

-- moves current block left once
function Map:move_left(block)

    if self:collision(block, 'left') ~= true then

        -- unrenders blocks previous position
        self:unrender_block(block)

        -- takes one away from current blocks x value and makes sure it doesn't go past the border
        block.x = math.max(block.x - 1,
            math.floor(self.visible_map_width * 0.2) + 1)

        -- renders block
        self:render_block(block.colour)
    end
end

-- collision for left and right
function Map:collision(block, side)

    -- block direction
    direction = block.direction

    for x = 1, block.area["x"] do
        for y = 1, block.area["y"] do

            -- tile at place in block
            tile_at = block.structs[direction][(y * block.area["y"]) + (x * block.area["x"])]

            -- if block in location
            if tile_at ~= "no_block" then
                
                -- index to id table
                index = tostring(block.x + x)..tostring(block.y + y)

                if side == "right" then

                    -- index of right block
                    index_right = tostring(block.x + x + 1)..tostring(block.y + y)
                    if self.block_ids[index] ~= self.block_ids[index_right] then
                        if self.block_ids[index_right] ~= "no_block" and self.block_ids[index_under] ~= nil then
                            return true end
                    end

                elseif side == "left" then

                    -- index of left block
                    index_left = tostring(block.x + x - 1)..tostring(block.y + y)
                    if self.block_ids[index] ~= self.block_ids[index_left] then
                        if self.block_ids[index_left] ~= "no_block" and self.block_ids[index_left] ~= nil then
                            return true end
                    end
                end
            end
        end
    end
    return false
end

-- adds to score with multiplier for number of rows deleted at once
function Map:add_points(multiplier)
    self.score = self.score + (10*multiplier)
end

-- deletes row at y value
function Map:delete_row(height, multiplier)

    -- does it for the ammount of rows found at once
    for rows = 0, multiplier do

        -- itterates over playable area
        for x = math.floor(self.visible_map_width * 0.2) + 2,
            math.floor(self.visible_map_width * 0.8) do

                -- index into block_ids
                index = tostring(x)..tostring(height)

                -- deletes id from block_ids of block
                self.block_ids[index] = "no_block"

                -- unrenders tile
                self:setTile(x, height, EMPTY_BLOCKS['GREY'])
        end
    end
end

-- moves everything down above a y value
function Map:move_row_down(height, multiplier)

    -- height
    y = height - 1

    -- does it for the ammount of rows found at once
    for rows = 0, multiplier do 

        -- itterates upwards on the tiles
        while y > 4 do

            -- itterates over playable area
            for x = math.floor(self.visible_map_width * 0.2) + 2,
                math.floor(self.visible_map_width * 0.8) do

                    -- original blocks index into block_ids
                    og_index = tostring(x)..tostring(y)

                    -- block underneaths index into block_ids
                    un_index = tostring(x)..tostring(y + 1)

                    -- makes id underneath equal current blocks id
                    self.block_ids[un_index] = self.block_ids[og_index]

                    -- renders blocks
                    self:setTile(x, y, EMPTY_BLOCKS['GREY'])
                    if self.block_ids[og_index] ~= nil and self.block_ids[og_index] ~= "no_block" then
                        self:setTile(x, y + 1, FULL_BLOCKS[self.all_blocks_ids[self.block_ids[og_index]].colour])
                    end

                    -- deletes the og index as no_block
                    self.block_ids[og_index] = "no_block"
            end

            -- itterates y down 
            y = y - 1
        end
    end
end

-- checks for a full row of block
function Map:check_full_row()

    -- number of rows found
    rows = 0

    -- goes through every possible height
    for y = 4, self.visible_map_height + 1 do

        -- counts blocks in a row
        block_counter = 0

        -- every block on height
        for x = 0, self.visible_map_width do

            -- index into block_ids
            index = tostring(x)..tostring(y)

            -- if theres a block
            if self.block_ids[index] ~= "no_block" and
                self.block_ids[index] ~= nil and
                    self.block_ids[index] ~= "border" then
                    block_counter = block_counter + 1
            end
        end

        -- if full row
        if block_counter == 15 then

            -- adds 1 to the number of rows found
            rows = rows + 1

            -- deletes row that needs to be deleted
            self:delete_row(y, rows)

            -- plays row deletion sound
            sounds['row_deleted']:play()

            -- moves every above deleted row down 1
            self:move_row_down(y, rows)

        end
    end

    -- adds points
    self:add_points(rows)
end

function Map:check_block(block)

    -- block direction
    direction = block.direction

    -- checks if block is touching the bottom border
    if (block.y + block.area["y"]) == self.visible_map_height + 1 then
        self:change_ids(block, direction)
        sounds['block_place']:play()
        self.game_state = "new block"
        return
    end

    -- checks if there is a block underneath the current block
    for x = 1, block.area["x"] do
        for y = 1, block.area["y"] do

            -- tile at place in block
            tile_at = block.structs[direction][(y * block.area["y"]) + (x * block.area["x"])]

            -- if block in location
            if tile_at ~= "no_block" then
                
                index_under = tostring(block.x + x)..tostring(block.y + y + 1)
                index = tostring(block.x + x)..tostring(block.y + y)

                -- block under
                if self.block_ids[index] ~= self.block_ids[index_under] then
                    if self.block_ids[index_under] ~= "no_block" and self.block_ids[index_under] ~= nil then
                        self:change_ids(block, direction) 
                        sounds['block_place']:play()
                        self.game_state = "new block" 
                    end
                end
            end
        end
    end
end

function Map:check_gameover(block)
    
    -- scans accross map width
    for x = 1, self.visible_map_width do

        -- index into block ids table
        index = tostring(x)..tostring(4)

        -- block under
        if self.block_ids[index] ~= "no_block" and self.block_ids[index] ~= "border" then
            self.game_state = "game over" return end
    end

    -- if there is no gameover than continue playing
    self.game_state = "playing"
end

-- controls screen
function Map:controls_screen()

    -- resets ids
    for x = 1, self.visible_map_width do
        for y = 1, self.visible_map_height + 1 do
            self.block_ids[tostring(x)..tostring(y)] = 'no_block'
        end
    end
    
    -- checks if not already in titlescreen
    if self:tileAt(16, 27) ~= EMPTY_BLOCKS['GREY'] then

        -- resets to title screen tiles
        for y = 1, self.map_height do
            for x = 1, self.map_width do
                self:setTile(x, y, EMPTY_BLOCKS['GREY'])
            end
        end
    end
end

-- game over screen
function Map:game_over()

    -- resets ids
    for x = 1, self.visible_map_width do
        for y = 1, self.visible_map_height + 1 do
            self.block_ids[tostring(x)..tostring(y)] = 'no_block'
        end
    end
    
    -- checks if not already in titlescreen
    if self:tileAt(16, 27) ~= EMPTY_BLOCKS['GREY'] then

        -- resets to title screen tiles
        for y = 1, self.map_height do
            for x = 1, self.map_width do
                self:setTile(x, y, EMPTY_BLOCKS['GREY'])
            end
        end
    end
end

-- playing screen tiles
function Map:playing_screen()

    -- resets ids
    for x = 1, self.visible_map_width do
        for y = 1, self.visible_map_height + 1 do
            self.block_ids[tostring(x)..tostring(y)] = 'no_block'
        end
    end

    -- sets only the middle tiles to be possible places for blocks
    for y = 1, self.visible_map_height + 1 do

        for x = 1, math.floor(self.visible_map_width * 0.2) do
            self:setTile(x, y, EMPTY_BLOCK1)    
        end

        for x = math.floor(self.visible_map_width * 0.8) + 2, self.visible_map_width do
            self:setTile(x, y, EMPTY_BLOCK1)
        end
    end


    -- sets border
    local x = math.floor(self.visible_map_width * 0.2) + 1
    for y = 1, self.visible_map_height + 1 do

        -- indexes into block ids table
        index_right = tostring(math.floor(self.visible_map_width * 0.2) + 1)..tostring(y)
        index_left = tostring(math.floor(self.visible_map_width * 0.8) + 1)..tostring(y)

        -- sets border in block_ids
        self.block_ids[index_right] = "border"
        self.block_ids[index_left] = "border"

        -- sets tiles
        self:setTile(math.floor(self.visible_map_width * 0.2) + 1, y, FULL_BLOCKS['GREY'])
        self:setTile(math.floor(self.visible_map_width * 0.8) + 1, y, FULL_BLOCKS['GREY'])
    end
end

-- titlescreen
function Map:title_screen()

    -- resets ids
    for x = 1, self.visible_map_width do
        for y = 1, self.visible_map_height + 1 do
            self.block_ids[tostring(x)..tostring(y)] = 'no_block'
        end
    end
	
    -- checks if not already in titlescreen
    if self:tileAt(16, 27) ~= EMPTY_BLOCKS['GREY'] then

        -- resets to title screen tiles
        for y = 1, self.map_height do
            for x = 1, self.map_width do
                self:setTile(x, y, EMPTY_BLOCKS['GREY'])
            end
        end
    end
end

-- tutorial tiles
function Map:tutorial()

    -- checks if not already in titlescreen
    if self:tileAt(16, 27) ~= EMPTY_BLOCKS['GREY'] then

        -- resets to tutorial screen tiles
        for y = 1, self.map_height do
            for x = 1, self.map_width do
                self:setTile(x, y, EMPTY_BLOCK1)
            end
        end
    end
end

-- gets a random colour from selection
function Map:get_colour()

    -- creates a selection of colours
    selection = {
        ['1'] = 'BLUE',
        ['2'] = 'GREEN',
        ['3'] = 'YELLOW',
        ['4'] = 'ORANGE',
        ['5'] = 'RED'
    }

    -- gets a random colour
    return selection[tostring(math.random(1, 5))]
end

-- unrenders block
function Map:unrender_block(block)

    -- block direction
    direction = block.direction

    -- goes through array of block for tile placements using the blocks area
    for x = 1, block.area["x"] do
        for y = 1, block.area["y"] do

            -- tile at place in block
            tile_at = block.structs[direction][(y * block.area["y"]) + (x * block.area["x"])]
            
            -- removes tiles from map
            if tile_at ~= "no_block" then
                self:setTile(block.x+x,
                block.y+y,
                EMPTY_BLOCKS['GREY'])
            end
        end
    end
end

-- renders the current block onto map
function Map:render_block(colour)

    -- gets current block
    block = self.all_blocks[current_block_type][self.all_blocks[current_block_type][1]]
    block.colour = colour

    -- block direction
    direction = block.direction

    -- goes through array of block for tile placements using the blocks area
    for i = 1, block.area["x"] do
        for j = 1, block.area["y"] do

            -- tile at place in block
            tile_at = block.structs[direction][(j * block.area["y"]) + (i * block.area["x"])]
            
            -- adds tile onto map and prints in terminal
            if tile_at ~= "no_block" then
                self:setTile(block.x+i, block.y+j, FULL_BLOCKS[block.colour])
            end
        end
    end 
end

-- gets a new block
function Map:get_new_block()

    -- picks random block between; t block, o block, i block, s block, z block, l block and j block
    block = math.random(1, 7)
    
    -- sets var equal to the number of blocks of the type of block chosen 
    var = self.all_blocks[block][1] + 1

    -- j block
    if block == 1 then
        -- "self.all_blocks[block]" access the table of the specific block
        -- "self.all_block[block][1] + 1" gets the number of current blocks of the specific block and adds 1
        -- "= J_block()" makes that location = that specific block class

        self.all_blocks[block][var] = J_block()
        self.all_blocks[block][1] = self.all_blocks[block][1] + 1
        self.all_blocks_ids[self.all_blocks[block][var].id] = self.all_blocks[block][var] 

    -- l block    
    elseif block == 2 then
        self.all_blocks[block][var] = L_block()
        self.all_blocks[block][1] = self.all_blocks[block][1] + 1
        self.all_blocks_ids[self.all_blocks[block][var].id] = self.all_blocks[block][var]

    -- s block
    elseif block == 3 then
        self.all_blocks[block][var] = S_block()
        self.all_blocks[block][1] = self.all_blocks[block][1] + 1
        self.all_blocks_ids[self.all_blocks[block][var].id] = self.all_blocks[block][var]

    -- z block
    elseif block == 4 then
        self.all_blocks[block][var] = Z_block()
        self.all_blocks[block][1] = self.all_blocks[block][1] + 1
        self.all_blocks_ids[self.all_blocks[block][var].id] = self.all_blocks[block][var]

    -- t block
    elseif block == 5 then
        self.all_blocks[block][var] = T_block()
        self.all_blocks[block][1] = self.all_blocks[block][1] + 1
        self.all_blocks_ids[self.all_blocks[block][var].id] = self.all_blocks[block][var]

    -- i block
    elseif block == 6 then
        self.all_blocks[block][var] = I_block()
        self.all_blocks[block][1] = self.all_blocks[block][1] + 1
        self.all_blocks_ids[self.all_blocks[block][var].id] = self.all_blocks[block][var]

    -- o block
    elseif block == 7 then
        self.all_blocks[block][var] = O_block()
        self.all_blocks[block][1] = self.all_blocks[block][1] + 1
        self.all_blocks_ids[self.all_blocks[block][var].id] = self.all_blocks[block][var]
    end

    -- returns block type
    return block
end


-- renders map
function Map:render()

    for y = 1, self.map_height do
        for x = 1, self.map_width do
            local tile = self:getTile(x, y)
            if tile ~= EMPTY_BLOCK2 then
                love.graphics.draw(self.blocks, self.sprites[tile],
                    (x - 1) * self.tile_width, (y - 1) * self.tile_height)
            end
        end
    end
end

-- gets the tile type at a given pixel coordinate
function Map:tileAt(x, y)
    return {
        x = math.floor(x / self.tile_width) + 1,
        y = math.floor(y / self.tile_height) + 1,
        id = self:getTile(math.floor(x / self.tile_width) + 1, math.floor(y / self.tile_height) + 1)
    }
end

-- returns an integer value for the tile at a given x-y coordinate
function Map:getTile(x, y)
    return self.tiles[(y - 1) * self.map_width + x]
end

-- sets a tile at a given x-y coordinate to an integer value
function Map:setTile(x, y, id)
    self.tiles[(y - 1) * self.map_width + x] = id
end