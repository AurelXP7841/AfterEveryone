extends CanvasLayer
## Une consigne à la fois, qui disparaît quand l'action est réussie. Gère aussi la pause.

var player: CharacterBody3D
var combat: CanvasLayer
var _goals := preload("res://scripts/ui/objectives.gd").new()
var _step := 0
var _time := 0.0
var _prompt: Prompt
var _use: Prompt
var _bag: Label
var _pause: Control

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_goals.player = player
	add_child(_goals)
	_prompt = Prompt.new(-150)
	add_child(_prompt)
	_use = Prompt.new(70)
	add_child(_use)
	_bag = Label.new()
	_bag.position = Vector2(32, 32)
	_bag.add_theme_constant_override("outline_size", 6)
	_bag.visible = false
	add_child(_bag)
	var dot := Label.new()
	dot.text = "·"
	dot.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	add_child(dot)
	_pause = ColorRect.new()
	(_pause as ColorRect).color = Color(0, 0, 0, 0.7)
	_pause.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause.visible = false
	add_child(_pause)
	var box := UI.column(_pause)
	UI.label(box, "PAUSED", 46).add_theme_color_override("font_color", Color(1.0, 0.72, 0.35))
	UI.volume(box)
	UI.button(box, "Resume", _set_pause.bind(false))
	UI.button(box, "Main menu", func() -> void:
		get_tree().paused = false
		get_tree().change_scene_to_file("res://scenes/menu.tscn"))

func _set_pause(on: bool) -> void:
	get_tree().paused = on
	_pause.visible = on
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_ESCAPE:
			_set_pause(not get_tree().paused)
		elif event.physical_keycode == KEY_TAB and not get_tree().paused:
			_bag.visible = not _bag.visible

func _key(code: Key) -> String:
	return OS.get_keycode_string(DisplayServer.keyboard_get_keycode_from_physical(code))

func _text() -> Array:
	match _step:
		0: return [["Mouse"], "Look around"]
		1: return [[_key(KEY_W), _key(KEY_A), _key(KEY_S), _key(KEY_D)], "Go around the crates to the workbench"]
		2: return [[_key(KEY_E)], "Take the flashlight and the bar"]
		3: return [["Tab"], "Open your inventory"]
		4: return [[_key(KEY_W)], "Climb the stairs to the mezzanine"]
		5: return [[_key(KEY_E)], "Read the note left up there"]
		6: return [[_key(KEY_W)], "Go back down"]
		7: return [["Shift"], "Run"]
		8: return [["Space"], "Jump over the pallets"]
		9: return [["Ctrl"], "Crouch and go under the crates"]
		10: return [[_key(KEY_F)], "Turn on the flashlight"]
		11: return [[_key(KEY_E)], "Search the locker"]
		12: return [[_key(KEY_E)], "Open the big door"]
		13: return [["Shift", "Space", "Ctrl"], "Escape! Run, jump, duck"]
		14: return combat.text()
		15: return [["E", "Click", "R"], player.range_text]
	return [[], "Tutorial complete"]

func _done(delta: float) -> bool:
	match _step:
		0: return player.looked > 600.0
		1: return player.position.distance_to(Vector3(7, 0, 6)) < 2.5
		2: return player.items.size() >= 2
		3: return _bag.visible
		4: return player.position.y > 2.7
		5: return player.message.begins_with("From up here")
		6: return player.position.y < 0.3
		7:
			if Input.is_physical_key_pressed(KEY_SHIFT) and player.velocity.length() > 4.0:
				_time += delta
			return _time > 1.2
		8: return player.position.x > 1.0 and player.position.z < 2.5
		9: return player.position.z < -8.6
		10: return player.torch.visible
		11: return player.opened.has("casier")
		12: return player.opened.has("entrepot_porte")
		13: return combat.state == "fight"
		14: return combat.dead
	return false

func _process(delta: float) -> void:
	if get_tree().paused:
		return
	_bag.text = "Inventory\n" + ("\n".join(player.items) if player.items else "Empty")
	if _done(delta):
		_step += 1
		_time = 0.0
		_prompt.success()
	var step := _text()
	_prompt.show_step(step[0], step[1])
	_goals.step = _step
	var seen: String = player.message if player.message else player.target()
	_use.show_step([_key(KEY_E)] if seen and not player.message else [], seen)
