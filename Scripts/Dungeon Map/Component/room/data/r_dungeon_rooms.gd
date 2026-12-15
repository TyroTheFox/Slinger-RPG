extends Resource
class_name R_Dungeon_Rooms
## Dungeom Map Room Data Component that manages data about each Room in the Map

var dungeon_map_component: R_Dungeon_Map = null

## Room Dictionary Database Resource for holding Room Data
var database_resource: R_Dictionary_Database

# Called when the node enters the scene tree for the first time. Sets up initial values.
func _init() -> void:
	CrabbyConsole.add_custom_command("print_room_list", func(): print(database_resource.data))
	CrabbyConsole.add_custom_command("print_room_count", func(): print(database_resource.entry_count()))
	CrabbyConsole.add_custom_command("print_current_room_context", func(): 
		var current_player_position = SaveManager.get_player_grid_position()
		var current_room_data: Dictionary = find_room_data_from_grid_position(current_player_position)

		if current_room_data.has("context_id"): 
			print(current_room_data.context_id)
		else:
			print("No Context Applied")
	)

	database_resource = R_Dictionary_Database.new()

	SignalBus.dungeon_map_set_room_as_traversable.connect(update_room_as_traversable_by_grid_position)

## Returns Room Data according to a Room ID. Returns a -1 if it doesn't exist.
func get_room_data_by_id(id: int) -> Dictionary:
	return database_resource.get_data_by_id(id)

## Returns the Room Data position within the Database list. Returns a -1 if it doesn't exists.
func get_room_data_index_by_id(id: int) -> int:
	return database_resource.get_data_index_by_id(id)

## Updates the Walls for each Room Square in the Room Grid
func update_room_walls():
	var room_grid: Array[Array] = dungeon_map_component.room_grid

	var max_x = room_grid.size()

	for grid_x in max_x:
		var max_y = room_grid[grid_x].size()
		for grid_y in max_y:
			var current_room_instance: C_Room_Square = room_grid[grid_x][grid_y]
			
			if current_room_instance:
				current_room_instance.calculate_room_walls()

## Scans the Room Grid for Rooms to record
func scan_room_grid_for_room_shapes():
	var room_grid: Array[Array] = dungeon_map_component.room_grid.duplicate_deep()

	scan_pass(room_grid, dungeon_map_component.room_grid)

## Intended to be used to scrawl through a copy of the Room Grid, find a square and discover an entire room through
## the neighbouring squares it's detected that match it's colour.
func scan_pass(room_grid_copy: Array[Array], room_grid: Array[Array]):
	var dungeon_squares_component = dungeon_map_component.dungeon_squares_component

	var new_room_squares: Array[C_Room_Square] = []
	var first_room_square: C_Room_Square

	var max_x = room_grid_copy.size()

	# Find a square to explore from
	for grid_x in max_x:
		var max_y = room_grid_copy[grid_x].size()
		for grid_y in max_y:
			var current_room_instance: C_Room_Square = room_grid_copy[grid_x][grid_y]
			
			if current_room_instance:
				first_room_square = current_room_instance
				new_room_squares.push_back(current_room_instance)
				break

		if first_room_square: 
			break
	
	# Figure out an entire room just by checking each square for it's neighbours then checking those neighbours too.
	for new_room_square in new_room_squares:
		var matching_neighbours: Array[int] = new_room_square.matching_neighbours

		for matching_neighbour_id in matching_neighbours:
			var matching_neighbour = dungeon_squares_component.get_square(matching_neighbour_id)
			var neighbour_square: C_Room_Square = room_grid[matching_neighbour.get_grid_x()][matching_neighbour.get_grid_y()]
			var check_is_first_room_square_again: int = neighbour_square.square_id == first_room_square.square_id

			if check_is_first_room_square_again != -1:
				# To ensure we don't add the First Room Square to this list again
				continue

			var check_for_matching_neighbour_index: int = new_room_squares.find_custom(func(square: C_Room_Square): return square.square_id == neighbour_square.square_id )

			if check_for_matching_neighbour_index == -1:
				new_room_squares.push_back(neighbour_square)
	
	if new_room_squares.size() > 0:
		register_shapes_to_room_id(new_room_squares)

		for new_room_square in new_room_squares:
			room_grid_copy[new_room_square.get_grid_x()][new_room_square.get_grid_y()] = null
		
		scan_pass(room_grid_copy, room_grid)

