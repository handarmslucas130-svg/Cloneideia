extends Control

const TeamManager = preload("res://scripts/team/team_manager.gd")

@export var shop_button_path: NodePath
@export var settings_button_path: NodePath
@export var character_button_paths: Array[NodePath] = []

@export var shop_panel_path: NodePath
@export var settings_panel_path: NodePath
@export var character_panel_path: NodePath
@export var close_button_paths: Array[NodePath] = []

# Cada opção deve apontar para um TextureButton com sua imagem em Texture Normal.
@export var character_option_paths: Array[NodePath] = []

# Container (GridContainer/HBoxContainer) onde os perfis dos 50 personagens sao listados.
@export var character_profiles_container_path: NodePath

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


func _ready() -> void:
	_connect_button(shop_button_path, _open_shop)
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
	_update_xp()
	_update_moedas()

	var gacha_button := get_node_or_null("HUD/ShopPanel/GachaButton") as BaseButton
	if gacha_button:
		gacha_button.pressed.connect(_on_gacha_pressed)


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
		return
	var dir := DirAccess.open("res://assets/characters/profiles")
	if dir == null:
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
	for nome in arquivos:
		var caminho := "res://assets/characters/profiles/" + nome
		var textura := load(caminho) as Texture2D
		if textura == null:
			continue
		var botao := TextureButton.new()
		botao.custom_minimum_size = Vector2(80, 80)
		botao.ignore_texture_size = true
		botao.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_COVERED
		botao.texture_normal = textura
		botao.tooltip_text = nome.get_basename()
		_animate_button(botao)
		botao.pressed.connect(_select_character.bind(botao))
		container.add_child(botao)


func _select_character(option: TextureButton) -> void:
	var selected_texture: Texture2D = option.texture_normal
	if selected_texture == null:
		return

	for path in character_icon_paths:
		var icon := get_node_or_null(path) as TextureRect
		if icon:
			icon.texture = selected_texture

	# Adiciona o personagem selecionado ao time (max 4).
	var tm := TeamManager.new()
	var time: Array = get_meta("time", [])
	tm.time = time
	tm.adicionar(option.tooltip_text)
	set_meta("time", tm.time)

	# Fecha a janela após selecionar o personagem.
	_close_active_panel()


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
	var moedas := int(get_meta("moedas", 0)) if has_meta("moedas") else 0
	var label := get_node_or_null("HUD/ShopPanel/MoedasLabel") as Label
	if label:
		label.text = "Moedas: %d" % moedas


func _on_gacha_pressed() -> void:
	var texto := get_node_or_null("HUD/ShopPanel/Texto") as Label
	var dir := DirAccess.open("res://assets/characters/profiles")
	if dir == null:
		if texto:
			texto.text = "Gacha indisponível."
		return
	dir.list_dir_begin()
	var arquivos: Array[String] = []
	var arquivo := dir.get_next()
	while arquivo != "":
		if not dir.current_is_dir():
			var ext := arquivo.get_extension().to_lower()
			if ext == "jpg" or ext == "jpeg" or ext == "png":
				arquivos.append(arquivo)
		arquivo = dir.get_next()
	dir.list_dir_end()
	if arquivos.is_empty():
		if texto:
			texto.text = "Gacha indisponível."
		return
	var sorteado: String = arquivos[randi() % arquivos.size()]
	var nome_carta: String = sorteado.get_basename()
	var cartas: Array = get_meta("cartas", [])
	cartas.append(nome_carta)
	set_meta("cartas", cartas)
	if texto:
		texto.text = "Gacha: você tirou %s! (Total: %d)" % [nome_carta, cartas.size()]
