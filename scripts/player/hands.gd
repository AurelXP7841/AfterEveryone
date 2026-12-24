extends Node3D
## Mains à la première personne (mains_fps.glb) et pistolet, animés en code.
## Enfant de la caméra : -Z devant, +X droite, +Y haut.
## Le pistolet (ou la barre) bouge d'abord, puis les bras le suivent (IK à deux os).

const LENGTHS := {"ramasser": 0.8, "interagir": 0.6, "attaque_legere": 0.45, "attaque_lourde": 0.75, "esquive": 0.45, "garde": 0.3}
const DRAW := 0.55
const RELOAD := 1.2
const INSPECT := 2.4
const GRIP := Vector3(-0.045, -0.01, 0.0) # poignée, dans le repère du pistolet (+X = canon)

var player: CharacterBody3D
var _skel: Skeleton3D
var _bar: Node3D
var _gun: Node3D
var _parts := {}
var _rest := {}
var _flash := OmniLight3D.new()
var _muzzle := MeshInstance3D.new()
var _act := ""
var _at := 0.0
var _t := 0.0
var _phase := 0.0
var _move := 0.0
var _run := 0.0
var _guard := 0.0
var _draw := 0.0
var _reload := 0.0
var _inspect := 0.0
var _locked := false
var _slide_kick := 0.0
var _flash_time := 0.0
var _recoil := 0.0 # ressort de recul
var _recoil_v := 0.0
var _land := 0.0 # ressort de saut / réception
var _land_v := 0.0
var _fall := 0.0
var _roll := 0.0
var _sway := Vector2.ZERO
var _last_look := Vector2.ZERO
var _had_gun := false

func _ready() -> void:
	var root := Models.spawn(self, "mains_fps", Vector3(0.5, 0.3, 0.6), Vector3(0, -1.62, -0.02), 180, false)
	_skel = root.find_child("Skeleton3D", true, false)
	for anim: AnimationPlayer in root.find_children("*", "AnimationPlayer", true, false):
		anim.stop()
		anim.active = false
	for mesh: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		mesh.extra_cull_margin = 2.0
	_bar = Models.spawn(self, "barre_metal", Vector3(0.8, 0.04, 0.04), Vector3.ZERO, 0, false)
	_gun = Armory.spawn(self, "pistolet")
	for id: String in ["Slider", "Extended_Magazine", "Trigger"]:
		var part := _gun.find_child("SF_XD_" + id, true, false) as Node3D
		if part:
			_parts[id] = part
			_rest[id] = part.position
	_build_flash()

func _build_flash() -> void:
	_flash.light_color = Color(1.0, 0.7, 0.35)
	_flash.omni_range = 7.0
	_flash.visible = false
	add_child(_flash)
	var quad := QuadMesh.new()
	quad.size = Vector2(0.16, 0.16)
	var tex := GradientTexture2D.new()
	var grad := Gradient.new()
	grad.set_color(0, Color(1.0, 0.9, 0.6, 1.0))
	grad.set_color(1, Color(1.0, 0.4, 0.05, 0.0))
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.albedo_texture = tex
	quad.material = mat
	_muzzle.mesh = quad
	_muzzle.visible = false
	add_child(_muzzle)

func shoot() -> void:
	_recoil_v += 11.0
	_slide_kick = 1.0
	_flash_time = 0.05
	_roll = randf_range(-0.12, 0.12)
	_inspect = 0.0
	_eject()

## Culasse bloquée en arrière quand le chargeur est vide.
func lock() -> void:
	_locked = true

func reload() -> void:
	_reload = RELOAD
	_inspect = 0.0

func play(id: String) -> void:
	if LENGTHS.has(id):
		_act = id
		_at = 0.0
		_inspect = 0.0

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_G:
		if player.gun and _reload <= 0.0 and _draw <= 0.0:
			_inspect = INSPECT

