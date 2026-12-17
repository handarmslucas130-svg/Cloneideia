extends Control

@export var shop_button_path: NodePath
@export var collection_button_path: NodePath
@export var settings_button_path: NodePath
@export var character_button_paths: Array[NodePath] = []

@export var shop_panel_path: NodePath
@export var collection_panel_path: NodePath
@export var settings_panel_path: NodePath
@export var character_panel_path: NodePath
@export var close_button_paths: Array[NodePath] = []

# Cada opção deve apontar para um TextureButton com sua imagem em Texture Normal.
@export var character_option_paths: Array[NodePath] = []

# Container (GridContainer/HBoxContainer) onde os perfis dos 50 personagens sao listados.
@export var character_profiles_container_path: NodePath
@export var character_name_path: NodePath
@export var collection_container_path: NodePath
@export var gacha_result_container_path: NodePath
@export var shop_message_path: NodePath

# Aponte para os TextureRect dos retratos do HUD, como o ícone superior e o inferior.
@export var character_icon_paths: Array[NodePath] = []

# Barra de XP e rótulo de nível.
@export var xp_bar_path: NodePath
@export var level_label_path: NodePath
@export var xp_per_level: int = 100

var xp: int = 0
var level: int = 1

var active_panel: Control
var button_tweens: Dictionary = {}
var panel_tweens: Dictionary = {}
var gacha_system := GachaSystem.new()


func _ready() -> void:
	_configurar_mascara_retrato()
	var texto_personagem := get_node_or_null("HUD/CharacterPanel/Texto") as Control
	if texto_personagem:
		texto_personagem.hide()
	_connect_button(shop_button_path, _open_shop)
	_connect_button(collection_button_path, _open_collection)
	_connect_button(settings_button_path, _open_settings)

	for path in character_button_paths:
		_connect_button(path, _open_character_panel)

	for path in character_icon_paths:
		var icon := get_node_or_null(path) as Control
		if icon:
			icon.gui_input.connect(_on_character_icon_input.bind(icon))

	for path in close_button_paths:
		_connect_button(path, _close_active_panel)

	for path in [
		shop_panel_path,
		collection_panel_path,
		settings_panel_path,
		character_panel_path
	]:
		var panel := get_node_or_null(path) as Control
		if panel:
			panel.hide()

	for path in character_option_paths:
		var option := get_node_or_null(path) as TextureButton
		if option:
			_animate_button(option)
			option.pressed.connect(_select_character.bind(option))

	_carregar_perfis()
	GameSession.team_changed.connect(_refresh_team_controls)
	GameSession.active_character_changed.connect(_refresh_active_character)
	GameSession.wallet_changed.connect(_on_wallet_changed)
	GameSession.collection_changed.connect(_refresh_collection)
	_refresh_active_character(GameSession.get_active_character())
	_refresh_team_controls()
	_update_xp()
	_update_moedas()
	_refresh_collection()

	var gacha_button := get_node_or_null("HUD/ShopPanel/GachaButton") as BaseButton
	if gacha_button:
		gacha_button.pressed.connect(_on_gacha_pressed)
		gacha_button.text = "GACHA — 10 MOEDAS"


func _configurar_mascara_retrato() -> void:
	var portrait := get_node_or_null("HUD/AvatarBase/Portrait") as TextureRect
	if portrait == null:
		return
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;

