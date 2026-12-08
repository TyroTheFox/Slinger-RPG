extends Node
class_name C_HP_NPC
## NPC Component for Hit Points

## Emitted upon the PLayer hitting 0 Hit Points
signal dies

var max_hp = 10
var hp = max_hp

var alive = true

## Enemy Stats Box node
@onready var enemy_stats: GUI_Enemy_Stat_Box = $"../enemy_stats"
## Damage Number Spawner node
@onready var damage_numbers: GUI_Damage_Numbers_Spawner = $"../damage_numbers"

## Resets the HP value to maximum
func reset():
	hp = max_hp
	alive = true
	
	if enemy_stats:
		enemy_stats.update_hp(hp)

## Applies damage to the HP pool
func take_damage(damage_taken: float):
	hp -= damage_taken
	
	print("New HP: ", hp)
	
	if hp <= 0:
		hp = 0
		alive = false
		dies.emit()
	
	if enemy_stats:
		enemy_stats.update_hp(hp)
		damage_numbers.spawn_number(int(damage_taken))

## Restore an amount of HP
func heal_hp(healing_given: float):
	hp += healing_given
	
	if hp > max_hp:
		hp = max_hp
	
	if enemy_stats:
		enemy_stats.update_hp(hp)
