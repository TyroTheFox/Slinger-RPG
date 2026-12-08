extends Node
class_name C_HP_Player
## Player Component for handling their Hit Points

## Emitted upon the PLayer hitting 0 Hit Points
signal dies

var max_hp = 10
var hp = max_hp

var alive = true

## Used for setting up the Player HP values across the Battle Scene
@export var hp_function_name = "set_up_hp_player"
## Used for updating the Player HP values across the Battle Scene
@export var hp_update_function_name = "update_hp_player"

## Damage Numbers Spawner Node
@onready var damage_numbers: GUI_Damage_Numbers_Spawner = $"../damage_numbers"

# Called when the node enters the scene tree for the first time. Sets up HP Values
func _ready() -> void:
	get_tree().call_group("Battle_Scene_GUI", hp_function_name, hp, max_hp)

## Resets the HP value to maximum
func reset():
	hp = max_hp
	alive = true
	
	update_gui_functions()

## Applies damage to the HP pool
func take_damage(damage_taken: float):
	hp -= damage_taken
	
	print("New HP: ", hp)
	damage_numbers.spawn_number(int(damage_taken))
	
	if hp <= 0:
		hp = 0
		alive = false
		dies.emit()
	
	update_gui_functions()

## Restore an amount of HP
func heal_hp(healing_given: float):
	hp += healing_given
	
	if hp > max_hp:
		hp = max_hp
	
	update_gui_functions()

## Update calls to the GUI
func update_gui_functions():
	get_tree().call_group("Battle_Scene_GUI", hp_update_function_name, hp)