extends Node3D

const GOLD := Color("#e6b84e")
const NAVY := Color("#081321")
const PANEL := Color("#142236")
const MUTED := Color("#9aacc0")
const TEXT := Color("#f3f0e8")
const SAVE_PATH := "user://tottifc_save.cfg"

var players: Array = []
var save_data: Dictionary = {}
var pack: Node3D
var pack_lid: MeshInstance3D
var pack_opening := false
var ui_root: Control
var body: VBoxContainer
var top_coins: Label
var current_screen := "home"
var last_player: Dictionary = {}
var match_score := [0, 0]
var match_turn := 0
var memory_deck: Array = []
var memory_open: Array = []
var memory_locked := false
var memory_pairs := 0
var memory_moves := 0
var memory_seconds := 0
var penalty_shots := 0
var penalty_goals := 0
var memory_timer: Timer

const NAV_ITEMS := [
	["home", "ГЛАВНАЯ"], ["store", "МАГАЗИН"], ["club", "КОЛЛЕКЦИЯ"],
	["squad", "СОСТАВ"], ["match", "МАТЧ"], ["minigames", "МИНИ-ИГРЫ"],
	["market", "РЫНОК"], ["achievements", "ДОСТИЖЕНИЯ"], ["database", "БАЗА"],
	["profile", "ПРОФИЛЬ"], ["friends", "ДРУЗЬЯ"], ["news", "НОВОСТИ"]
]

func _ready() -> void:
	randomize()
	_load_players()
	_load_save()
	_build_world()
	_build_pack()
	_build_ui()
	_show_screen("home")

func _load_players() -> void:
	var file := FileAccess.open("res://data/players.json", FileAccess.READ)
	if file:
		var parsed = JSON.parse_string(file.get_as_text())
		if parsed is Array:
			players = parsed
	if players.is_empty():
		push_error("Player database could not be loaded.")

func _load_save() -> void:
	var cfg := ConfigFile.new()
	var err := cfg.load(SAVE_PATH)
	if err == OK:
		save_data = cfg.get_value("save", "data", {})
	if save_data.is_empty():
		save_data = {"coins": 1000, "packs": 0, "cards": [], "squad": [], "daily_reward": "", "daily_login": {"date": "", "streak": 0}, "daily_quests": {}, "achievements": {}, "match_history": [], "ranked_rating": 1000}
	for key in ["cards", "squad", "match_history"]:
		if not save_data.has(key) or not save_data[key] is Array:
			save_data[key] = []
	if not save_data.has("coins"):
		save_data.coins = 1000
	if not save_data.has("packs"):
		save_data.packs = 0

func _persist() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("save", "data", save_data)
	cfg.save(SAVE_PATH)
	if is_instance_valid(top_coins):
		top_coins.text = str(int(save_data.get("coins", 0))) + " FC"

func _process(delta: float) -> void:
	if is_instance_valid(pack) and pack.visible and not pack_opening:
		pack.rotation.y += delta * 0.34
		pack.rotation.x = sin(Time.get_ticks_msec() * 0.00055) * 0.04

func _build_world() -> void:
	var camera := Camera3D.new()
	camera.position = Vector3(0, 0.15, 8.2)
	camera.look_at(Vector3.ZERO)
	add_child(camera)
	camera.make_current()
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, -25, 0)
	sun.light_energy = 1.65
	add_child(sun)
	var fill := OmniLight3D.new()
	fill.position = Vector3(-3, 2, 4)
	fill.light_color = Color("#47749b")
	fill.light_energy = 0.85
	fill.omni_range = 10.0
	add_child(fill)
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = NAVY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#53647b")
	env.ambient_light_energy = 0.5
	world.environment = env
	add_child(world)

