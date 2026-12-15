extends Node
class_name C_Avatar_Interaction
## Player Map Avatar Controls Component for handling Player input and turning it into actions

## Whether or not the controls do anything when input is detected
@export var controls_active = true:
	set(value):
		if value:
			connect_control_events()
		else:
			disconnect_control_events()

# Called when the node enters the scene tree for the first time. Sets up initial connections
func _ready() -> void:
	if controls_active:
		connect_control_events()

	PlayerManager.set_exploration_avatar_control_activation.connect(set_control_activation)

## Connects the control events to the input signals
func connect_control_events():
	PlayerManager.move.connect(_on_move)

## Disconnects the control events from the input signals
func disconnect_control_events():
	if PlayerManager.move.is_connected(_on_move):
		PlayerManager.move.disconnect(_on_move)

## Moves the Avatar based on the Player Input
func _on_move(move_x: int, move_y: int):
	PlayerManager.move_exploration_avatar.emit(Vector2i(move_x, move_y))

## Sets whether the Controls react to Player Input
func set_control_activation(state: bool):
	controls_active = state