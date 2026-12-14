extends Node
class_name C_Avatar_Spawner
## Player Spawner Component which spawns the Player Map Avatar

## The relative size of the Player Avatar
@export var player_avatar_scale: float = 1.0

## Spawns the Plater Avatar to the given Node designated as 'Avatar Space'
func spawn_player_avatar(avatar_space: Node3D, position: Vector2i) -> C_Player_Map_Avatar:
	var character_name = SaveManager.get_current_player_character_name()

	if !GlobalVariables.player_dungeon_map_scene_characters.has(character_name):
		return
	
	var player_scene: PackedScene = GlobalVariables.player_dungeon_map_scene_characters.get(character_name)
	var player: C_Player_Map_Avatar = player_scene.instantiate()

	avatar_space.add_child(player)
	player.scale.x = player_avatar_scale
	player.scale.y = player_avatar_scale
	player.scale.z = player_avatar_scale

	player.set_up()
	player.set_grid_position(position, false)

	return player
