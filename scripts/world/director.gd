extends Node
## Cinématiques de réveil et de sortie. Échap pour passer.

var player: CharacterBody3D
var hud: CanvasLayer
var combat: CanvasLayer
var _layer := CanvasLayer.new()
var _black := ColorRect.new()
var _text := Label.new()
var _lids: Array[ColorRect] = []
var _cam := Camera3D.new()
var _tween: Tween
var _state := "intro"

func _ready() -> void:
	_layer.layer = 5
	add_child(_layer)
	add_child(_cam)
	for i in 4:
		var bar := ColorRect.new()
		bar.color = Color.BLACK
		bar.anchor_right = 1.0
		bar.anchor_top = [0.0, 0.9, 0.0, 0.5][i]
		bar.anchor_bottom = [0.1, 1.0, 0.5, 1.0][i]
		_layer.add_child(bar)
		if i > 1:
			_lids.append(bar)
	_black.color = Color(0, 0, 0, 0)
	_black.set_anchors_preset(Control.PRESET_FULL_RECT)
	_layer.add_child(_black)
	_text.set_anchors_preset(Control.PRESET_FULL_RECT)
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_text.add_theme_font_size_override("font_size", 54)
	_text.add_theme_constant_override("outline_size", 8)
	_text.modulate.a = 0.0
	_layer.add_child(_text)
	_intro()

func _lock(on: bool) -> void:
	var mode := Node.PROCESS_MODE_DISABLED if on else Node.PROCESS_MODE_INHERIT
	player.process_mode = mode
	hud.process_mode = mode if on else Node.PROCESS_MODE_ALWAYS
	hud.visible = not on
	_layer.visible = on
	player.hands.visible = not on

func _intro() -> void:
	_lock(true)
	_cam.position = Vector3(-6.5, 0.72, 12.5)
	_cam.rotation_degrees = Vector3(82, 0, 10)
	_cam.fov = 70.0
	var lens := CameraAttributesPractical.new()
	lens.dof_blur_far_enabled = true
	lens.dof_blur_far_distance = 0.6
	lens.dof_blur_amount = 0.25
	_cam.attributes = lens
	_cam.make_current()
	_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var last := 0.0
	for open: float in [0.25, 0.0, 0.55, 0.1, 1.0]:
		_tween.tween_method(_eyes, last, open, 0.7)
		last = open
	_tween.tween_property(lens, "dof_blur_amount", 0.0, 2.0)
	# la tête roule sur le côté, puis on se redresse
	_look(Vector3(70, 28, 16), Vector3(-6.5, 0.72, 12.5), 1.6)
	_look(Vector3(62, -22, -6), Vector3(-6.5, 0.74, 12.45), 1.8)
	_look(Vector3(-18, 0, 4), Vector3(-6.5, 1.15, 12.05), 2.2)
	_look(Vector3(-4, 45, 0), Vector3(-6.45, 1.18, 12.0), 1.6)
	_look(Vector3(-2, -60, 0), Vector3(-6.4, 1.18, 12.0), 2.4)
	_look(Vector3(-25, -75, -3), Vector3(-5.8, 1.1, 12.0), 1.2)
	_look(Vector3(0, 0, 0), Vector3(-5, 1.65, 12), 1.8)
	_tween.tween_callback(_end_intro)

func _look(rot: Vector3, pos: Vector3, time: float) -> void:
	_tween.tween_property(_cam, "rotation_degrees", rot, time)
	_tween.parallel().tween_property(_cam, "position", pos, time)

## 0 = yeux fermés, 1 = ouverts .
func _eyes(v: float) -> void:
	_lids[0].anchor_bottom = 0.5 * (1.0 - v)
	_lids[1].anchor_top = 0.5 + 0.5 * v

func _end_intro() -> void:
	_state = "play"
	_lock(false)
	for lid in _lids:
		lid.visible = false
	(player.get("_cam") as Camera3D).make_current()

func _process(_delta: float) -> void:
	if _state == "play" and player.opened.has("entrepot_porte"):
		_state = "loading"
		_open_world()
	elif _state == "outside" and combat.dead:
		_state = "ending"
		get_tree().create_timer(3.0, false).timeout.connect(_training)