func _build_pack() -> void:
	pack = Node3D.new()
	pack.position = Vector3(0, 0.2, 0)
	add_child(pack)
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(1.9, 2.5, 0.42)
	var shell := MeshInstance3D.new()
	shell.mesh = body_mesh
	var shell_mat := StandardMaterial3D.new()
	shell_mat.albedo_color = Color("#153c5d")
	shell_mat.metallic = 0.72
	shell_mat.roughness = 0.24
	shell.material_override = shell_mat
	pack.add_child(shell)
	var face := MeshInstance3D.new()
	var face_mesh := BoxMesh.new()
	face_mesh.size = Vector3(1.68, 2.28, 0.035)
	face.mesh = face_mesh
	face.position.z = 0.23
	var face_mat := StandardMaterial3D.new()
	face_mat.albedo_color = Color("#0d2944")
	face_mat.metallic = 0.5
	face_mat.roughness = 0.26
	face.material_override = face_mat
	pack.add_child(face)
	var gold := StandardMaterial3D.new()
	gold.albedo_color = GOLD
	gold.metallic = 0.85
	gold.roughness = 0.18
	for x in [-0.81, 0.81]:
		_add_pack_bar(Vector3(x, 0, 0.26), Vector3(0.035, 2.18, 0.035), gold)
	for y in [-1.09, 1.09]:
		_add_pack_bar(Vector3(0, y, 0.26), Vector3(1.64, 0.035, 0.035), gold)
	var crest := MeshInstance3D.new()
	var crest_mesh := CylinderMesh.new()
	crest_mesh.top_radius = 0.43
	crest_mesh.bottom_radius = 0.43
	crest_mesh.height = 0.06
	crest.mesh = crest_mesh
	crest.rotation_degrees.x = 90
	crest.position = Vector3(0, 0.15, 0.31)
	crest.material_override = gold
	pack.add_child(crest)
	var letter := Label3D.new()
	letter.text = "T"
	letter.font_size = 128
	letter.pixel_size = 0.006
	letter.modulate = Color("#102b45")
	letter.position = Vector3(0, 0.03, 0.37)
	pack.add_child(letter)
	var title := Label3D.new()
	title.text = "TOTTIFC"
	title.font_size = 38
	title.pixel_size = 0.006
	title.modulate = Color("#f5e5b7")
	title.position = Vector3(0, -0.78, 0.29)
	pack.add_child(title)
	pack_lid = MeshInstance3D.new()
	var lid_mesh := BoxMesh.new()
	lid_mesh.size = Vector3(2.0, 0.17, 0.52)
	pack_lid.mesh = lid_mesh
	pack_lid.position = Vector3(0, 1.34, 0)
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
	ui_root = Control.new()
	ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(ui_root)
	var background := ColorRect.new()
	background.color = Color(0.02, 0.035, 0.06, 0.28)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_root.add_child(background)
	var header := HBoxContainer.new()
	header.position = Vector2(22, 30)
	header.size = Vector2(676, 70)
	ui_root.add_child(header)
	var brand := _label("TOTTIFC", 30, GOLD)
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(brand)
	top_coins = _label(str(int(save_data.get("coins", 0))) + " FC", 22, TEXT)
	top_coins.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	header.add_child(top_coins)
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(12, 108)
	scroll.size = Vector2(696, 100)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	ui_root.add_child(scroll)
	var nav := HBoxContainer.new()
	nav.add_theme_constant_override("separation", 8)
	scroll.add_child(nav)
	for item in NAV_ITEMS:
		var tab := Button.new()
		tab.text = item[1]
		tab.custom_minimum_size = Vector2(125, 58)
		tab.add_theme_font_size_override("font_size", 15)
		_style_button(tab, false)
		tab.pressed.connect(_show_screen.bind(item[0]))
		nav.add_child(tab)
	var content_scroll := ScrollContainer.new()
	content_scroll.position = Vector2(14, 220)
	content_scroll.size = Vector2(692, 1020)
	content_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	ui_root.add_child(content_scroll)
	body = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 14)
	content_scroll.add_child(body)

func _label(value: String, size: int = 18, color: Color = TEXT) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label

func _style_button(button: Button, primary: bool) -> void:
	button.add_theme_font_size_override("font_size", 18)
	button.add_theme_color_override("font_color", Color("#101722") if primary else TEXT)
	var style := StyleBoxFlat.new()
	style.bg_color = GOLD if primary else PANEL
	style.border_color = Color("#f5d783") if primary else Color("#38506b")
	style.set_border_width_all(2)
	style.corner_radius_top_left = 12
	style.corner_radius_top_right = 12
	style.corner_radius_bottom_left = 12
	style.corner_radius_bottom_right = 12
	style.shadow_color = Color(0, 0, 0, 0.45)
	style.shadow_size = 8
	style.shadow_offset = Vector2(0, 5)
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_stylebox_override("hover", style)
	button.add_theme_stylebox_override("pressed", style)

func _button(parent: Control, title: String, action: Callable, primary := false, height := 58) -> Button:
	var button := Button.new()
	button.text = title
	button.custom_minimum_size = Vector2(0, height)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_button(button, primary)
	button.pressed.connect(action)
	parent.add_child(button)
	return button

func _heading(title: String, subtitle := "") -> void:
	body.add_child(_label(title, 28, GOLD))
	if subtitle != "":
		body.add_child(_label(subtitle, 15, MUTED))

func _panel(title: String, description := "") -> VBoxContainer:
	var panel := VBoxContainer.new()
	panel.add_theme_constant_override("separation", 10)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.055, 0.10, 0.16, 0.78)
	style.border_color = Color("#344b64")
	style.set_border_width_all(1)
	style.corner_radius_top_left = 14
	style.corner_radius_top_right = 14
	style.corner_radius_bottom_left = 14
	style.corner_radius_bottom_right = 14
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	var wrapper := PanelContainer.new()
	wrapper.add_theme_stylebox_override("panel", style)
	wrapper.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wrapper.add_child(panel)
	body.add_child(wrapper)
	panel.add_child(_label(title, 20, GOLD))
	if description != "":
		panel.add_child(_label(description, 14, MUTED))
	return panel

func _show_screen(screen: String) -> void:
	current_screen = screen
	pack.visible = screen == "home" or screen == "store"
	for child in body.get_children():
		child.queue_free()
	match screen:
		"home": _screen_home()
		"store": _screen_store()
		"club": _screen_club()
		"squad": _screen_squad()
		"match": _screen_match()
		"minigames": _screen_minigames()
		"market": _screen_market()
		"achievements": _screen_achievements()
		"database": _screen_database()
		"profile": _screen_profile()
		"friends": _screen_friends()
		"news": _screen_news()

