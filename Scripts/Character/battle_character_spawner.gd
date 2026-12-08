extends Node
class_name Battle_Character_Spawner
## A class for loading in Battle Characters in the Battle Scene
##
## A class for loading in Battle Characters, either the Player character
## or the Enemy NPC characters.

## The Current Mode to Spawn in
enum character_mode { PLAYER, NPC }

@onready var character_space: Node3D = %character_space

## Spawns a given Character, based on the Mode given. Requires a target to be pointed at when spawned
func spawn_character_from_current_encounter_data(mode: character_mode, character_spawn_point: Vector3, direction_facing_target: Vector3) -> Variant:
	var character_name
	var character_node

	match(mode):
		character_mode.PLAYER:
			character_name = GameManager.current_encounter.player_character
			var player_scene: C_Player_Character = GlobalVariables.player_battle_scene_characters.get(character_name)
			character_node = player_scene.instantiate()

		character_mode.NPC:
			character_name = GameManager.current_encounter.npc_characters

			if character_name.size() == 0:
				return
	
			var npc_scene: C_NPC_Character = GlobalVariables.npc_battle_scene_characters.get(character_name[0])
			character_node = npc_scene.instantiate()
	
	character_space.add_child(character_node)
	character_node.look_at_from_position(character_spawn_point, direction_facing_target)

	return character_node

