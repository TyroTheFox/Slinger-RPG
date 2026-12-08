extends Node
class_name C_Avatar_Grid_Movement
## A Player Character Component Node used for moving the Character around while sticking
## to the map grid

signal start_moving
## Called during the Movement Tween between squares
signal moving_update(position: Vector2)
signal stopped

@export var movement_speed: float = 0.15
@export var player_model: Node3D
## Expected height of the Model
@export var model_height: float = 2.0

var player_map_avatar_component: C_Player_Map_Avatar = null

## Player Grid Position on the Map Grid
var grid_position: Vector2i = Vector2i(0, 0)
## Target Grid Position to move to
var grid_target: Vector2i = Vector2i(0, 0)

## Player Position in Game Space
var space_position: Vector2
## Target Position in Game Space
var target_position: Vector2

## Whether or not the Player is Currently Moving
var moving: bool = false

## Tweens the Player Character to the Target Position. Records the new position of the player after.
func tween_to_target():
	var tween = create_tween()

	tween.tween_method(tween_movement_update, space_position, target_position, movement_speed).set_trans(Tween.TRANS_SINE)

	moving = true
	
	start_moving.emit()
	
	await tween.finished
	
	moving = false
	
	grid_position = grid_target
	SaveManager.set_player_grid_position(grid_position)

	stopped.emit()

## Tween Update Method for handling the new position
func tween_movement_update(new_position: Vector2):
		space_position = new_position
		moving_update.emit(new_position)
		update_avatar_position()

## Updates the current In-Game Co-ordinates of the Player
func update_space_position():
	var x_position = grid_position.x * GlobalVariables.grid_square_dimentions.x
	var z_position = grid_position.y * GlobalVariables.grid_square_dimentions.y

	var grid_offset_x = GlobalVariables.full_grid_dimentions.x * 0.5
	var grid_offset_z = GlobalVariables.full_grid_dimentions.y * 0.5

	space_position.x = x_position - grid_offset_x
	space_position.y = z_position - grid_offset_z

## Updates the current In-Game Co-ordinates of the Target Square
func update_target_position():
	var x_position = grid_position.x * GlobalVariables.grid_square_dimentions.x
	var z_position = grid_position.y * GlobalVariables.grid_square_dimentions.y

	var grid_offset_x = GlobalVariables.full_grid_dimentions.x * 0.5
	var grid_offset_z = GlobalVariables.full_grid_dimentions.y * 0.5

	target_position.x = x_position - grid_offset_x
	target_position.y = z_position - grid_offset_z

## Updates the current Player Character's position
func update_avatar_position():
	player_map_avatar_component.position.x = space_position.x
	player_map_avatar_component.position.z = space_position.y

## Sets the Player's current position
func set_position(new_position: Vector2i): 
	grid_position = new_position
	update_space_position()
	update_avatar_position()

## Set the current Target position for the player to move towards.
func set_target_position(new_target_position: Vector2i, move_now: bool = false):
	if moving:
		return
	
	grid_target = new_target_position
	update_target_position()

	if move_now and not moving:
		move_avatar_to_target()

## Moves the Player Character towards the Target position
func move_avatar_to_target():
	if moving:
		return
	
	var valid_move_target: bool = player_map_avatar_component.check_valid_grid_navigation()

	if not moving:
		face_toward_target_square()
		if valid_move_target:
			tween_to_target()
		else:
			set_target_position(grid_position)

## Moves the Player Character to a new Target Grid Position that's relative to their current Grid Position
func move_target_by(move_vector: Vector2i, move_now: bool = false):
	if moving:
		return
	
	var new_target_vector = grid_position + move_vector

	set_target_position(new_target_vector, move_now)

## Rotates the Player Character to face in the direction it's moving in
func face_toward_target_square():
	if moving:
		return
	
	var target_square_3D = Vector3(target_position.x, 0, target_position.y)
	player_model.look_at(target_square_3D, Vector3(0, 1, 0))
	player_model.rotation.x = 0

## Declare the currently occupied room as Traversable, because the Player Character is standing in it
func update_current_room_as_traversable():
	get_tree().call_group("Exploration_Scene", "update_room_as_traversable_by_grid_position", grid_position)