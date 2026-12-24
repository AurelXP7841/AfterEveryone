extends CanvasLayer
## Tutoriel de combat contre le robot de manutention.

var player: CharacterBody3D
var dead := false
var state := "wait" # wait, chase, fight
var _broken: Array[CSGBox3D] = []
var lesson := 0
var _robot: Node3D
var _anim: AnimationPlayer
var _alarm := OmniLight3D.new()
var _hud := Control.new()
var _hp := 100.0
var _stamina := 100.0
var _enemy := 100.0
var _press := -1.0
var _guard := false
var _dodge := 0.0
var _wait := 1.5
var _windup := 0.0
var _heavy := false
var _shake := 0.0
var _hurt := 0.0
var _steps: AudioStreamPlayer
const HOME := Vector3(-5.5, 0, -13)
const ARENA_Z := -80.0

func _ready() -> void:
	_robot = Models.spawn(get_parent(), "robot_manutention", Vector3(1.4, 2, 1.3), HOME)
	_anim = _robot.find_child("AnimationPlayer", true, false)
	_alarm.position.y = 2.2
	_alarm.light_color = Color(1, 0.15, 0.05)
	_alarm.light_energy = 0.0
	_robot.add_child(_alarm)
	_hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.draw.connect(_draw_hud)
	add_child(_hud)
	for id in ["repos", "marche"]:
		if _anim and _anim.has_animation(id):
			_anim.get_animation(id).loop_mode = Animation.LOOP_LINEAR
	_play("repos")
	_steps = Sfx.loop(self, "robot_pas", -6.0)

func text() -> Array:
	match lesson:
		0: return [["Left click"], "Hit the robot"]
		1: return [["Hold click"], "Heavy attack: hold, then release"]
		2: return [["Right click"], "Block its blow when the red light blinks"]
		3: return [["Alt"], "Dodge. Watch your stamina"]
	return [["Back"], "Get behind it and hit the exposed cable"]

func _active() -> bool:
	return not dead and state == "fight" and player.can_process()

func _play(id: String) -> void:
	if _anim and _anim.has_animation(id):
		_anim.speed_scale = 1.0
		_anim.play(id, 0.2)

func _unhandled_input(event: InputEvent) -> void:
	if not _active():
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_press = 0.0
		elif _press >= 0.0:
			_attack(_press > 0.4)
			_press = -1.0
	elif event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_ALT and _stamina >= 25:
		_stamina -= 25
		_dodge = 0.45
		player.hands.play("esquive")
		if lesson == 3:
			lesson = 4

func _attack(heavy: bool) -> void:
	var cost := 28.0 if heavy else 12.0
	if _stamina < cost:
		return
	_stamina -= cost
	Sfx.play(self, "swing")
	player.hands.play("attaque_lourde" if heavy else "attaque_legere")
	var to := _robot.position - player.position
	var look := -player.global_basis.z
	if to.length() > 2.6 or look.dot(to.normalized()) < 0.5:
		return
	var back := _robot.global_basis.z.dot(-to.normalized()) < -0.3
	_enemy -= (22.0 if heavy else 9.0) * (3.0 if back else 1.0)
	if lesson == 0 or (lesson == 1 and heavy):
		lesson += 1
	if lesson < 4:
		_enemy = maxf(_enemy, 25.0)
	_impact(player.position + to * 0.7 + Vector3.UP * 1.2)
	_play("touche")
	if _enemy <= 0.0:
		dead = true
		player.door_locked = false
		_alarm.light_energy = 0.0
		_play("mort")
		Sfx.play(self, "robot_mort", 0.0, 4.0)

func _impact(at: Vector3) -> void:
	_shake = 0.25
	Sfx.play(self, "impact")
	var sparks := CPUParticles3D.new()
	var bit := BoxMesh.new()
	bit.size = Vector3.ONE * 0.025
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.7, 0.2)
	bit.material = mat
	sparks.mesh = bit
	sparks.one_shot = true
	sparks.explosiveness = 1.0
	sparks.amount = 40
	sparks.spread = 180.0
	sparks.initial_velocity_max = 4.0
	sparks.position = at
	get_parent().add_child(sparks)
	get_tree().create_timer(1.2).timeout.connect(sparks.queue_free)

