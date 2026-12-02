
I_block = Class{}

-- map width, used for defaulting values
local visible_map_width = 27

-- possible areas for block
local areas = {
	['1'] = {['x'] = 1, ['y'] = 4},
	['2'] = {['x'] = 4, ['y'] = 1}
}

function I_block:init()

	-- gives block an id
	self.id = os.time()

	-- number of directions
	self.directions = 2

	-- direction, defaults to 1
	self.direction = '1'

	-- sets block type and area of block
	self.block_type = "I"
	self.area = {
		["x"] = 1,
		["y"] = 4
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
function I_block:struct_1()

	-- empty structure
	i_block = {}

	-- makes structure
	local x = 1
	for y = 1, 4 do
		i_block[(x*self.area["x"]) + (y*self.area["y"])] = "GREY"
	end 

	-- returns structure
	return i_block
end

-- structure function
function I_block:struct_2()

	-- empty structure
	i_block = {}

	-- makes structure
	local y = 1
	for x = 1, 4 do
		i_block[(x*self.area["x"]) + (y*self.area["y"])] = "GREY"
	end 

	-- returns structure
	return i_block
end

-- changes direction
function I_block:change_direction(r)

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
