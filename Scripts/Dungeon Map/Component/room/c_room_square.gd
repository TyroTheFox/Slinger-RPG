extends Node3D
class_name C_Room_Square
## Map Room Square Controller Component that handles an individial Map Room Square object
##
## Map Room Square Controller Component that handles the representation of an individual
## square on the rendered form of the 3D In-Game Dungeon Map the player walks around in.
## Largely handles things like whether walls and doors are present, handling neighbours
## that match colour and keeping track of it's Grid Position

## The Colour of the Room
@export var room_colour: GlobalVariables.room_colours = GlobalVariables.room_colours.NULL:
	set(value):
		room_colour = value
		c_grid_room.room_colour = value
		
		change_room_meshes_colour()

## The Floor Mesh
@onready var room_floor: C_Room_Mesh_Part = $floor

## The Wall Controller Component
@onready var walls: C_Room_Walls = $floor/walls
## The Door Controller Component
@onready var doors: C_Room_Doors = $floor/doors
## The Square Data Component
@onready var c_grid_room: C_Grid_Room = $C_Grid_Room
## Dungeon Squares Data Component for getting Square Data when needed
var dungeon_squares_component: C_Dungeon_Squares = null
## List of Room Square IDs that are orthogonally adjacent and match this Square's colour
var matching_neighbours: Array[int] = []
## Current Square ID
var square_id: int = -1:
	set(value):
		square_id = value
		c_grid_room.square_id = value
## Associated Room ID
var room_id: int = -1

# Called when the node enters the scene tree for the first time. Sets Initial Values
func _ready() -> void:
	c_grid_room.room_colour = room_colour
	
	change_room_meshes_colour()

## Sets this Square's variables from a data, usually from Backed Up Data
func set_variables_from_data(saved_room_grid_sqaure: Dictionary):
	square_id = saved_room_grid_sqaure.id
	room_id = saved_room_grid_sqaure.room_id
	matching_neighbours = saved_room_grid_sqaure.matching_neighbours
	room_colour = saved_room_grid_sqaure.colour

	c_grid_room.restore_variables_from_data(saved_room_grid_sqaure.grid_room)

## Changes the Colour of the 3D Mesh's for this Square
func change_room_meshes_colour():
	var colour_material = GlobalVariables.room_textures.get(room_colour)

	room_floor.update_material(colour_material, 0)
	walls.update_materials(colour_material, 0)
	doors.update_materials(colour_material, 0)

## Calculates which Wall Meshes should be showing
func calculate_room_walls():
	var north_cell = dungeon_squares_component.get_square_grid_data_component(c_grid_room.north_cell)
	var south_cell = dungeon_squares_component.get_square_grid_data_component(c_grid_room.south_cell)
	var east_cell = dungeon_squares_component.get_square_grid_data_component(c_grid_room.east_cell)
	var west_cell = dungeon_squares_component.get_square_grid_data_component(c_grid_room.west_cell)

	calculate_room_wall(north_cell, walls.north_wall)
	calculate_room_wall(south_cell, walls.south_wall)
	calculate_room_wall(east_cell, walls.east_wall)
	calculate_room_wall(west_cell, walls.west_wall)

## Checks whether a given Wall should be visible based on whether the given Room Square matches
## this Square's colour. Also records that Sqaure as a Neighbour if it does match.
func calculate_room_wall(cell: C_Grid_Room, wall: MeshInstance3D):
	if cell and cell.room_colour == room_colour:
		wall.visible = false

		if !check_if_neighbour_already_recorded(cell):
			matching_neighbours.push_back(cell.square_id)
	else:
		wall.visible = true

## Checks if a given Room Square is already recorded as a Neightbour.
func check_if_neighbour_already_recorded(cell: C_Grid_Room):
	var found_index = matching_neighbours.find(cell.square_id)

	return found_index != -1

## Updates which walls should be visible.
func update_wall_state(direction: GlobalVariables.cardinal_direction, new_state: bool):
	match(direction):
		GlobalVariables.cardinal_direction.NORTH:
			walls.north_wall.visible = new_state
		GlobalVariables.cardinal_direction.SOUTH:
			walls.south_wall.visible = new_state
		GlobalVariables.cardinal_direction.WEST:
			walls.west_wall.visible = new_state
		GlobalVariables.cardinal_direction.EAST:
			walls.east_wall.visible = new_state

## Updates which doors should be visible
func update_door_state(direction: GlobalVariables.cardinal_direction, new_state: bool):
	match(direction):
		GlobalVariables.cardinal_direction.NORTH:
			doors.north_door.visible = new_state
		GlobalVariables.cardinal_direction.SOUTH:
			doors.south_door.visible = new_state
		GlobalVariables.cardinal_direction.WEST:
			doors.west_door.visible = new_state
		GlobalVariables.cardinal_direction.EAST:
			doors.east_door.visible = new_state

func get_grid_x() -> int:
	return c_grid_room.grid_position.x

func set_grid_x(value: int):
	c_grid_room.grid_position.x = value

func get_grid_y() -> int:
	return c_grid_room.grid_position.y

func set_grid_y(value: int):
	c_grid_room.grid_position.y = value

func get_grid_z() -> int:
	return c_grid_room.grid_position.z

func set_grid_z(value: int):
	c_grid_room.grid_position.z = value

func get_grid_xy() -> Vector2i:
	return Vector2i(get_grid_x(), get_grid_y())

func set_grid_xy(new_position: Vector2i):
	set_grid_x(new_position.x)
	set_grid_y(new_position.y)