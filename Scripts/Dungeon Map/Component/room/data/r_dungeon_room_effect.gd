extends Resource
class_name R_Dungeon_Room_Effect
## Dungeon Map Room Effect Data Component which manages data for the effect applied on each
## room from Door Cards

var dungeon_map_component: R_Dungeon_Map = null
var dungeon_room_component: R_Dungeon_Rooms = null

## Room Effect Dictionary Database Resource
var database_resource: R_Dictionary_Database

## Used to initialise the database
func _init() -> void:
	database_resource = R_Dictionary_Database.new()

## Either finds the context data entry or returns an empty Dictionary
func get_context_data_by_id(id: int) -> Dictionary:
	var return_data = database_resource.get_data_by_id(id)

	if return_data.id != -1:
		return return_data
	else:
		return {}

## Either finds the context data entry or returns an empty Dictionary
func get_context_data_by_room_id(room_id: int) -> Dictionary:
	var context_data_index = get_contex_data_index_by_room_id(room_id)

	if context_data_index != -1:
		return database_resource.data[context_data_index]
	else:
		return {}

## Finds the Context Data index in the database list, returning a -1 if the Room doesn't have an entry
func get_contex_data_index_by_room_id(room_id: int) -> int:
	return database_resource.data.find_custom(func(entry: Dictionary): return entry.get("room_id", -1) == room_id)

## Creates a new Room Context Entry
func create_room_context(room_id: int, context_effect_id: String, door_id: int) -> Dictionary:
	var room_context: Dictionary = {}

	if GlobalVariables.room_context_data.has(context_effect_id):
		var found_room_context: Room_Context_Data = GlobalVariables.room_context_data.get(context_effect_id)

		room_context = {
			"roll_per_encounter": found_room_context.roll_per_encounter,
			"success_threshold": found_room_context.success_threshold,
			"critical_failure_threshold": found_room_context.critical_failure_threshold
		}

	var new_context_data: Dictionary = {
		"room_id": room_id,
		"context_effect_id": context_effect_id,
		"door_id": door_id,
		"room_context": room_context
	}

	database_resource.create_entry(new_context_data)

	return new_context_data

## Restore data from back up
func restore_data(saved_map_data: R_Map_Data):
	database_resource.restore_data(saved_map_data.active_context_list, saved_map_data.active_context_index_count)

## Save data to back up
func save_data():
	var base_map_data: Map_Data = dungeon_map_component.map_data_resource

	if !SaveManager.check_for_map_data_entry_by_name(base_map_data.name):
		# Make new entry
		SaveManager.create_new_map_data_entry(base_map_data.name, true)

	# Update current data
	SaveManager.set_map_effect_data(base_map_data.name, database_resource.data, database_resource.id_count)