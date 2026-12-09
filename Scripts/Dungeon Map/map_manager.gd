extends Node
class_name Map_Manager
## Loads in the current Map Scene and initialises the Room Map it contains
## TODO: Refactor this to just swap the Resource data the Room Map uses to build itself rather than
## load an entire scene. This no longer needs to work like this anymore.

signal progress_changed(progress)
signal load_finished(map_instance: Room_Map, map_data_component: C_Dungeon_Map)

var loaded_resource: PackedScene
var scene_path: String
var progress: Array = []
var use_sub_threads: bool = true

@export var map_space: Node3D
@export var dungeon_map_component: C_Dungeon_Map

var map_instance: Room_Map = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_process(false)

func load_scene(_scene_path: String) -> void:
	scene_path = _scene_path
	
	start_load()

func load_saved_scene(scene_name: String) -> void:
	if GlobalVariables.map_scene_list.has(scene_name):
		SaveManager.set_current_map(scene_name)
		
		scene_path = GlobalVariables.map_scene_list.get(scene_name)
		
		start_load()
	else:
		print("Error: Cannot Find Scene called ", scene_name)

func start_load() -> void:
	var state = ResourceLoader.load_threaded_request(scene_path, "", use_sub_threads)
	
	if state == OK:
		set_process(true)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	var load_status = ResourceLoader.load_threaded_get_status(scene_path, progress)
	progress_changed.emit(progress[0])
	
	match load_status:
		ResourceLoader.THREAD_LOAD_INVALID_RESOURCE, ResourceLoader.THREAD_LOAD_FAILED:
			set_process(false)
		ResourceLoader.THREAD_LOAD_LOADED:
			loaded_resource = ResourceLoader.load_threaded_get(scene_path)
			map_instance = loaded_resource.instantiate()
			map_space.add_child(map_instance)

			dungeon_map_component.room_map_component = map_instance
			dungeon_map_component.process_room_data()

			load_finished.emit(map_instance, dungeon_map_component)
			dungeon_map_component.allow_for_encounters = true