func _screen_home() -> void:
	_heading("ТВОЯ ФУТБОЛЬНАЯ ВСЕЛЕННАЯ", "Старая игра переносится в Godot по модулям. Прогресс хранится на этом устройстве.")
	var stats := _panel("МОЙ КЛУБ", "Монеты: %s FC   ·   Карточки: %s   ·   Наборы: %s" % [save_data.coins, save_data.cards.size(), save_data.packs])
	_button(stats, "ОТКРЫТЬ МАГАЗИН", _show_screen.bind("store"), true)
	_button(stats, "МОЯ КОЛЛЕКЦИЯ", _show_screen.bind("club"))
	_button(stats, "СОБРАТЬ СОСТАВ", _show_screen.bind("squad"))
	var daily := _panel("ЕЖЕДНЕВНЫЙ ВХОД", "Серия: %s / 7. На седьмой день — Totti Ultimate Edition." % int(save_data.get("daily_login", {}).get("streak", 0)))
	_button(daily, "ЗАБРАТЬ НАГРАДУ", _claim_daily_login, true)
	var modes := _panel("ИГРОВЫЕ РЕЖИМЫ", "Матчи, пенальти и «Найди пару».")
	_button(modes, "МАТЧ", _show_screen.bind("match"))
	_button(modes, "МИНИ-ИГРЫ", _show_screen.bind("minigames"))

func _screen_store() -> void:
	_heading("МАГАЗИН НАБОРОВ", "Ultimate Player Pack · один футболист · 100 FC")
	var info := _panel("ULTIMATE PLAYER PACK", "Шансы редкости: Common 47,7% · Rare 35% · Elite 12% · Legendary 4% · Icon 1% · Ultimate 0,2% · Limited 0,1%.")
	info.add_child(_label("Одна карточка за открытие. Рейтинг берётся из базы игроков.", 14, MUTED))
	_button(info, "ОТКРЫТЬ НАБОР · 100 FC", _open_pack, true, 72)
	_button(info, "ЕЖЕДНЕВНЫЕ 100 FC", _claim_daily_coins)
	if not last_player.is_empty():
		_add_player_card(info, last_player, "ПОСЛЕДНИЙ ВЫПАВШИЙ ИГРОК")
	elif not save_data.cards.is_empty():
		_add_player_card(info, save_data.cards.back(), "ПОСЛЕДНИЙ ИГРОК В КОЛЛЕКЦИИ")

func _rarity_roll() -> String:
	var roll := randf() * 100.0
	if roll < 0.1: return "Limited"
	if roll < 0.3: return "Ultimate"
	if roll < 1.3: return "Icon"
	if roll < 5.3: return "Legendary"
	if roll < 17.3: return "Elite"
	if roll < 52.3: return "Rare"
	return "Common"

func _draw_player() -> Dictionary:
	var rarity := _rarity_roll()
	var pool: Array = []
	for player in players:
		if String(player.get("rarity", "Common")) == rarity:
			pool.append(player)
	if pool.is_empty():
		for player in players:
			if String(player.get("rarity", "Common")) == "Common":
				pool.append(player)
	if pool.is_empty():
		pool = players
	var chosen: Dictionary = pool[randi_range(0, pool.size() - 1)].duplicate(true)
	chosen["rarity"] = rarity
	chosen["baseOvr"] = int(chosen.get("ovr", 0))
	chosen["upgrades"] = 0
	return chosen

func _open_pack() -> void:
	if pack_opening:
		return
	if int(save_data.coins) < 100:
		_notice("Недостаточно монет. Нужно 100 FC.")
		return
	pack_opening = true
	save_data.coins = int(save_data.coins) - 100
	var player := _draw_player()
	save_data.cards.append(player)
	save_data.packs = int(save_data.packs) + 1
	_track_daily("pack")
	_track_stat("packs", 1)
	last_player = player
	_persist()
	var tween := create_tween()
	tween.tween_property(pack, "scale", Vector3(1.16, 1.16, 1.16), 0.18)
	tween.parallel().tween_property(pack, "rotation:y", deg_to_rad(15), 0.18)
	tween.tween_property(pack, "rotation:y", deg_to_rad(-12), 0.18)
	tween.parallel().tween_property(pack_lid, "position:y", 1.85, 0.25)
	tween.parallel().tween_property(pack_lid, "rotation:x", deg_to_rad(-55), 0.25)
	tween.tween_callback(func():
		pack_opening = false
		_show_screen("store")
		_notice("Выпал %s · %s · OVR %s" % [player.name, player.rarity, player.ovr])
	)
	# Reset the lid after the reveal so the next opening is ready.
	tween.tween_interval(0.8)
	tween.tween_callback(func():
		pack_lid.position = Vector3(0, 1.34, 0)
		pack_lid.rotation = Vector3.ZERO
		pack.scale = Vector3.ONE
	)

func _claim_daily_coins() -> void:
	var today := Time.get_date_string_from_system()
	if String(save_data.get("daily_reward", "")) == today:
		_notice("Ежедневные 100 FC уже получены.")
		return
	save_data.daily_reward = today
	save_data.coins = int(save_data.coins) + 100
	_persist()
	_show_screen("store")
	_notice("Получено 100 FC.")

