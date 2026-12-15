extends Node
class_name Map_Manager
## Loads in the current Map Scene and initialises the Room Map it contains

## Debug Draw Node used to draw doors to the screen to make them easier to see
@export var debug_draw: DebugDraw3D

@onready var map_instance: Room_Map = %room_map

var dungeon_map_component: R_Dungeon_Map

var draw_debug = true

func _ready() -> void:
	CrabbyConsole.add_custom_command("draw_door_debug", func(state: String): draw_debug = state == "1")
	
	dungeon_map_component = R_Dungeon_Map.new()

func load_saved_scene(scene_name: String) -> void:
	if GlobalVariables.map_data_resources.has(scene_name):
		SaveManager.set_current_map(scene_name)
		
		dungeon_map_component.room_map_component = map_instance
		dungeon_map_component.process_room_data()

		GameManager.map_manager_load_finished.emit(map_instance, dungeon_map_component)
		dungeon_map_component.allow_for_encounters = true
	else:
		print("Error: Cannot Find Map Data called ", scene_name)

## Called on each Process tick, draws the Debug Draw shapes to the screen
func _process(_delta: float) -> void:
	if debug_draw and draw_debug:
		var database_resource = dungeon_map_component.dungeon_rooms_component.database_resource

		if database_resource.entry_count() == 0:
			return

		var dungeon_squares_component = dungeon_map_component.dungeon_squares_component

		for door_data in database_resource.get_data_filtered():
			var square_1: C_Room_Square = dungeon_squares_component.get_square(door_data.square_id_1)
			var square_2 = dungeon_squares_component.get_square(door_data.square_id_2)

			var line_start_position = square_1.global_position
			var line_end_position = square_2.global_position

			line_start_position.y = 1
			line_end_position.y = 1

			debug_draw.draw_line(
				line_start_position,
				line_end_position,
				Color.WHITE,
				3.0
			)