## Registers a Shape made up of individual Room Squares to either a new Room or an existing Room
func register_shapes_to_room_id(new_room_squares: Array[C_Room_Square]):
	var current_id_count = database_resource.id_count
	var neighbour_room_ids = search_neighbours_for_room_ids(new_room_squares)
	neighbour_room_ids.sort()

	if neighbour_room_ids.size() != 0:
		for room_square in new_room_squares:
			room_square.room_id = neighbour_room_ids[0]
		
		if neighbour_room_ids.size() > 1:
			merge_rooms_together(neighbour_room_ids)
	else:
		for room_square in new_room_squares:
			room_square.room_id = current_id_count
			# room_square.room_id = room_index_count
		current_id_count += 1
		# room_index_count += 1

	for room_square in new_room_squares:
		var found_room_index = database_resource.get_data_index_by_id(room_square.room_id)
		# var found_room_index = room_list.find_custom(func(entry: Dictionary): return entry.id == room_square.room_id)

		if found_room_index == -1:
			create_new_room_data(room_square)
		else:
			update_existing_room_data(found_room_index, room_square)

## Merges two Room entries together into one Room
func merge_rooms_together(neighbour_room_ids: Array[int]):
	var dungeon_squares_component = dungeon_map_component.dungeon_squares_component
	var dungeon_doors_component = dungeon_map_component.dungeon_doors_component

	# The neighbour IDs are sorted so the lowest, and oldest relevant ID is first
	# Default to this when merging rooms to avoid conflicts
	var oldest_id = neighbour_room_ids.pop_at(0)
	var oldest_room_index = database_resource.get_data_index_by_id(oldest_id)
	# var oldest_room_index = room_list.find_custom(func(room_data: Dictionary): return oldest_id == room_data.id)
	
	# Remove any instances of the Oldest ID from the list to ensure we don't accidentally delete that room entry
	neighbour_room_ids = neighbour_room_ids.filter(func(room_id): return room_id != oldest_id)

	for room_id in neighbour_room_ids:
		var room_data = database_resource.get_data_by_id(room_id) 
		# var room_index = room_list.find_custom(func(room_entry: Dictionary): return room_id == room_entry.id)

		if room_data.id != -1:
		# if room_index != -1:
		# 	var room_data: Dictionary = room_list[room_index]

			# Convert all squares Room ID to the newly merged Oldest Room ID
			for room_sqaure_id in room_data.squares:
				var room_square: C_Room_Square = dungeon_squares_component.get_square(room_sqaure_id)

				if room_square:
					dungeon_squares_component.update_square_room_id(room_sqaure_id, oldest_id)
					update_existing_room_data(oldest_room_index, room_square)
			
			dungeon_doors_component.update_doors_with_new_room_id(room_data.id, oldest_id)
			
			database_resource.remove_entry_by_id(room_data.id)
			# room_list.pop_at(room_index)

## Creates a new Room Entry
func create_new_room_data(room_square: C_Room_Square):
	# Room doesn't exist so make new room
	var new_room_data = {
		"id": room_square.room_id,
		"squares": [
			room_square.square_id
		],
		"colour": room_square.room_colour,
		"traversable": false,
		"width": 1,
		"height": 1,
		"x": room_square.get_grid_x(),
		"y": room_square.get_grid_y()
	}

	database_resource.add_entry(new_room_data)
	# room_list.push_back(new_room_data)

## Updates a Room Entry with a new Room Square as part of it
func update_existing_room_data(found_room_index: int, room_square: C_Room_Square):
	var dungeon_squares_component: R_Dungeon_Squares = dungeon_map_component.dungeon_squares_component
	var square_list: Array[C_Room_Square] = dungeon_squares_component.square_list

	# Room does exist, check if already registered
	var room_data = database_resource.data[found_room_index]
	var check_if_registered = room_data.squares.find(room_square.square_id)

	if check_if_registered == -1:
		var smallest_x = room_square.get_grid_x()
		var smallest_y = room_square.get_grid_y()
		var largest_x = room_square.get_grid_x()
		var largest_y = room_square.get_grid_y()

		# Attempt to figure out the bounds of the shape
		for square_id in room_data.squares:
			var current_room_square = square_list[square_id]
			if current_room_square.get_grid_x() < smallest_x:
				smallest_x = current_room_square.get_grid_x()
			
			if current_room_square.get_grid_x() > largest_x:
				largest_x = current_room_square.get_grid_x()
			
			if current_room_square.get_grid_y() < smallest_y:
				smallest_y = current_room_square.get_grid_y()
			
			if current_room_square.get_grid_y() > largest_y:
				largest_y = current_room_square.get_grid_y()

		var new_width = largest_x - smallest_x + 1
		var new_height = largest_y - smallest_y + 1

		database_resource.data[found_room_index].width = new_width
		database_resource.data[found_room_index].height = new_height

		database_resource.data[found_room_index].x = smallest_x
		database_resource.data[found_room_index].y = smallest_y

		database_resource.data[found_room_index].squares.push_back(room_square.square_id)

