extends Resource
class_name R_Dungeon_Map
## Top Level Dungeon Map Data Component that handles the game's Dungeon Map data

var dungeon_rooms_component: R_Dungeon_Rooms
var dungeon_squares_component: R_Dungeon_Squares
var dungeon_doors_component: R_Dungeon_Doors
var dungeon_room_effect_component: R_Dungeon_Room_Effect
var dungeon_random_encounter_component: R_Dungeon_Random_Encounter

## Base Map Resource to build the initial data from
var map_data_resource: Map_Data

## The 3D Room Map Component that handles the 3D representation of the In-Game Room Map
var room_map_component: Room_Map = null

## Room Map Grid Array that holds all the C_Room_Square instances in their appropriate positions
var room_grid: Array[Array]

## Whether or not to allow Random Encounters to happen
var allow_for_encounters = false

## Initialise variables. Mostly tell the other Data Components about this Component
func _init() -> void:
	CrabbyConsole.add_custom_command("toggle_encounter_rolling", func(): allow_for_encounters = !allow_for_encounters)

	dungeon_rooms_component = R_Dungeon_Rooms.new()
	dungeon_squares_component = R_Dungeon_Squares.new()
	dungeon_doors_component = R_Dungeon_Doors.new()
	dungeon_room_effect_component = R_Dungeon_Room_Effect.new()
	dungeon_random_encounter_component = R_Dungeon_Random_Encounter.new()

	dungeon_doors_component.dungeon_map_component = self
	dungeon_rooms_component.dungeon_map_component = self
	dungeon_squares_component.dungeon_map_component = self

	dungeon_room_effect_component.dungeon_map_component = self
	dungeon_room_effect_component.dungeon_room_component = dungeon_rooms_component

	dungeon_random_encounter_component.dungeon_map_component = self

	SignalBus.room_map_add_room.connect(add_room)
	SignalBus.dungeon_map_add_door_to_room.connect(add_door_to_room)
	SignalBus.dungeon_map_update_room_context_display.connect(update_room_context_display)
	SignalBus.dungeon_map_update_encounter_check_values.connect(update_encounter_check_values)
	SignalBus.dungeon_map_perform_encounter_checks.connect(perform_encounter_checks)
	SignalBus.dungeon_map_reset_encounter_die.connect(reset_encounter_die)

	SaveManager.save_game_data.connect(save_game_data)

## Returns the Room List from Dungeon Rooms Component
func get_room_list() -> Array[Dictionary]:
	return dungeon_rooms_component.database_resource.data

## Get the Dungeon Rooms Component database
func get_room_database() -> R_Dictionary_Database:
	return dungeon_rooms_component.database_resource

## Get the Squares list from Dungeon Squares Component
func get_squares_list() -> Array[C_Room_Square]:
	return dungeon_squares_component.square_list

## Process the Room Data to create the Room Map data, either from backed up data or from a base data resource
func process_room_data() -> void:
	if SaveManager.check_for_first_save_made_status():
		recreate_map_data_from_saved_data()
	else:
		create_map_data_from_base_map_resource()

## Recreates the Room Map data from backed up data
func recreate_map_data_from_saved_data():
	var saved_map_data: R_Map_Data = SaveManager.get_map_data_entry_by_name(map_data_resource.name)
	var saved_room_grid: Array[Array] = saved_map_data.room_grid

	GlobalVariables.full_grid_dimentions.x = saved_map_data.full_grid_width
	GlobalVariables.full_grid_dimentions.y = saved_map_data.full_grid_height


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
	
	SignalBus.dungeon_map_room_data_updated.emit(room_grid)
	SignalBus.dungeon_map_room_list_updated.emit(dungeon_rooms_component.database_resource.data, dungeon_squares_component.square_list)
	
	dungeon_doors_component.update_squares_with_doors()
	dungeon_doors_component.check_if_attached_to_current_room()

