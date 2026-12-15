extends Node3D
class_name Dungeon_Map_Scene
## Top Level Controller for the Dungeon Map Scene itself, handling the Room Map and it's menus

@onready var map_manager: Map_Manager = %map_manager
@onready var lookdown_camera: Camera3D = %lookdown_camera
@onready var menu: GUI_Dungeon_Map_Menu = $gui/exploration_menu

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	PlayerManager.change_exploration_avatar_camera_state.emit(true)
	# explore_look_camera.current = true
	map_manager.load_saved_scene("test_map")

	SignalBus.exploration_scene_switch_to_use_door_card_mode.connect(switch_to_use_door_card_mode)
	SignalBus.exploration_scene_switch_to_explore_mode.connect(switch_back_to_explore_mode)
	SignalBus.exploration_scene_switch_to_place_room_mode.connect(switch_to_place_room_mode)

	PlayerManager.update_player_position_data.connect(update_player_position_data)

func switch_to_lookdown_camera():
	lookdown_camera.current = true
	PlayerManager.change_exploration_avatar_camera_state.emit(false)

func switch_to_explore_camera():
	lookdown_camera.current = false
	PlayerManager.change_exploration_avatar_camera_state.emit(true)

func switch_to_place_room_mode():
	# Switch Active Control Nodes
	PlayerManager.set_exploration_avatar_control_activation.emit(false)
	get_tree().call_group("Exploration_GUI", "set_control_activation", true)

	get_tree().call_group("Exploration_GUI", "display_place_shape_overlay")
	
	switch_to_lookdown_camera()
	menu.hide_add_room_button()

func switch_to_use_door_card_mode(door_data: Dictionary):
	PlayerManager.set_exploration_avatar_control_activation.emit(false)

	get_tree().call_group("Exploration_GUI", "display_use_door_card_overlay")
	get_tree().call_group("Exploration_GUI", "set_current_door_data", door_data)

	menu.hide_add_room_button()

func switch_back_to_explore_mode():
	SaveManager.save_game_data.emit()

	# Switch Active Control Nodes
	PlayerManager.set_exploration_avatar_control_activation.emit(true)
	get_tree().call_group("Exploration_GUI", "set_control_activation", false)

	# Hide UI
	get_tree().call_group("Exploration_GUI", "_on_choice_shape_cancel")
	get_tree().call_group("Exploration_GUI", "hide_place_shape_overlay")
	get_tree().call_group("Exploration_GUI", "hide_use_door_card_overlay")

	switch_to_explore_camera()
	menu.show_add_room_button()

func update_player_position_data(_current_room_id: int):
	get_tree().call_group("Exploration_GUI", "check_if_attached_to_current_room")
	SignalBus.dungeon_map_update_room_context_display.emit()

	SignalBus.dungeon_map_update_encounter_check_values.emit()
	SignalBus.dungeon_map_perform_encounter_checks.emit()