void fragment() {
	vec4 color = texture(TEXTURE, UV) * COLOR;
	float radius = length(UV * 2.0 - 1.0);
	color.a *= 1.0 - smoothstep(0.94, 1.0, radius);
	COLOR = color;
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	portrait.material = material


func _connect_button(path: NodePath, action: Callable) -> void:
	var button := get_node_or_null(path) as BaseButton
	if button == null:
		return

	_animate_button(button)
	button.pressed.connect(action)


func _animate_button(button: Control) -> void:
	button.pivot_offset = button.size / 2.0
	button.mouse_entered.connect(
		_scale_button.bind(button, Vector2(1.07, 1.07), 0.12)
	)
	button.mouse_exited.connect(
		_scale_button.bind(button, Vector2.ONE, 0.12)
	)
	button.button_down.connect(
		_scale_button.bind(button, Vector2(0.94, 0.94), 0.07)
	)
	button.button_up.connect(
		_scale_button.bind(button, Vector2(1.05, 1.05), 0.10)
	)


func _scale_button(button: Control, target: Vector2, duration: float) -> void:
	button.pivot_offset = button.size / 2.0
	if button_tweens.has(button):
		var previous: Tween = button_tweens[button]
		if previous and previous.is_running():
			previous.kill()

	var tween := create_tween()
	button_tweens[button] = tween
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(button, "scale", target, duration)


func _open_shop() -> void:
	_toggle_panel(shop_panel_path)


func _open_collection() -> void:
	_refresh_collection()
	_toggle_panel(collection_panel_path)


func _open_settings() -> void:
	_toggle_panel(settings_panel_path)


func _open_character_panel() -> void:
	_toggle_panel(character_panel_path)


func _toggle_panel(path: NodePath) -> void:
	var panel := get_node_or_null(path) as Control
	if panel == null:
		return

	if active_panel == panel and panel.visible:
		_hide_panel(panel)
		active_panel = null
		return

	if active_panel and active_panel != panel:
		_hide_panel(active_panel)

	active_panel = panel
	panel.show()
	panel.pivot_offset = panel.size / 2.0
	panel.scale = Vector2(0.94, 0.94)
	panel.modulate.a = 0.0

	if panel_tweens.has(panel) and panel_tweens[panel].is_running():
		panel_tweens[panel].kill()
	var tween := create_tween()
	panel_tweens[panel] = tween
	tween.set_parallel(true)
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(panel, "scale", Vector2.ONE, 0.18)
	tween.tween_property(panel, "modulate:a", 1.0, 0.16)


func _hide_panel(panel: Control) -> void:
	if not is_instance_valid(panel):
		return

	if panel_tweens.has(panel) and panel_tweens[panel].is_running():
		panel_tweens[panel].kill()
	var tween := create_tween()
	panel_tweens[panel] = tween
	tween.set_parallel(true)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_IN)
	tween.tween_property(panel, "scale", Vector2(0.96, 0.96), 0.12)
	tween.tween_property(panel, "modulate:a", 0.0, 0.12)
	tween.chain().tween_callback(panel.hide)


func _close_active_panel() -> void:
	if active_panel:
		_hide_panel(active_panel)
		active_panel = null


func _carregar_perfis() -> void:
	var container := get_node_or_null(character_profiles_container_path) as Container
	if container == null:
		push_error("Container de perfis não encontrado: " + String(character_profiles_container_path))
		return
	var dir := DirAccess.open("res://assets/characters/profiles")
	if dir == null:
		push_error("Pasta de retratos não encontrada: res://assets/characters/profiles")
		return
	dir.list_dir_begin()
	var arquivo := dir.get_next()
	var arquivos: Array[String] = []
	while arquivo != "":
		if not dir.current_is_dir():
			var ext := arquivo.get_extension().to_lower()
			if ext == "jpg" or ext == "jpeg" or ext == "png":
				arquivos.append(arquivo)
		arquivo = dir.get_next()
	dir.list_dir_end()
	arquivos.sort()
	if arquivos.is_empty():
		push_error("Nenhum retrato encontrado em res://assets/characters/profiles")
		return

	for nome in arquivos:
		var caminho := "res://assets/characters/profiles/" + nome
		var textura := load(caminho) as Texture2D
		if textura == null:
			push_error("Não foi possível carregar o retrato: " + caminho)
			continue
		var botao := TextureButton.new()
		botao.custom_minimum_size = Vector2(92, 92)
		botao.ignore_texture_size = true
		botao.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_COVERED
		botao.texture_normal = textura
		botao.tooltip_text = nome.get_basename()
		botao.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_animate_button(botao)
		botao.pressed.connect(_select_character.bind(botao))

		var item := VBoxContainer.new()
		item.custom_minimum_size = Vector2(100, 160)
		item.add_theme_constant_override("separation", 3)
		item.add_child(botao)
		var rotulo := Label.new()
		rotulo.text = nome.get_basename().replace(" - ", "\n")
		rotulo.custom_minimum_size = Vector2(96, 30)
		rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rotulo.add_theme_font_size_override("font_size", 10)
		item.add_child(rotulo)
		var personagem_id := nome.get_basename()
		botao.set_meta("character_id", personagem_id)

		var team_button := Button.new()
		team_button.custom_minimum_size = Vector2(96, 26)
		team_button.add_theme_font_size_override("font_size", 10)
		team_button.pressed.connect(_toggle_team_member.bind(personagem_id))
		item.add_child(team_button)
		item.set_meta("character_id", personagem_id)
		item.set_meta("team_button", team_button)
		container.add_child(item)


