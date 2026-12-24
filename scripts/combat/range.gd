extends Node3D
## Entraînement au tir : pistolet, robot d'exercice mobile.

signal finished

const GOAL := 10
const MAG := 8
var player: CharacterBody3D
var _robot: Node3D
var _table: Node3D
var _flash := OmniLight3D.new()
var _ammo := MAG
var _hits := 0
var _cool := 0.0
var _reload := 0.0
var _t := 0.0
var _end := false

func _ready() -> void:
	_table = Models.spawn(self, "etabli", Vector3(2, 0.9, 0.8), Vector3(2, 0, -83), 0)
	var gun := Armory.spawn(_table, "pistolet")
	gun.position = Vector3(0, 0.95, 0)
	gun.rotation.x = PI / 2
	_robot = Models.spawn(self, "robot_manutention", Vector3(1.4, 2, 1.3), Vector3(0, 0, -95))
	_flash.light_color = Color(1.0, 0.75, 0.4)
	_flash.light_energy = 0.0
	add_child(_flash)

func _process(delta: float) -> void:
	_t += delta
	_cool -= delta
	_flash.light_energy = move_toward(_flash.light_energy, 0.0, delta * 60.0)
	if not player.gun:
		player.range_text = "Grab the pistol on the workbench"
		if player.position.distance_to(_table.position) < 2.0:
			player.range_text = "Press E to take the pistol"
			if Input.is_physical_key_pressed(KEY_E):
				player.gun = true
				_table.get_child(_table.get_child_count() - 1).visible = false
				Sfx.play(self, "ramasser")
		return
	_robot.position.x = sin(_t * (0.5 + _hits * 0.06)) * 5.0
	if _reload > 0.0:
		_reload -= delta
		if _reload <= 0.0:
			_ammo = MAG
	player.range_text = "Hit the robot: %d / %d   Ammo %d (R)   Inspect (G)" % [_hits, GOAL, _ammo]

func _unhandled_input(event: InputEvent) -> void:
	if not player.gun or _end or not player.can_process():
		return
	if event is InputEventKey and event.pressed and event.physical_keycode == KEY_R and _ammo < MAG:
		_ammo = 0
		_reload = 1.2
		player.hands.reload()
		Sfx.play(self, "recharge")
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _cool > 0.0 or _ammo <= 0:
			return
		_ammo -= 1
		_cool = 0.22
		_fire()
		if _ammo == 0:
			player.hands.lock()

func _fire() -> void:
	player.hands.shoot()
	Sfx.play(self, "tir")
	var cam := get_viewport().get_camera_3d()
	var from := cam.global_position
	_flash.global_position = from - cam.global_basis.z * 0.7
	_flash.light_energy = 6.0
	var query := PhysicsRayQueryParameters3D.create(from, from - cam.global_basis.z * 60.0, 0xFFFFFFFF, [player.get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit and _robot.is_ancestor_of(hit.collider):
		_hits += 1
		Sfx.play(self, "impact")
		if _hits >= GOAL:
			_end = true
			Sfx.play(self, "robot_mort", 0.0, 4.0)
			var anim := _robot.find_child("AnimationPlayer", true, false) as AnimationPlayer
			if anim and anim.has_animation("mort"):
				anim.play("mort")
			get_tree().create_timer(3.0, false).timeout.connect(func() -> void:
				player.gun = false
				finished.emit())
