extends Node
class_name Map_Manager
## Loads in the current Map Scene and initialises the Room Map it contains

@onready var map_instance: Room_Map = %room_map
@onready var dungeon_map_component: C_Dungeon_Map = %c_dungeon_map

func load_saved_scene(scene_name: String) -> void:
	if GlobalVariables.map_data_resources.has(scene_name):
		SaveManager.set_current_map(scene_name)
		
		dungeon_map_component.room_map_component = map_instance
		dungeon_map_component.process_room_data()

		GameManager.map_manager_load_finished.emit(map_instance, dungeon_map_component)
		dungeon_map_component.allow_for_encounters = true
	else:
		print("Error: Cannot Find Map Data called ", scene_name)
