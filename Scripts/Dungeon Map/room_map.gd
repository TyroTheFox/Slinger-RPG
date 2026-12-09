extends Node3D
class_name Room_Map
## Top Level Controller for the Room Map that handles the creation of the 3D representation of the
## Exploration Mode's level

@export var room_scene: PackedScene

@onready var grid_space: Node3D = $grid_space
@onready var avatar_space: Node3D = $avatar_space
@onready var interactable_space: Node3D = $interactable_space

## Adds a new 3D Room to the Room Map
func add_room(room_position: Vector2i, room_square_list: Array[Vector2i], colour: GlobalVariables.room_colours) -> Array[C_Room_Square]:
	var room_squares: Array[C_Room_Square] = []

	for i in room_square_list.size():
		var room_square_coords = room_square_list[i]
		
		var grid_x = room_position.x + room_square_coords.x
		var grid_y = room_position.y + room_square_coords.y
		
		var room_instance = create_room_square(grid_x, grid_y, colour)
		room_squares.push_back(room_instance)

	return room_squares

## Creates a new 3D Room Square to the Room Map
func create_room_square(x: int, y: int, colour: GlobalVariables.room_colours) -> C_Room_Square:
	var new_room: C_Room_Square = room_scene.instantiate()
	grid_space.add_child(new_room)
	
	var x_position = x * GlobalVariables.grid_square_dimentions.x
	var z_position = y * GlobalVariables.grid_square_dimentions.y
	var grid_offset_x = GlobalVariables.full_grid_dimentions.x * 0.5
	var grid_offset_z = GlobalVariables.full_grid_dimentions.y * 0.5
	
	new_room.position.x += x_position - grid_offset_x
	new_room.position.z += z_position - grid_offset_z

	new_room.set_grid_xy(Vector2i(x, y))
	new_room.set_grid_z(0)
	
	new_room.room_colour = colour
	
	return new_room
