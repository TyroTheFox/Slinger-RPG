extends MeshInstance3D
class_name C_Room_Mesh_Part
## Map Room Mesh Part Controller Component that handles an individual Mesh object's state

func update_material(new_material: Material, surf_idx: int = 0):
	mesh.surface_set_material(surf_idx, new_material)