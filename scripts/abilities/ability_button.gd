class_name AbilityButton
extends TextureButton

# 1 botão por habilidade: ícone da sprite sheet, recarga radial animada,
# contador, custo MP/SP no canto e trava sem recurso/nível.

signal habilidade_usada(resultado: Dictionary)

var hab: Dictionary
var usuario: CharacterStats
var sistema: AbilitySystem
var alvo: CharacterStats
var _recarga: float = 0.0
var _overlay: TextureProgressBar
var _label_tempo: Label
var _tween: Tween

func setup(p_hab: Dictionary, icone: Texture2D, p_usuario: CharacterStats,
		p_sistema: AbilitySystem, p_alvo: CharacterStats) -> void:
	hab = p_hab; usuario = p_usuario; sistema = p_sistema; alvo = p_alvo
	texture_normal = icone
	ignore_texture_size = true
	stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	custom_minimum_size = Vector2(72, 72)
	tooltip_text = "%s\n%s\nCusto: %d %s | Recarga: %.0fs" % [
		hab.nome, hab.descricao, int(hab.custo), hab.custo_tipo, float(hab.cooldown)]

	_overlay = TextureProgressBar.new()
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.fill_mode = TextureProgressBar.FILL_CLOCKWISE
	var img := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	img.fill(Color.WHITE)
	_overlay.texture_progress = ImageTexture.create_from_image(img)
	_overlay.tint_progress = Color(0, 0, 0, 0.65)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_overlay)

	_label_tempo = _label(20, Control.PRESET_FULL_RECT)
	var custo := _label(13, Control.PRESET_BOTTOM_WIDE)
	custo.text = "%d %s" % [int(hab.custo), hab.custo_tipo]
	custo.add_theme_color_override("font_color",
		Color(0.4, 0.7, 1) if hab.custo_tipo == "MP" else Color(1, 0.8, 0.3))

	pressed.connect(_ao_pressionar)
	usuario.changed.connect(_atualizar_estado)
	_atualizar_estado()

func _label(tamanho: int, preset: int) -> Label:
	var l := Label.new()
	l.set_anchors_preset(preset)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", tamanho)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l

func _ao_pressionar() -> void:
	if _recarga > 0.0: return
	var destino := usuario if hab.tipo in ["Cura", "Defesa", "Buff / Passiva", "Mobilidade"] else alvo
	var resultado := sistema.usar(hab, usuario, destino)
	if resultado.is_empty(): return # sem MP/SP ou nível insuficiente
	_recarga = float(hab.cooldown)
	pivot_offset = size / 2.0
	if _tween and _tween.is_running():
		_tween.kill()
	_tween = create_tween() # pulso ao usar
	_tween.tween_property(self, "scale", Vector2(1.15, 1.15), 0.07)
	_tween.tween_property(self, "scale", Vector2.ONE, 0.12)
	habilidade_usada.emit(resultado)

func _process(delta: float) -> void:
	if _recarga <= 0.0: return
	_recarga = maxf(_recarga - delta, 0.0)
	_overlay.max_value = float(hab.cooldown)
	_overlay.value = _recarga # véu radial esvazia = animação de recarga
	_label_tempo.text = "%.0f" % ceil(_recarga) if _recarga > 0.0 else ""
	if _recarga == 0.0:
		if _tween and _tween.is_running():
			_tween.kill()
		_tween = create_tween() # brilho quando fica pronta
		_tween.tween_property(self, "modulate", Color(1.8, 1.8, 1.8), 0.08)
		_tween.tween_property(self, "modulate", Color.WHITE, 0.2)
	_atualizar_estado()

func _atualizar_estado() -> void:
	var sem_recurso := not usuario.tem_custo(hab.custo_tipo, float(hab.custo))
	var bloqueada := usuario.nivel < int(hab.nivel_desbloqueio)
	disabled = _recarga > 0.0 or sem_recurso or bloqueada
	modulate = Color(0.45, 0.45, 0.45) if (sem_recurso or bloqueada) else Color.WHITE
	if bloqueada: _label_tempo.text = "Nv %d" % int(hab.nivel_desbloqueio)
