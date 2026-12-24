extends Node3D
## Corps du joueur (SWAT) à la troisième personne, animé en code sur le squelette Mixamo.
## Garde le nom « hands » et les mêmes fonctions (play, shoot, reload) que l'ancienne version.

const LENGTHS := {"ramasser": 0.8, "interagir": 0.6, "attaque_legere": 0.45, "attaque_lourde": 0.75, "esquive": 0.45, "garde": 0.3}

var player: CharacterBody3D
var _skel: Skeleton3D
var _bar: Node3D
var _gun: Node3D
var _slide: Node3D
var _slide_x := 0.0
var _kick := 0.0
var _dip := 0.0
var _act := ""
var _at := 0.0
var _t := 0.0
var _phase := 0.0
var _move := 0.0
var _run := 0.0
var _low := 0.0
var _armed := 0.0
var _guard := 0.0

func _ready() -> void:
	var model := Armory.spawn(self, "swat")
	model.rotation.y = PI
	_skel = model.find_child("Skeleton3D", true, false)
	for anim: AnimationPlayer in model.find_children("*", "AnimationPlayer", true, false):
		anim.stop()
		anim.active = false
	# mise à l'échelle : 1,8 m, pieds au sol
	var height := _rest_y("HeadTop_End") - _rest_y("LeftToe_End")
	if height > 0.01:
		model.scale *= 1.78 / height
	model.position.y -= _rest_y("LeftToe_End") - 0.02
	_bar = Models.spawn(self, "barre_metal", Vector3(0.8, 0.04, 0.04), Vector3.ZERO, 0, false)
	_gun = Armory.spawn(self, "pistolet")
	_slide = _gun.find_child("SF_XD_Slider", true, false)
	if _slide:
		_slide_x = _slide.position.x

func head_position() -> Vector3:
	return _pos("Head")

func shoot() -> void:
	_kick = 1.0

func reload() -> void:
	_dip = 1.2

func play(id: String) -> void:
	if LENGTHS.has(id):
		_act = id
		_at = 0.0

func _id(bone: String) -> int:
	return _skel.find_bone("mixamorig_" + bone)

func _rest_y(bone: String) -> float:
	return to_local(_skel.global_transform * _skel.get_bone_global_rest(_id(bone)).origin).y

func _pos(bone: String) -> Vector3:
	return _skel.global_transform * _skel.get_bone_global_pose(_id(bone)).origin

## Oriente l'os vers son enfant dans la direction voulue (repère du personnage : -Z devant, +X droite).
func _aim(bone: String, child: String, dir: Vector3, weight := 1.0) -> void:
	var i := _id(bone)
	var c := _id(child)
	if i < 0 or c < 0:
		return
	var pose := _skel.get_bone_global_pose(i)
	var now := (_skel.get_bone_global_pose(c).origin - pose.origin).normalized()
	var goal := (_skel.global_basis.inverse() * (global_basis * dir)).normalized()
	var turn := Quaternion.IDENTITY.slerp(Quaternion(now, goal), weight)
	var parent := _skel.get_bone_global_pose(_skel.get_bone_parent(i)).basis.get_rotation_quaternion()
	_skel.set_bone_pose_rotation(i, parent.inverse() * turn * pose.basis.get_rotation_quaternion())

## Repère de la main droite : -Z le long des doigts, +Y côté pouce.
func _hand_frame() -> Basis:
	var forward := (_pos("RightHandMiddle1") - _pos("RightHand")).normalized()
	var thumb := _pos("RightHandIndex1") - _pos("RightHandPinky1")
	thumb = (thumb - forward * thumb.dot(forward)).normalized()
	return Basis(forward.cross(thumb), thumb, -forward)

func _wrist(forward: Vector3, up: Vector3, weight: float) -> void:
	var i := _id("RightHand")
	var goal := Basis.looking_at((global_basis * forward).normalized(), (global_basis * up).normalized())
	var turn := Quaternion.IDENTITY.slerp((goal * _hand_frame().inverse()).get_rotation_quaternion(), weight)
	var space := _skel.global_basis.get_rotation_quaternion()
	var parent := _skel.get_bone_global_pose(_skel.get_bone_parent(i)).basis.get_rotation_quaternion()
	var pose := _skel.get_bone_global_pose(i).basis.get_rotation_quaternion()
	_skel.set_bone_pose_rotation(i, parent.inverse() * space.inverse() * turn * space * pose)

