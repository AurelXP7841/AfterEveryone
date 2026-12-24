class_name Armory
## Charge le SWAT et le pistolet (FBX) et leur applique leurs textures.

static func spawn(parent: Node, id: String) -> Node3D:
	var node := (load("res://assets/armes/%s.fbx" % id) as PackedScene).instantiate() as Node3D
	parent.add_child(node)
	for mesh: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		for i in mesh.mesh.get_surface_count():
			var source := mesh.mesh.surface_get_material(i).resource_name.to_lower()
			for part: String in ["body", "headgear", "ksvr", "sf_xd"]:
				if source.begins_with(part):
					mesh.set_surface_override_material(i, _material("pistolet" if part == "sf_xd" else part))
	return node

static func _material(part: String) -> StandardMaterial3D:
	var base := "res://assets/armes/" + part + "_%s.png"
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = load(base % "albedo")
	if ResourceLoader.exists(base % "normale"):
		mat.normal_enabled = true
		mat.normal_texture = load(base % "normale")
	if ResourceLoader.exists(base % "rugosite"):
		mat.roughness_texture = load(base % "rugosite")
	if ResourceLoader.exists(base % "metal"):
		mat.metallic = 1.0
		mat.metallic_texture = load(base % "metal")
	return mat
