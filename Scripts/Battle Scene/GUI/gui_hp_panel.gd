extends Panel
class_name GUI_HP_Panel
## The GUI Controller for the elements of the HP Panel

@onready var current_hp_label: Label = $current_hp
@onready var max_hp_label: Label = $max_hp

## Sets up initial values
func set_up(current_hp: int, max_hp: int):
	current_hp_label.text = str(current_hp)
	max_hp_label.text = str(max_hp)

## Updates the representation of the HP
func update_hp(current_hp: int):
	current_hp_label.text = str(current_hp)
