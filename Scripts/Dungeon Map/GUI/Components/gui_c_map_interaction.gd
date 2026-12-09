extends Node
class_name GUI_C_Map_Interaction
## Map Interaction Controller GUI Component that handles the Player's inputs and turns them
## into actions

@export var player_controls_component: C_Player_Controls
@export var controls_active: bool = false:
	set(value):
		if value:
			connect_control_events()
		else:
			disconnect_control_events()

var explortation_gui_controller: Exploration_GUI_Controller = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if controls_active:
		connect_control_events()

## Connect all Player Input Signals to Actions
func connect_control_events():
	attempt_connect(player_controls_component.move, _on_choice_shape_move)
	attempt_connect(player_controls_component.rotate_shape, _on_choice_shape_rotate)
	attempt_connect(player_controls_component.confirm_choice, _on_choice_shape_confirm)
	attempt_connect(player_controls_component.cancel_choice, _on_choice_shape_cancel)

## Disconnects all Player Input Signals
func disconnect_control_events():
	attempt_disconnect(player_controls_component.move, _on_choice_shape_move)
	attempt_disconnect(player_controls_component.rotate_shape, _on_choice_shape_rotate)
	attempt_disconnect(player_controls_component.confirm_choice, _on_choice_shape_confirm)
	attempt_disconnect(player_controls_component.cancel_choice, _on_choice_shape_cancel)

## Double check that there is no existing connection before attempting to connect
func attempt_connect(given_signal: Signal, function: Callable):
	if !given_signal.is_connected(function):
		given_signal.connect(function)

## Double check that there is an existing connection before attempting to disconnect
func attempt_disconnect(given_signal: Signal, function: Callable):
	if given_signal.is_connected(function):
		given_signal.disconnect(function)

## Confirms the current Room Choice and add it to the Map
func confirm_chosen_room_choice():
	if not explortation_gui_controller.interaction_shape:
		return
	
	var interaction_shape = explortation_gui_controller.interaction_shape
	var choice_position = interaction_shape.grid_position
	var square_position_list = interaction_shape.square_position_list
	var chosen_room_colour =  interaction_shape.room_colour

	if not check_choice_position_is_in_bounds(choice_position, square_position_list):
		get_tree().call_group("Exploration_GUI", "show_shape_out_of_bounds_message")
		return
	
	if not check_choice_position_is_not_covering_existing_rooms(choice_position, square_position_list):
		get_tree().call_group("Exploration_GUI", "show_shape_covers_another_room_message")
		return

	if not check_choice_position_is_adjacent_to_a_traversable_room(choice_position, square_position_list):
		get_tree().call_group("Exploration_GUI", "show_shape_not_next_to_traversable_room")
		return
	
	for square_position in square_position_list:
		get_tree().call_group("Exploration_GUI", "add_room_to_map", choice_position.x + square_position.x, choice_position.y + square_position.y, chosen_room_colour)
	
	get_tree().call_group("Exploration_Scene", "add_room", choice_position, square_position_list, chosen_room_colour)
	# Room has to be next to a traversable
	get_tree().call_group("Exploration_Scene", "update_room_as_traversable_by_grid_position", Vector2i(choice_position.x + square_position_list[0].x, choice_position.y + square_position_list[0].y))
	
	get_tree().call_group("Exploration_Scene", "add_door_to_room", choice_position)

	get_tree().call_group("Exploration_GUI", "remove_shape_from_interaction_space")
	get_tree().call_group("Exploration_GUI", "remove_used_card")
	#remove_shape_from_interaction_space()
	get_tree().call_group("Exploration_GUI", "show_shape_card_menu")

func check_choice_position_is_in_bounds(choice_position: Vector2i, square_position_list: Array[Vector2i]) -> bool:
	var invalid_square_found: bool = false

	for square_position in square_position_list:
		var square_x: int = choice_position.x + square_position.x
		var square_y: int = choice_position.y + square_position.y

		invalid_square_found = (square_x < 0 or square_x >= explortation_gui_controller.full_grid_width) or (square_y < 0 or square_y >= explortation_gui_controller.full_grid_height)

		if invalid_square_found:
			break

	return not invalid_square_found

