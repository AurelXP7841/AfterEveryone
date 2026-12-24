extends CharacterBody3D
## Déplacement et vue à la première personne.
## Touches physiques (AZERTY/QWERTY).

const WALK := 3.0
const RUN := 5.5
const CROUCH := 1.5
const JUMP := 4.2
const SENS := 0.0022

var looked := 0.0
var door_locked := true
var hands: Node3D
var message := ""
var _walk: AudioStreamPlayer
var _sprint: AudioStreamPlayer
var items: Array[String] = []
var opened: Array[String] = []
var bob := Vector2.ZERO
var _phase := 0.0
var gun := false
var range_text := ""
var pitch := 0.0
var low := false
var _eye := 1.6
var torch := SpotLight3D.new()
var _cam := Camera3D.new()
var _shape := CapsuleShape3D.new()
var _col := CollisionShape3D.new()
var _aiming := 0.0

func _ready() -> void:
	_shape.radius = 0.3
	_shape.height = 1.78
	_col.shape = _shape
	_col.position.y = 0.89
	add_child(_col)
	floor_snap_length = 0.35
	_cam.position.y = 1.65
	_cam.near = 0.05
	add_child(_cam)
	_walk = Sfx.loop(self, "pas", -6.0)
	_sprint = Sfx.loop(self, "course", -4.0)
	torch.visible = false
	torch.spot_range = 18.0
	torch.light_energy = 4.0
	torch.shadow_enabled = true
	_cam.add_child(torch)
	hands = Node3D.new()
	hands.set_script(preload("res://scripts/player/hands.gd"))
	hands.player = self
	_cam.add_child(hands)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		looked += event.relative.length()
		rotate_y(-event.relative.x * SENS * UI.sens)
		pitch = clampf(pitch - event.relative.y * SENS * UI.sens, -1.1, 0.9)
		_cam.rotation.x = pitch
	elif event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_F:
		torch.visible = not torch.visible and items.has("Flashlight")
	elif event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_E:
		_interact()
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	var dir := Vector2(
		float(_key(KEY_D)) - float(_key(KEY_A)),
		float(_key(KEY_S)) - float(_key(KEY_W))).normalized()
	low = _key(KEY_CTRL) or (_shape.height < 1.5 and test_move(global_transform, Vector3.UP * 0.7))
	_shape.height = 1.0 if low else 1.78
	_col.position.y = _shape.height / 2.0
	_eye = move_toward(_eye, 1.15 if low else 1.6, 4.0 * delta)
	var speed := CROUCH if low else (RUN if _key(KEY_SHIFT) else WALK)
	var move := transform.basis * Vector3(dir.x, 0, dir.y) * speed
	velocity.x = move.x
	velocity.z = move.z
	if not is_on_floor():
		velocity += get_gravity() * delta
	elif _key(KEY_SPACE) and not low:
		velocity.y = JUMP
	move_and_slide()
	var moving := is_on_floor() and Vector2(velocity.x, velocity.z).length() > 0.5
	var pace := Vector2(velocity.x, velocity.z).length() if moving else 0.0
	_phase += pace * delta * 3.6
	var amp := 0.0 if not moving else (0.055 if speed >= RUN else 0.03)
	var goal := Vector2(cos(_phase * 0.5) * amp * 0.6, -absf(sin(_phase * 0.5)) * amp)
	bob = bob.lerp(goal, 1.0 - exp(-12.0 * delta))
	_cam.rotation.z = lerpf(_cam.rotation.z, -dir.x * 0.015 + bob.x * 0.25, 8.0 * delta)
	var fov := 82.0 if moving and speed >= RUN else 75.0
	_cam.fov = lerpf(_cam.fov, lerpf(fov, 55.0, _aiming), 5.0 * delta)
	_follow(delta)
	Sfx.run(_walk, moving and speed < RUN)
	Sfx.run(_sprint, moving and speed >= RUN)

func _follow(delta: float) -> void:
	var aim := gun and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	_aiming = move_toward(_aiming, 1.0 if aim else 0.0, delta * 5.0)
	_cam.position = Vector3(0, _eye, 0)

func _key(code: Key) -> bool:
	return Input.is_physical_key_pressed(code)

## Ce que vise le joueur : « Prendre », « Ouvrir » ou rien.
func target() -> String:
	var hit := _ray()
	if not hit:
		return ""
	if hit.collider.has_meta("read"):
		return "Examine"
	if hit.collider.has_meta("pickup"):
		return "Take: " + String(hit.collider.get_meta("pickup"))
	return "Open" if hit.collider.has_meta("openable") else ""

func _ray() -> Dictionary:
	var from := _cam.global_position
	var query := PhysicsRayQueryParameters3D.create(from, from - _cam.global_basis.z * 2.4, 0xFFFFFFFF, [get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(query)

func _interact() -> void:
	var hit := _ray()
	if not hit:
		return
	var body: Object = hit.collider
	hands.play("ramasser" if body.has_meta("pickup") else "interagir")
	if body.has_meta("pickup"):
		Sfx.play(self, "ramasser")
	if body.has_meta("read"):
		if body.get_parent().name == "radio":
			Sfx.play(self, "radio", -4.0, 6.0)
		message = body.get_meta("read")
		get_tree().create_timer(6.0).timeout.connect(func() -> void: message = "")
		return
	if body.has_meta("openable") and door_locked and body.get_parent().name == "entrepot_porte":
		message = "Locked. The control is in the locker."
		get_tree().create_timer(3.0).timeout.connect(func() -> void: message = "")
		return
	if body.has_meta("pickup"):
		items.append(body.get_meta("pickup"))
		body.get_parent().queue_free()
	elif body.has_meta("openable"):
		(body.get_meta("openable") as Openable).toggle()
		var big: bool = body.get_parent().name == "entrepot_porte"
		Sfx.play(self, "porte_garage" if big else "casier", 0.0, 9.0 if big else 2.5)
		opened.append(String(body.get_parent().name))
		if body.get_meta("openable") and big:
			body.remove_meta("openable")
			var shape := body.get_child(0) as CollisionShape3D
			get_tree().create_timer(3.0).timeout.connect(func() -> void: shape.disabled = true)
		if opened.has("casier"):
			door_locked = false