## Douille éjectée sur la droite, qui retombe dans le monde.
func _eject() -> void:
	var shell := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.005
	mesh.bottom_radius = 0.005
	mesh.height = 0.022
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.85, 0.65, 0.25)
	mat.metallic = 1.0
	mat.roughness = 0.3
	mesh.material = mat
	shell.mesh = mesh
	player.get_parent().add_child(shell)
	var from := _gun.global_transform * Vector3(0.0, 0.05, 0.0)
	var right := global_basis.x
	var end := from + right * randf_range(0.6, 1.0) - global_basis.z * randf_range(-0.1, 0.3)
	end.y = player.global_position.y + 0.01
	shell.global_position = from
	var tween := shell.create_tween().set_parallel()
	var fly := func(k: float) -> void:
		var p := from.lerp(end, k)
		p.y = lerpf(from.y, end.y, k * k) + sin(PI * k) * 0.25
		shell.global_position = p
		shell.rotation = Vector3(k * 14.0, k * 5.0, k * 9.0)
	tween.tween_method(fly, 0.0, 1.0, 0.55)
	tween.chain().tween_interval(4.0)
	tween.chain().tween_callback(shell.queue_free)

func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	_t += delta
	var speed := Vector2(player.velocity.x, player.velocity.z).length()
	var ground := player.is_on_floor()
	_move = move_toward(_move, 1.0 if ground and speed > 0.3 else 0.0, delta * 5.0)
	_run = move_toward(_run, 1.0 if ground and speed > 4.0 else 0.0, delta * 4.0)
	_guard = move_toward(_guard, 1.0 if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and not player.gun else 0.0, delta * 7.0)
	_phase += speed * delta * 2.2

	# inertie de la visée : les mains traînent derrière la caméra
	var look := Vector2(player.rotation.y, player.pitch)
	var turn := Vector2(wrapf(look.x - _last_look.x, -PI, PI), look.y - _last_look.y)
	_last_look = look
	_sway = _sway.lerp((turn / maxf(delta, 0.001) * 0.012).limit_length(0.07), 1.0 - exp(-9.0 * delta))
	# réception d'un saut
	if ground and _fall < -1.0:
		_land_v += _fall * 0.12
	_fall = 0.0 if ground else player.velocity.y
	_land_v += (-_land * 140.0 - _land_v * 14.0) * delta
	_land += _land_v * delta
	_recoil_v += (-_recoil * 260.0 - _recoil_v * 22.0) * delta
	_recoil += _recoil_v * delta

	var p := 0.0
	if _act != "":
		_at += delta / LENGTHS[_act]
		p = sin(PI * clampf(_at, 0.0, 1.0))
		if _at >= 1.0:
			_act = ""

	var bob := Vector3(sin(_phase) * 0.012, -absf(cos(_phase)) * 0.014, 0.0) * _move * (1.0 + _run * 1.4)
	var air := 0.0 if ground else clampf(-player.velocity.y * 0.008, -0.04, 0.04)
	var drift := bob + Vector3(_sway.x * 0.5, -_sway.y * 0.5 + sin(_t * 1.7) * 0.003 + _land * 0.25 + air, 0.0)
	if _act == "esquive":
		drift += Vector3(0.0, -0.08, 0.06) * p

	_skel.reset_bone_poses()
	_gun.visible = player.gun
	if player.gun and not _had_gun:
		_draw = DRAW
		_locked = false
	_had_gun = player.gun
	var holding: bool = player.items.has("Metal bar") and not player.gun
	_bar.visible = holding
	if player.gun:
		_pose_gun(delta, drift)
	else:
		_reload = 0.0
		_draw = 0.0
		_pose_free(drift, p, holding)

	_flash_time -= delta
	_flash.visible = player.gun and _flash_time > 0.0
	_muzzle.visible = _flash.visible