func check_choice_position_is_not_covering_existing_rooms(choice_position: Vector2i, square_position_list: Array[Vector2i]) -> bool:
	var invalid_square_found: bool = false

	for square_position in square_position_list:
		var square_x: int = choice_position.x + square_position.x
		var square_y: int = choice_position.y + square_position.y

		var room_square: Room_Grid_Map_Square = explortation_gui_controller.room_grid[square_x][square_y]
			
		invalid_square_found = room_square.room_colour != Global_Variables.room_colours.NULL

		if invalid_square_found:
			break

	return not invalid_square_found

## Check that the Player can actually reach the Room
func check_choice_position_is_adjacent_to_a_traversable_room(choice_position: Vector2i, square_position_list: Array[Vector2i]):
	var valid_square_found: bool = false
	var dungeon_map_grid = explortation_gui_controller.map_data_node.room_grid
	# var room_list: Array[Dictionary] = explortation_gui_controller.map_data_node.get_room_list()
	var room_database: R_Dictionary_Database = explortation_gui_controller.map_data_node.get_room_database()

	for square_position in square_position_list:
		var square_x: int = choice_position.x + square_position.x
		var square_y: int = choice_position.y + square_position.y

		var north_coord: int = 0
		var south_coord: int = 0
		var west_coord: int = 0
		var east_coord: int = 0

		if (square_y - 1) >= 0: north_coord = -1
		if (square_y + 1) < dungeon_map_grid[0].size(): south_coord = 1
		if (square_x - 1) >= 0: west_coord = -1
		if (square_x + 1) < dungeon_map_grid.size(): east_coord = 1

		var room_square_north: C_Room_Square = dungeon_map_grid[square_x][square_y + north_coord]
		var room_square_south: C_Room_Square = dungeon_map_grid[square_x][square_y + south_coord]
		var room_square_east: C_Room_Square = dungeon_map_grid[square_x + west_coord][square_y]
		var room_square_west: C_Room_Square = dungeon_map_grid[square_x + east_coord][square_y]

		var neighbouring_room_squares: Array[C_Room_Square] = [
			room_square_north,
			room_square_south,
			room_square_east,
			room_square_west
		]

		for room_square in neighbouring_room_squares:
			if room_square and room_square.room_id > -1:
				var room_index = room_database.get_data_index_by_id(room_square.room_id)
				# var room_index = room_list.find_custom(func(entry: Dictionary): return entry.id == room_square.room_id)

				if room_index != -1:
					# var room_data = room_list[room_index]
					var room_data = room_database.data[room_index]

					if room_data.traversable:
						valid_square_found = true
						break

	return valid_square_found

## The Player moves the Choice Shape
func _on_choice_shape_move(move_x: int, move_y: int):
	if explortation_gui_controller.interaction_shape: 
		explortation_gui_controller.interaction_shape.move_by(move_x, move_y)

## The Player rotates the Choice Shape
func _on_choice_shape_rotate(rotation_direction: Room_Grid_Choice_Shape.SHAPE_ROTATE_DIRECTION): 
	if explortation_gui_controller.interaction_shape: 
		explortation_gui_controller.interaction_shape.rotate_shape(rotation_direction)

## The Player Confirms the current Choice Shape
func _on_choice_shape_confirm():
	if explortation_gui_controller.interaction_shape:
		confirm_chosen_room_choice()

## The Player Cancels the current Choice Shape
func _on_choice_shape_cancel():
	if explortation_gui_controller.interaction_shape:
		var player_data = SaveManager.get_current_player_data_resource()
		var used_card_data = explortation_gui_controller.used_card_data

		get_tree().call_group("Exploration_GUI", "remove_used_card")
		player_data.add_room_shape_card(used_card_data.name, used_card_data.colour)
		get_tree().call_group("Exploration_GUI", "remove_shape_from_interaction_space")
		get_tree().call_group("Exploration_GUI", "show_shape_card_menu")

## Sets whether the Controls should be currently active
func set_control_activation(state: bool):
	controls_active = state
