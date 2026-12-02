
-- imports modules
Class = require 'utils/class'
push = require 'utils/push'

-- imports map
require 'Map'

-- imports all block modules
require 'blocks/L_block'
require 'blocks/J_block'
require 'blocks/Z_block'
require 'blocks/S_block'
require 'blocks/O_block'
require 'blocks/T_block'
require 'blocks/I_block'

-- sets a variable to map
map = Map()

-- seed RNG
math.randomseed(os.time())

-- current colour
colour = 0

-- creates a table with the 5 different colour values
colours = {
		-- blue 3, 65, 174
		["0"] = {["r"] = 3/255, ["b"] = 65/255, ["g"] = 174/255},
		["1"] = {["r"] = 3/255, ["b"] = 65/255, ["g"] = 174/255},

		-- green 114, 203, 59
		["2"] = {["r"] = 114/255, ["b"] = 203/255, ["g"] = 59/255},
		["3"] = {["r"] = 114/255, ["b"] = 203/255, ["g"] = 59/255},

		-- yellow 255, 213, 0
		["4"] = {["r"] = 255/255, ["b"] = 213/255, ["g"] =  0/255},
		["5"] = {["r"] = 255/255, ["b"] = 213/255, ["g"] =  0/255},

		-- orange 255, 151, 28
		["6"] = {["r"] = 255/255, ["b"] = 151/255, ["g"] = 28/255},
		["7"] = {["r"] = 255/255, ["b"] = 151/255, ["g"] = 28/255},

		-- red 255, 50, 19
		["8"] = {["r"] = 255/255, ["b"] = 50/255, ["g"] = 19/255},
		["9"] = {["r"] = 255/255, ["b"] = 50/255, ["g"] = 19/255}
	}

-- gets a second variable to compare os.time with every frame
second = 0

-- virtual resolution
VIRTUAL_HEIGHT = 240
VIRTUAL_WIDTH = 432

-- actual resolution
WINDOW_HEIGHT = 711
WINDOW_WIDTH = 1280

-- sets default zoom filtering to be nearest
love.graphics.setDefaultFilter('nearest', 'nearest')

function love.load()

	-- Creates a fonts for a more retro vibe
	small_font = love.graphics.newFont('utils/fonts/font.ttf', 8)
	medium_font = love.graphics.newFont('utils/fonts/font.ttf', 16)
	big_font = love.graphics.newFont('utils/fonts/font.ttf', 32)

	-- audio
	sounds = {
		['block_place'] = love.audio.newSource('sounds/blockplace.wav', 'static'),
		['row_deleted'] = love.audio.newSource('sounds/rowdeletion.wav', 'static')
	}

	-- sets up virtual screen resolution for an authentic retro feel
	push:setupScreen(VIRTUAL_WIDTH, VIRTUAL_HEIGHT, WINDOW_WIDTH, WINDOW_HEIGHT, {
        fullscreen = false,
        resizable = false
    })

	-- sets title
    love.window.setTitle('Tetris')
end

-- called whenever window is resized
function love.resize(w, h)
    push:resize(w, h)
end