## Index posé sur la détente, qui se replie à chaque tir.
func _trigger(squeeze: float) -> void:
	for n in [1, 2, 3]:
		var i := _id("RightHandIndex%d" % n)
		if i >= 0:
			_skel.set_bone_pose_rotation(i, _skel.get_bone_rest(i).basis.get_rotation_quaternion() * Quaternion(Vector3.RIGHT, 0.35 + squeeze * 0.5))

## Angle vers l'avant à partir de la verticale basse.
func _down(a: float, side := 0.0) -> Vector3:
	return Vector3(side, -cos(a), -sin(a))

func _arm(side: String, upper: Vector3, fore: Vector3, weight := 1.0) -> void:
	_aim(side + "Arm", side + "ForeArm", upper, weight)
	_aim(side + "ForeArm", side + "Hand", fore, weight)
	_aim(side + "Hand", side + "HandMiddle1", fore, weight)

func _fist(side: String, amount: float) -> void:
	for finger in ["Index", "Middle", "Ring", "Pinky"]:
		for n in [1, 2, 3]:
			var i := _id("%sHand%s%d" % [side, finger, n])
			if i >= 0:
				_skel.set_bone_pose_rotation(i, _skel.get_bone_rest(i).basis.get_rotation_quaternion() * Quaternion(Vector3.RIGHT, amount))

