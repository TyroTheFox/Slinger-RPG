extends Resource
class_name R_Dictionary_Database

@export var data: Array[Dictionary] = []
@export var id_count: int = 0

func _init(initial_entry_count: int = 20):
    data.resize(initial_entry_count)
    data.fill({ "id": -1 })

func entry_count() -> int:
    var data_count = 0

    for entry in data:
        if entry.id != -1:
            data_count += 1

    return data_count

func create_entry(new_data: Dictionary) -> Dictionary:
    var return_data = {}

    if id_count < data.size():
        data[id_count] = new_data
        data[id_count].id = id_count
        return_data = data[id_count]
    else:
        data.push_back(new_data)
        data[data.size() - 1].id = id_count
        return_data = data[data.size() - 1]
    
    id_count += 1

    return return_data

# Adds an entry to the data directly
func add_entry(new_data: Dictionary):
    if id_count < data.size():
        data[id_count] = new_data
    else:
        data.push_back(new_data)
    
    id_count += 1

func remove_entry_by_id(id: int):
    var data_index = get_data_index_by_id(id)
	
    if data_index != -1:
        data.remove_at(data_index)
    else:
        return

func get_data_by_id(id: int) -> Dictionary:
    var data_index = get_data_index_by_id(id)
	
    if data_index != -1:
        return data[data_index]
    else:
        return { "id": -1 }

func get_data_index_by_id(id: int) -> int:
    return data.find_custom(func(entry: Dictionary): return entry.id == id)

func get_data_copy(deep_subresources_mode: int = 1) -> Array[Dictionary]:
    var data_copy = data.duplicate_deep(deep_subresources_mode)
    data_copy = data_copy.filter(func(entry: Dictionary): return entry.id != -1)

    return data_copy

## Returns a filtered version of the data so that any 'empty' slots are removed
func get_data_filtered() -> Array[Dictionary]:
    return data.filter(func(entry: Dictionary): return entry.id != -1)

func restore_data(saved_data: Array[Dictionary], new_index_count: int):
    data = saved_data
    id_count = new_index_count