func _claim_daily_login() -> void:
	var today := Time.get_date_string_from_system()
	var state: Dictionary = save_data.get("daily_login", {"date": "", "streak": 0})
	if String(state.get("date", "")) == today:
		_notice("Награда за сегодня уже получена.")
		return
	var yesterday := Time.get_unix_time_from_system() - 86400
	var yesterday_key := Time.get_datetime_string_from_unix_time(yesterday).substr(0, 10)
	var streak := int(state.get("streak", 0))
	if String(state.get("date", "")) != yesterday_key:
		streak = 0
	streak = mini(streak + 1, 7)
	state.date = today
	state.streak = streak
	save_data.daily_login = state
	if streak == 7 and not bool(save_data.get("totti_login_claimed", false)):
		var totti: Dictionary = {}
		for p in players:
			if p.get("id", "") == "francesco-totti-limited":
				totti = p.duplicate(true)
				break
		if not totti.is_empty():
			totti.rarity = "Ultimate"
			totti.edition = "TOTTI ULTIMATE EDITION"
			save_data.cards.append(totti)
			save_data.totti_login_claimed = true
			_notice("Серия 7 дней! Получена карточка Totti Ultimate Edition.")
	else:
		var rewards := [100, 150, 200, 250, 300, 400, 0]
		save_data.coins = int(save_data.coins) + int(rewards[streak - 1])
		_notice("День %s из 7. Награда получена." % streak)
	_persist()
	_show_screen("home")

func _screen_club() -> void:
	_heading("МОЯ КОЛЛЕКЦИЯ", "%s карточек в клубе." % save_data.cards.size())
	var controls := _panel("КАРТОЧКИ ИГРОКОВ", "Выбери футболиста, чтобы добавить его в состав или улучшить.")
	if save_data.cards.is_empty():
		controls.add_child(_label("Коллекция пока пуста. Открой первый набор в магазине.", 16, MUTED))
	else:
		for i in range(save_data.cards.size()):
			var card: Dictionary = save_data.cards[i]
			var row := HBoxContainer.new()
			row.add_child(_label("%s  ·  %s  ·  %s  ·  OVR %s" % [card.get("name", "Игрок"), card.get("pos", "?"), card.get("rarity", "Common"), card.get("ovr", 0)], 15, TEXT))
			row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			controls.add_child(row)
			_button(controls, "В СОСТАВ", _add_to_squad.bind(i))
			_button(controls, "УЛУЧШИТЬ · 150 FC", _upgrade_card.bind(i))
		var exchange := _panel("ОБМЕН ДУБЛИКАТОВ", "Три одинаковые карточки превращаются в одну улучшенную (+1 OVR).")
		_button(exchange, "ОБМЕНЯТЬ ДУБЛИКАТЫ", _exchange_duplicates, true)

func _add_to_squad(index: int) -> void:
	if index < 0 or index >= save_data.cards.size():
		return
	if save_data.squad.size() >= 11:
		_notice("В составе уже 11 игроков. Удали кого-нибудь.")
		return
	if save_data.squad.has(index):
		_notice("Этот игрок уже в составе.")
		return
	save_data.squad.append(index)
	if save_data.squad.size() == 11: _track_daily("squad")
	_persist()
	_show_screen("club")
	_notice("Игрок добавлен в состав.")

func _upgrade_card(index: int) -> void:
	if index < 0 or index >= save_data.cards.size():
		return
	if int(save_data.coins) < 150:
		_notice("Нужно 150 FC.")
		return
	var card: Dictionary = save_data.cards[index]
	if int(card.get("ovr", 0)) >= 99:
		_notice("У игрока максимальный OVR.")
		return
	save_data.coins = int(save_data.coins) - 150
	card.ovr = mini(99, int(card.ovr) + 1)
	card.upgrades = int(card.get("upgrades", 0)) + 1
	save_data.cards[index] = card
	_persist()
	_show_screen("club")
	_notice("Рейтинг игрока повышен.")

func _exchange_duplicates() -> void:
	var counts := {}
	for card in save_data.cards:
		var key := "%s|%s|%s|%s" % [card.get("name", ""), card.get("rarity", ""), card.get("ovr", 0), card.get("pos", "")]
		counts[key] = int(counts.get(key, 0)) + 1
	for key in counts.keys():
		if int(counts[key]) >= 3:
			var parts := String(key).split("|")
			var chosen_index := -1
			for i in range(save_data.cards.size()):
				var card: Dictionary = save_data.cards[i]
				if card.get("name", "") == parts[0] and card.get("rarity", "") == parts[1] and str(card.get("ovr", 0)) == parts[2] and card.get("pos", "") == parts[3]:
					chosen_index = i
					break
			if chosen_index >= 0:
				var chosen: Dictionary = save_data.cards[chosen_index].duplicate(true)
				if int(chosen.ovr) >= 99:
					continue
				var removed := 0
				for i in range(save_data.cards.size() - 1, -1, -1):
					var c: Dictionary = save_data.cards[i]
					if c.get("name", "") == parts[0] and c.get("rarity", "") == parts[1] and str(c.get("ovr", 0)) == parts[2] and c.get("pos", "") == parts[3] and removed < 3:
						if save_data.squad.has(i):
							_notice("Сначала убери дубликаты из состава.")
							return
						save_data.cards.remove_at(i)
						removed += 1
				chosen.ovr = mini(99, int(chosen.ovr) + 1)
				for stat in ["pac", "sho", "pas", "dri", "def", "phy"]:
					chosen.stats[stat] = mini(99, int(chosen.stats.get(stat, 0)) + 1)
				save_data.cards.append(chosen)
				_persist()
				_show_screen("club")
				_notice("Обмен выполнен: получена улучшенная карточка.")
				return
	_notice("Нет трёх одинаковых карточек для обмена.")

