extends Node3D
## Monde repris par la nature : route, herbes, voitures, ville, papillons, oiseaux.

var _flyers: Array[Dictionary] = []
var _t := 0.0

func _ready() -> void:
	seed(7)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(500, 500)
	var mat := StandardMaterial3D.new()
	mat.uv1_scale = Vector3.ONE * 250.0
	mat.albedo_texture = load("res://assets/textures/terre_herbe_albedo.png")
	mat.normal_enabled = true
	mat.normal_texture = load("res://assets/textures/terre_herbe_normale.png")
	plane.material = mat
	ground.mesh = plane
	ground.position = Vector3(0, -0.03, -266)
	add_child(ground)
	for i in 14:
		_put("route_fissuree", Vector3(0, -0.15, -20 - i * 8), 0)
	_put("voiture_berline", Vector3(-2, 0, -34), 25)
	_put("voiture_utilitaire", Vector3(2.5, 0, -52), -160)
	_put("voiture_berline", Vector3(-1.5, 0, -68), 190)
	for i in 36:
		var side := -1.0 if i % 2 else 1.0
		_put("arbre", Vector3(side * randf_range(11, 40), 0, randf_range(-130, -22)), randf() * 360)
	_put("ville_lointaine", Vector3(0, 0, -340), 0)
	_grass()
	_course()
	for i in 60:
		_flyer("papillon", "battement", Vector3(randf_range(-6, 6), randf_range(0.5, 2.5), randf_range(-60, -18)), 0.0)
	for i in 25:
		_flyer("oiseau", "vol", Vector3(randf_range(-9, 9), randf_range(0.3, 1.5), randf_range(-55, -35)), randf_range(14, 22))

## Sol solide, limites, obstacles de la poursuite et arène plate.
func _course() -> void:
	_solid(Vector3(30, 1, 134), Vector3(0, -0.53, -83), null)
	for x in [-9.0, 9.0]:
		_solid(Vector3(0.5, 6, 134), Vector3(x, 3, -83), null)
	_solid(Vector3(18, 6, 0.5), Vector3(0, 3, -99), null)
	# à sauter : tas de palettes
	for z in [-27.0, -46.0, -63.0]:
		var jump := _obstacle(Vector3(17.5, 0.6, 0.6), Vector3(0, 0.3, z))
		for i in 9:
			_deco(jump, "palettes_tombees", Vector3(-7.8 + i * 1.95, -0.3, 0), 180.0 * (i % 2), Vector3(1, 1, 0.8))
	# à passer accroupi : poutres tombées en travers
	for z in [-40.0, -58.0]:
		var duck := _obstacle(Vector3(17.5, 1.4, 0.6), Vector3(0, 1.95, z))
		for x in [-4.4, 4.4]:
			for y in [-0.7, -0.05]:
				_deco(duck, "entrepot_poutre", Vector3(x, y, 0), 0.0, Vector3(1.1, 1, 2.5))
	# à contourner : rayonnages effondrés
	for spot: Vector2 in [Vector2(-4.5, -74), Vector2(4.5, -77)]:
		var wall := _obstacle(Vector3(9, 2.2, 0.8), Vector3(spot.x, 1.1, spot.y))
		for i in 3:
			_deco(wall, "entrepot_rayonnage_effondre", Vector3(-3.0 + i * 3.0, -1.1, 0), 180.0 * (i % 2), Vector3(1, 0.85, 0.6))

## Collision invisible, cassable par le robot ; les modèles sont ses enfants et disparaissent avec elle.
func _obstacle(size: Vector3, pos: Vector3) -> CSGBox3D:
	var clear := StandardMaterial3D.new()
	clear.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	clear.albedo_color = Color(0, 0, 0, 0)
	var box := _solid(size, pos, clear)
	box.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	box.add_to_group("breakable")
	return box

func _deco(box: Node3D, id: String, pos: Vector3, rot: float, stretch: Vector3) -> void:
	Models.spawn(box, id, Vector3.ONE, pos, rot, false).scale = stretch

func _solid(size: Vector3, pos: Vector3, mat: Material) -> CSGBox3D:
	var box := CSGBox3D.new()
	box.size = size
	box.position = pos
	box.material = mat
	box.use_collision = true
	box.visible = mat != null
	add_child(box)
	return box

func _put(id: String, pos: Vector3, rot: float) -> Node3D:
	return Models.spawn(self, id, Vector3(1.8, 1.4, 4.0), pos, rot, id.begins_with("voiture"))

func _flyer(id: String, anim: String, pos: Vector3, takeoff: float) -> void:
	var node := _put(id, pos, randf() * 360)
	var player := node.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if player and player.has_animation(anim):
		player.get_animation(anim).loop_mode = Animation.LOOP_LINEAR
		player.play(anim)
		player.seek(randf() * player.current_animation_length)
	_flyers.append({"node": node, "home": pos, "go": takeoff, "phase": randf() * TAU})

func _grass() -> void:
	var source := (load("res://assets/models/herbes_hautes.glb") as PackedScene).instantiate()
	var found := source.find_children("*", "MeshInstance3D", true, false)
	if found.is_empty():
		return
	var mesh: Mesh = found[0].mesh
	var wind := Shader.new()
	wind.code = """shader_type spatial;
render_mode cull_disabled;
uniform sampler2D tex : source_color;
void vertex() { VERTEX.x += sin(TIME * 1.8 + MODEL_MATRIX[3].x + INSTANCE_CUSTOM.x + float(INSTANCE_ID)) * 0.12 * VERTEX.y; }
void fragment() { vec4 c = texture(tex, UV); ALBEDO = c.rgb; ALPHA = c.a; ALPHA_SCISSOR_THRESHOLD = 0.4; }"""
	var base := mesh.surface_get_material(0) as BaseMaterial3D
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = 7000
	for i in multi.instance_count:
		var x := randf_range(3.0, 30.0) * (-1.0 if i % 2 else 1.0)
		var basis := Basis(Vector3.UP, randf() * TAU).scaled(Vector3.ONE * randf_range(0.7, 1.3))
		multi.set_instance_transform(i, Transform3D(basis, Vector3(x, 0, randf_range(-110, -17))))
	var grass := MultiMeshInstance3D.new()
	grass.multimesh = multi
	if base and base.albedo_texture:
		var sway := ShaderMaterial.new()
		sway.shader = wind
		sway.set_shader_parameter("tex", base.albedo_texture)
		grass.material_override = sway
	add_child(grass)
	source.free()

func _process(delta: float) -> void:
	_t += delta
	for f in _flyers:
		var node: Node3D = f.node
		var a: float = _t + f.phase
		if f.go == 0.0:
			node.position = f.home + Vector3(sin(a * 0.9), sin(a * 2.3) * 0.3, cos(a * 0.7))
		elif _t > f.go + f.phase * 0.3:
			var s: float = _t - f.go - f.phase * 0.3
			node.position = f.home + Vector3(sin(f.phase) * s * 3.0, s * 1.8, -s * 4.0)
			node.rotation.y = atan2(sin(f.phase) * 3.0, -4.0)