func _pose_gun(delta: float, drift: Vector3) -> void:
	_draw = maxf(0.0, _draw - delta)
	_reload = maxf(0.0, _reload - delta)
	_inspect = maxf(0.0, _inspect - delta)
	_slide_kick = move_toward(_slide_kick, 0.0, delta * 9.0)
	var aim: float = player._aiming
	var sprint := _run * (1.0 - aim) * (1.0 if _reload <= 0.0 and _recoil < 0.05 else 0.0)
	var r := 1.0 - _reload / RELOAD if _reload > 0.0 else 0.0
	var tilt := smoothstep(0.0, 0.15, r) * (1.0 - smoothstep(0.85, 1.0, r))
	var drawn := _draw / DRAW
	var display := sin(PI * _inspect / INSPECT) if _inspect > 0.0 else 0.0
	display = minf(1.0, display * 1.8)

	var pos := Vector3(0.11, -0.15, -0.46).lerp(Vector3(0.0, -0.085, -0.44), aim)
	pos += drift * lerpf(1.0, 0.25, aim)
	pos = pos.lerp(Vector3(0.1, -0.21, -0.4), sprint)
	pos += Vector3(-0.04, 0.04, 0.03) * tilt + Vector3(-0.07, 0.04, 0.04) * display
	pos += Vector3(0.05, -0.28, 0.1) * drawn * drawn
	pos += Vector3(0.0, 0.012, 0.07) * _recoil
	# secousse au moment où le chargeur est enclenché
	pos.y += 0.02 * maxf(0.0, 1.0 - absf(r - 0.68) / 0.05)

	var rot := Vector3(_recoil * 0.3, 0.0, _roll * clampf(_recoil * 3.0, 0.0, 1.0))
	rot += Vector3(-_sway.y, _sway.x, _sway.x * 1.6) * lerpf(1.0, 0.3, aim)
	rot += Vector3(-0.45, 0.65, 0.2) * sprint
	rot += Vector3(0.3, 0.25, 0.75) * tilt
	rot += Vector3(0.1, 1.1, -0.5 + sin(_t * 3.0) * 0.25) * display
	rot += Vector3(-1.1, 0.0, -0.6) * drawn

	var tilted := Basis.from_euler(rot)
	_gun.transform = Transform3D(tilted * Basis(Vector3.UP, PI / 2), pos)

	# culasse, détente, chargeur
	var back := _slide_kick
	if _locked:
		back = 1.0
	# armement : à la sortie de l'étui et à la fin du rechargement
	var rack := 0.0
	if _draw > 0.0:
		rack = sin(PI * clampf((1.0 - drawn - 0.5) / 0.45, 0.0, 1.0))
	if r > 0.8:
		rack = sin(PI * clampf((r - 0.8) / 0.18, 0.0, 1.0))
		if r > 0.89:
			_locked = false
			back = 0.0
	_shift("Slider", Vector3(-0.032 * maxf(back, rack), 0, 0))
	_shift("Trigger", Vector3(-0.006 * _slide_kick, 0, 0))
	var out := smoothstep(0.15, 0.32, r) * (1.0 - smoothstep(0.45, 0.68, r))
	_shift("Extended_Magazine", Vector3(-0.03, -0.3, 0) * out)
	if _parts.has("Extended_Magazine"):
		(_parts["Extended_Magazine"] as Node3D).visible = r < 0.3 or r > 0.42

	var grip := _gun.transform * GRIP
	var fwd := (tilted * Vector3(-0.06, 0.02, -1)).normalized()
	var up := (tilted * Vector3.UP).normalized()
	_arm("D", grip - fwd * 0.075 + tilted * Vector3(0.018, -0.01, 0.0), fwd, up)
	_fingers("D", 1.25)
	_index(0.35 + _slide_kick * 0.45)

	# main gauche : soutien, chargeur à la ceinture, culasse, ou relâchée
	var side := (tilted * Vector3(0.6, 0.15, -0.78)).normalized()
	var support := grip + tilted * Vector3(-0.022, -0.025, -0.005) - side * 0.07
	var hand := support
	var dir := side
	var thumb := up
	if _reload > 0.0:
		var belt := Vector3(-0.16, -0.42, -0.2)
		var well := grip + tilted * Vector3(-0.02, -0.11, 0.0) - side * 0.05
		var top := _gun.transform * Vector3(-0.05, 0.05, 0.0) + tilted * Vector3(-0.04, 0.0, 0.03)
		if r < 0.42:
			hand = support.lerp(belt, smoothstep(0.1, 0.4, r))
		elif r < 0.7:
			hand = belt.lerp(well, smoothstep(0.42, 0.64, r)) + up * 0.03 * smoothstep(0.64, 0.7, r)
		elif r < 0.9:
			hand = well.lerp(top, smoothstep(0.7, 0.8, r)) + tilted * Vector3(0, 0, 0.035 * rack)
		else:
			hand = top.lerp(support, smoothstep(0.9, 1.0, r))
	var free := maxf(maxf(sprint, display), drawn)
	hand = hand.lerp(Vector3(-0.2, -0.3, -0.32) + drift, free)
	_arm("G", hand, dir, thumb)
	_fingers("G", lerpf(1.05, 0.45, maxf(free, tilt)))

	var tip := _gun.transform * Vector3(0.13, 0.035, 0.0)
	_flash.position = tip
	_muzzle.position = tip
	_muzzle.scale = Vector3.ONE * randf_range(0.8, 1.4)
	_flash.light_energy = randf_range(2.5, 4.0)