func _screen_squad() -> void:
	_heading("СОСТАВ КОМАНДЫ", "Собери стартовую одиннадцатку. Выбери расстановку и тактику.")
	var tactics := _panel("НАСТРОЙКИ", "Расстановка: %s · Тактика: %s" % [save_data.get("formation", "4-3-3"), save_data.get("tactic", "Баланс")])
	for formation in ["4-3-3", "4-4-2", "4-2-3-1", "3-5-2", "5-3-2"]:
		_button(tactics, formation, _set_formation.bind(formation))
	for tactic in ["Баланс", "Прессинг", "Контроль", "Контратака"]:
		_button(tactics, tactic, _set_tactic.bind(tactic))
	var panel := _panel("ТВОЯ ОДИННАДЦАТКА", "%s / 11 игроков" % save_data.squad.size())
	if save_data.squad.is_empty():
		panel.add_child(_label("Состав пуст. Добавляй игроков из коллекции.", 15, MUTED))
	for slot in range(save_data.squad.size()):
		var idx := int(save_data.squad[slot])
		if idx >= 0 and idx < save_data.cards.size():
			var card: Dictionary = save_data.cards[idx]
			_button(panel, "%s · OVR %s — УБРАТЬ" % [card.name, card.ovr], _remove_from_squad.bind(slot))
	_button(panel, "АВТОСБОР", _auto_squad, true)
	_button(panel, "ОЧИСТИТЬ СОСТАВ", _clear_squad)
	var avg := 0
	for idx in save_data.squad:
		if int(idx) < save_data.cards.size():
			avg += int(save_data.cards[int(idx)].get("ovr", 0))
	if save_data.squad.size() > 0:
		avg = roundi(float(avg) / save_data.squad.size())
	panel.add_child(_label("Средний рейтинг состава: %s" % (str(avg) if avg > 0 else "—"), 18, GOLD))

func _set_formation(value: String) -> void:
	save_data.formation = value
	_persist()
	_show_screen("squad")

func _set_tactic(value: String) -> void:
	save_data.tactic = value
	_persist()
	_show_screen("squad")

func _remove_from_squad(slot: int) -> void:
	if slot >= 0 and slot < save_data.squad.size():
		save_data.squad.remove_at(slot)
		_persist()
		_show_screen("squad")

func _clear_squad() -> void:
	save_data.squad.clear()
	_persist()
	_show_screen("squad")

func _auto_squad() -> void:
	save_data.squad.clear()
	var order := []
	for i in range(save_data.cards.size()):
		order.append(i)
	order.sort_custom(func(a, b): return int(save_data.cards[a].get("ovr", 0)) > int(save_data.cards[b].get("ovr", 0)))
	for i in range(mini(11, order.size())):
		save_data.squad.append(order[i])
	_persist()
	_show_screen("squad")

func _screen_match() -> void:
	_heading("МАТЧ", "Локальный матч против ИИ. Онлайн-режим подключим после переноса аккаунтов.")
	var panel := _panel("ТРЕНИРОВКА", "Состав: %s / 11 · Рейтинг: %s" % [save_data.squad.size(), save_data.get("ranked_rating", 1000)])
	_button(panel, "НАЧАТЬ МАТЧ", _start_match, true, 70)
	_button(panel, "ИСТОРИЯ МАТЧЕЙ", _show_match_history)
	_button(panel, "РЕЙТИНГ", _show_rank_info)

func _start_match() -> void:
	if save_data.squad.size() < 1:
		_notice("Сначала собери состав хотя бы из одного игрока.")
		return
	match_score = [0, 0]
	match_turn = 0
	for child in body.get_children():
		child.queue_free()
	_heading("МАТЧ НАЧАЛСЯ", "Восемь игровых эпизодов. Выбирай действие.")
	var score_panel := _panel("СЧЁТ", "0 : 0")
	_button(score_panel, "ЗАЩИТА: ПРЕССИНГ", _match_action.bind("press"))
	_button(score_panel, "ЗАЩИТА: ПЕРЕХВАТ", _match_action.bind("intercept"))
	_button(score_panel, "ЗАЩИТА: ПЕРЕКРЫТЬ ЗОНУ", _match_action.bind("cover"))
	_button(score_panel, "АТАКА: ПАС", _match_action.bind("pass"))
	_button(score_panel, "АТАКА: ДРИБЛИНГ", _match_action.bind("dribble"))
	_button(score_panel, "АТАКА: УДАР", _match_action.bind("shoot"))
	_button(score_panel, "ЗАВЕРШИТЬ МАТЧ", _finish_match)

func _match_action(action: String) -> void:
	match_turn += 1
	var chance := 0.48
	if action in ["cover", "shoot"]: chance = 0.42
	if action in ["intercept", "pass"]: chance = 0.58
	if randf() < chance:
		if action == "shoot":
			match_score[0] += 1
			_notice("ГОЛ! Точный удар.")
		else:
			_notice("Действие успешно.")
	else:
		if randf() < 0.28:
			match_score[1] += 1
		_notice("Соперник перехватил инициативу.")
	if match_turn >= 8:
		_finish_match()
	else:
		_show_match_turn()

