
T_block = Class{}

-- map width, used for defaulting values
local visible_map_width = 27

-- possible areas for block
local areas = {
	['1'] = {['x'] = 3, ['y'] = 2},
	['2'] = {['x'] = 2, ['y'] = 3},
	['3'] = {['x'] = 3, ['y'] = 2},
	['4'] = {['x'] = 2, ['y'] = 3}
}

function T_block:init()

	-- gives block an id
	self.id = os.time()

	-- empty structures
		self.t_blocks = {
			['1'] = {},
			['2'] = {},
			['3'] = {},
			['4'] = {}
		}


	-- number of directions
	self.directions = 4

	-- direction, defaults to 1
	self.direction = '1'

	-- sets block type and area of block
	self.block_type = "T"
	self.area = {
		["x"] = 3,
		["y"] = 2
	}

	-- inits x and y values and defaults to center
	self.x = math.floor(visible_map_width * 0.5) - math.floor(self.area["x"] / 2)
	self.y = 2

	-- colour of block
	self.colour = ""

	-- directional structures
	self.structs = {
		['1'] = self:struct_1(),
		['2'] = self:struct_2(),
		['3'] = self:struct_3(),
		['4'] = self:struct_4()
	}
end

-- structure function
function T_block:struct_1()
	
	-- empty structure
	t_block = self.t_blocks['1']

	-- makes structure
	for y = 1, 2 do
		for x = 1, 3 do

			if x == 2 or y == 1 then
				t_block[(x*self.area["x"]) + (y*self.area["y"])] = "GREY"

			else
				t_block[(x*self.area["x"]) + (y*self.area["y"])] = "no_block"
			end
		end
	end

	-- returns structure
	return t_block
end

-- structure function
function T_block:struct_2()

	-- empty structure
	t_block = {}

	-- makes structure
	for y = 1, 2 do
		for x = 1, 3 do

			if x == 2 or y == 1 then
				t_block[(x*self.area["x"]) + (y*self.area["y"])] = "GREY"

			else
				t_block[(x*self.area["x"]) + (y*self.area["y"])] = "no_block"
			end
		end
	end

	-- returns structure
	return t_block
end

-- structure function
function T_block:struct_3()

	-- empty structure
	t_block = self.t_blocks['3']

	-- makes structure
	-- makes structure
	for y = 1, 2 do
		for x = 1, 3 do

			if x == 2 or y == 2 then
				t_block[(x*self.area["x"]) + (y*self.area["y"])] = "GREY"

			else
				t_block[(x*self.area["x"]) + (y*self.area["y"])] = "no_block"
			end
		end
	end

	-- returns structure
	return t_block
end

-- structure function
function T_block:struct_4()

	-- empty structure
	t_block = {}

	-- makes structure
	for y = 1, 2 do
		for x = 1, 3 do

			if x == 2 or y == 2 then
				t_block[(x*self.area["x"]) + (y*self.area["y"])] = "GREY"

			else
				t_block[(x*self.area["x"]) + (y*self.area["y"])] = "no_block"
			end
		end
	end

	-- returns structure
	return t_block
end

-- changes direction
function T_block:change_direction(r)
	
	-- possible argument
	r = r or false
	
	-- direction change reveres requested
	if r == 'r' then

		-- changes self.direction
		if tonumber(self.direction) ~= 1 then
			self.direction = tostring(tonumber(self.direction) - 1)
		else self.direction = tostring(self.directions) end
	else

		-- changes self.direction
		if tonumber(self.direction) ~= self.directions then
			self.direction = tostring(tonumber(self.direction) + 1)
		else self.direction = '1' end
	end

	-- changes area
	self.area = areas[self.direction]

end