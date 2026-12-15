extends Resource
class_name R_Dungeon_Squares
## Dungeom Map Room Square Data Component that manages data about each individual square on the Grid Map

var dungeon_map_component: R_Dungeon_Map = null

## Room Square list containing all the Squares on the map in a linear list.
var square_list: Array[C_Room_Square] = []
## Current ID value, used for creating Unique IDs for each Room Square
var square_index_count: int = 0

# Called when the node enters the scene tree for the first time.
func _init() -> void:
	CrabbyConsole.add_custom_command("print_square_list", func(): print(square_list))
	CrabbyConsole.add_custom_command("print_square_count", func(): print(square_list.size()))

## Returns a Room Square according to the Unique ID
func get_square(id: int) -> C_Room_Square:
	var square_index = square_list.find_custom(func(square: C_Room_Square): return square.square_id == id)

	if square_index > -1:
		return square_list[square_index]

	return null

## Returns a Grid Room Component according to a Room Square id
func get_square_grid_data_component(id: int) -> C_Grid_Room:
	var found_square = get_square(id)

	if found_square != null:
		return found_square.c_grid_room
	
	return null

## Updates the Room ID for a given Room Square
func update_square_room_id(id: int, new_room_id: int):
	var square = get_square(id)

	if square:
		square.room_id = new_room_id

## Updates all Room Square data, mainly for checking for checking for Adjacent Squares
func update_room_square_data():
	var room_grid: Array[Array] = dungeon_map_component.room_grid

	var max_x = room_grid.size()
	
	for grid_x in max_x:
		var max_y = room_grid[grid_x].size()
		for grid_y in max_y:
			var current_room_instance: C_Room_Square = room_grid[grid_x][grid_y]
			
			if current_room_instance:
				process_room_adjacency_checks(grid_x, grid_y, max_x, max_y)

## Processes a Room Square to update it's list of adjacent Room Squares that match it's Room Colour.
func process_room_adjacency_checks(grid_x: int, grid_y: int, max_x: int, max_y: int):
	var room_grid: Array[Array] = dungeon_map_component.room_grid

	var north_cell: C_Grid_Room = null
	var east_cell: C_Grid_Room = null
	var south_cell: C_Grid_Room = null
	var west_cell: C_Grid_Room = null

	var north_cell_id: int = -1
	var east_cell_id: int = -1
	var south_cell_id: int = -1
	var west_cell_id: int = -1
	
	var north_coord = grid_y - 1
	var east_coord = grid_x + 1
	var south_coord = grid_y + 1
	var west_coord = grid_x - 1
	
	var current_room_data_component: C_Grid_Room = room_grid[grid_x][grid_y].c_grid_room
	
	# North
	if north_coord >= 0 and room_grid[grid_x][north_coord]:
		north_cell = room_grid[grid_x][north_coord].c_grid_room

		if north_cell != null:
			north_cell_id = north_cell.square_id
	
	# South
	if south_coord < max_y and room_grid[grid_x][south_coord]:
		south_cell = room_grid[grid_x][south_coord].c_grid_room

		if south_cell != null:
			south_cell_id = south_cell.square_id
	
	# East
	if east_coord < max_x and room_grid[east_coord][grid_y]:
		east_cell = room_grid[east_coord][grid_y].c_grid_room

		if east_cell != null:
			east_cell_id = east_cell.square_id	
	# West
	if west_coord >= 0 and room_grid[west_coord][grid_y]:
		west_cell = room_grid[west_coord][grid_y].c_grid_room

		if west_cell != null:
			west_cell_id = west_cell.square_id
	
	current_room_data_component.north_cell = north_cell_id
	current_room_data_component.east_cell = east_cell_id
	current_room_data_component.south_cell = south_cell_id
	current_room_data_component.west_cell = west_cell_id

	room_grid[grid_x][grid_y].c_grid_room = current_room_data_component

## Update the Room Squares Door State. Whether or not to show a Door and where.
func update_door_state(room_1_id: int, room_2_id: int):
	var square_1: C_Room_Square = get_square(room_1_id)
	var square_2: C_Room_Square = get_square(room_2_id)

	var square_1_grid_position = square_1.get_grid_xy()
	var square_2_grid_position = square_2.get_grid_xy()

	var is_room_1_above_room_2 = square_1_grid_position.y < square_2_grid_position.y
	var is_room_1_below_room_2 = square_1_grid_position.y > square_2_grid_position.y
	var is_room_1_left_of_room_2 = square_1_grid_position.x > square_2_grid_position.x
	var is_room_1_right_of_room_2 = square_1_grid_position.x < square_2_grid_position.x

	var square_1_direction = -1
	var square_2_direction = -1

	if is_room_1_above_room_2 or is_room_1_below_room_2:
		if is_room_1_above_room_2:
			square_1_direction = GlobalVariables.cardinal_direction.SOUTH
			square_2_direction = GlobalVariables.cardinal_direction.NORTH
		
		if is_room_1_below_room_2:
			square_1_direction = GlobalVariables.cardinal_direction.NORTH
			square_2_direction = GlobalVariables.cardinal_direction.SOUTH
	else:
		if is_room_1_left_of_room_2:
			square_1_direction = GlobalVariables.cardinal_direction.WEST
			square_2_direction = GlobalVariables.cardinal_direction.EAST

		if is_room_1_right_of_room_2:
			square_1_direction = GlobalVariables.cardinal_direction.EAST
			square_2_direction = GlobalVariables.cardinal_direction.WEST
	
	if square_1_direction != -1 and square_2_direction != -1:
		square_1.update_wall_state(square_1_direction, false)
		square_1.update_door_state(square_1_direction, true)
		square_2.update_wall_state(square_2_direction, false)
		square_2.update_door_state(square_2_direction, true)

## Registers a Room Square to this Component
func register_square_id(room_square: C_Room_Square) -> int:
	if room_square.square_id == -1:
		room_square.square_id = square_index_count
		square_index_count += 1

		room_square.dungeon_squares_component = self

		square_list.push_back(room_square)
	
	return room_square.square_id

## Restores data from a back up
func restore_data(saved_map_data: R_Map_Data):
	var room_grid = dungeon_map_component.room_grid
	var saved_square_list: Array[int] = saved_map_data.square_list.duplicate_deep()

	square_index_count = saved_map_data.square_index_count

	if saved_square_list.is_empty():
		return

	for x in room_grid.size():
		for y in room_grid[x].size():
			if !room_grid[x][y]:
				continue
			
			var room_grid_square: C_Room_Square = room_grid[x][y]

			var found_room_square_id_index = saved_square_list.find(room_grid_square.square_id)

			if found_room_square_id_index != -1:
				saved_square_list.pop_at(found_room_square_id_index)
				square_list.push_back(room_grid_square)
				room_grid_square.dungeon_squares_component = self

## Saves data to a back up.
func save_data():
	var base_map_data: Map_Data = dungeon_map_component.map_data_resource

	if !SaveManager.check_for_map_data_entry_by_name(base_map_data.name):
		# Make new entry
		SaveManager.create_new_map_data_entry(base_map_data.name, true)

	# Update current data
	SaveManager.set_map_squares_data(base_map_data.name, square_list, square_index_count)