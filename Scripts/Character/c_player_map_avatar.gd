extends Node3D
class_name C_Player_Map_Avatar
## Player Component used for handling the Map Avatar Character that moves around the Grid Map

@onready var avatar_grid_movement_component: C_Avatar_Grid_Movement = $c_avatar_grid_movement
@onready var avatar_grid_navigation_component: C_Avatar_Grid_Navigation = $c_avatar_grid_navigation
## Camera that follows the player around
@onready var explore_camera: Node3D = $explore_camera

# Called when the node enters the scene tree for the first time. Sets up initial variables.
func _ready() -> void:
	CrabbyConsole.add_custom_command("print_current_room", func(): print(get_current_room()))

	avatar_grid_movement_component.player_map_avatar_component = self
	avatar_grid_navigation_component.player_map_avatar_component = self

	PlayerManager.change_exploration_avatar_camera_state.connect(change_current_camera_state)

## Sets up important variables to match that of the Grid Map system
func set_up():
	avatar_grid_movement_component.stopped.connect(update_ui_event_calls)
	update_ui_event_calls()

## 
func change_current_camera_state(new_state: bool):
	explore_camera.current = new_state

func set_room_grid(_room_grid: Array[Array]):
	avatar_grid_navigation_component.room_grid = _room_grid

func set_room_list(room_database_resource: R_Dictionary_Database, _square_list: Array[C_Room_Square]):
	# avatar_grid_navigation_component.room_list = _room_list
	avatar_grid_navigation_component.room_database_resource = room_database_resource
	avatar_grid_navigation_component.square_list = _square_list

func set_grid_position(new_position: Vector2i, save_new_position: bool = true):
	avatar_grid_movement_component.set_position(new_position)

	if save_new_position:
		SaveManager.set_player_grid_position(avatar_grid_movement_component.grid_position)

	update_ui_event_calls()

func get_grid_position() -> Vector2i:
	return avatar_grid_movement_component.grid_position

func move_by(move_vector: Vector2i):
	avatar_grid_movement_component.move_target_by(move_vector, true)

func check_valid_grid_navigation() -> bool:
	return avatar_grid_navigation_component.check_for_valid_navigation(avatar_grid_movement_component.grid_position, avatar_grid_movement_component.grid_target)

# If found, returns Room Data. If not found, returns Dictionary with an ID set to -1. MAKE SURE YOU CHECK FOR THIS!!
func get_current_room() -> Dictionary:
	var room_data = get_room_position_is_in(get_grid_position())

	return room_data

# If found, returns Room Data. If not found, returns Dictionary with an ID set to -1. MAKE SURE YOU CHECK FOR THIS!!
func get_room_position_is_in(grid_position: Vector2i) -> Dictionary:
	var room_data = avatar_grid_navigation_component.get_room_position_is_in(grid_position)

	return room_data

func update_ui_event_calls():
	var current_room = get_current_room()

	PlayerManager.update_player_position_data.emit(current_room.id)
	