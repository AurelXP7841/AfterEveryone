extends Node3D
## Lumière, brume, poussière, grain de vieille pellicule.

var _env := Environment.new()
var _sun := DirectionalLight3D.new()
var _lamps: Array[OmniLight3D] = []
var _t := 0.0

func _ready() -> void:
	_sun.rotation_degrees = Vector3(-62, 28, 0)
	_sun.shadow_enabled = true
	_sun.light_color = Color(1.0, 0.82, 0.58)
	_sun.light_energy = 2.2
	_sun.light_volumetric_fog_energy = 3.0
	add_child(_sun)
	_env.background_mode = Environment.BG_COLOR
	_env.background_color = Color(0.09, 0.1, 0.11)
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = Color(0.22, 0.26, 0.32)
	_env.ambient_light_energy = 0.65
	_env.tonemap_exposure = 1.35
	_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_env.glow_enabled = true
	_env.ssao_enabled = true
	_env.ssil_enabled = true
	_env.volumetric_fog_enabled = true
	_env.volumetric_fog_density = 0.035
	_env.volumetric_fog_albedo = Color(0.85, 0.76, 0.62)
	_env.adjustment_enabled = true
	_env.adjustment_saturation = 0.72
	_env.adjustment_contrast = 1.12
	var world := WorldEnvironment.new()
	world.environment = _env
	add_child(world)
	for pos: Vector3 in [Vector3(-6, 2.6, 12), Vector3(6.3, 2.4, 5.5), Vector3(-6.5, 3, 0), Vector3(5.5, 3, -5), Vector3(0, 3.6, -14)]:
		var lamp := OmniLight3D.new()
		lamp.position = pos
		lamp.light_color = Color(1.0, 0.6, 0.28)
		lamp.omni_range = 8.5
		lamp.shadow_enabled = true
		add_child(lamp)
		_lamps.append(lamp)
	_dust()
	_grain()

func _dust() -> void:
	var speck := QuadMesh.new()
	speck.size = Vector2(0.01, 0.01)
	var mat := StandardMaterial3D.new()
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(1.0, 0.86, 0.62, 0.55)
	mat.emission_enabled = true
	mat.emission = Color(0.35, 0.27, 0.16)
	speck.material = mat
	var dust := CPUParticles3D.new()
	dust.mesh = speck
	dust.amount = 2500
	dust.lifetime = 14.0
	dust.preprocess = 14.0
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents = Vector3(8, 2.8, 16)
	dust.gravity = Vector3(0.012, -0.008, 0.006)
	dust.spread = 180.0
	dust.initial_velocity_max = 0.05
	dust.position.y = 3.0
	add_child(dust)

func _grain() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 0
	var rect := ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader := Shader.new()
	shader.code = """shader_type canvas_item;
void fragment() {
	float v = smoothstep(0.25, 0.8, distance(UV, vec2(0.5)));
	float n = fract(sin(dot(FRAGCOORD.xy + fract(TIME) * 91.0, vec2(12.9898, 78.233))) * 43758.5453);
	COLOR = vec4(mix(vec3(n) * vec3(0.9, 0.75, 0.55), vec3(0.0), v), v * 0.65 + 0.03);
}"""
	var mat := ShaderMaterial.new()
	mat.shader = shader
	rect.material = mat
	rect.add_to_group("grain")
	layer.add_child(rect)
	add_child(layer)

## Plein jour pour la sortie.
func daylight() -> void:
	var tween := create_tween().set_parallel()
	tween.tween_property(_env, "background_color", Color(0.55, 0.66, 0.8), 6.0)
	tween.tween_property(_env, "ambient_light_color", Color(0.7, 0.75, 0.85), 6.0)
	tween.tween_property(_env, "ambient_light_energy", 0.9, 6.0)
	tween.tween_property(_env, "volumetric_fog_density", 0.004, 6.0)
	tween.tween_property(_env, "adjustment_saturation", 0.95, 6.0)

func _process(delta: float) -> void:
	_t += delta
	for i in _lamps.size():
		var cut := fmod(_t + i * 2.7, 7.0 + i) < 0.1
		_lamps[i].light_energy = 0.15 if cut else 1.3 + sin(_t * 11.0 + i) * 0.1
