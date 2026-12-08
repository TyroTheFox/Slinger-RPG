extends Node
class_name C_NPC_Character
## NPC Controller Component that gives an NPC all it's functionality

## Emitted when the NPC hits 0 HP
signal dead

@export var enemy_name = "Test"
@export var beehave_tree: BeehaveTree
@export var animation_player: AnimationPlayer
@export var dead_animation_name: String = "dead"
@export var take_damage_animation_name: String = "hurt"

@onready var hp_component: C_HP_NPC = $C_HP
@onready var enemy_stats: GUI_Enemy_Stat_Box = $enemy_stats

# Called when the node enters the scene tree for the first time. Sets initial values.
func _ready() -> void:
	enemy_stats.set_enemy_name(enemy_name)
	enemy_stats.set_up(hp_component.hp, hp_component.max_hp)

## Triggered when the NPC deals damage to a Player
func on_deal_damage(damage_dealt: float):
	get_tree().call_group("Player_Character", "on_take_damage", damage_dealt)
	print("NPC DEAL DAMAGE: ", damage_dealt)

## Triggered when the NPC is dealt damage
func on_take_damage(damage_taken: float):
	hp_component.take_damage(damage_taken)
	
	if hp_component.alive:
		animation_player.play(take_damage_animation_name)
		await animation_player.animation_finished
	
	print("NPC TAKE DAMAGE: ", damage_taken)

## Called when the Enemy is dead
func on_dead():
	beehave_tree.disable()
	
	animation_player.play(dead_animation_name)
	await animation_player.animation_finished
	
	dead.emit()
	print("NPC DEAD!")
