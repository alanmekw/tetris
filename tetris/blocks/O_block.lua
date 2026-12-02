
O_block = Class{}

-- map width, used for defaulting values
local visible_map_width = 27

-- possible areas for block
local areas = {
	['1'] = {['x'] = 2, ['y'] = 2}
}

function O_block:init()

	-- gives block an id
	self.id = os.time()

	-- number of directions
	self.directions = 1

	-- direction defaults to 1 and number of possible directions
	self.direction = '1'

	-- sets block type and area of block
	self.block_type = "O"
	self.area = {
		["x"] = 2,
		["y"] = 2
	}

	-- inits x and y values and defaults to center
	self.x = math.floor(visible_map_width * 0.5) - math.floor(self.area["x"] / 2)
	self.y = 2

	-- colour of block
	self.colour = ""

	-- directional structures
	self.structs = {
		['1'] =  self:struct_1()
	}
end

-- structure function
function O_block:struct_1()

	-- empty structure
	o_block = {}

	-- makes structure
	for y = 1, 2 do
		for x = 1, 2 do
			o_block[(x*self.area["y"]) + (y*self.area["x"])] = "GREY"
		end
	end

	-- returns structure
	return o_block
end

-- placeholder
function O_block:change_direction(r)
	r = false
	return
end