extends Node
class_name G_Signal_Bus

signal dungeon_map_room_data_updated(room_grid: Array[Array])
signal dungeon_map_room_list_updated(room_database: R_Dictionary_Database, square_list: Array[C_Room_Square])
signal dungeon_map_room_context_updated(room_data: Dictionary)
signal dungeon_map_set_room_as_traversable(grid_position: Vector2i)
signal dungeon_map_add_door_to_room(grid_position: Vector2i)
signal dungeon_map_update_room_context_display()
signal dungeon_map_update_encounter_check_values()
signal dungeon_map_perform_encounter_checks()
signal dungeon_map_reset_encounter_die()

signal exploration_gui_controller_set_current_context_label_value(context_name: String)

signal room_map_add_room(room_position: Vector2i, room_square_list: Array[Vector2i], colour: GlobalVariables.room_colours)

signal exploration_scene_switch_to_use_door_card_mode(door_data: Dictionary)
signal exploration_scene_switch_to_explore_mode()
signal exploration_scene_switch_to_place_room_mode()
