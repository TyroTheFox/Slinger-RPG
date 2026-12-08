extends Node
class_name Battle_Scene
## The Battle Scene Controller
##
## A Battle Scene for handling the Game's Battle Encounters. Spawns in Battle Characters
## and acts as the Controller for the Scene as a whole.

## The Container Space node where both Player and NPC characters are spawned
@export var character_space: Node3D
## Binary flag for whether or not to reset the Encounter Die upon winning an Encounter
@export var reset_encounter_die_on_victory: bool = true

## Spawns Battle Characters specifically for the Battle Scene's use
@onready var battle_character_spawner: Battle_Character_Spawner = %battle_character_spawner

## Player Spawn Point Container Node
@onready var player_spawn_node: Node3D = %player_spawn_points
## NPC Spawn Point Container Node
@onready var enemy_spawn_node: Node3D = %enemy_spawn_points

## All Player Spawn Points
var player_spawn_points: Array[Marker3D]
## All NPC Spawn Points
var enemy_spawn_points: Array[Marker3D]
## All Player Spawn Points not filled
var unused_player_spawn_points: Array[Marker3D]
## All NPC Spawn Points not filled
var unused_enemy_spawn_points: Array[Marker3D]

## Current Player Scene Node
var player: C_Player_Character = null
## Current NPC Scene Node
var enemy: C_NPC_Character = null

## Called when the node enters the scene tree for the first time. Sets up Scene Variables
## and spawns in Characters
func _ready() -> void:
	for node in player_spawn_node.get_children():
		player_spawn_points.push_back(node)
	
	for node in enemy_spawn_node.get_children():
		enemy_spawn_points.push_back(node)
	
	reset_available_spawn_points()
	
	var rand_player_spawn_point = get_random_player_spawn_point()
	var rand_enemy_spawn_point = get_random_npc_spawn_point()
	
	player = battle_character_spawner.spawn_character_from_current_encounter_data(
		battle_character_spawner.character_mode.PLAYER,
		rand_player_spawn_point.position,
		rand_enemy_spawn_point.position
	)

	enemy = battle_character_spawner.spawn_character_from_current_encounter_data(
		battle_character_spawner.character_mode.NPC,
		rand_enemy_spawn_point.position,
		rand_player_spawn_point.position
	)
	player.dead.connect(_on_player_dead)
	enemy.dead.connect(_on_npc_dead)

## Returns a Random Player Spawn Point
func get_random_player_spawn_point() -> Marker3D:
	var random_number = randi() % unused_player_spawn_points.size()
	var rand_player_spawn_point = unused_player_spawn_points.pop_at(random_number)
	
	return rand_player_spawn_point

## Returns a Random NPC Spawn Point
func get_random_npc_spawn_point() -> Marker3D:
	var random_number = randi() % unused_enemy_spawn_points.size()
	var rand_enemy_spawn_point = unused_enemy_spawn_points.pop_at(random_number)
	
	return rand_enemy_spawn_point

## Resets all Spawn Points to be usable
func reset_available_spawn_points():
	unused_player_spawn_points = player_spawn_points.duplicate()
	unused_enemy_spawn_points = enemy_spawn_points.duplicate()

## Called when the Player is declared dead
func _on_player_dead():
	GameManager.go_to_game_over_scene()

## Called when the NPC is declared dead
func _on_npc_dead():
	GameManager.go_to_map_scene(reset_encounter_die_on_victory)