## Creates Room Map data from the Base Map Resource object
func create_map_data_from_base_map_resource():
	map_data_resource = GlobalVariables.map_data_resources.get(SaveManager.get_current_map())

	map_data_resource.calculate_room_data()
	var room_map = map_data_resource.map_grid

	GlobalVariables.full_grid_dimentions.x = room_map.size() * GlobalVariables.grid_square_dimentions.x
	GlobalVariables.full_grid_dimentions.y = room_map[0].size() * GlobalVariables.grid_square_dimentions.y
	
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
	SignalBus.dungeon_map_room_data_updated.emit(room_grid)
	SignalBus.dungeon_map_room_list_updated.emit(dungeon_rooms_component.database_resource.data, dungeon_squares_component.square_list)

	save_game_data()

## Updates the state of all Room Squares, usually regarding adjacent squares and walls
func update_room_squares():
	dungeon_squares_component.update_room_square_data()
	dungeon_rooms_component.update_room_walls()

## Creates a new Room Square entry
func create_room_square(x: int, y: int, colour: GlobalVariables.room_colours) -> C_Room_Square:
	return room_map_component.create_room_square(x, y, colour)

## Creates a new Room Entry
## TODO: Decouple Room Map from Dungeon Map data?
func add_room(room_position: Vector2i, room_square_list: Array[Vector2i], colour: GlobalVariables.room_colours):
	var new_room_squares: Array[C_Room_Square] = room_map_component.add_room(room_position, room_square_list, colour)

	for new_room_square in new_room_squares:
		var square_position: Vector2i = new_room_square.get_grid_xy()

		room_grid[square_position.x][square_position.y] = new_room_square

		dungeon_squares_component.register_square_id(new_room_square)
	
	update_room_squares()

	dungeon_rooms_component.register_shapes_to_room_id(new_room_squares)

	SignalBus.dungeon_map_room_data_updated.emit(room_grid)

## Adds a Door entry for a given room based on it's Grid Position
func add_door_to_room(grid_position: Vector2i):
	dungeon_doors_component.add_door(grid_position)
	dungeon_doors_component.update_squares_with_doors()

## Updates a Room entry as a Tranversable Room, meaning the player can access it
func update_room_as_traversable_by_grid_position(grid_position: Vector2i):
	dungeon_rooms_component.update_room_as_traversable_by_grid_position(grid_position)

## Updates the Context Data of the Room the Player has interacted with. This cannot be the Room the Player
## is currently in.
func update_room_context_display():
	var current_player_room = dungeon_rooms_component.find_room_data_from_grid_position(SaveManager.get_player_grid_position())

	if current_player_room.id == -1:
		return
	
	var current_room_id = current_player_room.id

	var context_data: Dictionary = dungeon_room_effect_component.get_context_data_by_room_id(current_room_id)

	if context_data.is_empty():
		SignalBus.exploration_gui_controller_set_current_context_label_value.emit("")
	else:
		SignalBus.exploration_gui_controller_set_current_context_label_value.emit(context_data.context_effect_id)

## Checks for an Encounter
func perform_encounter_checks():
	if allow_for_encounters:
		dungeon_random_encounter_component.roll_for_encounter()

## Checks for the current Room Effect Data for the Player's Position 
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

## Resets the current Encounter Die
func reset_encounter_die():
	dungeon_random_encounter_component.reset_encounter_die()

## Saves data to back up for this Component and all Subcomponents
func save_game_data():
	var map_resource_name: String = map_data_resource.name

	if !SaveManager.check_for_map_data_entry_by_name(map_resource_name):
		SaveManager.create_new_map_data_entry(map_resource_name, true)

	SaveManager.set_map_grid_data(
		map_resource_name, 
		room_grid, 
		GlobalVariables.full_grid_dimentions.x, 
		GlobalVariables.full_grid_dimentions.y
	)

	dungeon_squares_component.save_data()
	dungeon_rooms_component.save_data()
	dungeon_doors_component.save_data()
	dungeon_room_effect_component.save_data()
	dungeon_random_encounter_component.save_data()

	SaveManager.save_data()