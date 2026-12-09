extends Control
class_name Game_Over_Scene
## GUI Controller for the Game Over Scene

@export var reset_encounter_die_on_reload: bool = true

func _on_try_again_pressed() -> void:
	GameManager.go_to_map_scene(reset_encounter_die_on_reload)

func _on_main_menu_pressed() -> void:
	GameManager.go_to_main_menu_scene()
