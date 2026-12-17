extends Panel
## Painel de configurações: áudio, vídeo e aplicação.

var _master_slider: HSlider
var _music_slider: HSlider
var _sfx_slider: HSlider
var _fullscreen_check: CheckBox
var _vsync_check: CheckBox
var _status_label: Label
var _redeem_edit: LineEdit
var _redeem_status: Label

var _master_bus := AudioServer.get_bus_index("Master")


func _ready() -> void:
	# Evita duplicar se a cena já tiver filhos de UI.
	if get_node_or_null("ConfigVBox") != null:
		return
	_montar_ui()
	_carregar_valores()


func _montar_ui() -> void:
	var vbox := VBoxContainer.new()
	vbox.name = "ConfigVBox"
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 16
	vbox.offset_top = 60
	vbox.offset_right = -16
	vbox.offset_bottom = -60
	add_child(vbox)

	_master_slider = _criar_slider(vbox, "Volume geral", 0, 100, 80)
	_master_slider.value_changed.connect(_on_master_volume_changed)

	_music_slider = _criar_slider(vbox, "Música", 0, 100, 70)
	_music_slider.value_changed.connect(_on_music_volume_changed)

	_sfx_slider = _criar_slider(vbox, "Efeitos", 0, 100, 80)
	_sfx_slider.value_changed.connect(_on_sfx_volume_changed)

	_fullscreen_check = CheckBox.new()
	_fullscreen_check.text = "Tela cheia"
	_fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	vbox.add_child(_fullscreen_check)

	_vsync_check = CheckBox.new()
	_vsync_check.text = "VSync"
	_vsync_check.toggled.connect(_on_vsync_toggled)
	vbox.add_child(_vsync_check)

	var redeem_title := Label.new()
	redeem_title.text = "Resgatar código"
	vbox.add_child(redeem_title)

	_redeem_edit = LineEdit.new()
	_redeem_edit.placeholder_text = "Código"
	vbox.add_child(_redeem_edit)

	var redeem_button := Button.new()
	redeem_button.text = "Resgatar"
	redeem_button.pressed.connect(_on_redeem)
	vbox.add_child(redeem_button)

	_redeem_status = Label.new()
	_redeem_status.text = ""
	_redeem_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_redeem_status)

	var botoes := HBoxContainer.new()
	vbox.add_child(botoes)

	var aplicar := Button.new()
	aplicar.text = "Aplicar"
	aplicar.pressed.connect(_on_apply)
	botoes.add_child(aplicar)

	var restaurar := Button.new()
	restaurar.text = "Restaurar"
	restaurar.pressed.connect(_on_reset)
	botoes.add_child(restaurar)

	_status_label = Label.new()
	_status_label.text = "Pronto."
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_status_label)


func _criar_slider(parent: Node, titulo: String, minimo: float, maximo: float, valor: float) -> HSlider:
	var label := Label.new()
	label.text = titulo
	parent.add_child(label)

	var slider := HSlider.new()
	slider.min_value = minimo
	slider.max_value = maximo
	slider.value = valor
	slider.step = 1
	parent.add_child(slider)
	return slider


func _carregar_valores() -> void:
	if _master_slider:
		_master_slider.value = db_to_linear(AudioServer.get_bus_volume_db(_master_bus)) * 100.0
	_on_master_volume_changed(_master_slider.value)

	_fullscreen_check.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	_vsync_check.button_pressed = DisplayServer.window_get_vsync_mode() != DisplayServer.VSYNC_DISABLED


func _on_master_volume_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(_master_bus, linear_to_db(value / 100.0))
	if _status_label:
		_status_label.text = "Volume geral: %d%%" % int(value)


func _on_music_volume_changed(value: float) -> void:
	# Bus de música pode não existir; guarda em metadados para uso futuro.
	set_meta("music_volume", value)
	if _status_label:
		_status_label.text = "Música: %d%%" % int(value)


func _on_sfx_volume_changed(value: float) -> void:
	set_meta("sfx_volume", value)
	if _status_label:
		_status_label.text = "Efeitos: %d%%" % int(value)


func _on_fullscreen_toggled(pressed: bool) -> void:
	if pressed:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	if _status_label:
		_status_label.text = "Tela cheia: %s" % ("ligada" if pressed else "desligada")


func _on_vsync_toggled(pressed: bool) -> void:
	if pressed:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	if _status_label:
		_status_label.text = "VSync: %s" % ("ligado" if pressed else "desligado")


func _on_apply() -> void:
	# Os valores já são aplicados em tempo real; aqui apenas confirma.
	if _status_label:
		_status_label.text = "Configurações aplicadas."


func _on_reset() -> void:
	if _master_slider:
		_master_slider.value = 80
	if _music_slider:
		_music_slider.value = 70
	if _sfx_slider:
		_sfx_slider.value = 80
	if _fullscreen_check:
		_fullscreen_check.button_pressed = false
	if _vsync_check:
		_vsync_check.button_pressed = true
	if _status_label:
		_status_label.text = "Configurações restauradas."


func _on_close() -> void:
	hide()


func _on_redeem() -> void:
	var code := _redeem_edit.text.strip_edges().to_lower()
	if code != "adminlk":
		if _redeem_status:
			_redeem_status.text = "Código inválido."
		return

	var scene := get_tree().current_scene
	if scene == null:
		if _redeem_status:
			_redeem_status.text = "Erro ao resgatar."
		return

	if scene.has_meta("redeemed_adminlk"):
		if _redeem_status:
			_redeem_status.text = "Código já usado."
		return

	var moedas := 0
	if scene.has_meta("moedas"):
		moedas = int(scene.get_meta("moedas"))
	moedas += 10000
	scene.set_meta("moedas", moedas)
	scene.set_meta("redeemed_adminlk", true)

	if _redeem_status:
		_redeem_status.text = "Recompensa resgatada: +10000 moedas."

	var label := scene.get_node_or_null("HUD/ShopPanel/MoedasLabel") as Label
	if label:
		label.text = "Moedas: %d" % moedas