func _pose_free(drift: Vector3, p: float, holding: bool) -> void:
	var swing := sin(_phase) * 0.09 * _run
	var right := Vector3(0.21, -0.29, -0.4 + swing) + drift
	var left := Vector3(-0.21, -0.29, -0.4 - swing) + drift
	var rdir := Vector3(-0.15, 0.2, -1)
	var ldir := Vector3(0.15, 0.2, -1)
	var rup := Vector3.UP
	var lup := Vector3.UP
	if holding:
		right = Vector3(0.19, -0.23, -0.43) + drift
		rdir = Vector3(-0.15, 0.0, -1)
	if _guard > 0.0:
		right = right.lerp(Vector3(0.07, -0.13, -0.36), _guard)
		left = left.lerp(Vector3(-0.07, -0.15, -0.37), _guard)
		rdir = rdir.lerp(Vector3(-0.6, 0.8, -0.3), _guard)
		ldir = ldir.lerp(Vector3(0.6, 0.8, -0.3), _guard)
		rup = rup.lerp(Vector3(0, 0, 1), _guard)
		lup = rup
	match _act:
		"attaque_legere":
			var k := smoothstep(0.2, 0.55, _at)
			var w := minf(1.0, p * 2.0)
			right = right.lerp(Vector3(0.3, -0.08, -0.3).lerp(Vector3(-0.12, -0.2, -0.56), k), w)
			rdir = rdir.lerp(Vector3(0.3, 0.6, -0.5).lerp(Vector3(-0.8, -0.3, -0.6), k), w)
		"attaque_lourde":
			var k := smoothstep(0.4, 0.62, _at)
			var w := minf(1.0, p * 2.2)
			right = right.lerp(Vector3(0.12, 0.08, -0.3).lerp(Vector3(0.03, -0.34, -0.52), k), w)
			left = left.lerp(Vector3(-0.04, 0.04, -0.3).lerp(Vector3(-0.07, -0.37, -0.5), k), w)
			rdir = rdir.lerp(Vector3(-0.1, 0.9, 0.3).lerp(Vector3(-0.1, -0.6, -0.8), k), w)
			ldir = ldir.lerp(Vector3(0.1, 0.9, 0.3).lerp(Vector3(0.1, -0.6, -0.8), k), w)
		"interagir", "ramasser":
			var low := -0.3 if _act == "ramasser" else -0.12
			right = right.lerp(Vector3(0.04, low, -0.58), p)
			rdir = rdir.lerp(Vector3(-0.1, -0.2 if _act == "ramasser" else 0.1, -1), p)
	rdir = rdir.normalized()
	_arm("D", right, rdir, rup)
	_arm("G", left, ldir.normalized(), lup)
	_fingers("D", 1.35 if holding or _act.begins_with("attaque") else lerpf(0.3, 1.3, _guard))
	_fingers("G", 1.3 if _act == "attaque_lourde" else lerpf(0.3, 1.3, _guard))
	if holding:
		var grip := right + rdir * 0.075
		var x := (rdir * 0.6 + Vector3(-0.05, 0.8, 0.0)).normalized()
		var y := x.cross(Vector3.RIGHT).normalized()
		_bar.transform = Transform3D(Basis(x, y, x.cross(y)), grip + x * 0.25)

## Décale une pièce du pistolet, en mètres dans le repère du pistolet.
func _shift(id: String, offset: Vector3) -> void:
	if not _parts.has(id):
		return
	var part: Node3D = _parts[id]
	var space := (part.get_parent() as Node3D).global_basis
	part.position = _rest[id] + space.inverse() * (_gun.global_basis * offset)

func _origin(i: int) -> Vector3:
	return _skel.get_bone_global_pose(i).origin

