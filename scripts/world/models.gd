class_name Models
## Charge un modèle par son nom, ou un volume temporaire. Ajoute la collision.

static func spawn(parent: Node3D, id: String, size: Vector3, pos: Vector3, rot_y := 0.0, solid := true, exact := false) -> Node3D:
	var root := Node3D.new()
	root.name = id
	root.position = pos
	root.rotation_degrees.y = rot_y
	parent.add_child(root, true)
	var path := "res://assets/models/%s.glb" % id
	var model: Node3D
	if ResourceLoader.exists(path):
		model = (load(path) as PackedScene).instantiate()
	else:
		push_warning("Modèle temporaire : " + id)
		var mesh := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = size
		mesh.mesh = box
		mesh.position.y = size.y / 2.0
		model = Node3D.new()
		model.add_child(mesh)
	root.add_child(model)
	if not solid:
		return root
	if exact:
		for m: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
			m.create_trimesh_collision()
	else:
		var body := StaticBody3D.new()
		var col := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		col.shape = shape
		col.position.y = size.y / 2.0
		body.add_child(col)
		root.add_child(body)
		var anim := model.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if anim and anim.has_animation("ouvrir"):
			body.set_meta("openable", Openable.new(anim))
	return root
