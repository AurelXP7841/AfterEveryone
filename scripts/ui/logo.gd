extends Control
## Logo animé : lettres qui tombent en place, flottent, traversées par un éclat.

var _t := 0.0

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()

func _draw() -> void:
	_word("AFTER", 70.0, 54, 26.0, 0)
	_word("EVERYONE", 165.0, 96, 14.0, 5)
	var w := size.x * 0.34 * smoothstep(1.0, 2.2, _t)
	draw_rect(Rect2(size.x / 2 - w, 190, w * 2, 2), Color(0.85, 0.55, 0.25))

func _word(text: String, y: float, font_size: int, gap: float, first: int) -> void:
	var font := get_theme_default_font()
	var total := -gap
	for c in text:
		total += font.get_string_size(c, 0, -1, font_size).x + gap
	var x := (size.x - total) / 2.0
	var sweep := fmod(_t * 420.0, size.x + 900.0)
	for i in text.length():
		var k := clampf((_t - 0.3 - (first + i) * 0.09) * 2.2, 0.0, 1.0)
		var glitch := 1.0 if _t > 3.0 and fmod(_t, 4.7) < 0.18 else 0.0
		var off := Vector2(glitch * sin(_t * 90.0 + i * 3.0) * 6.0, -60.0 * pow(1.0 - k, 3.0) + sin(_t * 1.6 + (first + i) * 0.5) * 4.0)
		var glow := clampf(1.0 - absf(x - sweep) / 90.0, 0.0, 1.0)
		var color := Color(0.82, 0.8, 0.74).lerp(Color(1.0, 0.72, 0.35), glow)
		var pos := Vector2(x, y) + off
		draw_char_outline(font, pos, text[i], font_size, 10, Color(0, 0, 0, 0.7 * k))
		if glitch > 0.0:
			draw_char(font, pos + Vector2(-5, 0), text[i], font_size, Color(1, 0.2, 0.1, 0.6))
			draw_char(font, pos + Vector2(5, 0), text[i], font_size, Color(0.2, 0.8, 1, 0.6))
		draw_char(font, pos, text[i], font_size, Color(color, k))
		x += font.get_string_size(text[i], 0, -1, font_size).x + gap
