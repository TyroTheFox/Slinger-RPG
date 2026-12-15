extends Node
class_name Global_Variables
## The Global Variables for the game read and accessed across the game
##
## A read-only repository of Global Variables and functions that are handled across
## the game for consistency

## Types of Damage allowed
enum damage_types {PHYSICAL, FIRE, ICE, ELECTRICITY}
## All possible colours a room square can take
enum room_colours {NULL = 0, RED = 1, BLUE = 2, GREEN = 3}
## A more human readable method of handling cardinal directions
enum cardinal_direction {NORTH, SOUTH, EAST, WEST}
## Types of cards the game handles and the player can be given
enum card_type {NONE, ROOM_SHAPE, ROOM_CONTEXT}

## The different main screens of the game to flip between
enum screen_state { LOADING, MAIN_MENU, BATTLE, DUNGEON_MAP, GAME_OVER }

## The specific place where the game will keep save files
const save_file_path: String = "res://Data/Save_Files/"

## A dictionary containing each Scene object to load for each Screen State
const scene_list: Dictionary = {
	screen_state.LOADING: "uid://ctgaweu03c52w",
	screen_state.MAIN_MENU: "uid://d34vae1phmym1",
	screen_state.BATTLE: "uid://yxlb8lulst2t",
	screen_state.DUNGEON_MAP: "uid://b3pleediwacwn",
	screen_state.GAME_OVER: "uid://cmxvge7nkpy0v"
}

# A Dictionary that holds all base Map Data objects
const map_data_resources: Dictionary = {
	"test_map": preload("uid://di6jst8w0kko7")
}

## A dictionary for all the colour values for each of the possible Colours a room can be
const room_colour_values: Dictionary = {
	room_colours.NULL: Color(1.0, 1.0, 1.0, 1.0),
	room_colours.RED: Color(0.586, 0.0, 0.0, 1.0),
	room_colours.BLUE: Color(0.0, 0.0, 0.586, 1.0),
	room_colours.GREEN: Color(0.0, 0.586, 0.0, 1.0)
}

## A dictionary of all the possible matrial objects for each of the 3D Room Tile objects
const room_textures: Dictionary = {
	room_colours.NULL: preload("uid://bki71vcdilrqo"),
	room_colours.RED: preload("uid://cu7qmn8yyvhxv"),
	room_colours.BLUE: preload("uid://daybptfswylyw"),
	room_colours.GREEN: preload("uid://byd823dy2xuum")
}

## A dictionary of all possible Room Shape cards the game recognises and their Resource objects
const room_shape_data: Dictionary = {
	"1x1": preload("uid://cw4uymuslvut7"),
	"1x2": preload("uid://bdvsovkwrba5t"),
	"2x2": preload("uid://ne4tcv6h30lw"),
	"2x2+1x1": preload("uid://ch250l88phbyf"),
	"L": preload("uid://3dtnpcp54xmb")
}

## A dictionary of all possible Door cards the game recognises and their Scene object
const room_context_data: Dictionary = {
	"test": preload("uid://c357jh2y6o4gq")
}

## A dictionary containing the base Scenes for each card type
const card_data: Dictionary = {
	card_type.ROOM_SHAPE: preload("uid://bx7rqr7nfs1p5"),
	card_type.ROOM_CONTEXT: preload("uid://btefmttiqcxwf")
}

## A dictionary containing battle scene character scenes for the Player
const player_battle_scene_characters = {
	"test": preload("uid://bkyjwgxwfhbgx")
}

const player_dungeon_map_scene_characters = {
	"test": preload("uid://nvamo3io8wk5")
}

## A dictionary containing battle scene character scenes for the NPCs
const npc_battle_scene_characters = {
	"test": preload("uid://bd3tuqc3m30gr")
}

## The base scene for the GUI Interaction point that is spawned at a Door's co-ordinates
const gui_interaction_point_scene: PackedScene = preload("uid://bvf5kp04u577p")

## Dimensions of a Single Grid Square
var grid_square_dimentions: Vector2 = Vector2(1.0, 1.0)
## Dimensions of the entry Grid Map space
var full_grid_dimentions: Vector2 = Vector2(0.0, 0.0)

## Get random NPC character from the list
func get_random_npc_name() -> String:
	return get_random_dictionary_result(npc_battle_scene_characters)

## Get a random Room Shape card name
func get_random_room_shape_name() -> String:
	return get_random_dictionary_result(room_shape_data)

## Get a random Door Card name
func get_random_room_context_name() -> String:
	return get_random_dictionary_result(room_context_data)

## Get a Random Room Colour
func get_random_room_colour() -> room_colours:
	var room_colour_name = get_random_dictionary_result(room_colours, -1, 1)

	return room_colours.get(room_colour_name)

## Get a Random Dictionary result from the given dictionary
func get_random_dictionary_result(dictionary: Dictionary, size_modifer: int = 0, result_modifier: int = 0) -> Variant:
	var dictionary_keys = dictionary.keys()
	var dictionary_keys_size = dictionary_keys.size()

	if dictionary_keys_size == 1:
		return dictionary_keys[0]

	var result = DiceRoller.roll((dictionary_keys_size - 1) + size_modifer) + result_modifier
	return dictionary_keys[result]