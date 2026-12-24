extends Node3D
## Hangar géant (44 x 124 x 18 m) qui contient tout le tutoriel, de la zone de départ au stand de tir.

const NORTH := -104.0
const SOUTH := 20.0

var _steel := _metal(Color(0.3, 0.27, 0.25), 0.4)

func _ready() -> void:
	var sheet := _metal(Color(0.42, 0.44, 0.45), 0.25)
	var length := SOUTH - NORTH
	var mid := (SOUTH + NORTH) / 2.0
	# murs et toit en tôle, avec des verrières qui laissent passer le soleil
	for x in [-22.0, 22.0]:
		_solid(Vector3(0.6, 18, length), Vector3(x, 9, mid), sheet)
	for z in [NORTH, SOUTH]:
		_solid(Vector3(44, 18, 0.6), Vector3(0, 9, z), sheet)
	for i in 10:
		_solid(Vector3(44, 0.4, 10), Vector3(0, 18.2, SOUTH - 5.0 - i * 12.4), sheet)
	# portiques : poteaux, poutre et treillis
	for i in 11:
		var z := SOUTH - 0.4 - i * 12.3
		for x in [-21.4, 21.4]:
			_solid(Vector3(0.6, 18, 0.6), Vector3(x, 9, z), _steel)
		for y in [15.6, 17.6]:
			_solid(Vector3(43, 0.3, 0.3), Vector3(0, y, z), _steel)
		for n in 16:
			var brace := _solid(Vector3(0.15, 3.3, 0.15), Vector3(-20.25 + n * 2.7, 16.6, z), _steel)
			brace.rotation.z = 0.93 * (1.0 if n % 2 else -1.0)
	# suspensions industrielles
	for z in [8.0, -12.0, -32.0, -52.0, -72.0, -92.0]:
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(0, 11, z)
		lamp.light_color = Color(1.0, 0.86, 0.66)
		lamp.light_energy = 2.0
		lamp.omni_range = 26.0
		add_child(lamp)
	_containers()
	_exit_door()
	_course()
	_put("voiture_berline", Vector3(-2, 0, -34), 25)
	_put("voiture_utilitaire", Vector3(2.5, 0, -52), -160)
	_put("voiture_berline", Vector3(-1.5, 0, -68), 190)

## Conteneurs : ils bordent le parcours (x = ±9,3) et remplissent les côtés.
func _containers() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var paints: Array[StandardMaterial3D] = []
	for c: Color in [Color(0.42, 0.16, 0.1), Color(0.12, 0.25, 0.3), Color(0.45, 0.33, 0.1), Color(0.18, 0.26, 0.16)]:
		paints.append(_metal(c, 0.6))
	for i in 14:
		var z := -19.0 - i * 6.05
		for x in [-10.5, 10.5]:
			for level in 2:
				_solid(Vector3(2.4, 2.9, 6), Vector3(x, 1.45 + level * 2.9, z), paints[rng.randi() % 4])
	# ferme les passages entre la cloison nord et les conteneurs
	for x in [-9.0, 9.0]:
		_solid(Vector3(2.4, 4.5, 0.8), Vector3(x, 2.25, -16.2), paints[0])
	for i in 18:
		var z := 16.0 - i * 6.8
		for x in [-18.0, 18.0]:
			for level in rng.randi_range(1, 3):
				_solid(Vector3(2.4, 2.9, 6), Vector3(x + rng.randf_range(-0.6, 0.6), 1.45 + level * 2.9, z), paints[rng.randi() % 4])

## Grande porte entrouverte au fond : le jour entre dans le hangar.
func _exit_door() -> void:
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = Color(1.0, 0.93, 0.8)
	_solid(Vector3(6, 9, 0.1), Vector3(0, 4.5, NORTH + 0.36), glow)
	for x in [-6.2, 6.2]:
		_solid(Vector3(6.4, 9.6, 0.3), Vector3(x, 4.8, NORTH + 0.55), _steel)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 5, NORTH + 3.0)
	light.light_color = Color(1.0, 0.92, 0.75)
	light.light_energy = 5.0
	light.omni_range = 22.0
	light.light_volumetric_fog_energy = 4.0
	add_child(light)

func _metal(color: Color, scale: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.albedo_texture = load("res://assets/textures/acier_rouille_albedo.png")
	mat.normal_enabled = true
	mat.normal_texture = load("res://assets/textures/acier_rouille_normale.png")
	mat.roughness = 0.75
	mat.metallic = 0.3
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3.ONE * scale
	return mat

## Obstacles de la poursuite ; l'arène et le stand de tir sont au fond, à plat.
func _course() -> void:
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
	return Models.spawn(self, id, Vector3(1.8, 1.4, 4.0), pos, rot, true)
