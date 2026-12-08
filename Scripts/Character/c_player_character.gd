extends Node3D
class_name C_Player_Character
## Player Controller Component that gives the Player Battle Character it's functionality

## Called when the Character's HP is reduced to 0
signal dead

## Current Weapon scene used with this character
var weapon_scene = preload("res://Scenes/Weapons/weapon.tscn")

## The Node the weapon is attached to on the player model
@export var weapon_hold_point: Node3D
@export var animation_player: AnimationPlayer

@export var cooldown_recovery_rate_modifier: float = 10

var weapon_instance: C_Weapon
@onready var hp_component: C_HP_Player = $C_HP

var charging_attack: bool = false

var defending: bool = false;

var on_attack_cooldown: bool = false
var current_attack_cooldown: float = 0

# Movement Key Binds
## Left Movement
@export var key_bind_left: String = "ui_left"
## Right Movement
@export var key_bind_right: String = "ui_right"
## Up Movement
@export var key_bind_up: String = "ui_up"
## Down Movement
@export var key_bind_down: String = "ui_down"
## Attack Movement
@export var key_bind_attack: String = "ui_accept"
## Defend Movement
@export var key_bind_defend: String = "ui_select"

## Called on every keyboard event to capture inputs
func _input(event: InputEvent) -> void:
	if not weapon_instance:
		return
	
	var make_action = event.is_action_pressed(key_bind_attack) or event.is_action_pressed(key_bind_defend)
	
	if make_action:
		charging_attack = event.is_action_pressed(key_bind_attack)
		defending = event.is_action_pressed(key_bind_defend)
		
		if charging_attack and defending:
			defending = true
			charging_attack = false
		
		if charging_attack and !on_attack_cooldown:
			weapon_instance.charge_weapon.emit()
		
		if defending:
			weapon_instance.start_defend.emit()
	else:
		weapon_instance.start_recharge.emit()
	
	if event.is_action_released(key_bind_attack):
		weapon_instance.fire_weapon.emit()
		on_attack_cooldown = true
	
	if event.is_action_released(key_bind_defend):
		weapon_instance.end_defend.emit()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# var direction_vector = Input.get_vector(key_bind_left, key_bind_right, key_bind_up, key_bind_down)
	
	weapon_instance.global_position = (weapon_hold_point as Node3D).global_position
	weapon_instance.global_rotation = (weapon_hold_point as Node3D).global_rotation
	
	if on_attack_cooldown:
		current_attack_cooldown += cooldown_recovery_rate_modifier * delta
		
		print("ON ATTACK COOLDOWN: ", current_attack_cooldown)
		if weapon_instance.weapon_attack_component.attack_cooldown <= current_attack_cooldown:
			current_attack_cooldown = 0
			on_attack_cooldown = false

## Spawns the Weapon Scene into the Character's Hold Point
func spawn_weapon() -> void:
	weapon_instance = weapon_scene.instantiate()
	weapon_hold_point.add_child(weapon_instance)
	
	weapon_instance.holder_animation_player = animation_player

## Called when added to the Node Tree
func _on_tree_entered() -> void:
	spawn_weapon()

## Called when the Player deals damage to a Target
func on_deal_damage(damage_dealt: float):
	get_tree().call_group("NPC_Character", "on_take_damage", damage_dealt)
	print("DEAL DAMAGE: ", damage_dealt)

## Called when the Player takes damage
func on_take_damage(damage_taken: float):
	var modified_damage = damage_taken
	
	if weapon_instance.weapon_defend_component.defending_active:
		modified_damage = 0
	
	hp_component.take_damage(modified_damage)
	
	if modified_damage > 0 and hp_component.alive:
		animation_player.play("take_damage")
		
	print("TAKE DAMAGE: ", modified_damage)

## Called when the Player is declared dead
func on_dead():
	animation_player.play("dead")
	await animation_player.animation_finished
	
	dead.emit()
	print("DEAD!")
