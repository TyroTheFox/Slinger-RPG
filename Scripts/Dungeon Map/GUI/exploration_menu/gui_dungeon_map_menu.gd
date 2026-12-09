extends Control
class_name GUI_Dungeon_Map_Menu
## Dungeon Map Menu GUI Controller

@onready var add_room_button: Button = $add_room_button
@onready var gui_controller: Exploration_GUI_Controller = $".."

## Fires when the Add Room Button is pressed
func _on_add_room_button_pressed() -> void:
	get_tree().call_group("Exploration_Scene", "switch_to_place_room_mode")

func show_add_room_button():
	add_room_button.visible = true

func hide_add_room_button():
	add_room_button.visible = false