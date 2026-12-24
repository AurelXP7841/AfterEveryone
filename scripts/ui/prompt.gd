class_name Prompt
extends Control
## Consigne animée : touches dessinées qui pulsent, texte qui s'écrit, éclat à la réussite.

var _keys: Array = []
var _text := ""
var _t := 0.0
var _flash := 0.0

func _init(offset_y: float) -> void:
	set_anchors_preset(Control.PRESET_CENTER if offset_y > 0 else Control.PRESET_CENTER_BOTTOM)
	position.y = offset_y
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func show_step(keys: Array, text: String) -> void:
	if text != _text and _flash <= 0.0:
		_keys = keys
		_text = text
		_t = 0.0

func success() -> void:
	_flash = 0.7

func _process(delta: float) -> void:
	_t += delta
	_flash -= delta
	queue_redraw()

func _draw() -> void:
	if _text == "":
		return
	var font := get_theme_default_font()
	var widths: Array = _keys.map(func(k: String) -> float: return maxf(46.0, font.get_string_size(k, 0, -1, 22).x + 24.0))
	var total: float = font.get_string_size(_text, 0, -1, 24).x
	for w: float in widths:
		total += w + 8.0
	var k := 1.0 - pow(1.0 - clampf(_t * 2.5, 0.0, 1.0), 3.0)
	var x := -total / 2.0
	var y := (1.0 - k) * 40.0
	var done := _flash > 0.0
	var accent := Color(0.6, 0.85, 0.45) if done else Color(1.0, 0.68, 0.3)
	draw_rect(Rect2(x - 22, y - 12, total + 56, 70), Color(0, 0, 0, 0.6 * k))
	draw_rect(Rect2(x - 22, y + 58, (total + 56) * (1.0 - _flash if done else k), 3), accent)
	for i in _keys.size():
		var bob := sin(_t * 5.0 - i * 0.7) * 3.0
		var r := Rect2(x, y + bob, widths[i], 46)
		draw_rect(r, Color(accent, 0.18 * k))
		draw_rect(r, Color(accent, k), false, 2.0)
		draw_string(font, Vector2(x, y + bob + 31), _keys[i], HORIZONTAL_ALIGNMENT_CENTER, widths[i], 22, Color(1, 1, 1, k))
		x += widths[i] + 8.0
	draw_string(font, Vector2(x + 8, y + 31), _text.left(int(_t * 45.0)), 0, -1, 24, Color(0.93, 0.9, 0.82, k))