## Search through all Neighbouring Room Squares that match the Room Colour of that Square that are Orthognallty
## adjacent, looking for the Room IDs they're attached to.
func search_neighbours_for_room_ids(new_room_squares: Array[C_Room_Square]) -> Array[int]:
	var dungeon_squares_component = dungeon_map_component.dungeon_squares_component

	var room_grid: Array[Array] = dungeon_map_component.room_grid

	# Check Neighbours for Room ID
	var neighbour_room_ids: Array[int] = []

	for room_square in new_room_squares:
		var matching_neighbours = room_square.matching_neighbours

		for neighbour_grid_square_id in matching_neighbours:
			var neighbour_grid_square = dungeon_squares_component.get_square(neighbour_grid_square_id)
			var neighbour_square: C_Room_Square = room_grid[neighbour_grid_square.get_grid_x()][neighbour_grid_square.get_grid_y()]

			# If Neighbour has a Room ID and matches colour, set that as the Room ID
			if neighbour_square.room_id > -1:
				neighbour_room_ids.push_back(neighbour_square.room_id)

	return neighbour_room_ids

## Returns a list of Rooms marked as accessible by the Player in order of distance from the Player's
## current position.
func all_traversable_rooms_ordered_by_distance_to_room(new_room_id: int) -> Array:
	var new_room_index = database_resource.get_data_index_by_id(new_room_id)
	var new_room_data = database_resource.get_data_by_id(new_room_id)
	var new_room_corner_position = Vector2i(new_room_data.x, new_room_data.y)

	var room_list_copy = database_resource.get_data_copy()
	room_list_copy.remove_at(new_room_index)

	room_list_copy.sort_custom(sort_by_distance_to_position.bind(new_room_corner_position))

	var return_ids = room_list_copy.map(func(entry: Dictionary): return entry.id) as Array[int]

	return return_ids

## Used to sort a list of Room Data by distance away from a given Grid Co-ordinate
func sort_by_distance_to_position(room_entry_a: Dictionary, room_entry_b: Dictionary, new_room_corner_position: Vector2i):
	var room_corner_position_a = Vector2i(room_entry_a.x, room_entry_a.y)
	var room_corner_position_b = Vector2i(room_entry_b.x, room_entry_b.y)

	var distance_between_rooms_a = new_room_corner_position.distance_to(room_corner_position_a)
	var distance_between_rooms_b = new_room_corner_position.distance_to(room_corner_position_b)

	return distance_between_rooms_a < distance_between_rooms_b

## Checks whether a given room is adjacent to another room by checking whether any of their constituant
## squares touch or overlap with each other.
func check_if_room_1_is_adjacent_to_room_2(room_id_1: int, room_id_2: int) -> bool:
	var room_1_data: Dictionary = get_room_data_by_id(room_id_1)
	var room_2_data: Dictionary = get_room_data_by_id(room_id_2)

	if room_1_data.is_empty() or room_2_data.is_empty():
		return false

	var any_room_1_squares_intersect_with_room_2_squares = false

	for room_1_square_id in room_1_data.squares:
		for room_2_square_id in room_2_data.squares:
			if check_if_square_1_is_intersecting_with_square_2(room_1_square_id, room_2_square_id):
				any_room_1_squares_intersect_with_room_2_squares = true

	return any_room_1_squares_intersect_with_room_2_squares

## Check if a given Room Square is touching or overlapping with another Room Square
func check_if_square_1_is_intersecting_with_square_2(square_id_1: int, square_id_2: int) -> bool:
	var dungeon_squares_component: R_Dungeon_Squares = dungeon_map_component.dungeon_squares_component

	var sqaure_1_data: C_Room_Square = dungeon_squares_component.get_square(square_id_1)
	var square_2_data: C_Room_Square = dungeon_squares_component.get_square(square_id_2)

	if sqaure_1_data and square_2_data:
		var square_1_corner_position: Vector3 = Vector3(sqaure_1_data.get_grid_x(), 0, sqaure_1_data.get_grid_y())
		var square_2_corner_position: Vector3 = Vector3(square_2_data.get_grid_x(), 0, square_2_data.get_grid_y())

		var square_1_AABB: AABB = AABB(square_1_corner_position, Vector3(1, 0, 1))
		var square_2_AABB: AABB = AABB(square_2_corner_position, Vector3(1, 0, 1))

		var intersection: AABB = square_1_AABB.intersection(square_2_AABB)

		var intersection_size = intersection.size.length()

		return intersection_size > 0
	else:
		return false