func _show_match_turn() -> void:
	# Keep match screen compact and redraw score/action controls.
	for child in body.get_children():
		child.queue_free()
	_heading("МАТЧ · ЭПИЗОД %s / 8" % (match_turn + 1), "Счёт %s : %s" % [match_score[0], match_score[1]])
	var p := _panel("ВЫБЕРИ ДЕЙСТВИЕ", "Решение влияет на исход эпизода.")
	for pair in [["Прессинг", "press"], ["Перехват", "intercept"], ["Перекрыть зону", "cover"], ["Пас", "pass"], ["Дриблинг", "dribble"], ["Удар", "shoot"]]:
		_button(p, pair[0], _match_action.bind(pair[1]))

func _finish_match() -> void:
	var result := "ПОБЕДА" if match_score[0] > match_score[1] else ("НИЧЬЯ" if match_score[0] == match_score[1] else "ПОРАЖЕНИЕ")
	save_data.match_history.push_front({"date": Time.get_datetime_string_from_system(), "score": "%s:%s" % [match_score[0], match_score[1]], "result": result})
	if save_data.match_history.size() > 50:
		save_data.match_history.resize(50)
	_track_stat("matches", 1)
	if result == "ПОБЕДА":
		save_data.coins = int(save_data.coins) + 50
		_track_stat("wins", 1)
	_persist()
	_show_screen("match")
	_notice("%s · %s:%s. За победу +50 FC." % [result, match_score[0], match_score[1]])

func _show_match_history() -> void:
	var p := _panel("ИСТОРИЯ МАТЧЕЙ", "Последние 50 результатов.")
	if save_data.match_history.is_empty():
		p.add_child(_label("Матчей пока нет.", 15, MUTED))
	for item in save_data.match_history:
		p.add_child(_label("%s · %s · %s" % [item.get("date", ""), item.get("result", ""), item.get("score", "")], 14, TEXT))

func _show_rank_info() -> void:
	_notice("Рейтинг и онлайн-очередь будут перенесены вместе с Supabase.")

func _screen_minigames() -> void:
	_heading("МИНИ-ИГРЫ", "Отдельные игровые режимы.")
	var p := _panel("ПЕНАЛЬТИ", "Серия из пяти ударов. Выбери направление.")
	_button(p, "ИГРАТЬ В ПЕНАЛЬТИ", _start_penalties, true)
	var m := _panel("НАЙДИ ПАРУ", "Открывай карточки и находи одинаковых футболистов.")
	_button(m, "НАЧАТЬ ИГРУ", _start_memory, true)

func _start_penalties() -> void:
	penalty_shots = 0
	penalty_goals = 0
	_render_penalties()

func _render_penalties() -> void:
	for child in body.get_children(): child.queue_free()
	_heading("ПЕНАЛЬТИ", "Пять ударов · выбери направление.")
	var p := _panel("СЧЁТ · %s / 5 УДАРОВ" % penalty_shots, "Забито: %s" % penalty_goals)
	if penalty_shots >= 5:
		var reward := penalty_goals * 20
		p.add_child(_label("Серия завершена. Награда: %s FC." % reward, 18, GOLD))
		_button(p, "ЗАБРАТЬ НАГРАДУ", _finish_penalties, true)
	else:
		for direction in ["ЛЕВЫЙ ВЕРХНИЙ", "ЦЕНТР", "ПРАВЫЙ ВЕРХНИЙ", "ЛЕВЫЙ НИЖНИЙ", "ПРАВЫЙ НИЖНИЙ"]:
			_button(p, direction, _penalty_shot.bind(direction))
	_button(p, "НАЗАД К МИНИ-ИГРАМ", _show_screen.bind("minigames"))

func _penalty_shot(direction: String) -> void:
	if penalty_shots >= 5: return
	penalty_shots += 1
	if randf() > 0.42:
		penalty_goals += 1
		_notice("ГОЛ! Удар в %s угол." % direction)
	else:
		_notice("Вратарь отбил удар.")
	_render_penalties()

func _finish_penalties() -> void:
	var reward := penalty_goals * 20
	save_data.coins = int(save_data.coins) + reward
	_track_stat("goals", penalty_goals)
	_persist()
	_show_screen("minigames")
	_notice("Серия завершена: %s из 5. Получено %s FC." % [penalty_goals, reward])

func _start_memory() -> void:
	memory_deck.clear()
	memory_open.clear()
	memory_pairs = 0
	memory_moves = 0
	memory_seconds = 0
	var unique := []
	var seen := {}
	for p in players:
		var name := String(p.get("name", ""))
		if not seen.has(name):
			seen[name] = true
			unique.append(p)
		if unique.size() == 8: break
	for i in range(unique.size()):
		memory_deck.append({"pair": i, "player": unique[i], "open": false, "matched": false})
		memory_deck.append({"pair": i, "player": unique[i], "open": false, "matched": false})
	memory_deck.shuffle()
	for child in body.get_children(): child.queue_free()
	_heading("НАЙДИ ПАРУ", "Найди 8 пар. Нажатие на две карточки считается одной попыткой.")
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	body.add_child(grid)
	for i in range(memory_deck.size()):
		_button(grid, "?", _memory_flip.bind(i), false, 105)
	_button(body, "ЗАНОВО", _start_memory)

