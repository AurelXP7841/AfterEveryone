extends Node3D
## Entrepôt 16 x 32 m, porte au nord (-Z).

var atmosphere: Node3D

func _ready() -> void:
	Sfx.run(Sfx.loop(self, "ambiance", -10.0), true)
	_floor()
	atmosphere = Node3D.new()
	atmosphere.set_script(preload("res://scripts/world/atmosphere.gd"))
	add_child(atmosphere)
	_roof()
	for i in 8:
		var z := -14.0 + i * 4.0
		_put("entrepot_mur", Vector3(4, 6, 0.3), Vector3(-8, 0, z), 90)
		_put("entrepot_mur", Vector3(4, 6, 0.3), Vector3(8, 0, z), -90)
	for x in [-6.0, -2.0, 2.0, 6.0]:
		_put("entrepot_mur", Vector3(4, 6, 0.3), Vector3(x, 0, 16), 180)
	for x in [-5.5, 5.5]:
		var wall := _put("entrepot_mur", Vector3(4, 6, 0.3), Vector3(x, 0, -16))
		wall.scale.x = 1.25
	_put("entrepot_porte", Vector3(6, 5, 0.2), Vector3(0, 0, -16))
	for i in 5:
		var z := -16.0 + i * 8.0
		for x in [-7.7, 7.7]:
			_put("entrepot_poteau", Vector3(0.3, 6, 0.3), Vector3(x, 0, z))
		for x in [-4.0, 4.0]:
			_put("entrepot_poutre", Vector3(8, 0.6, 0.16), Vector3(x, 5.4, z), 0, false)
	for z in [-10.0, 2.0]:
		var glass := _put("entrepot_verriere", Vector3(4, 3, 0.2), Vector3(0, 6, z), 0, false)
		glass.rotation_degrees.x = 90
	_put("entrepot_mezzanine", Vector3(8, 4, 4), Vector3(3.8, 0, 13.8), 180, true, true)
	Clutter.build(self)
	var ramp := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	var from := Vector3(-0.45, 0.0, 12.27)
	var to := Vector3(3.35, 3.03, 12.27)
	shape.size = Vector3(from.distance_to(to), 0.1, 0.85)
	col.shape = shape
	ramp.add_child(col)
	ramp.rotation.z = atan2(to.y - from.y, to.x - from.x)
	ramp.position = (from + to) / 2.0 - ramp.basis.y * 0.05
	add_child(ramp)
	_read("From up here, the door is the only way out. Don't wake the machine.", _put("notes", Vector3(0.7, 0.05, 0.8), Vector3(5.5, 3.02, 14.5), 0, false))
	for z in [-1.5, 0.0, 1.5]:
		_put("palettes_tombees", Vector3(2, 0.6, 1), Vector3(-0.5, 0, z), 90)
	_put("entrepot_rayonnage_effondre", Vector3(3, 2.7, 1.5), Vector3(-5, 0, -5), 70, true, true)
	_put("entrepot_rayonnage", Vector3(2.7, 4, 1), Vector3(-2, 0, 6.8), 0)
	_put("entrepot_rayonnage", Vector3(2.7, 4, 1), Vector3(2, 0, -4.3), 0)
	_put("lit_camp", Vector3(1.9, 0.45, 0.7), Vector3(-6.5, 0, 12), 90)
	_put("etabli", Vector3(2, 0.9, 0.8), Vector3(7, 0, 6), -90)
	_put("casier", Vector3(0.4, 1.8, 0.5), Vector3(7.4, 0, -12), -90)
	_put("meuble_tiroir", Vector3(0.6, 0.9, 0.6), Vector3(7.4, 0, -10.5), -90)
	_put("local_electrique", Vector3(1.6, 2, 0.5), Vector3(-7.5, 0, -12), 90)
	_put("radio", Vector3(0.3, 0.29, 0.1), Vector3(7, 0.9, 6.5), -90, false)
	_pickup("Flashlight", _put("lampe_torche", Vector3(0.06, 0.06, 0.22), Vector3(6.8, 1.0, 5.6), 0, false))
	_pickup("Metal bar", _put("barre_metal", Vector3(0.8, 0.04, 0.04), Vector3(6, 0.02, 4.6), 30, false))
	_put("notes", Vector3(0.7, 0.05, 0.8), Vector3(-6, 0.01, 10), 0, false)
	_read("A radio. Nothing but static.", _put("radio", Vector3(0.3, 0.29, 0.1), Vector3(-6.3, 0, 10.8), 60, false))
	_read("“If you wake up, don’t stay here.”", _put("notes", Vector3(0.7, 0.05, 0.8), Vector3(-5.2, 0.02, 11), 20, false))
	_read("The calendar stops at the 14th. The day is circled.", _put("calendrier", Vector3(0.3, 0.42, 0.03), Vector3(-7.8, 1.4, 12), 90, false))
	for spot: Vector3 in [Vector3(-7.83, 2, 6), Vector3(7.83, 3, -2), Vector3(-7.83, 1, -10), Vector3(7.83, 1.5, 9)]:
		_put("lierre", Vector3(2, 0.1, 2), spot, -signf(spot.x) * 90, false)
	var player := CharacterBody3D.new()
	player.set_script(preload("res://scripts/player/player.gd"))
	player.position = Vector3(-5, 0, 12)
	add_child(player)
	var combat := CanvasLayer.new()
	combat.set_script(preload("res://scripts/combat/combat.gd"))
	combat.player = player
	add_child(combat)
	var hud := CanvasLayer.new()
	hud.set_script(preload("res://scripts/ui/tutorial.gd"))
	hud.player = player
	hud.combat = combat
	add_child(hud)
	var director := Node.new()
	director.set_script(preload("res://scripts/world/director.gd"))
	director.player = player
	director.hud = hud
	director.combat = combat
	add_child(director)