## Calculate the shortest distance between two given Room Squares
func check_shortest_distance_between_room_squares(room_id_1: int, room_id_2: int) -> Dictionary:
	var dungeon_squares_component: R_Dungeon_Squares = dungeon_map_component.dungeon_squares_component
	var square_list: Array[C_Room_Square] = dungeon_squares_component.square_list

	var return_data = { "id_1": -1, "id_2": -1}

	var room_1_data = database_resource.get_data_by_id(room_id_1)
	var room_2_data = database_resource.get_data_by_id(room_id_2)

	var room_1_first_square_position = square_list[room_1_data.squares[0]].get_grid_xy()
	var room_2_first_square_position = square_list[room_2_data.squares[0]].get_grid_xy()

	var shortest_distance: float = room_1_first_square_position.distance_to(room_2_first_square_position)
	var square_1_id = square_list[room_1_data.squares[0]].square_id
	var square_2_id = square_list[room_2_data.squares[0]].square_id

	for room_1_square_id in room_1_data.squares:
		var room_1_square = square_list[room_1_square_id]

		for room_2_square_id in room_2_data.squares:
			var room_2_square = square_list[room_2_square_id]

			var room_1_square_position = room_1_square.get_grid_xy()
			var room_2_square_position = room_2_square.get_grid_xy()

			var distance_between_squares: float = room_1_square_position.distance_to(room_2_square_position)

			if shortest_distance > distance_between_squares:
				shortest_distance = distance_between_squares
				square_1_id = room_1_square.square_id
				square_2_id = room_2_square.square_id
	
	return_data.id_1 = square_1_id
	return_data.id_2 = square_2_id

	return return_data

## Update Room Data to be considered 'Accessible by the Player' according to Grid Position.
## Usually the Grid Position is the Player's position.
func update_room_as_traversable_by_grid_position(grid_position: Vector2i):
	var considered_room_square_data = find_room_data_from_grid_position(grid_position)

	if considered_room_square_data.id != -1 and not considered_room_square_data.traversable:
		var room_index = get_room_data_index_by_id(considered_room_square_data.id)
		# var room_index = room_list.find_custom(func(room_data: Dictionary): return considered_room_square_data.id == room_data.id)
		
		if room_index != -1:
			database_resource.data[room_index].traversable = true

## Find the Room that covers the Given Grid Position. Returns a Dictionary with it's id set to -1
## if no Room covers that Grid Position.
func find_room_data_from_grid_position(grid_position: Vector2i) -> Dictionary:
	var room_grid: Array[Array] = dungeon_map_component.room_grid

	var return_data = { "id": -1 }
	var considered_room_square: C_Room_Square = room_grid[grid_position.x][grid_position.y]

	if considered_room_square == null:
		return return_data
	
	var room_index = get_room_data_index_by_id(considered_room_square.room_id)

	if considered_room_square and database_resource.data[room_index]:
		return_data = database_resource.data[room_index]
	
	return return_data

## Used in maths made for checking the distance between two Squares. Calculates the second length of
## a triangle where you know the size of both the Hypotenuse and one of the sides' length.
func find_pythagoras_short_size(known_side_a: float, hypotenuse: float) -> float:
	var short_side_squared = absf((hypotenuse*hypotenuse) - (known_side_a*known_side_a))

	return sqrt(short_side_squared)

## Applies a Room Context effect to a given Room
func apply_room_context_card_effect(context_card_data: Dictionary, current_door_data: Dictionary):
	var dungeon_room_effect_component = dungeon_map_component.dungeon_room_effect_component

	var current_room_data = find_room_data_from_grid_position(SaveManager.get_player_grid_position())

	var room_id_to_apply_context_to = -1

	if current_door_data.room_id_1 == current_room_data.id:
		room_id_to_apply_context_to = current_door_data.room_id_2

	if current_door_data.room_id_2 == current_room_data.id:
		room_id_to_apply_context_to = current_door_data.room_id_1
	
	if room_id_to_apply_context_to == -1:
		printerr("Something went wrong applying Context to Room via a Door Card")
		return

	var room_index = get_room_data_index_by_id(room_id_to_apply_context_to)

	var context: Dictionary = dungeon_room_effect_component.create_room_context(room_id_to_apply_context_to, context_card_data.name, current_door_data.id)

	# room_list[room_index].set("context_id", context.id)
	database_resource.data[room_index].set("context_id", context.id)

	# room_context_updated.emit(room_list[room_index])
	SignalBus.dungeon_map_room_context_updated.emit(database_resource.data[room_index])

## Restores data from a back up.
func restore_data(saved_map_data: R_Map_Data):
	database_resource.restore_data(saved_map_data.room_list, saved_map_data.room_index_count)

## Saves data to a back up
func save_data():
	var base_map_data: Map_Data = dungeon_map_component.map_data_resource

	if !SaveManager.check_for_map_data_entry_by_name(base_map_data.name):
		# Make new entry
		SaveManager.create_new_map_data_entry(base_map_data.name, true)

	# Update current data
	SaveManager.set_map_room_data(base_map_data.name, database_resource.data, database_resource.id_count)