function love.keypressed(key)

	-- titlescreen
	if map.game_state == "ts" then

		-- starts game
		if key == 'return' then
			map.game_state = "play screen"
		
		-- controls 
		elseif key == 'c' then
			map.game_state = "controls"
		
		-- quits
		elseif key == 'escape' then
			love.event.quit()
		end

	-- controls screen
	elseif map.game_state == "controls" then

		-- returns to home scren
		if key == 'h' then
			map.game_state = "ts"
		end

	-- end screen
	elseif map.game_state == "game over" then

		-- restarts
		if key == 'return' then
			map.game_state = "play screen"

		-- exits
		elseif key == 'escape' then
			love.event.quit()
		
		end

	-- if escape key is pressed : goes to a pause screen 
	elseif key == 'escape' then
		map.game_state = "pause"

	-- if in pause screen
	elseif map.game_state == "pause" then
		
		-- exits
		if key == 'return' then
			love.event.quit()

		-- if t key is pressed : goes to tutorial screen
		elseif key == 't' then
			map.game_state = "tutorial"

		-- if h is pressed, returns to titlescreen
		elseif key == 'h' then
			map.game_state = "ts"

		-- resumes playing
		else
			map.game_state = "playing"

		end

	-- goes to playing screen if in new block and return key was pressed
	elseif map.game_state == "new block" then
		if key == 'return' then
			map.game_state = "playing"
		end
	
	-- if in playing state check if a or d was pressed
	elseif map.game_state == "playing" then

		-- change state to move left
		if key == 'a' then
			map.game_state = "move left"

		-- change state to move right
		elseif key == 'd' then
			map.game_state = "move right"

		-- change state to move down
		elseif key == 's' then
			map.game_state = "move down"

		-- changes direction
		elseif key == 'space' then
			map.game_state = "change direction"
		end
	end
end

function love.update(dt)
	map:update(dt)
end

function love.draw()

	-- applys push
	push:apply('start')

	-- title screen
	if map.game_state == 'ts' then

		-- clears screen
		love.graphics.clear(50/255, 50/255, 50/255, 1)

		-- renders map object onto the screen
    	love.graphics.translate(math.floor(-map.camX + 0.5), math.floor(-map.camY + 0.5))
    	map:render()

    	-- sets font and prints the title screen text
		love.graphics.setFont(big_font)
		print_welcomeScreen()
		love.graphics.setFont(small_font)
    
    -- tutorial screen
    elseif map.game_state == "tutorial" then

    	-- clears screen
    	love.graphics.clear(50/255, 50/255, 50/255, 1)

    	-- renders map object onto the screen
    	love.graphics.translate(math.floor(-map.camX + 0.5), math.floor(-map.camY + 0.5))
    	map:render()

    	-- sets font and prints tutorial screen text
    	love.graphics.setFont(medium_font)
    	print_tutorialScreen()
    	love.graphics.setFont(small_font) 

    -- pause screen
    elseif map.game_state == "pause" then

    	-- clears screen and prints quit_screen screen text
    	love.graphics.clear(50/255, 50/255, 50/255, 1)
    	pause()

    -- end screen
	elseif map.game_state == "game over" then

		-- clears screen and prints gameover screen text
    	love.graphics.clear(50/255, 50/255, 50/255, 1)
    	print_endScreen()

    elseif map.game_state == "playing" then

    	--	clears screen, prints score and renders everything
    	love.graphics.clear(50/255, 50/255, 50/255, 1)
    	map:render()
    	print_score()

    elseif map.game_state == "controls" then

    	-- clears screen and prints controls
    	love.graphics.clear(50/255, 50/255, 50/255, 1)
    	map:render()
    	print_controls()

    -- other screens
    else

    	-- renders all objects
    	map:render()
	end

	-- ends push application
	push:apply('end')
end

-- displays FPS, mainly for testing
function displayFPS()
    -- simple FPS display across all states
    love.graphics.setFont(small_font)
    love.graphics.setColor(0, 255, 0, 255)
    love.graphics.print('FPS: ' .. tostring(love.timer.getFPS()), 10, 10)
end

-- gets a new colour
function get_colour()

	-- checks if 2 seconds have passed, if not return the previous colour
	if os.time() ~= second then
		second = os.time()
	else
		return colour
	end

	-- gets random val between 1 and 10
	colour = tostring(os.time() % 10)
	return colour
end

function print_tutorialScreen()

	-- gets a new colour and sets it for all text
	new_colour = colours[get_colour()]
	love.graphics.setColor(new_colour["r"], new_colour["b"], new_colour["g"], 1)

	-- prints text
	love.graphics.printf("welcome to the tutorial", 0, VIRTUAL_HEIGHT * 0.3, VIRTUAL_WIDTH, 'center')
	love.graphics.printf("move right to continue\n------>", 0, VIRTUAL_HEIGHT * 0.4, VIRTUAL_WIDTH, 'center')