## IK : place le poignet en « target », oriente les doigts vers « fwd », le pouce vers « up ».
func _arm(side: String, target: Vector3, fwd: Vector3, up: Vector3) -> void:
	var upper := _skel.find_bone("bras_" + side)
	var fore := _skel.find_bone("avantbras_" + side)
	var hand := _skel.find_bone("main_" + side)
	if upper < 0 or fore < 0 or hand < 0:
		return
	var to_skel := _skel.global_transform.affine_inverse() * global_transform
	var goal := to_skel * target
	var f := (to_skel.basis * fwd).normalized()
	var u := (to_skel.basis * up).normalized()
	var rest_a := _skel.get_bone_rest(fore).origin
	var rest_b := _skel.get_bone_rest(hand).origin
	var a := rest_a.length()
	var b := rest_b.length()
	var from := _origin(upper)
	var d := clampf(from.distance_to(goal), absf(a - b) + 0.01, a + b - 0.002)
	var dir := (goal - from).normalized()
	var pole := (to_skel.basis * Vector3(0.6 if side == "D" else -0.6, -1.0, 0.1)).normalized()
	pole = (pole - dir * pole.dot(dir)).normalized()
	var cosine := clampf((a * a + d * d - b * b) / (2.0 * a * d), -1.0, 1.0)
	var elbow := from + (dir * cosine + pole * sqrt(1.0 - cosine * cosine)) * a
	var parent := Quaternion.IDENTITY
	var above := _skel.get_bone_parent(upper)
	if above >= 0:
		parent = _skel.get_bone_global_pose(above).basis.get_rotation_quaternion()
	var q_upper := Quaternion(rest_a.normalized(), (elbow - from).normalized())
	var q_fore := Quaternion(rest_b.normalized(), (from + dir * d - elbow).normalized())

	var middle := _skel.find_bone("majeur_1_" + side)
	var index := _skel.find_bone("index_1_" + side)
	var little := _skel.find_bone("auriculaire_1_" + side)
	var q_hand := q_fore
	if middle >= 0 and index >= 0 and little >= 0:
		var rest := _frame(_skel.get_bone_rest(middle).origin, _skel.get_bone_rest(index).origin - _skel.get_bone_rest(little).origin)
		q_hand = (_frame(f, u) * rest.inverse()).get_rotation_quaternion()
		# une partie de la torsion passe dans l'avant-bras, pour ne pas écraser le poignet
		var rel := q_fore.inverse() * q_hand
		var axis := rest_b.normalized()
		var along := axis * Vector3(rel.x, rel.y, rel.z).dot(axis)
		var twist := Quaternion(along.x, along.y, along.z, rel.w)
		if twist.length() > 0.001:
			q_fore = q_fore * Quaternion.IDENTITY.slerp(twist.normalized(), 0.6)
	_skel.set_bone_pose_rotation(upper, parent.inverse() * q_upper)
	_skel.set_bone_pose_rotation(fore, q_upper.inverse() * q_fore)
	_skel.set_bone_pose_rotation(hand, q_fore.inverse() * q_hand)

## Repère d'une main : -Z le long des doigts, +Y côté pouce.
func _frame(forward: Vector3, thumb: Vector3) -> Basis:
	var f := forward.normalized()
	var t := (thumb - f * thumb.dot(f)).normalized()
	return Basis(f.cross(t), t, -f)

## Axe qui replie les doigts vers la paume (repos).
func _curl_axis(side: String) -> Vector3:
	var middle := _skel.find_bone("majeur_1_" + side)
	var index := _skel.find_bone("index_1_" + side)
	var little := _skel.find_bone("auriculaire_1_" + side)
	if middle < 0 or index < 0 or little < 0:
		return Vector3.RIGHT
	var f := _skel.get_bone_rest(middle).origin.normalized()
	var t := _skel.get_bone_rest(index).origin - _skel.get_bone_rest(little).origin
	var palm := f.cross(_frame(f, t).y) * (-1.0 if side == "D" else 1.0)
	return f.cross(palm).normalized()

func _curl(bone: String, axis: Vector3, angle: float) -> void:
	var i := _skel.find_bone(bone)
	if i >= 0:
		_skel.set_bone_pose_rotation(i, Quaternion(axis, angle))

func _fingers(side: String, amount: float) -> void:
	var axis := _curl_axis(side)
	for finger: String in ["index", "majeur", "annulaire", "auriculaire"]:
		for n in [1, 2, 3]:
			# léger mouvement des doigts au repos
			var live := sin(_t * 1.3 + n + finger.length()) * 0.025
			_curl("%s_%d_%s" % [finger, n, side], axis, amount * [0.75, 0.95, 0.6][n - 1] + live)
	for n in [1, 2, 3]:
		_curl("pouce_%d_%s" % [n, side], axis, amount * 0.22)

## Index sur la détente, qui se replie à chaque tir.
func _index(squeeze: float) -> void:
	var axis := _curl_axis("D")
	for n in [1, 2, 3]:
		_curl("index_%d_D" % n, axis, squeeze * [0.6, 1.0, 0.7][n - 1])
