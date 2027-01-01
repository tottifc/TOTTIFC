extends Node3D

const GOLD := Color("#e6b84e")
const PANEL := Color("#111c2c")
const LIGHT_TEXT := Color("#f4f0e5")

var pack: Node3D
var pack_lid: MeshInstance3D
var pack_opening := false
var status_label: Label

func _ready() -> void:
	_build_world()
	_build_pack()
	_build_ui()

func _process(delta: float) -> void:
	if is_instance_valid(pack) and not pack_opening:
		pack.rotation.y += delta * 0.38
		pack.rotation.x = sin(Time.get_ticks_msec() * 0.00055) * 0.045

func _build_world() -> void:
	var camera := Camera3D.new()
	camera.position = Vector3(0, 0.1, 7.8)
	camera.look_at(Vector3.ZERO)
	add_child(camera)
	camera.make_current()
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
	pack = Node3D.new()
	pack.position = Vector3(0, 0.25, 0)
	add_child(pack)

	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(1.85, 2.45, 0.38)
	body.mesh = body_mesh
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color("#173b5b")
	body_mat.metallic = 0.62
	body_mat.roughness = 0.28
	body.material_override = body_mat
	pack.add_child(body)

	var front := MeshInstance3D.new()
	var front_mesh := BoxMesh.new()
	front_mesh.size = Vector3(1.63, 2.22, 0.035)
	front.mesh = front_mesh
	front.position.z = 0.211
	var front_mat := StandardMaterial3D.new()
	front_mat.albedo_color = Color("#102b45")
	front_mat.metallic = 0.48
	front_mat.roughness = 0.3
	front.material_override = front_mat
	pack.add_child(front)

	var gold := StandardMaterial3D.new()
	gold.albedo_color = GOLD
	gold.metallic = 0.78
	gold.roughness = 0.2
	for x in [-0.79, 0.79]:
		_add_pack_bar(Vector3(x, 0, 0.24), Vector3(0.035, 2.16, 0.035), gold)
	for y in [-1.08, 1.08]:
		_add_pack_bar(Vector3(0, y, 0.24), Vector3(1.62, 0.035, 0.035), gold)
	_add_pack_bar(Vector3(0, 0.73, 0.245), Vector3(1.56, 0.025, 0.025), gold)
	_add_pack_bar(Vector3(0, -0.73, 0.245), Vector3(1.56, 0.025, 0.025), gold)

	var crest := MeshInstance3D.new()
	var crest_mesh := CylinderMesh.new()
	crest_mesh.top_radius = 0.42
	crest_mesh.bottom_radius = 0.42
	crest_mesh.height = 0.055
	crest.mesh = crest_mesh
	crest.rotation_degrees.x = 90
	crest.position = Vector3(0, 0.05, 0.29)
	var crest_mat := StandardMaterial3D.new()
	crest_mat.albedo_color = Color("#d5a83f")
	crest_mat.metallic = 0.82
	crest_mat.roughness = 0.2
	crest.material_override = crest_mat
	pack.add_child(crest)

	var crest_inner := MeshInstance3D.new()
	var inner_mesh := CylinderMesh.new()
	inner_mesh.top_radius = 0.34
	inner_mesh.bottom_radius = 0.34
	inner_mesh.height = 0.06
	crest_inner.mesh = inner_mesh
	crest_inner.rotation_degrees.x = 90
	crest_inner.position = Vector3(0, 0.05, 0.34)
	var inner_mat := StandardMaterial3D.new()
	inner_mat.albedo_color = Color("#153653")
	inner_mat.metallic = 0.65
	crest_inner.material_override = inner_mat
	pack.add_child(crest_inner)

	var crest_text := Label3D.new()
	crest_text.text = "T"
	crest_text.font_size = 128
	crest_text.pixel_size = 0.006
	crest_text.modulate = GOLD
	crest_text.position = Vector3(0, -0.13, 0.39)
	pack.add_child(crest_text)

	var title := Label3D.new()
	title.text = "TOTTIFC"
	title.font_size = 42
	title.pixel_size = 0.006
	title.modulate = Color("#f5e5b7")
	title.position = Vector3(0, -0.72, 0.27)
	pack.add_child(title)

	pack_lid = MeshInstance3D.new()
	var lid_mesh := BoxMesh.new()
	lid_mesh.size = Vector3(1.96, 0.16, 0.48)
	pack_lid.mesh = lid_mesh
	pack_lid.position = Vector3(0, 1.3, 0)
	pack_lid.material_override = gold
	pack.add_child(pack_lid)

func _add_pack_bar(pos: Vector3, dimensions: Vector3, material: Material) -> void:
	var bar := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	bar.mesh = mesh
	bar.position = pos
	bar.material_override = material
	pack.add_child(bar)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var ui := Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(ui)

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
	status_label.text = "ОТКРЫВАЕМ ПАК..."
	if is_instance_valid(pack) and not pack_opening:
		pack_opening = true
		var tween := create_tween()
		tween.tween_property(pack, "scale", Vector3(1.12, 1.12, 1.12), 0.18)
		tween.parallel().tween_property(pack, "rotation:y", deg_to_rad(14), 0.18)
		tween.tween_property(pack, "rotation:y", deg_to_rad(-12), 0.2)
		tween.tween_property(pack, "rotation:y", 0.0, 0.18)
		if is_instance_valid(pack_lid):
			tween.parallel().tween_property(pack_lid, "position:y", 1.8, 0.28)
			tween.parallel().tween_property(pack_lid, "rotation:x", deg_to_rad(-55), 0.28)
		tween.tween_property(pack, "scale", Vector3.ONE, 0.2)
		tween.tween_callback(func():
			if is_instance_valid(pack_lid):
				pack_lid.position.y = 1.3
				pack_lid.rotation = Vector3.ZERO
			pack_opening = false
			status_label.text = "ПАК ОТКРЫТ · КАРТОЧКИ СКОРО ПОЯВЯТСЯ"
		)

func _on_collection_pressed() -> void:
	status_label.text = "КОЛЛЕКЦИЯ БУДЕТ ПЕРЕНЕСЕНА СЛЕДУЮЩЕЙ"

func _on_market_pressed() -> void:
	status_label.text = "РЫНОК БУДЕТ ПОДКЛЮЧЁН К SUPABASE"