func _select_character(option: TextureButton) -> void:
	var selected_texture: Texture2D = option.texture_normal
	if selected_texture == null:
		return

	var character_id := String(option.get_meta("character_id", ""))
	if not GameSession.select_character(character_id):
		_show_team_message("Equipe cheia. Remova um membro antes de selecionar outro.")
		return

	_show_team_message("")
	_close_active_panel()


func _toggle_team_member(character_id: String) -> void:
	var succeeded := false
	if GameSession.team_ids.has(character_id):
		if GameSession.team_ids.size() <= 1:
			_show_team_message("Mantenha ao menos um personagem na equipe.")
			return
		succeeded = GameSession.remove_from_team(character_id)
	else:
		succeeded = GameSession.add_to_team(character_id)

	if not succeeded:
		_show_team_message("Equipe cheia: o limite é 4 personagens.")
	else:
		_show_team_message("")
	_refresh_active_character(GameSession.get_active_character())
	_refresh_team_controls()


func _refresh_active_character(character: Dictionary) -> void:
	if character.is_empty():
		return
	var portrait := load(String(character.portrait_path)) as Texture2D
	for path in character_icon_paths:
		var icon := get_node_or_null(path) as TextureRect
		if icon:
			icon.texture = portrait

	var name_label := get_node_or_null(character_name_path) as Label
	if name_label:
		name_label.text = String(character.nome)

	var ability_icons := get_node_or_null("HUD/AbilityIcons")
	if ability_icons and ability_icons.has_method("set_class_name"):
		ability_icons.call("set_class_name", String(character.classe))


func _refresh_team_controls() -> void:
	var container := get_node_or_null(character_profiles_container_path) as Container
	if container == null:
		return
	for item in container.get_children():
		var character_id := String(item.get_meta("character_id", ""))
		var team_button := item.get_meta("team_button") as Button
		if team_button == null:
			continue
		var is_member: bool = GameSession.team_ids.has(character_id)
		team_button.text = "REMOVER" if is_member else "ADICIONAR"
		team_button.disabled = not is_member and GameSession.team_ids.size() >= GameSession.TEAM_LIMIT
		var portrait_button := item.get_child(0) as TextureButton
		portrait_button.modulate = Color("ffe6a3") if character_id == GameSession.active_character_id else Color.WHITE

	var summary := get_node_or_null("HUD/CharacterPanel/TeamSummary") as Label
	if summary:
		var names: Array[String] = []
		for character: Dictionary in GameSession.get_team():
			names.append(String(character.nome))
		var active_character: Dictionary = GameSession.get_active_character()
		var active_name := String(active_character.get("nome", "nenhum"))
		summary.text = "Ativo: %s | Equipe %d/%d — %s" % [
			active_name,
			GameSession.team_ids.size(),
			GameSession.TEAM_LIMIT,
			", ".join(names),
		]


func _show_team_message(message: String) -> void:
	var summary := get_node_or_null("HUD/CharacterPanel/TeamSummary") as Label
	if summary and not message.is_empty():
		summary.text = message


func add_xp(amount: int) -> void:
	xp += amount
	while xp >= xp_per_level and xp_per_level > 0:
		xp -= xp_per_level
		level += 1
	_update_xp()


func _update_xp() -> void:
	var bar := get_node_or_null(xp_bar_path) as Range
	if bar:
		bar.max_value = xp_per_level
		bar.value = xp
	var label := get_node_or_null(level_label_path) as Label
	if label:
		label.text = "Nível %d" % level


func _on_character_icon_input(event: InputEvent, _icon: Control) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_open_character_panel()


func _update_moedas() -> void:
	var moedas := GameSession.coins
	var label := get_node_or_null("HUD/ShopPanel/MoedasLabel") as Label
	if label:
		label.text = "Moedas: %d" % moedas


func _on_wallet_changed(_balance: int) -> void:
	_update_moedas()


func _on_gacha_pressed() -> void:
	var message := get_node_or_null(shop_message_path) as Label
	if GameSession.coins < 10:
		if message:
			message.text = "Moedas insuficientes. Cada carta custa 10 moedas."
		return

	if GameSession.roster.is_empty():
		if message:
			message.text = "Gacha indisponível: nenhum personagem carregado."
		return

	var profile: Dictionary = GameSession.roster[randi_range(0, GameSession.roster.size() - 1)]
	var card := gacha_system.generate_card(profile, GameSession.next_nft_id)
	if card.is_empty():
		if message:
			message.text = "Não foi possível gerar a carta. Tente novamente."
		return
	if not GameSession.purchase_nft(card, 10):
		if message:
			message.text = "Compra não realizada. Verifique seu saldo."
		return

	if message:
		message.text = "Carta adquirida! Confira os detalhes abaixo."
	_show_card_in_container(gacha_result_container_path, card, false)


