extends Control
## Menu d'accueil : jouer, options, crédits, quitter.

var _page: Control

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var back := Node3D.new()
	back.set_script(preload("res://scripts/world/backdrop.gd"))
	add_child(back)
	var music := AudioStreamPlayer.new()
	var stream := load("res://assets/audio/menu.mp3") as AudioStreamMP3
	stream.loop = true
	music.stream = stream
	add_child(music)
	music.play()
	_main()

## Voile sombre au centre pour détacher le menu du décor.
func _shade() -> void:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(0, 0, 0, 0.75))
	gradient.set_color(1, Color(0, 0, 0, 0))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(0.5, 0.0)
	var rect := TextureRect.new()
	rect.texture = texture
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_page.add_child(rect)
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

## Les éléments apparaissent l'un après l'autre.
func _cascade(box: Control) -> void:
	await get_tree().process_frame
	if not is_instance_valid(box):
		return
	var i := 0
	for child: Control in box.get_children():
		if child is Button:
			child.pivot_offset = child.size / 2.0
			child.modulate.a = 0.0
			child.scale = Vector2(0.6, 0.6)
			var tween := child.create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tween.tween_property(child, "modulate:a", 1.0, 0.35).set_delay(0.1 * i)
			tween.tween_property(child, "scale", Vector2.ONE * (1.08 if child.has_focus() else 1.0), 0.45).set_delay(0.1 * i)
			i += 1

func _new_page(title: String) -> VBoxContainer:
	if _page:
		_page.queue_free()
	_page = Control.new()
	add_child(_page)
	_page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shade()
	var box := UI.column(_page)
	_cascade.call_deferred(box)
	if title == "":
		var logo := Control.new()
		logo.set_script(preload("res://scripts/ui/logo.gd"))
		logo.custom_minimum_size = Vector2(900, 220)
		box.add_child(logo)
	else:
		UI.label(box, title.to_upper(), 46).add_theme_color_override("font_color", Color(1.0, 0.72, 0.35))
		box.add_child(HSeparator.new())
	_page.modulate.a = 0.0
	_page.create_tween().tween_property(_page, "modulate:a", 1.0, 0.5)
	return box

func _main() -> void:
	var box := _new_page("")
	UI.button(box, "Play", _play).grab_focus()
	UI.button(box, "Controls", _controls)
	UI.button(box, "Options", _options)
	UI.button(box, "Credits", _credits)
	UI.button(box, "Quit", get_tree().quit)

func _play() -> void:
	if _page:
		_page.visible = false
	var paths: Array[String] = ["res://scenes/entrepot.tscn"]
	for id in ["mains_fps", "barre_metal", "survivant", "robot_manutention", "entrepot_mur", "entrepot_porte", "entrepot_poteau", "entrepot_poutre", "entrepot_verriere", "entrepot_mezzanine", "palettes_tombees", "entrepot_rayonnage", "entrepot_rayonnage_effondre", "lit_camp", "etabli", "casier", "meuble_tiroir", "local_electrique", "radio", "lampe_torche", "notes", "lierre"]:
		paths.append("res://assets/models/%s.glb" % id)
	var loading := Loading.new(paths)
	add_child(loading)
	await loading.done
	get_tree().change_scene_to_file("res://scenes/entrepot.tscn")

func _options() -> void:
	var box := _new_page("Options")
	UI.volume(box)
	var full := CheckButton.new()
	full.text = "Fullscreen"
	full.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	full.toggled.connect(func(on: bool) -> void:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED))
	box.add_child(full)
	_graphics(box)
	UI.button(box, "Back", _main).grab_focus()

func _graphics(box: VBoxContainer) -> void:
	UI.label(box, "Level of detail", 20)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(row)
	var group := ButtonGroup.new()
	var levels := [
		["Potato", "If you are launching this game on a Raspberry Pi or something darker, come here."],
		["Normal", "You can't afford a NASA PC? This option is made for you."],
		["Realism", "You HAVE A NASA PC, LET'S GO!"]]
	for i in levels.size():
		var b := UI.button(row, levels[i][0], Gfx.set_level.bind(i))
		b.custom_minimum_size.x = 132
		b.tooltip_text = levels[i][1]
		b.toggle_mode = true
		b.button_group = group
		b.button_pressed = Gfx.level == i
		var mark := func(on: bool) -> void: b.text = ("● " if on else "") + String(levels[i][0])
		b.toggled.connect(mark)
		mark.call(b.button_pressed)
	var rays := CheckButton.new()
	rays.text = "Ray tracing"
	rays.tooltip_text = "Godot's built-in SDFGI global illumination and screen-space reflections.\nSoftware ray tracing, not RTX hardware. Costs performance."
	rays.button_pressed = Gfx.ray_tracing
	rays.toggled.connect(Gfx.set_ray_tracing)
	rays.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(rays)

func _controls() -> void:
	var box := _new_page("Controls")
	for line: String in ["Move: WASD / ZQSD", "Run: Shift     Jump: Space     Crouch: Ctrl", "Interact: E     Flashlight: F     Inventory: Tab", "Attack: left click (hold: heavy attack)", "Block: right click     Dodge: Alt     Pause: Esc", "F5: first / third person", "Third person: wheel to zoom, V to swap shoulder", "Gun: hold right click to aim closer"]:
		UI.label(box, line, 20)
	UI.button(box, "Back", _main).grab_focus()

func _credits() -> void:
	var box := _new_page("Credits")
	UI.label(box, "Sound effects", 24)
	UI.label(box, "Pixabay (pixabay.com)\nPixabay Content License", 18)
	UI.label(box, "3D models", 24)
	UI.label(box, "SWAT Operator et Springfield XD (CGTrader)", 18)
	UI.label(box, "Menu music", 24)
	UI.label(box, "Slowly Evolving Beat (Black Bag)\nby SilverIllusionist\nhttps://freesound.org/s/887918/\nLicense: Attribution NonCommercial 4.0", 18)
	UI.button(box, "Back", _main).grab_focus()
