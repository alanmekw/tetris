
S_block = Class{}

-- map width, used for defaulting values
local visible_map_width = 27

-- possible areas for block
local areas = {
	['1'] = {['x'] = 2, ['y'] = 3},
	['2'] = {['x'] = 3, ['y'] = 2}
}

DIRECTION = nil

function S_block:init()

	-- gives block an id
	self.id = os.time()

	-- empty structures
	self.s_blocks = {
		['1'] = {},
		['2'] = {}
	}

	-- number of directions
	self.directions = 2

	-- direction, defaults to 1
	self.direction = '1'

	-- sets block type and area of block
	self.block_type = "S"
	self.area = {
		["x"] = 2,
		["y"] = 3
	}

	-- inits x and y values and defaults to center
	self.x = math.floor(visible_map_width * 0.5) - math.floor(self.area["x"] / 2)
	self.y = 2

	-- colour of block
	self.colour = ""

	-- directional structures
	self.structs = {
		['1'] = self:struct_1(),
		['2'] = self:struct_2()
	}
end

-- structure function
function S_block:struct_1()

	-- empty structure
	s_block = self.s_blocks['1']

	-- makes structure
	for y = 1, 3 do
		for x = 1, 2 do
			
			if x == 1 and y == 1 then
				s_block[(x*self.area["x"]) + (y*self.area["y"])] = "GREY"

			elseif x == 2 and y == 3 then
				s_block[(x*self.area["x"]) + (y*self.area["y"])] = "GREY"

			elseif y == 2 then
				s_block[(x*self.area["x"]) + (y*self.area["y"])] = "GREY"

			else
				s_block[(x*self.area["x"]) + (y*self.area["y"])] = "no_block"
			end
		end
	end

	-- returns structure
	return s_block
end

-- structure function
function S_block:struct_2()

	-- empty structure
	s_block = self.s_blocks['2']

	-- makes structure
	for y = 1, 3 do
		for x = 1, 2 do
			
			if x == 2 and y == 1 then
				s_block[(x*self.area["x"]) + (y*self.area["y"])] = "GREY"

			elseif x == 1 and y == 3 then
				s_block[(x*self.area["x"]) + (y*self.area["y"])] = "GREY"

			elseif y == 2 then
				s_block[(x*self.area["x"]) + (y*self.area["y"])] = "GREY"

			else
				s_block[(x*self.area["x"]) + (y*self.area["y"])] = "no_block"
			end
		end
	end

	-- returns structure
	return s_block
end

-- changes direction
function S_block:change_direction(r)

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
