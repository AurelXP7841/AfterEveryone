class_name UI
## Petits éléments d'interface partagés.

static var sens := 1.0

static func slider(box: Control, title: String, value: float, low: float, high: float, action: Callable) -> void:
	label(box, title, 16)
	var s := HSlider.new()
	s.min_value = low
	s.max_value = high
	s.step = 0.05
	s.value = value
	s.value_changed.connect(action)
	box.add_child(s)

static func volume(box: Control) -> void:
	slider(box, "Master volume", db_to_linear(AudioServer.get_bus_volume_db(0)), 0.0, 1.0,
		func(v: float) -> void: AudioServer.set_bus_volume_db(0, linear_to_db(v)))
	slider(box, "Mouse sensitivity", sens, 0.3, 2.5, func(v: float) -> void: sens = v)

static func column(parent: Control) -> VBoxContainer:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = 420
	box.add_theme_constant_override("separation", 12)
	center.add_child(box)
	return box

static func label(box: Control, text: String, size := 20) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(l)
	return l

static func button(box: Control, text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size.y = 44
	b.pressed.connect(action)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.custom_minimum_size.x = 340
	var idle := StyleBoxFlat.new()
	idle.bg_color = Color(0, 0, 0, 0.55)
	idle.border_width_left = 3
	idle.border_color = Color(0.4, 0.35, 0.28)
	var hot := idle.duplicate() as StyleBoxFlat
	hot.bg_color = Color(0.35, 0.2, 0.08, 0.85)
	hot.border_width_left = 10
	hot.border_color = Color(1.0, 0.68, 0.3)
	b.add_theme_stylebox_override("normal", idle)
	for state in ["hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(state, hot)
	b.mouse_entered.connect(b.grab_focus)
	var grow := func(to: float) -> void:
		b.pivot_offset = b.size / 2.0
		if b.is_inside_tree():
			b.create_tween().tween_property(b, "scale", Vector2.ONE * to, 0.15)
	b.focus_entered.connect(grow.bind(1.08))
	b.focus_exited.connect(grow.bind(1.0))
	box.add_child(b)
	return b