func _memory_flip(index: int) -> void:
	if memory_locked or index < 0 or index >= memory_deck.size(): return
	if memory_deck[index].matched or memory_deck[index].open: return
	memory_deck[index].open = true
	memory_open.append(index)
	memory_moves += 1 if memory_open.size() == 2 else 0
	if memory_open.size() == 2:
		memory_locked = true
		var a := memory_open[0]
		var b := memory_open[1]
		if memory_deck[a].pair == memory_deck[b].pair:
			memory_deck[a].matched = true
			memory_deck[b].matched = true
			memory_pairs += 1
			memory_open.clear()
			memory_locked = false
			if memory_pairs == 8:
				save_data.coins = int(save_data.coins) + 100
				_persist()
				_notice("Все пары найдены! +100 FC.")
				_show_screen("minigames")
				return
		else:
			memory_deck[a].open = false
			memory_deck[b].open = false
			memory_open.clear()
			memory_locked = false
	for child in body.get_children(): child.queue_free()
	_heading("НАЙДИ ПАРУ", "Найдено пар: %s / 8 · Попыток: %s" % [memory_pairs, memory_moves])
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	body.add_child(grid)
	for i in range(memory_deck.size()):
		var card: Dictionary = memory_deck[i]
		var text := "✓" if card.matched else (String(card.player.name) if card.open else "?")
		_button(grid, text, _memory_flip.bind(i), card.matched, 105)
	_button(body, "ВЫЙТИ", _show_screen.bind("minigames"))

func _screen_market() -> void:
	_heading("РЫНОК ИГРОКОВ", "Переносим серверную торговлю и историю сделок из старой версии.")
	var p := _panel("МОИ КАРТОЧКИ", "Выставление, покупка, комиссия 5% и возврат карточки будут подключены к Supabase.")
	p.add_child(_label("Сейчас локальный прототип не создаёт фиктивные объявления и не списывает монеты за чужие карточки.", 14, MUTED))
	_button(p, "МОЯ КОЛЛЕКЦИЯ", _show_screen.bind("club"))

func _screen_achievements() -> void:
	_heading("ДОСТИЖЕНИЯ", "Ежедневные задания обновляются каждый день. Постоянные остаются навсегда.")
	var daily := _panel("ВРЕМЕННЫЕ · СЕГОДНЯ", "Награды выдаются за выполнение заданий.")
	var qstate: Dictionary = _ensure_daily_quests()
	var quests := [{"id":"pack","title":"Открой 1 набор","target":1,"reward":50},{"id":"match","title":"Сыграй 1 матч","target":1,"reward":50},{"id":"squad","title":"Собери полный состав","target":1,"reward":100}]
	var all_done := true
	for q in quests:
		var progress := int(qstate.progress.get(q.id, 0))
		var claimed := bool(qstate.claimed.get(q.id, false))
		if progress < q.target: all_done = false
		var line := "%s · %s/%s · %s FC" % [q.title, progress, q.target, q.reward]
		_button(daily, line + (" · ПОЛУЧЕНО" if claimed else (" · ЗАБРАТЬ" if progress >= q.target else "")), _claim_daily_quest.bind(q.id, q.reward), progress >= q.target and not claimed)
	if all_done and not bool(qstate.get("bonus_claimed", false)):
		_button(daily, "БОНУС ЗА ВСЕ ЗАДАНИЯ · +200 FC", _claim_daily_bonus, true)
	var permanent := _panel("ПОСТОЯННЫЕ ДОСТИЖЕНИЯ", "Статистика сохраняется на устройстве.")
	var stats: Dictionary = save_data.get("stats", {"matches":0,"wins":0,"goals":0,"packs":0})
	for achievement in [{"id":"matches10","stat":"matches","target":10,"reward":150,"title":"10 матчей"},{"id":"matches50","stat":"matches","target":50,"reward":500,"title":"50 матчей"},{"id":"wins10","stat":"wins","target":10,"reward":250,"title":"10 побед"},{"id":"wins50","stat":"wins","target":50,"reward":1000,"title":"50 побед"},{"id":"goals50","stat":"goals","target":50,"reward":250,"title":"50 голов"},{"id":"goals250","stat":"goals","target":250,"reward":1000,"title":"250 голов"},{"id":"packs10","stat":"packs","target":10,"reward":200,"title":"10 наборов"},{"id":"packs50","stat":"packs","target":50,"reward":750,"title":"50 наборов"}]:
		var progress := int(stats.get(achievement.stat, 0))
		var claimed := bool(save_data.get("permanent_claimed", {}).get(achievement.id, false))
		var ready := progress >= achievement.target and not claimed
		_button(permanent, "%s · %s/%s · %s FC%s" % [achievement.title, progress, achievement.target, achievement.reward, " · ПОЛУЧЕНО" if claimed else ""], _claim_permanent.bind(achievement.id, achievement.stat, achievement.target, achievement.reward), ready)

func _ensure_daily_quests() -> Dictionary:
	var today := Time.get_date_string_from_system()
	var state: Dictionary = save_data.get("daily_quests", {})
	if String(state.get("date", "")) != today:
		state = {"date": today, "progress": {}, "claimed": {}, "bonus_claimed": false}
	if not state.has("progress"): state.progress = {}
	if not state.has("claimed"): state.claimed = {}
	save_data.daily_quests = state
	return state

