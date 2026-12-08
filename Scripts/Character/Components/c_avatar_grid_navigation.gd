extends Node
class_name C_Avatar_Grid_Navigation
## A Player Character Grid Component that checks whether moves made by the player are 'Legal'

var player_map_avatar_component: C_Player_Map_Avatar = null

## The Current Map Grid containing each Map Grid object
var room_grid: Array[Array] = []

## Room Data Database Resource for each Room currently recorded by the game
var room_database_resource: R_Dictionary_Database

## Room Squares Data for every individual Occupied Square on the Map Grid
var square_list: Array[C_Room_Square] = []

## Check whether moving into the current Square is allowed and isn't blocked by a wall
func check_for_valid_navigation(current_position: Vector2i, target_position: Vector2i) -> bool:
	var valid_target: bool = false

	var current_room_instance: C_Room_Square = room_grid[current_position.x][current_position.y]

	if current_room_instance:
		var is_target_north = target_position.y < current_position.y
		var is_target_south = target_position.y > current_position.y
		var is_target_east = target_position.x > current_position.x
		var is_target_west = target_position.x < current_position.x

		var north_wall_up = current_room_instance.walls.north_wall.visible
		var south_wall_up = current_room_instance.walls.south_wall.visible
		var east_wall_up = current_room_instance.walls.east_wall.visible
		var west_wall_up = current_room_instance.walls.west_wall.visible

		if is_target_north or is_target_south:
			if is_target_north and not is_target_south:
				valid_target = not north_wall_up
			if not is_target_north and is_target_south:
				valid_target = not south_wall_up
		else:
			if is_target_east and not is_target_west:
				valid_target = not east_wall_up
			if not is_target_east and is_target_west:
				valid_target = not west_wall_up
	
	return valid_target

# If found, returns Room Data. If not found, returns Dictionary with an ID set to -1. MAKE SURE YOU CHECK FOR THIS!!
func get_room_position_is_in(grid_position: Vector2i) -> Dictionary:
	var found_room_data = {
		"id": -1
	}

	if !room_database_resource:
		return found_room_data

	if room_database_resource.entry_count() < 0:
		return found_room_data

	for room_data in room_database_resource.data:
		var found_index = room_data.squares.find_custom(find_square_matching_coords.bind(grid_position))

		if found_index > -1:
			found_room_data = room_data
			break
	
	return found_room_data

## Checks whether the Room Square matching the Square ID is in the same position as the Current Grid Position
func find_square_matching_coords(square_id: int, current_position: Vector2i):
	var square_index = square_list.find_custom(func(square: C_Room_Square): return square.square_id == square_id)

	if square_index > -1:
		var found_square = square_list[square_index]
		var found_square_position = found_square.get_grid_xy()
		return found_square_position.x == current_position.x and found_square_position.y == current_position.y
	else:
		return false