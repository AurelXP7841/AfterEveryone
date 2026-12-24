class_name Loading
extends CanvasLayer
## Écran de chargement avec barre : charge les fichiers en arrière-plan.

signal done

static var _cache := {} # garde les ressources en mémoire
var _paths: Array[String] = []
var _bar := ProgressBar.new()
var _finished := false

func _init(paths: Array[String]) -> void:
	layer = 20
	for path in paths:
		if ResourceLoader.exists(path):
			_paths.append(path)

func _ready() -> void:
	var back := ColorRect.new()
	back.color = Color(0.03, 0.03, 0.03)
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(back)
	var box := UI.column(back)
	UI.label(box, "Loading…", 28)
	_bar.custom_minimum_size = Vector2(420, 18)
	box.add_child(_bar)
	var tip := UI.label(box, ["Watch your stamina before you strike.", "The cable on the robot's back is its weak spot.", "Crouched, you slip through where the machine has to smash.", "Press F to switch on the flashlight."].pick_random(), 16)
	tip.modulate.a = 0.6
	for path in _paths:
		ResourceLoader.load_threaded_request(path)

func _process(delta: float) -> void:
	if _finished:
		return
	var total := 0.0
	var ready_count := 0
	for path in _paths:
		var part := []
		var status := ResourceLoader.THREAD_LOAD_LOADED
		if not _cache.has(path):
			status = ResourceLoader.load_threaded_get_status(path, part)
		if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			total += part[0]
		else:
			total += 1.0
			ready_count += 1
			if status == ResourceLoader.THREAD_LOAD_LOADED and not _cache.has(path):
				_cache[path] = ResourceLoader.load_threaded_get(path)
	_bar.value = move_toward(_bar.value, 100.0 * total / maxf(_paths.size(), 1), 120.0 * delta)
	if ready_count == _paths.size() and _bar.value >= 99.9:
		_finished = true
		done.emit()