func _track_daily(quest_id: String) -> void:
	var state := _ensure_daily_quests()
	state.progress[quest_id] = mini(1, int(state.progress.get(quest_id, 0)) + 1)
	save_data.daily_quests = state
	_persist()

func _track_stat(stat: String, amount: int) -> void:
	var stats: Dictionary = save_data.get("stats", {"matches":0,"wins":0,"goals":0,"packs":0})
	stats[stat] = int(stats.get(stat, 0)) + amount
	save_data.stats = stats

func _claim_daily_quest(quest_id: String, reward: int) -> void:
	var state := _ensure_daily_quests()
	if int(state.progress.get(quest_id, 0)) < 1 or bool(state.claimed.get(quest_id, false)):
		_notice("Задание ещё не выполнено или награда уже получена.")
		return
	state.claimed[quest_id] = true
	save_data.coins = int(save_data.coins) + reward
	_persist()
	_show_screen("achievements")
	_notice("Получено %s FC." % reward)

func _claim_daily_bonus() -> void:
	var state := _ensure_daily_quests()
	if bool(state.get("bonus_claimed", false)):
		return
	for id in ["pack", "match", "squad"]:
		if int(state.progress.get(id, 0)) < 1:
			_notice("Сначала выполни все ежедневные задания.")
			return
	state.bonus_claimed = true
	save_data.coins = int(save_data.coins) + 200
	_persist()
	_show_screen("achievements")
	_notice("Бонус получен: +200 FC.")

func _claim_permanent(id: String, stat: String, target: int, reward: int) -> void:
	var stats: Dictionary = save_data.get("stats", {})
	var claimed: Dictionary = save_data.get("permanent_claimed", {})
	if int(stats.get(stat, 0)) < target or bool(claimed.get(id, false)):
		return
	claimed[id] = true
	save_data.permanent_claimed = claimed
	save_data.coins = int(save_data.coins) + reward
	_persist()
	_show_screen("achievements")
	_notice("Награда за достижение: +%s FC." % reward)

func _screen_database() -> void:
	_heading("БАЗА ИГРОКОВ", "%s футболистов в исходной базе TOTTIFC." % players.size())
	for p in players:
		_add_player_card(body, p, "")

func _add_player_card(parent: Control, player: Dictionary, prefix: String) -> void:
	var panel := VBoxContainer.new()
	panel.add_theme_constant_override("separation", 4)
	var wrapper := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#142338")
	style.border_color = GOLD if player.get("rarity", "") in ["Legendary", "Icon", "Ultimate", "Limited"] else Color("#344b64")
	style.set_border_width_all(1)
	style.corner_radius_top_left = 10
	style.corner_radius_top_right = 10
	style.corner_radius_bottom_left = 10
	style.corner_radius_bottom_right = 10
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	wrapper.add_theme_stylebox_override("panel", style)
	wrapper.add_child(panel)
	parent.add_child(wrapper)
	if prefix != "": panel.add_child(_label(prefix, 12, GOLD))
	panel.add_child(_label("%s  ·  OVR %s" % [player.get("name", "Игрок"), player.get("ovr", 0)], 18, TEXT))
	panel.add_child(_label("%s · %s · %s · %s" % [player.get("pos", ""), player.get("club", ""), player.get("nation", ""), player.get("rarity", "")], 13, MUTED))

func _screen_profile() -> void:
	_heading("ПРОФИЛЬ ИГРОКА", "Локальный профиль на устройстве.")
	var p := _panel("TOTTIFC PLAYER", "Игрок · %s FC · %s карточек" % [save_data.coins, save_data.cards.size()])
	p.add_child(_label("Рейтинг: %s · Матчей: %s" % [save_data.get("ranked_rating", 1000), save_data.match_history.size()], 16, TEXT))
	_button(p, "ЕЖЕДНЕВНЫЙ ВХОД", _claim_daily_login, true)
	_button(p, "ПРОМОКОДЫ", _show_promo_info)

func _show_promo_info() -> void:
	_notice("Промокоды подключим через защищённый RPC Supabase. Локально коды не активируются.")

func _screen_friends() -> void:
	_heading("ДРУЗЬЯ", "Список друзей и приглашения в матч.")
	var p := _panel("ОНЛАЙН-ДРУЗЬЯ", "Для безопасного переноса нужны авторизация Supabase, friend requests и realtime-каналы.")
	p.add_child(_label("Старые аккаунты и список друзей не изменяются. Подключение будет добавлено отдельным этапом.", 14, MUTED))

func _screen_news() -> void:
	_heading("НОВОСТИ", "Новости и обновления TOTTIFC.")
	var p := _panel("ПЕРЕНОС ПРОЕКТА", "Сейчас Godot-версия работает отдельно от старой браузерной игры. Старый сайт и данные не затронуты.")
	p.add_child(_label("Следующие этапы: облачные аккаунты и сохранения, серверный рынок, онлайн-матчи, рейтинги и друзья.", 14, MUTED))

func _notice(message: String) -> void:
	var dialog := AcceptDialog.new()
	dialog.dialog_text = message
	dialog.title = "TOTTIFC"
	ui_root.add_child(dialog)
	dialog.popup_centered(Vector2i(560, 220))

func _screen_unused() -> void:
	pass