func _process(delta: float) -> void:
	_t += delta
	var speed := Vector2(player.velocity.x, player.velocity.z).length()
	var ground := player.is_on_floor()
	_move = move_toward(_move, 1.0 if ground and speed > 0.3 else 0.0, delta * 5.0)
	_run = move_toward(_run, 1.0 if speed > 4.0 else 0.0, delta * 4.0)
	_low = move_toward(_low, 1.0 if player.low else 0.0, delta * 4.0)
	_armed = move_toward(_armed, 1.0 if player.gun else 0.0, delta * 5.0)
	_guard = move_toward(_guard, 1.0 if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and not player.gun else 0.0, delta * 7.0)
	_kick = move_toward(_kick, 0.0, delta * 7.0)
	_dip = maxf(0.0, _dip - delta)
	_phase += speed * delta * lerpf(2.6, 1.9, _run)
	var swing_amount := _move
	var p := 0.0
	if _act != "":
		_at += delta / LENGTHS[_act]
		p = sin(PI * clampf(_at, 0.0, 1.0))
		if _at >= 1.0:
			_act = ""
	var bend := p if _act == "ramasser" else 0.0

	_skel.reset_bone_poses()
	if player.head_hidden():
		_skel.set_bone_pose_scale(_id("Head"), Vector3.ONE * 0.001)
	# bassin : respiration, rebond des pas, accroupi
	var hips := _id("Hips")
	var drop := _low * 0.42 + bend * 0.35 + _move * absf(sin(_phase)) * lerpf(0.03, 0.07, _run) - sin(_t * 1.8) * 0.006
	var root := _skel.get_bone_parent(hips)
	var space := _skel.global_basis
	if root >= 0:
		space = space * _skel.get_bone_global_pose(root).basis
	_skel.set_bone_pose_position(hips, _skel.get_bone_rest(hips).origin + space.inverse() * (Vector3.DOWN * drop))

	# buste
	var lean := _run * 0.25 + _low * 0.35 + bend * 0.9 + (p * 0.25 if _act.begins_with("attaque") else 0.0)
	var back := -1.0 if player.velocity.dot(player.global_basis.z) > 0.5 else 1.0
	_aim("Spine", "Spine1", Vector3(0, cos(lean), -sin(lean)))
	_aim("Neck", "Head", Vector3(0, 1, -0.1))

	# jambes
	for side: String in ["Left", "Right"]:
		var x := -0.06 if side == "Left" else 0.06
		var ph := _phase + (0.0 if side == "Left" else PI)
		var thigh := sin(ph) * lerpf(0.5, 0.85, _run) * swing_amount * back + _low * 1.0 + bend * 0.7
		var knee := maxf(0.0, cos(ph) * back) * lerpf(0.8, 1.6, _run) * swing_amount + _low * 1.8 + bend * 1.3
		if not ground:
			thigh = 0.6 if side == "Left" else 0.15
			knee = 1.1 if side == "Left" else 0.5
		_aim(side + "UpLeg", side + "Leg", _down(thigh, x))
		_aim(side + "Leg", side + "Foot", _down(thigh - knee, x * 0.5))
		_aim(side + "Foot", side + "ToeBase", Vector3(x, -0.5, -0.87))

	# bras au repos / marche / course
	for side: String in ["Left", "Right"]:
		var x := -0.16 if side == "Left" else 0.16
		var s := sin(_phase + (PI if side == "Left" else 0.0)) * swing_amount * back
		var a := s * lerpf(0.4, 0.9, _run) + sin(_t * 1.8) * 0.02
		_arm(side, _down(a, x), _down(a + 0.25 + _run * 1.2, x * 0.4))

	# à la première personne, la barre reste dans le champ de vision
	if player.head_hidden() and player.items.has("Metal bar") and not player.gun and _act == "":
		var look := Basis(Vector3.RIGHT, player.pitch)
		_arm("Right", look * Vector3(0.2, -0.75, -0.6), look * Vector3(-0.1, -0.05, -1))

	# actions
	if _guard > 0.0:
		_arm("Left", Vector3(-0.2, -0.6, -0.7), Vector3(0.6, 0.7, -0.4), _guard)
		_arm("Right", Vector3(0.2, -0.6, -0.7), Vector3(-0.6, 0.7, -0.4), _guard)
	match _act:
		"attaque_legere":
			var k := smoothstep(0.2, 0.6, _at)
			_arm("Right", Vector3(0.5, 0.1, -0.2).lerp(Vector3(-0.1, -0.3, -1), k), Vector3(0.2, 0.8, -0.4).lerp(Vector3(-0.4, -0.1, -1), k), minf(1.0, p * 2.0))
		"attaque_lourde":
			var k := smoothstep(0.35, 0.65, _at)
			for side: String in ["Left", "Right"]:
				var x := -0.15 if side == "Left" else 0.15
				_arm(side, Vector3(x, 0.8, 0.1).lerp(Vector3(x, -0.6, -0.8), k), Vector3(-x, 0.7, 0.5).lerp(Vector3(-x, -0.5, -0.9), k), minf(1.0, p * 2.0))
		"interagir", "ramasser":
			_arm("Right", Vector3(0.1, -0.5, -0.85), Vector3(0, -0.2 - bend * 0.7, -1), p)

	# pistolet : visée, respiration, pas, recul et rechargement passent tous par les bras
	var down := sin(PI * _dip / 1.2)
	var sway := sin(_t * 1.8) * 0.008 + sin(_phase * 2.0) * 0.025 * _move
	var up := Basis(Vector3.RIGHT, player.pitch + sway + _kick * 0.16 - down * 0.35) * Basis(Vector3.UP, sin(_t * 0.9) * 0.006 + sin(_phase) * 0.02 * _move)
	if _armed > 0.0:
		var pull := _kick * 0.3
		_arm("Right", up * Vector3(0.12, -0.32 - pull * 0.3, -1.0 + pull), up * Vector3(-0.14, 0.08 + pull * 0.5, -1), _armed)
		# la main gauche soutient la droite, et descend chercher un chargeur à la ceinture
		var support := up * Vector3(0.62, 0.04, -0.78)
		_arm("Left", (up * Vector3(0.38, -0.36, -0.86)).lerp(Vector3(-0.25, -0.95, -0.1), down), support.lerp(Vector3(0.35, -0.3, -0.9), down), _armed)
	var holding: bool = player.items.has("Metal bar") and not player.gun
	_fist("Right", 1.3 if holding or player.gun or _act.begins_with("attaque") else 0.25)
	_fist("Left", 1.0 if player.gun or _guard > 0.5 else 0.25)
	if player.gun:
		# poignet : canon dans l'axe, pouce vers le haut, sursaut au tir, bascule au rechargement
		var wrist := up * Basis(Vector3.RIGHT, _kick * 0.22 + down * 0.45) * Basis(Vector3.FORWARD, -down * 0.7)
		_wrist(wrist * Vector3.FORWARD, wrist * Vector3.UP, _armed)
		_trigger(_kick)

	var grip := _pos("RightHand").lerp(_pos("RightHandMiddle1"), 0.8)
	_gun.visible = player.gun
	if player.gun:
		var frame := _hand_frame()
		var aim := frame * Basis(Vector3.UP, PI / 2)
		_gun.global_transform = Transform3D(aim, grip - aim * Vector3(-0.045, -0.01, 0.0))
		if _slide:
			_slide.position.x = _slide_x - _kick * 0.03
	_bar.visible = holding
	var fore := (_pos("RightHand") - _pos("RightForeArm")).normalized()
	var x := (fore + global_basis.y * 0.9).normalized()
	var y := x.cross(global_basis.x).normalized()
	_bar.global_transform = Transform3D(Basis(x, y, x.cross(y)), grip + x * 0.25)