func _training() -> void:
	var training := Node3D.new()
	training.set_script(preload("res://scripts/combat/range.gd"))
	training.player = player
	get_parent().add_child(training)
	training.finished.connect(func() -> void:
		training.queue_free()
		_outro())

func _open_world() -> void:
	var paths: Array[String] = []
	for id in ["route_fissuree", "voiture_berline", "voiture_utilitaire", "arbre", "ville_lointaine", "herbes_hautes", "papillon", "oiseau"]:
		paths.append("res://assets/models/%s.glb" % id)
	var loading := Loading.new(paths)
	add_child(loading)
	_lock(true)
	_layer.visible = false
	(player.get("_cam") as Camera3D).make_current()
	await loading.done
	var outside := Node3D.new()
	outside.set_script(preload("res://scripts/world/exterior.gd"))
	get_parent().add_child(outside)
	get_parent().atmosphere.daylight()
	Sfx.run(Sfx.loop(self, "dehors", -8.0), true)
	loading.queue_free()
	_lock(false)
	_state = "outside"
	combat.start_chase()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and _state in ["intro", "outro"]:
		get_viewport().set_input_as_handled()
		_tween.kill()
		if _state == "intro":
			_end_intro()
		else:
			get_tree().change_scene_to_file("res://scenes/menu.tscn")

func _survivor(id: String, pos: Vector3, rot: float) -> Node3D:
	var node := Models.spawn(get_parent(), "survivant", Vector3(0.6, 1.8, 0.4), pos, rot, false)
	var anim := node.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim and anim.has_animation(id):
		anim.get_animation(id).loop_mode = Animation.LOOP_LINEAR if id == "marche" else Animation.LOOP_NONE
		anim.play(id)
	return node

func _outro() -> void:
	_state = "outro"
	_lock(true)
	for lid in _lids:
		lid.visible = false
	var music := AudioStreamPlayer.new()
	music.stream = load("res://assets/audio/menu.mp3")
	add_child(music)
	music.play()
	_cam.position = Vector3(0, 1.7, -82)
	_cam.rotation = Vector3.ZERO
	var lens := CameraAttributesPractical.new()
	lens.dof_blur_far_enabled = true
	lens.dof_blur_far_distance = 90.0
	lens.dof_blur_amount = 0.04
	lens.exposure_multiplier = 4.0
	_cam.attributes = lens
	_cam.make_current()
	var walker := _survivor("marche", Vector3(1.2, 0, -90), 180)
	create_tween().tween_property(walker, "position", Vector3(1.2, 0, -117), 24.0).set_delay(5.0)
	_tween = create_tween()
	_tween.tween_interval(5.0)
	_tween.tween_property(_cam, "position", Vector3(0, 1.8, -95), 9.0).set_trans(Tween.TRANS_SINE)
	_tween.parallel().tween_property(lens, "exposure_multiplier", 1.0, 9.0)
	_tween.tween_property(_cam, "position", Vector3(2.5, 1.2, -118), 12.0).set_trans(Tween.TRANS_SINE)
	_tween.parallel().tween_property(_cam, "rotation_degrees", Vector3(0, 18, 0), 12.0)
	_tween.tween_property(_cam, "position", Vector3(-1, 9, -143), 13.0).set_trans(Tween.TRANS_SINE)
	_tween.parallel().tween_property(_cam, "rotation_degrees", Vector3(-3, 0, 0), 13.0)
	for line in ["AFTER EVERYONE", "TO BE CONTINUED", "Still in development"]:
		_tween.tween_callback(_text.set_text.bind(line))
		_tween.tween_property(_text, "modulate:a", 1.0, 1.5)
		_tween.tween_interval(2.0)
		if line == "AFTER EVERYONE":
			_tween.tween_property(_black, "color:a", 1.0, 2.0)
		_tween.tween_property(_text, "modulate:a", 0.0, 1.0)
	_tween.tween_callback(get_tree().change_scene_to_file.bind("res://scenes/menu.tscn"))