func _refresh_collection() -> void:
	var container := get_node_or_null(collection_container_path) as Container
	if container == null:
		return
	for child in container.get_children():
		child.queue_free()

	var empty_label := get_node_or_null("HUD/CollectionPanel/Vazio") as Label
	if empty_label:
		empty_label.visible = GameSession.collection.is_empty()
	for card: Dictionary in GameSession.collection:
		_add_card_widget(container, card, true)


func _show_card_in_container(path: NodePath, card: Dictionary, compact: bool) -> void:
	var container := get_node_or_null(path) as Container
	if container == null:
		push_error("Container de exibição de carta não encontrado: " + String(path))
		return
	for child in container.get_children():
		child.queue_free()
	_add_card_widget(container, card, compact)


func _add_card_widget(container: Container, card: Dictionary, compact: bool) -> void:
	var card_panel := PanelContainer.new()
	card_panel.custom_minimum_size = Vector2(250, 0) if compact else Vector2(480, 0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.12, 0.10, 0.98)
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.border_color = _rarity_color(String(card.get("raridade", "")))
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	style.content_margin_left = 10
	style.content_margin_top = 10
	style.content_margin_right = 10
	style.content_margin_bottom = 10
	card_panel.add_theme_stylebox_override("panel", style)
	container.add_child(card_panel)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 6)
	card_panel.add_child(content)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	content.add_child(header)

	var portrait := TextureRect.new()
	portrait.custom_minimum_size = Vector2(88, 88)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var portrait_path := String(card.get("portrait_path", ""))
	if not portrait_path.is_empty() and ResourceLoader.exists(portrait_path):
		portrait.texture = load(portrait_path) as Texture2D
	header.add_child(portrait)

	var identity := VBoxContainer.new()
	identity.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(identity)
	var name_label := Label.new()
	name_label.text = String(card.get("nome", "Personagem"))
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.add_theme_font_size_override("font_size", 17)
	identity.add_child(name_label)
	var rarity_label := Label.new()
	rarity_label.text = "%s • Tier %s" % [
		String(card.get("raridade", "")).to_upper(),
		String(card.get("tier", "")),
	]
	rarity_label.add_theme_color_override("font_color", _rarity_color(String(card.get("raridade", ""))))
	rarity_label.add_theme_font_size_override("font_size", 13)
	identity.add_child(rarity_label)
	var class_label := Label.new()
	class_label.text = String(card.get("classe", ""))
	class_label.add_theme_font_size_override("font_size", 13)
	identity.add_child(class_label)

	var stats: Dictionary = card.get("status", {})
	var stats_label := Label.new()
	stats_label.text = "HP %d  |  MP %d  |  ATK %d/%d  |  DEF %d/%d\nINT %d  |  MAG %d  |  SOR %d  |  CRIT %.1f%%" % [
		int(stats.get("hp", 0)),
		int(stats.get("mp", 0)),
		int(stats.get("atk_fisico", 0)),
		int(stats.get("atk_magico_final", 0)),
		int(stats.get("def_fisica", 0)),
		int(stats.get("def_magica_final", 0)),
		int(stats.get("int", 0)),
		int(stats.get("mag", 0)),
		int(stats.get("sor", 0)),
		float(stats.get("crit", 0.0)),
	]
	stats_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stats_label.add_theme_font_size_override("font_size", 12)
	content.add_child(stats_label)

	var abilities_label := Label.new()
	var ability_names: Array[String] = []
	for ability: Dictionary in card.get("habilidades", []):
		ability_names.append(String(ability.get("nome", "Habilidade")))
	abilities_label.text = "HABILIDADES\n" + "\n".join(ability_names)
	abilities_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	abilities_label.add_theme_font_size_override("font_size", 12)
	content.add_child(abilities_label)
	if compact:
		var id_label := Label.new()
		id_label.text = "NFT #%d" % int(card.get("id", 0))
		id_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		id_label.add_theme_font_size_override("font_size", 10)
		content.add_child(id_label)


func _rarity_color(rarity: String) -> Color:
	match rarity.to_lower():
		"raro":
			return Color("67c8ff")
		"épico", "epico":
			return Color("c27bff")
		"lendário", "lendario":
			return Color("ffc857")
		"mítico", "mitico":
			return Color("ff6b73")
		_:
			return Color("d9c18b")
