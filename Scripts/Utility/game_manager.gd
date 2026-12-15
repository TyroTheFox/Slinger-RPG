extends Node
class_name G_Game_Manager
## Global Game Manager that handles the Overall Game State, mainly transitioning between different
## Game Screens

signal map_manager_progress_changed(progress)
signal map_manager_load_finished(map_instance: Room_Map, map_data_component: R_Dungeon_Map)

var current_encounter: Dictionary = {}

var current_map: String = ""

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	CrabbyConsole.add_custom_command.call_deferred(
		"add_room_card_to_player_inventory", 
		func(room_card_name, room_colour): SaveManager.get_current_player_data_resource().add_room_shape_card(room_card_name, GlobalVariables.room_colours.get(room_colour))
	)

	CrabbyConsole.add_custom_command.call_deferred(
		"add_door_card_to_player_inventory", 
		func(room_card_name): SaveManager.get_current_player_data_resource().add_room_context_card(room_card_name)
	)

func set_current_encounter_data(npcs: Array[String] = [], reward_room_card_ids: Array[Dictionary] = [], reward_door_card_ids: Array[String] = []):
	current_encounter = {
		"player_character": SaveManager.get_current_player_character_name(),
		"npc_characters": npcs,
		"rewards": {
			"room_cards": reward_room_card_ids,
			"door_cards": reward_door_card_ids
		}
	}

func go_to_main_menu_scene():
	SceneManager.load_saved_scene(GlobalVariables.screen_state.MAIN_MENU)

func go_to_battle_scene():
	SceneManager.load_saved_scene(GlobalVariables.screen_state.BATTLE)

func go_to_map_scene(reset_encounter_die: bool = false):
	if !current_encounter.is_empty():
		grant_player_encounter_reward()
		
	SceneManager.load_saved_scene(GlobalVariables.screen_state.DUNGEON_MAP)

	if reset_encounter_die:
		SignalBus.dungeon_map_reset_encounter_die.emit()

func go_to_game_over_scene():
	SceneManager.load_saved_scene(GlobalVariables.screen_state.GAME_OVER)

func start_battle_encounter():
	SaveManager.save_game_data.emit()
	go_to_battle_scene()

func grant_player_encounter_reward():
	var player_data = SaveManager.get_current_player_data_resource()

	var rewards_data: Dictionary = current_encounter.rewards
	var rewards_data_keys = rewards_data.keys()

	for reward_key in rewards_data_keys:
		match (reward_key):
			"room_cards":
				var room_cards_data = rewards_data[reward_key]

				for room_card_data in room_cards_data:
					player_data.add_room_shape_card(room_card_data.name, room_card_data.room_colour)
			"door_cards":
				var door_cards_data = rewards_data[reward_key]

				for door_card in door_cards_data:
					player_data.add_room_context_card(door_card)