
INTRODUCTION:
My Project is tetris made out of lua. I have given the game all the features that tetris has. This includes directionality of the blocks, a score, when a column of blocks is created it gets deleted.

BLOCKS:
For this project I have made my own blocks textures. Each type of block has it's own class this includes; a j-block, l-block, s-block, z-block, t-block, o-block and an i-block. In the class of each block there is a number of structure functions. Each function provides a direction for the block. For example the i-block has a side ways and a upright structure function. This structure function creates a 2D array in a lua table to show the program where there is a block and where there is no block. This is then used to render the block in the map function as the block is less of a sprite and more of a texture on the screen. 
In the render_block function in map.lua the block's strucuture is gone through to find where a block should be placed and where it shouldn't. It then gets the blocks x and y values to determine it's location of where on the map the block is. The same happens for the unrender function, however instead of rendering the block tiles, it renders an empty tile.
When a new block is generated, a random number is picked (between 1 and 7), which each block is assigned to in the function get_new_block. In the here the newly generated block is added to a table which contains all the blocks. The table is orginized into the different block types. This allows the program to find the current block that it is moving. Once the block reaches the floor or another block it gets added to a table which has the ids for every single tile on the map. Each tile has an id but if the tile is not a block or a border block, it gets the id of no_block. However when the block is generated it gets its own id using os.time(). This id is then put into the table. This is then used for collision of a moving block as the that moving block hasn't signed any blocks to it's id therefore when it'll check the block it's going to, it'll see if it has an id other than no_block.
The movement of the Block is created by unrendering and rendering the block in a different position then it was previously. This makes the block move across the screen, however like stated before unless the tile that it's moving to has an id of no_block, it won't move. The block moves down every second and before it moves down the check_block function is run to check collision underneath the block.
The directionality like stated before is done by using different structure functions, the player can switch between these using the spacebar. The block switches between these functions using a table. Every strucuture function is put into a table in each blocks block.lua. This then gets changed by itterating a value : direction. This value gets itterated by 1 whenever spacebar gets pressed and if it reaches the ammount of directions that the block has it goes back to 1. The variable direction is used whenever rendering the block to see which strucuture function is going to be used. Whenever a block is changed of it's direction, it first changes and doesn't rerender it. This is to check for collision, using the collision function (this checks the left or right collision depending of the argument given). If there is no collision in this temporary direction change then the block changes direction, otherwise it goes back to normal and gets rerenderd that way.
The colour for each block is selected at random when the block gets generated, this then is used to render the block with the blocks colour tile. The randomness is done with math.random().


MAP:
Each map is a set of tile, however some game_states have different arrangments of tiles, take for example the title screen which uses different tiles for the map then the playing screen. These get changed through changing map.game_state, which updates the maps tile set.
Every time a new block gets created, the program checks for a row of blocks in the playing area of the map. If a row is detected it'll delete that row and add 30 points to the score. If multiple rows are found ontop of each other it'll multiply the ammount of points added by the ammount of rows ontop of eachother. Once the row is deleted, it'll move every tile above it down one, aswell as changing the id's to match the blocks that fall down.

SCORE:
The score gets added 10 points every block and 30 points for every row of blocks deleted. As stated previously the ammount of points gets multiplied by the ammount of rows. This all gets done in the add_points function which adds to the map.score.

SOUNDS:
The sounds have been added using using love.audio.newSource and play when row gets deleted or when a block hits the ground

END:
Once a single block gets passed a certain height and it's id is detected by the program the game stops and the ending screen gets launched. The user can then press enter to start the game again. Which clears the screen and resets all the ids.

