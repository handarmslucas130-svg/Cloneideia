extends HBoxContainer

# Exemplo: anexe a um HBoxContainer no HUD e troque classe_id (1 a 50).
# Recorta os 8 ícones da sprite sheet 4x2 e cria 1 botão por habilidade.

@export var classe_id: int = 29 # 29 = Sacerdote (curandeiro)
@export var pos_usuario: Vector2 = Vector2(200, 300)
@export var pos_alvo: Vector2 = Vector2(600, 300)

var usuario := CharacterStats.new()
var alvo := CharacterStats.new()
var sistema := AbilitySystem.new()


func _ready() -> void:
	# Barras de status ligadas aos stats pelo sinal changed.
	var box := VBoxContainer.new()
	add_child(box)
	var bar_hp := ResourceBar.new()
	bar_hp.setup(usuario, "hp", Color.GREEN, Color.RED)
	bar_hp.custom_minimum_size = Vector2(200, 24)
	box.add_child(bar_hp)
	var bar_mp := ResourceBar.new()
	bar_mp.setup(usuario, "mp", Color.DODGER_BLUE)
	bar_mp.custom_minimum_size = Vector2(200, 24)
	box.add_child(bar_mp)
	var bar_sp := ResourceBar.new()
	bar_sp.setup(usuario, "sp", Color.YELLOW)
	bar_sp.custom_minimum_size = Vector2(200, 24)
	box.add_child(bar_sp)

	add_child(sistema)
	usuario.nome = "Herói"
	usuario.nivel = 40
	alvo.nome = "Inimigo"
	var classe := sistema.get_classe(classe_id)
	var sheet: Texture2D = load(classe.sprite_sheet)
	var largura := sheet.get_width() / 4.0
	var altura := sheet.get_height() / 2.0
	var habilidades := classe.habilidades
	if habilidades.size() > 4:
		habilidades = habilidades.slice(0, 4)
	for i in habilidades.size():
		var icone := AtlasTexture.new()
		icone.atlas = sheet
		icone.region = Rect2((i % 4) * largura, (i / 4) * altura, largura, altura)
		var botao := AbilityButton.new()
		add_child(botao)
		botao.setup(habilidades[i], icone, usuario, sistema, alvo)
		botao.habilidade_usada.connect(_ao_usar)


func _process(delta: float) -> void:
	usuario.regenerar(delta) # MP/SP voltam com o tempo


func _ao_usar(r: Dictionary) -> void:
	print(r.habilidade, " | dano=", r.dano, " cura=", r.cura, " escudo=", r.escudo,
		" critico=", r.critico, " | HP=", usuario.hp, " MP=", usuario.mp, " SP=", usuario.sp)

	if float(r.get("dano", 0.0)) > 0.0:
		var critico := bool(r.get("critico", false))
		var texto := "-%d" % int(r.dano)
		if critico:
			texto += "!"
		var cor := Color.YELLOW if critico else Color.RED
		var escala := Vector2(1.3, 1.3) if critico else Vector2.ONE
		_spawn_float(texto, cor, pos_alvo, escala)

	if float(r.get("cura", 0.0)) > 0.0:
		_spawn_float("+%d" % int(r.cura), Color.GREEN, pos_usuario, Vector2.ONE)

	if float(r.get("escudo", 0.0)) > 0.0:
		_spawn_float("+%d escudo" % int(r.escudo), Color.CYAN, pos_alvo, Vector2.ONE)


func _spawn_float(texto: String, cor: Color, pos: Vector2, escala: Vector2) -> void:
	var ft := FloatingCombatText.new()
	ft.text = texto
	ft.modulate = cor
	ft.position = pos
	ft.pulse_scale = escala
	add_child(ft)