end

function print_welcomeScreen()

	-- gets a new colour and sets it for all text
	new_colour = colours[get_colour()]
	love.graphics.setColor(new_colour["r"], new_colour["b"], new_colour["g"], 1)

	-- prints text
	love.graphics.printf("T E T R I S !", 0, VIRTUAL_HEIGHT * 0.3, VIRTUAL_WIDTH, 'center')
	love.graphics.setFont(medium_font)
	love.graphics.printf("PRESS 'enter' TO PLAY", 0, VIRTUAL_HEIGHT * 0.45, VIRTUAL_WIDTH, 'center')
	love.graphics.printf("press 'c' to see controls", 0, VIRTUAL_HEIGHT * 0.55, VIRTUAL_WIDTH, 'center')
end

function pause()

	-- gets a new colour and sets it for all text
	new_colour = colours[get_colour()]
	love.graphics.setColor(new_colour["r"], new_colour["b"], new_colour["g"], 1)

	-- prints text
	love.graphics.setFont(medium_font)
	love.graphics.printf("PRESS 'enter' TO QUIT", 0, VIRTUAL_HEIGHT * 0.45, VIRTUAL_WIDTH, 'center')
	love.graphics.printf("PRESS 'h' TO RETURN TO TITLESCREEN", 0, VIRTUAL_HEIGHT * 0.6, VIRTUAL_WIDTH, 'center')
	love.graphics.printf("PRESS ANYTHING ELSE TO RESUME", 0, VIRTUAL_HEIGHT * 0.75, VIRTUAL_WIDTH, 'center')
end

function print_endScreen()

	-- gets a new colour and sets it for all text
	new_colour = colours[get_colour()]
	love.graphics.setColor(new_colour["r"], new_colour["b"], new_colour["g"], 1)

	-- prints text
	love.graphics.setFont(big_font)
	love.graphics.printf("Game Over", 0, VIRTUAL_HEIGHT * 0.3, VIRTUAL_WIDTH, 'center')

	love.graphics.setFont(medium_font)
	love.graphics.printf("your score is "..map.score, 0, VIRTUAL_HEIGHT * 0.4, VIRTUAL_WIDTH, 'center')
	love.graphics.printf("press 'enter' to retry and press 'esc' to quit", 0, VIRTUAL_HEIGHT * 0.5, VIRTUAL_WIDTH, 'center')
end

function print_score()

	-- gets a new colour and sets it for all text
	new_colour = colours[get_colour()]
	love.graphics.setColor(new_colour["r"], new_colour["b"], new_colour["g"], 1)

	-- sets font
	love.graphics.setFont(medium_font)

	-- prints test
	love.graphics.printf("current score:"..map.score, 0, VIRTUAL_HEIGHT * 0.2, VIRTUAL_WIDTH * 0.2, 'center')
end

function print_controls()

	-- gets a new colour and sets it for all text
	new_colour = colours[get_colour()]
	love.graphics.setColor(new_colour["r"], new_colour["b"], new_colour["g"], 1)

	-- sets font
	love.graphics.setFont(medium_font)

	-- prints test
	love.graphics.printf("press 'esc' to pause game", 0, VIRTUAL_HEIGHT * 0.3, VIRTUAL_WIDTH, 'center')
	love.graphics.printf("use a, s, d to move", 0, VIRTUAL_HEIGHT * 0.4, VIRTUAL_WIDTH, 'center')
	love.graphics.printf("press 'space' to change direction", 0, VIRTUAL_HEIGHT * 0.5, VIRTUAL_WIDTH, 'center')
	love.graphics.printf("press 'h' to return to home screen", 0, VIRTUAL_HEIGHT * 0.6, VIRTUAL_WIDTH, 'center')
end

