extends Node
class_name C_Grid_Room
## A Room Square Data Component intended to retain information regarding the Map Grid
##
## A Room Square Data Component intended to retain information regarding the Map Grid
## like the ID of each Square in each neighbouring position, room grid, current grid 
## position and the Square ID of the Square ID it's attached to.

var square_id: int = -1

var grid_position: Vector3i = Vector3i(0, 0, 0)

# Uses Square IDs from C_Room_Square. -1 means nothing

var north_cell: int = -1
var east_cell: int = -1
var west_cell: int = -1
var south_cell: int = -1

var room_colour: GlobalVariables.room_colours = GlobalVariables.room_colours.NULL

func restore_variables_from_data(saved_data: Dictionary):
    square_id = saved_data.square_id
    grid_position = saved_data.grid_position

    north_cell = saved_data.neighbour_cells.north
    south_cell = saved_data.neighbour_cells.south
    west_cell = saved_data.neighbour_cells.west
    east_cell = saved_data.neighbour_cells.east
    
    room_colour = saved_data.colour