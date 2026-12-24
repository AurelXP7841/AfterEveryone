extends Node
## Autoload « Gfx » : niveau de détail et ray tracing, avec les réglages intégrés de Godot.
## Les modèles ne changent pas. « Realism » garde le rendu d'origine.

const PATH := "user://graphics.cfg"
const POTATO := 0
const NORMAL := 1
const REALISM := 2

var level := REALISM
var ray_tracing := false

func _ready() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) == OK:
		level = clampi(cfg.get_value("graphics", "level", REALISM), POTATO, REALISM)
		ray_tracing = cfg.get_value("graphics", "ray_tracing", false)
	get_tree().node_added.connect(_on_node)
	_viewport()

func set_level(value: int) -> void:
	level = value
	_refresh()

func set_ray_tracing(on: bool) -> void:
	ray_tracing = on
	_refresh()

func _refresh() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("graphics", "level", level)
	cfg.set_value("graphics", "ray_tracing", ray_tracing)
	cfg.save(PATH)
	_viewport()
	for node in get_tree().root.find_children("*", "", true, false):
		_apply(node)

func _viewport() -> void:
	var view := get_tree().root
	view.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if level == NORMAL else Viewport.SCALING_3D_MODE_BILINEAR
	view.scaling_3d_scale = [0.5, 0.77, 1.0][level]
	view.mesh_lod_threshold = [8.0, 2.0, 1.0][level]
	view.positional_shadow_atlas_size = [0, 2048, 4096][level]
	RenderingServer.directional_shadow_atlas_set_size([256, 2048, 4096][level], true)

func _on_node(node: Node) -> void:
	if node is WorldEnvironment or node is Light3D or node is GeometryInstance3D or node.is_in_group("grain"):
		_apply.call_deferred(node)

## La valeur d'origine est mémorisée pour pouvoir revenir en arrière.
func _original(object: Object, property: String) -> Variant:
	var key := "gfx_" + property
	if not object.has_meta(key):
		object.set_meta(key, object.get(property))
	return object.get_meta(key)

func _apply(node: Variant) -> void:
	if not is_instance_valid(node):
		return
	if node is WorldEnvironment and node.environment:
		var env: Environment = node.environment
		env.ssao_enabled = _original(env, "ssao_enabled") and level > POTATO
		env.ssil_enabled = _original(env, "ssil_enabled") and level == REALISM
		env.glow_enabled = _original(env, "glow_enabled") and level > POTATO
		env.volumetric_fog_enabled = _original(env, "volumetric_fog_enabled") and level > POTATO
		env.sdfgi_enabled = ray_tracing
		env.ssr_enabled = ray_tracing
	elif node is Light3D:
		node.shadow_enabled = _original(node, "shadow_enabled") and level > POTATO
	elif node is MultiMeshInstance3D and node.multimesh:
		var total: int = node.multimesh.instance_count
		node.multimesh.visible_instance_count = [total / 5, total / 2, -1][level]
	elif node is CPUParticles3D and not node.one_shot:
		node.visible = level > POTATO
	elif node is CanvasItem and node.is_in_group("grain"):
		node.visible = level > POTATO
