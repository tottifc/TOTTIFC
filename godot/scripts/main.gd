extends Node3D

const GOLD := Color("#e6b84e")
const PANEL := Color("#111c2c")
const LIGHT_TEXT := Color("#f4f0e5")

var pack: MeshInstance3D
var status_label: Label

func _ready() -> void:
	_build_world()
	_build_pack()
	_build_ui()

func _process(delta: float) -> void:
	if is_instance_valid(pack):
		pack.rotation.y += delta * 0.38
		pack.rotation.x = sin(Time.get_ticks_msec() * 0.00055) * 0.045

func _build_world() -> void:
	var camera := Camera3D.new()
	camera.position = Vector3(0, 0.1, 7.8)
	camera.look_at(Vector3.ZERO)
	add_child(camera)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, -25, 0)
	sun.light_energy = 1.7
	add_child(sun)
	var fill := OmniLight3D.new()
	fill.position = Vector3(-3, 2, 4)
	fill.light_color = Color("#47749b")
	fill.light_energy = 0.8
	fill.omni_range = 10.0
	add_child(fill)
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#07111f")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#53647b")
	env.ambient_light_energy = 0.45
	world.environment = env
	add_child(world)

func _build_pack() -> void:
	pack = MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.65, 2.25, 0.28)
	pack.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#14263b")
	mat.metallic = 0.72
	mat.roughness = 0.24
	mat.emission_enabled = true
	mat.emission = Color("#6d4a19")
	mat.emission_energy_multiplier = 0.22
	pack.material_override = mat
	pack.position = Vector3(0, 0.35, 0)
	add_child(pack)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var ui := Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(ui)
	var bg := ColorRect.new()
	bg.color = Color(0.025, 0.035, 0.055, 0.76)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.add_child(bg)

	var header := _label("T O T T I F C", 34, GOLD)
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.position = Vector2(30, 55)
	header.size = Vector2(660, 54)
	ui.add_child(header)
	var subtitle := _label("ULTIMATE FOOTBALL COLLECTION", 13, Color("#aab8c8"))
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.position = Vector2(30, 108)
	subtitle.size = Vector2(660, 26)
	ui.add_child(subtitle)
	var caption := _label("НОВЫЙ УРОВЕНЬ ФУТБОЛЬНОЙ КОЛЛЕКЦИИ", 14, LIGHT_TEXT)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.position = Vector2(40, 750)
	caption.size = Vector2(640, 28)
	ui.add_child(caption)

	var buttons := VBoxContainer.new()
	buttons.position = Vector2(72, 820)
	buttons.size = Vector2(576, 300)
	buttons.add_theme_constant_override("separation", 18)
	ui.add_child(buttons)
	_add_button(buttons, "ОТКРЫТЬ ПАК", true, _on_pack_pressed)
	_add_button(buttons, "МОЯ КОЛЛЕКЦИЯ", false, _on_collection_pressed)
	_add_button(buttons, "РЫНОК ИГРОКОВ", false, _on_market_pressed)

	status_label = _label("ПРОТОТИП GODOT 4 · БРАУЗЕРНАЯ ВЕРСИЯ", 12, Color("#93a2b4"))
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.position = Vector2(20, 1190)
	status_label.size = Vector2(680, 24)
	ui.add_child(status_label)

func _label(value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label

func _add_button(parent: VBoxContainer, title: String, primary: bool, action: Callable) -> void:
	var button := Button.new()
	button.text = title
	button.custom_minimum_size = Vector2(0, 76)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 20)
	button.add_theme_color_override("font_color", Color("#101722") if primary else LIGHT_TEXT)
	var style := StyleBoxFlat.new()
	style.bg_color = GOLD if primary else PANEL
	style.border_color = Color("#f5d783") if primary else Color("#38506b")
	style.set_border_width_all(2)
	style.corner_radius_top_left = 14
	style.corner_radius_top_right = 14
	style.corner_radius_bottom_left = 14
	style.corner_radius_bottom_right = 14
	style.shadow_color = Color(0, 0, 0, 0.48)
	style.shadow_size = 12
	style.shadow_offset = Vector2(0, 7)
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_stylebox_override("hover", style)
	button.add_theme_stylebox_override("pressed", style)
	button.pressed.connect(action)
	parent.add_child(button)

func _on_pack_pressed() -> void:
	status_label.text = "ПАК ГОТОВ К АНИМАЦИИ ОТКРЫТИЯ"
	if is_instance_valid(pack):
		var tween := create_tween()
		tween.tween_property(pack, "scale", Vector3(1.14, 1.14, 1.14), 0.18)
		tween.tween_property(pack, "scale", Vector3.ONE, 0.25)

func _on_collection_pressed() -> void:
	status_label.text = "КОЛЛЕКЦИЯ БУДЕТ ПЕРЕНЕСЕНА СЛЕДУЮЩЕЙ"

func _on_market_pressed() -> void:
	status_label.text = "РЫНОК БУДЕТ ПОДКЛЮЧЁН К SUPABASE"
