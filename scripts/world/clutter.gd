class_name Clutter
## Barricades de caisses qui dessinent le parcours.

static func build(root: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	var noise := NoiseTexture2D.new()
	noise.seamless = true
	noise.as_normal_map = true
	noise.noise = FastNoiseLite.new()
	var woods: Array[StandardMaterial3D] = []
	for c: Color in [Color(0.2, 0.13, 0.07), Color(0.27, 0.2, 0.11), Color(0.13, 0.12, 0.09)]:
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = 0.9
		m.normal_enabled = true
		m.normal_texture = noise
		m.uv1_triplanar = true
		woods.append(m)
	# x début, x fin, z
	for wall: Vector3 in [Vector3(-8, 4, 9), Vector3(-5, 8, 2.5), Vector3(-8, 4, -2.5), Vector3(-8, -1.2, -8), Vector3(1.2, 8, -8)]:
		var x := wall.x
		while x < wall.y - 0.05:
			var w := minf(rng.randf_range(0.8, 1.3), wall.y - x)
			var y := 0.0
			while y < 2.2:
				var h := rng.randf_range(0.5, 0.9)
				_crate(root, Vector3(w - 0.03, h, rng.randf_range(0.8, 1.1)), Vector3(x + w / 2, y + h / 2, wall.z), rng.randf_range(-7, 7), woods.pick_random())
				y += h
			x += w
	# passage bas : on ne passe qu'accroupi
	_crate(root, Vector3(2.5, 0.3, 1.1), Vector3(0, 1.3, -8), 0.0, woods[2])
	_crate(root, Vector3(2.4, 0.9, 0.9), Vector3(0, 1.9, -8), 3.0, woods[0])
	# encombrement contre les murs
	for i in 70:
		var s := rng.randf_range(0.3, 0.8)
		var side := -1.0 if i % 2 else 1.0
		var z := rng.randf_range(-15, 9)
		if absf(z - 5.5) < 2.0 or absf(z + 12.0) < 1.5:
			continue
		_crate(root, Vector3(s, s, s), Vector3(side * rng.randf_range(7.0, 7.5), s / 2, z), rng.randf_range(0, 90), woods.pick_random())

static func _crate(root: Node3D, size: Vector3, pos: Vector3, rot: float, mat: Material) -> void:
	var box := CSGBox3D.new()
	box.size = size
	box.position = pos
	box.rotation_degrees.y = rot
	box.material = mat
	box.use_collision = true
	root.add_child(box)
