extends Node3D
## Décor 3D du menu : la grande porte, un rai de lumière, la poussière.

var _cam := Camera3D.new()
var _light := OmniLight3D.new()
var _t := 0.0
var _robot: Node3D
var _skel: Skeleton3D
var _box: MeshInstance3D

func _ready() -> void:
	add_child(_cam)
	Models.spawn(self, "entrepot_porte", Vector3(6, 5, 0.2), Vector3(0, 0, -6), 0, false)
	for x in [-5.0, 5.0]:
		Models.spawn(self, "entrepot_mur", Vector3(4, 6, 0.3), Vector3(x, 0, -6), 0, false)
		Models.spawn(self, "entrepot_rayonnage", Vector3(2.7, 4, 1), Vector3(x, 0, -3), -signf(x) * 75, false)
	_robot = Models.spawn(self, "robot_manutention", Vector3(1.4, 2, 1.3), Vector3(2.7, 0, -2.2), -40, false)
	_skel = _robot.find_child("Skeleton3D", true, false)
	_box = _crate(Vector3(1.0, 0.55, 0.55))
	add_child(_box)
	var tape := _crate(Vector3(0.14, 0.56, 0.56))
	_box.add_child(tape)
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(1.6, 2.4, 0.0)
	lamp.light_color = Color(1.0, 0.85, 0.65)
	lamp.light_energy = 1.6
	lamp.omni_range = 4.5
	add_child(lamp)
	_crate_at(Vector3(1.2, 0.5, 0.8), _robot.transform * Vector3(0, 0.25, 0.75))
	_crate_at(Vector3(14, 0.2, 14), Vector3(0, -0.1, -2))
	_light.position = Vector3(-1, 3.5, -3)
	_light.light_color = Color(1.0, 0.7, 0.4)
	_light.omni_range = 14.0
	_light.shadow_enabled = true
	add_child(_light)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.02, 0.025, 0.03)
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.06
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var dust := CPUParticles3D.new()
	var speck := QuadMesh.new()
	speck.size = Vector2(0.012, 0.012)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.albedo_color = Color(1.0, 0.85, 0.6)
	speck.material = mat
	dust.mesh = speck
	dust.amount = 350
	dust.lifetime = 9.0
	dust.preprocess = 9.0
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents = Vector3(5, 3, 3)
	dust.gravity = Vector3(0.03, -0.02, 0)
	dust.position = Vector3(0, 2, -2)
	add_child(dust)

func _crate(size: Vector3) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.75, 0.55, 0.32) if size.x < 5 else Color(0.14, 0.13, 0.12)
	mat.roughness = 0.9
	box.material = mat
	mesh.mesh = box
	return mesh

func _crate_at(size: Vector3, at: Vector3) -> void:
	var mesh := _crate(size)
	mesh.position = at
	add_child(mesh)

## Le robot soulève la caisse, la montre, puis la repose.
func _work() -> void:
	if not _skel:
		return
	var lift := smoothstep(-0.5, 0.5, sin(_t * 0.9))
	for side: String in ["G", "D"]:
		_turn("epaule_" + side, lerpf(-0.55, -1.35, lift))
		_turn("coude_" + side, lerpf(-0.75, -0.55, lift))
	_turn("tete", lerpf(0.3, -0.1, lift))
	var hands := (_bone("pince_G_avant") + _bone("pince_D_avant")) / 2.0
	_box.global_transform = Transform3D(_robot.global_basis, hands)

func _turn(id: String, angle: float) -> void:
	var i := _skel.find_bone(id)
	if i >= 0:
		_skel.set_bone_pose_rotation(i, _skel.get_bone_rest(i).basis.get_rotation_quaternion() * Quaternion(Vector3.RIGHT, angle))

func _bone(id: String) -> Vector3:
	return _skel.global_transform * _skel.get_bone_global_pose(_skel.find_bone(id)).origin

func _process(delta: float) -> void:
	_t += delta
	_work()
	_cam.position = Vector3(sin(_t * 0.15) * 1.2, 1.6 + sin(_t * 0.23) * 0.15, 3.0)
	_cam.look_at(Vector3(0, 2.2, -6))
	_light.light_energy = 2.5 + sin(_t * 7.0) * 0.15 + (-1.8 if fmod(_t, 6.0) < 0.12 else 0.0)
