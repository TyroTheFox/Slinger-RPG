extends Node
class_name G_Signal_Bus

signal dungeon_map_room_updated(room_grid: Array[Array])
signal dungeon_map_room_list_updated(room_database: R_Dictionary_Database, square_list: Array[C_Room_Square])

signal dungeon_map_room_context_updated(room_data: Dictionary)

signal exploration_gui_controller_set_current_context_label_value(context_name: String)