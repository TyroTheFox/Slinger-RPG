extends Node
class_name C_Dungeon_Doors
## Dungeon Map Door Data Component which manages all doors in the Map

## Debug Draw Node used to draw doors to the screen to make them easier to see
@export var debug_draw: DebugDraw3D

## The base scene for the GUI Interaction point that is spawned at a Door's co-ordinates
@onready var gui_interaction_point_scene: PackedScene = preload("uid://bvf5kp04u577p")

var dungeon_map_component: C_Dungeon_Map = null

## Door Dictionary Database Resource
var database_resource: R_Dictionary_Database

var draw_debug = true

## Sets up initial variables
func _ready() -> void:
	CrabbyConsole.add_custom_command("print_door_list", func(): print(database_resource.data))
	CrabbyConsole.add_custom_command("print_door_count", func(): print(database_resource.entry_count()))
	CrabbyConsole.add_custom_command("draw_door_debug", func(state: String): draw_debug = state == "1")

	database_resource = R_Dictionary_Database.new()

## Called on each Process tick, draws the Debug Draw shapes to the screen
func _process(_delta: float) -> void:
	if debug_draw and draw_debug:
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

## Creates a new door entry from given Room and Square ids that the Door conntects
func create_door_from_ids(room_id_1: int, square_id_1: int, room_id_2: int, square_2_id: int):
	database_resource.create_entry({
		"room_id_1": room_id_1,
		"square_id_1": square_id_1,
		"room_id_2": room_id_2,
		"square_id_2": square_2_id
	})

## Returns all Doors that are connected to the given Room, via that Room's ID
func get_doors_with_room_id(room_id: int) -> Array[Dictionary]:
	var return_data = database_resource.data.filter(func(door_entry: Dictionary): return door_entry.room_id_1 == room_id or door_entry.room_id_2 == room_id)

	return return_data

## Updates all doors that connect to the given Room with a new Room ID
func update_doors_with_new_room_id(room_id: int, new_room_id: int):
	var affected_doors = get_doors_with_room_id(room_id)

	for door_data in affected_doors:
		if door_data.room_id_1 == room_id:
			door_data.room_id_1 = new_room_id
		
		if door_data.room_id_2 == room_id:
			door_data.room_id_2 = new_room_id

## Creates a new Door Entry from a given Grid Position
func add_door(grid_position: Vector2i):
	var dungeon_rooms_component: C_Dungeon_Rooms = dungeon_map_component.dungeon_rooms_component

	var new_room_data: Dictionary = dungeon_rooms_component.find_room_data_from_grid_position(grid_position)

	# Room added is added to another, traversable room
	var closest_room_ids = dungeon_rooms_component.all_traversable_rooms_ordered_by_distance_to_room(new_room_data.id)

	for closest_room_id in closest_room_ids:
		if new_room_data.id == closest_room_id:
			continue

		if check_rooms_already_have_door(new_room_data.id, closest_room_id):
			continue

		var new_room_is_adjacent = dungeon_rooms_component.check_if_room_1_is_adjacent_to_room_2(new_room_data.id, closest_room_id)

		if new_room_is_adjacent:
			var shortest_distance_squares_data = dungeon_rooms_component.check_shortest_distance_between_room_squares(new_room_data.id, closest_room_id)

			if shortest_distance_squares_data.id_1 != -1 and shortest_distance_squares_data.id_2 != -1:
				create_door_from_ids(new_room_data.id, shortest_distance_squares_data.id_1, closest_room_id, shortest_distance_squares_data.id_2)
			else:
				continue
		else:
			continue

## Checks whether either of the two Rooms checked already have a door between them
func check_rooms_already_have_door(room_id_1: int, room_id_2: int):
	var found_index = database_resource.get_data_filtered().find_custom(func(entry): 
		return (entry.room_id_1 == room_id_1 and entry.room_id_2 == room_id_2) or (entry.room_id_1 == room_id_2 and entry.room_id_2 == room_id_1)
	)

	# If true, door found
	return found_index != -1

## Updates the Square Data with relevant door data
func update_squares_with_doors():
	var dungeon_squares_component: C_Dungeon_Squares = dungeon_map_component.dungeon_squares_component

	for door_data in database_resource.get_data_filtered():
		dungeon_squares_component.update_door_state(door_data.square_id_1, door_data.square_id_2)
		if !door_data.has("interaction_point"):
			create_door_interaction_point(door_data)

## Creates a Door Interaction Point for a given Door Entry
func create_door_interaction_point(door_data: Dictionary):
	var dungeon_squares_component: C_Dungeon_Squares = dungeon_map_component.dungeon_squares_component

	var square_1: C_Room_Square = dungeon_squares_component.get_square(door_data.square_id_1)
	var square_2: C_Room_Square = dungeon_squares_component.get_square(door_data.square_id_2)

	var square_1_grid_position = square_1.position
	var square_2_grid_position = square_2.position

	var new_door_interaction_point: Two_Grid_Pos_Interaction_Point = gui_interaction_point_scene.instantiate()
	dungeon_map_component.room_map_component.interactable_space.add_child(new_door_interaction_point)
	
	new_door_interaction_point.set_up(square_1_grid_position, square_2_grid_position, door_data)

	door_data.set("interaction_point", new_door_interaction_point)

	check_if_attached_to_current_room()

## Checks if any Door Interaction Point is attached to the Room the Player Avatar is currently in
func check_if_attached_to_current_room() -> void:
	var dungeon_rooms_component: C_Dungeon_Rooms = dungeon_map_component.dungeon_rooms_component
	var current_player_room = dungeon_rooms_component.find_room_data_from_grid_position(SaveManager.get_player_grid_position())

	if current_player_room.id == -1:
		return
	
	var current_room_id = current_player_room.id

	for door_data in database_resource.data:
		if door_data.is_empty():
			return
		
		if !door_data.has("interaction_point"):
			return
		
		if door_data.interaction_point == null:
			return

		var is_attached_to_current_room = door_data.room_id_1 == current_room_id or door_data.room_id_2 == current_room_id

		door_data.interaction_point.set_gui_space_visibility(is_attached_to_current_room)

## Restores data from back up
func restore_data(saved_map_data: R_Map_Data):
	database_resource.restore_data(saved_map_data.door_list, saved_map_data.door_index_count)

## Saves data to back up
func save_data():
	var base_map_data: Map_Data = dungeon_map_component.map_data_resource

	if !SaveManager.check_for_map_data_entry_by_name(base_map_data.name):
		# Make new entry
		SaveManager.create_new_map_data_entry(base_map_data.name, true)

	# Update current data
	SaveManager.set_map_door_data(base_map_data.name, database_resource.data, database_resource.id_count)