func _process(delta: float) -> void:
	_hud.visible = _active()
	_hud.queue_redraw()
	var cam := player.get("_cam") as Camera3D
	_shake = maxf(0.0, _shake - delta)
	cam.h_offset = player.bob.x + randf_range(-1, 1) * _shake * 0.12
	cam.v_offset = player.bob.y + randf_range(-1, 1) * _shake * 0.12
	Sfx.run(_steps, state == "chase" or (_active() and _windup <= 0.0 and player.position.distance_to(_robot.position) > 2.0))
	if state == "chase" and player.can_process():
		_chase(delta)
	if not _active():
		return
	_stamina = minf(100.0, _stamina + 22.0 * delta)
	_hurt = maxf(0.0, _hurt - delta)
	if _press >= 0.0:
		_press += delta
	var guard := Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	if guard and not _guard:
		player.hands.play("garde")
	_guard = guard
	if _dodge > 0.0:
		_dodge -= delta
		player.move_and_collide(player.global_basis.z * 5.0 * delta)
	var to := player.position - _robot.position
	to.y = 0
	_robot.rotation.y = rotate_toward(_robot.rotation.y, atan2(to.x, to.z), delta * 1.3)
	if _windup > 0.0:
		_windup -= delta
		_alarm.light_energy = 4.0 if fmod(_windup, 0.2) > 0.1 else 0.0
		if _windup <= 0.0:
			_strike(to)
	elif to.length() > 2.0:
		_robot.position += to.normalized() * delta * 1.6
		if _anim and _anim.current_animation == "marche":
			_anim.speed_scale = 1.45
		if _anim and _anim.current_animation != "marche" and not (_anim.is_playing() and _anim.current_animation in ["touche", "attaque_legere", "attaque_lourde"]):
			_play("marche")
	else:
		if _anim and _anim.current_animation == "marche":
			_play("repos")
		_wait -= delta
		if _wait <= 0.0:
			_heavy = randf() < 0.35
			_windup = 1.2 if _heavy else 0.7
			_play("annonce_lourd" if _heavy else "annonce_leger")
			Sfx.play(self, "robot_alerte", -4.0, 1.2)

func _strike(to: Vector3) -> void:
	_wait = 1.8
	Sfx.play(self, "robot_coup", 0.0, 1.0)
	_alarm.light_energy = 0.0
	_play("attaque_lourde" if _heavy else "attaque_legere")
	if to.length() > 2.6 or _dodge > 0.0 or _robot.global_basis.z.dot(to.normalized()) < 0.4:
		return
	var damage := 30.0 if _heavy else 16.0
	if _guard and _stamina >= 15.0:
		_stamina -= 20.0
		damage *= 0.2
		if lesson == 2:
			lesson = 3
	else:
		_hurt = 0.5
	_hp -= damage
	_shake = 0.3
	if _hp <= 0.0:
		_hp = 100.0
		_enemy = 100.0
		lesson = 0
		_hurt = 1.2
		player.position = Vector3(0, 0, ARENA_Z - 1.0)
		_robot.position = Vector3(0, 0, ARENA_Z - 10.0)

func start_chase() -> void:
	state = "chase"
	_robot.position = Vector3(0, 0, -11)
	_robot.rotation.y = PI
	_alarm.light_energy = 3.0
	Sfx.play(self, "robot_alerte", 0.0, 1.5)

func _chase(delta: float) -> void:
	var to := player.position - _robot.position
	to.y = 0
	# attend que le joueur soit sorti, puis accélère s'il prend trop d'avance
	if player.position.z > -22.0 and _robot.position.z > -14.0:
		return
	var speed := 5.0 if to.length() > 12.0 else 3.6
	_robot.position += to.normalized() * speed * delta
	_robot.rotation.y = rotate_toward(_robot.rotation.y, atan2(to.x, to.z), delta * 4.0)
	_play_walk(speed / 1.1)
	_shake = maxf(_shake, clampf(0.2 - to.length() * 0.012, 0.0, 0.15))
	for box: CSGBox3D in get_tree().get_nodes_in_group("breakable"):
		if box.visible and absf(box.position.z - _robot.position.z) < 0.8 and absf(box.position.x - _robot.position.x) < box.size.x / 2.0 + 0.7:
			box.visible = false
			box.use_collision = false
			_broken.append(box)
			_impact(box.position)
	if player.position.z < ARENA_Z:
		state = "fight"
		_alarm.light_energy = 0.0
		_wait = 2.0
		_play("repos")
	elif to.length() < 1.7:
		_hurt = 0.0
		player.position = Vector3(0, 0, -19)
		_robot.position = Vector3(0, 0, -11)
		for box in _broken:
			box.visible = true
			box.use_collision = true
		_broken.clear()

func _play_walk(rate: float) -> void:
	if not _anim or not _anim.has_animation("marche"):
		return
	if _anim.current_animation != "marche":
		_anim.play("marche", 0.25)
	_anim.speed_scale = rate

func _draw_hud() -> void:
	var size := _hud.size
	_hud.draw_rect(Rect2(Vector2.ZERO, size), Color(0.5, 0, 0, _hurt * 0.5))
	var bars := [[_hp, Color(0.85, 0.3, 0.25), size.y - 60, 40.0], [_stamina, Color(0.9, 0.75, 0.4), size.y - 42, 40.0], [_enemy, Color(0.9, 0.5, 0.2), 60.0, size.x / 2 - 150]]
	for b in bars:
		_hud.draw_rect(Rect2(b[3], b[2], 300, 8), Color(0, 0, 0, 0.6))
		_hud.draw_rect(Rect2(b[3], b[2], 3.0 * maxf(b[0], 0), 8), b[1])
