extends Control
## Objectif en haut à gauche et repère dans le décor, avec la distance.

var player: CharacterBody3D
var step := 0
const LIST := [["Come to your senses", null], ["Reach the workbench", Vector3(7, 1.2, 6)], ["Gear up", Vector3(6.8, 1.0, 5.6)], ["Check your bag", null], ["Get up to the mezzanine", Vector3(-0.4, 1, 12.3)], ["Read the note", Vector3(5.5, 3.3, 14.5)], ["Go back down", Vector3(-0.4, 0.5, 12.3)], ["Leave the rest area", Vector3(-6, 1, 2.5)], ["Cross the pallets", Vector3(2, 1, 0)], ["Get under the blockade", Vector3(0, 1, -8)], ["See in the dark", null], ["Search the locker", Vector3(7.4, 1.2, -12)], ["Open the door", Vector3(0, 2, -16)], ["Escape the robot", Vector3(0, 1, -82)], ["Take down the robot", null], ["Shooting practice", null]]

func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var font := get_theme_default_font()
	var entry: Array = LIST[mini(step, LIST.size() - 1)]
	var gold := Color(0.95, 0.8, 0.5)
	draw_rect(Rect2(32, size.y * 0.16, 3, 48), gold)
	draw_string(font, Vector2(46, size.y * 0.16 + 16), "OBJECTIVE", 0, -1, 14, gold)
	draw_string(font, Vector2(46, size.y * 0.16 + 42), entry[0], 0, -1, 22, Color.WHITE)
	var cam := get_viewport().get_camera_3d()
	if entry[1] == null or cam == null or cam.is_position_behind(entry[1]):
		return
	var p := cam.unproject_position(entry[1]).clamp(Vector2(40, 40), size - Vector2(40, 40))
	draw_polyline(PackedVector2Array([p + Vector2(0, -9), p + Vector2(9, 0), p + Vector2(0, 9), p + Vector2(-9, 0), p + Vector2(0, -9)]), gold, 2.0)
	draw_string(font, p + Vector2(-30, 28), "%d m" % roundi(player.position.distance_to(entry[1])), HORIZONTAL_ALIGNMENT_CENTER, 60, 14, Color.WHITE)
