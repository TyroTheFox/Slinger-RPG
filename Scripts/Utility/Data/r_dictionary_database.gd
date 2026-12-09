extends Resource
class_name R_Dictionary_Database
## Dictionary Database Resource that handles a list of Dictionaries that can be searched for according to a
## Unique ID attached to each entry
##
## A Dictionary Database with an Array of Dictionaries in it's centre that gives Unique IDs to each Entry to
## make them easily searchable. In an attempt to make this more performant, the Array is pre-allocated with
## entries intended to be erased later. Many functions account for whether an Entry actually contains anything
## or not.
##
## The idea is that pre-allocating that data ahead of time will pre-allocate the memory that Array takes up,
## making accessing and writing faster. It's minimal but might make a difference at much larger data sizes.

@export var data: Array[Dictionary] = []
@export var id_count: int = 0

## Initialises the dictionary. Default is to iinitialise with 20 blank entries.
func _init(initial_entry_count: int = 20):
    data.resize(initial_entry_count)
    data.fill({ "id": -1 })

## Count of all non-Empty or non-'blank' entires
func entry_count() -> int:
    var data_count = 0

    for entry in data:
        if entry.id != -1:
            data_count += 1

    return data_count

## Creates a new entry, either by overiding a 'blank' entry or adding to the list.
## Unique IDs are added once added to the Database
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

## Adds an entry to the data directly, ignoring any checks. Usually used for adding
## entires that already have unique IDs 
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

## Gets a Duplicated Deep Copy of the Database's Data Array
func get_data_copy(deep_subresources_mode: int = 1) -> Array[Dictionary]:
    var data_copy = data.duplicate_deep(deep_subresources_mode)
    data_copy = data_copy.filter(func(entry: Dictionary): return entry.id != -1)

    return data_copy

## Returns a filtered version of the data so that any 'empty' slots are removed
func get_data_filtered() -> Array[Dictionary]:
    return data.filter(func(entry: Dictionary): return entry.id != -1)

## Restores data from a Back Up
func restore_data(saved_data: Array[Dictionary], new_index_count: int):
    data = saved_data
    id_count = new_index_count