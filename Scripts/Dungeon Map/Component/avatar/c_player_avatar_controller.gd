extends Node
class_name C_Player_Avatar_Controller
## Player Avatar Controller Component that handles overall Functionality

@onready var map_manager: Map_Manager = %map_manager
@onready var avatar_spawner: C_Avatar_Spawner = $"../c_avatar_spawner"

@export var explore_camera: Camera3D

var avatar_instance: C_Player_Map_Avatar

# Called when the node enters the scene tree for the first time. Connects to the Map Manager Load Complete Signal
func _ready() -> void:
	GameManager.map_manager_load_finished.connect(_on_map_load_complete)
	PlayerManager.move_exploration_avatar.connect(move_avatar)

## When the map is complete, sets up the variables for the Player Avatar
func _on_map_load_complete(map_instance: Room_Map, map_data_component: R_Dungeon_Map):
	var map_default_spawn_position: Vector2i = map_data_component.map_data_resource.avatar_spawn_position

	if SaveManager.check_for_first_save_made_status():
		avatar_instance = avatar_spawner.spawn_player_avatar(map_instance.avatar_space, SaveManager.get_player_grid_position())
	else:
		avatar_instance = avatar_spawner.spawn_player_avatar(map_instance.avatar_space, map_default_spawn_position)
		SaveManager.set_first_save_made_state(true)

	if !SignalBus.dungeon_map_room_data_updated.is_connected(_on_room_data_updated):
		SignalBus.dungeon_map_room_data_updated.connect(_on_room_data_updated)

	if !SignalBus.dungeon_map_room_list_updated.is_connected(_on_room_data_updated):
		SignalBus.dungeon_map_room_list_updated.connect(_on_room_list_updated)

	avatar_instance.set_room_grid(map_data_component.room_grid)
	avatar_instance.set_room_list(map_data_component.get_room_database(), map_data_component.get_squares_list())

	avatar_instance.avatar_grid_movement_component.update_current_room_as_traversable()

## When the Room Grid is updated in the Map Grid Data Component, updates the Avatar instance
func _on_room_data_updated(room_grid: Array[Array]):
	avatar_instance.set_room_grid(room_grid)

## When the Room Data list is updated in the Map Room Data Component, updates the Avatar instance
func _on_room_list_updated(room_database: R_Dictionary_Database, square_list: Array[C_Room_Square]):
	avatar_instance.set_room_list(room_database, square_list)

## Moves the avatar to a given position
func move_avatar(move_vector: Vector2i):
	if avatar_instance:
		avatar_instance.move_by(move_vector)
