extends Node
class_name C_Dungeon_Map

signal room_data_updated(room_grid: Array[Array])
signal room_list_updated(room_database: R_Dictionary_Database, square_list: Array[C_Room_Square])

@export var map_data_resource: Map_Data
@export var spacing_x: float = 1.0
@export var spacing_z: float = 1.0

@export var dungeon_squares_component: C_Dungeon_Squares
@export var dungeon_rooms_component: C_Dungeon_Rooms
@export var dungeon_doors_component: C_Dungeon_Doors
@export var dungeon_room_effect_component: C_Dungeon_Room_Effect
@export var dungeon_random_encounter_component: C_Dungeon_Random_Encounter

var room_map_component: Room_Map = null

var room_grid: Array[Array]

var full_grid_width = 0
var full_grid_height = 0

var allow_for_encounters = false

func _ready() -> void:
	CrabbyConsole.add_custom_command("toggle_encounter_rolling", func(): allow_for_encounters = !allow_for_encounters)
	dungeon_doors_component.dungeon_map_component = self
	dungeon_rooms_component.dungeon_map_component = self
	dungeon_squares_component.dungeon_map_component = self

	dungeon_room_effect_component.dungeon_map_component = self
	dungeon_room_effect_component.dungeon_room_component = dungeon_rooms_component

	dungeon_random_encounter_component.dungeon_map_component = self

	# save_game_data()

func get_room_list() -> Array[Dictionary]:
	return dungeon_rooms_component.database_resource.data

func get_room_database() -> R_Dictionary_Database:
	return dungeon_rooms_component.database_resource

func get_squares_list() -> Array[C_Room_Square]:
	return dungeon_squares_component.square_list

func process_room_data() -> void:
	if SaveManager.check_for_first_save_made_status():
		recreate_map_data_from_saved_data()
	else:
		create_map_data_from_base_map_resource()

func recreate_map_data_from_saved_data():
	var saved_map_data: R_Map_Data = SaveManager.get_map_data_entry_by_name(map_data_resource.name)
	var saved_room_grid: Array[Array] = saved_map_data.room_grid

	full_grid_width = saved_map_data.full_grid_width
	full_grid_height = saved_map_data.full_grid_height

	room_map_component.set_up_values(spacing_x, spacing_z, full_grid_width, full_grid_height)

	room_grid.clear()

	for x in saved_room_grid.size():
		room_grid.push_back([])
		for y in saved_room_grid[x].size():
			var saved_room_grid_sqaure = saved_room_grid[x][y]

			if saved_room_grid_sqaure:
				var new_room_square = create_room_square(x, y, saved_room_grid_sqaure.colour)
				new_room_square.set_variables_from_data(saved_room_grid_sqaure)
				room_grid[x].push_back(new_room_square)
			else:
				room_grid[x].push_back(null)

	dungeon_squares_component.restore_data(saved_map_data)
	dungeon_rooms_component.restore_data(saved_map_data)
	dungeon_doors_component.restore_data(saved_map_data)
	dungeon_room_effect_component.restore_data(saved_map_data)
	dungeon_random_encounter_component.restore_data(saved_map_data)

	dungeon_rooms_component.update_room_walls()
	
	room_data_updated.emit(room_grid)
	room_list_updated.emit(dungeon_rooms_component.database_resource.data, dungeon_squares_component.square_list)
	
	dungeon_doors_component.update_squares_with_doors()
	dungeon_doors_component.check_if_attached_to_current_room()

func create_map_data_from_base_map_resource():
	map_data_resource.calculate_room_data()
	var room_map = map_data_resource.map_grid
	
	full_grid_width = room_map.size() * spacing_x
	full_grid_height = room_map[0].size() * spacing_z

	room_map_component.set_up_values(spacing_x, spacing_z, full_grid_width, full_grid_height)
	
	for i in room_map.size():
		room_grid.append([])
		for j in room_map[i].size():
			if room_map[i][j] == GlobalVariables.room_colours.keys()[0]:
				room_grid[i].push_back(null)
			else:
				var room_colour = Global_Variables.room_colours.get(room_map[i][j])
				var room_instance = create_room_square(i, j, room_colour)
				room_grid[i].push_back(room_instance)
				dungeon_squares_component.register_square_id(room_instance)
	
	update_room_squares()
	dungeon_rooms_component.scan_room_grid_for_room_shapes()
	room_data_updated.emit(room_grid)
	room_list_updated.emit(dungeon_rooms_component.database_resource.data, dungeon_squares_component.square_list)

	save_game_data()

func update_room_squares():
	dungeon_squares_component.update_room_square_data()
	dungeon_rooms_component.update_room_walls()
	
func create_room_square(x: int, y: int, colour: GlobalVariables.room_colours) -> C_Room_Square:
	return room_map_component.create_room_square(x, y, colour)

func add_room(room_position: Vector2i, room_square_list: Array[Vector2i], colour: GlobalVariables.room_colours):
	var new_room_squares: Array[C_Room_Square] = room_map_component.add_room(room_position, room_square_list, colour)

	for new_room_square in new_room_squares:
		var square_position: Vector2i = new_room_square.get_grid_xy()

		room_grid[square_position.x][square_position.y] = new_room_square

		dungeon_squares_component.register_square_id(new_room_square)
	
	update_room_squares()

	dungeon_rooms_component.register_shapes_to_room_id(new_room_squares)

	room_data_updated.emit(room_grid)

func add_door_to_room(grid_position: Vector2i):
	dungeon_doors_component.add_door(grid_position)
	dungeon_doors_component.update_squares_with_doors()

func update_room_as_traversable_by_grid_position(grid_position: Vector2i):
	dungeon_rooms_component.update_room_as_traversable_by_grid_position(grid_position)

func update_room_context_display():
	var current_player_room = dungeon_rooms_component.find_room_data_from_grid_position(SaveManager.get_player_grid_position())

	if current_player_room.id == -1:
		return
	
	var current_room_id = current_player_room.id

	var context_data: Dictionary = dungeon_room_effect_component.get_context_data_by_room_id(current_room_id)

	if context_data.is_empty():
		get_tree().call_group("Exploration_GUI", "set_current_context_label_value", "")
	else:
		get_tree().call_group("Exploration_GUI", "set_current_context_label_value", context_data.context_effect_id)

func perform_encounter_checks():
	if allow_for_encounters:
		dungeon_random_encounter_component.roll_for_encounter()

func update_encounter_check_values():
	var current_player_room = dungeon_rooms_component.find_room_data_from_grid_position(SaveManager.get_player_grid_position())

	if current_player_room.id == -1:
		return
	
	var current_room_id = current_player_room.id

	var room_effect_data: Dictionary = dungeon_room_effect_component.get_context_data_by_room_id(current_room_id)

	if room_effect_data.is_empty():
		return
	
	var room_context_data: Dictionary = room_effect_data.room_context

	dungeon_random_encounter_component.process_room_context_data(room_context_data)

func reset_encounter_die():
	dungeon_random_encounter_component.reset_encounter_die()

func save_game_data():
	var map_resource_name: String = map_data_resource.name

	if !SaveManager.check_for_map_data_entry_by_name(map_resource_name):
		SaveManager.create_new_map_data_entry(map_resource_name, true)

	SaveManager.set_map_grid_data(map_resource_name, room_grid, full_grid_width, full_grid_height)

	dungeon_squares_component.save_data()
	dungeon_rooms_component.save_data()
	dungeon_doors_component.save_data()
	dungeon_room_effect_component.save_data()
	dungeon_random_encounter_component.save_data()

	SaveManager.save_data()