func _read(line: String, item: Node3D) -> void:
	_pickup("", item)
	var body := item.get_child(item.get_child_count() - 1)
	body.remove_meta("pickup")
	body.set_meta("read", line)

func _pickup(title: String, item: Node3D) -> void:
	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.5, 0.25, 0.5)
	col.shape = shape
	body.add_child(col)
	body.set_meta("pickup", title)
	item.add_child(body)

func _put(id: String, size: Vector3, pos: Vector3, rot := 0.0, solid := true, exact := false) -> Node3D:
	return Models.spawn(self, id, size, pos, rot, solid, exact)

func _floor() -> void:
	var mat := StandardMaterial3D.new()
	mat.uv1_triplanar = true
	mat.albedo_color = Color(0.32, 0.3, 0.28)
	mat.uv1_scale = Vector3.ONE * 0.5
	var base := "res://assets/textures/beton_sol_%s.png"
	if ResourceLoader.exists(base % "albedo"):
		mat.albedo_texture = load(base % "albedo")
		mat.normal_enabled = true
		mat.normal_texture = load(base % "normale")
		mat.roughness_texture = load(base % "rugosite")
		mat.ao_enabled = true
		mat.ao_texture = load(base % "occlusion")
	var box := CSGBox3D.new()
	box.size = Vector3(16, 1, 32)
	box.position.y = -0.5
	box.material = mat
	box.use_collision = true
	add_child(box)

## Toit en tôle, ouvert au-dessus des deux verrières, et deux lampes de secours.
func _roof() -> void:
	var mat := StandardMaterial3D.new()
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3.ONE * 0.5
	mat.albedo_color = Color(0.45, 0.45, 0.45)
	mat.albedo_texture = load("res://assets/textures/acier_rouille_albedo.png")
	for r: Rect2 in [Rect2(-8, -16, 6, 32), Rect2(2, -16, 6, 32), Rect2(-2, -16, 4, 6), Rect2(-2, -7, 4, 9), Rect2(-2, 5, 4, 11)]:
		var slab := CSGBox3D.new()
		slab.size = Vector3(r.size.x, 0.2, r.size.y)
		slab.position = Vector3(r.get_center().x, 6.15, r.get_center().y)
		slab.material = mat
		add_child(slab)
