extends Node
class_name C_Floating_UI
## A Component for 2D elements intended to allow it to move along with a 3D object
##
## A Component Node for 2D screen elements intended to allow it to track and move 
## along with a 3D target Object and appear to be following it in 2D space. Useful
## for UI elements intended to hover over 3D in-game objects.
##
## A suitable object target would either be an extra Node3D attached just for this

## The 3D Target Node
@export var target: Node3D
## 3D offset from the position
@export var offset_3d: Vector3
## The attached node, expecting a Control object
@onready var _parent: Control = get_parent()

# Called every frame. Updates the attached Node's current position
func _process(_delta: float) -> void:
	if !_parent:
		return
	
	var pos_3d := target.global_position + offset_3d
	var cam := get_viewport().get_camera_3d()
	var pos_2d := cam.unproject_position(pos_3d)
	_parent.global_position = pos_2d - _parent.pivot_offset
	_parent.visible = not cam.is_position_behind(pos_3d)
