class_name CharacterStats
extends Resource

signal died

@export var nome: String = "Personagem"
@export var nivel: int = 1
@export var hp_max: float = 500.0
@export var mp_max: float = 100.0
@export var sp_max: float = 100.0
@export var atk: float = 20.0 # ATK: dano físico
@export var def: float = 10.0 # DEF: reduz dano, aumenta escudo
@export var mag: float = 20.0 # MAG: dano mágico e cura
@export var intel: float = 15.0 # INT (palavra reservada, por isso intel)
@export var sor: float = 10.0 # SOR: sorte
@export var cri: float = 5.0 # CRI: % base de crítico

var hp: float = 500.0
var mp: float = 100.0
var sp: float = 100.0
var escudo: float = 0.0
var buff_multiplier: float = 1.0
var buff_turns_remaining: int = 0
var stunned_turns: int = 0
var evasion_ready := false
var last_evasion := false

func get_stat(chave: String) -> float:
	match chave:
		"ATK": return atk * buff_multiplier
		"DEF": return def * buff_multiplier
		"MAG": return mag * buff_multiplier
		"INT": return intel * buff_multiplier
		"SOR": return sor * buff_multiplier
		"CRI": return cri * buff_multiplier
	return 0.0

func aplicar_buff(poder: float) -> void:
	buff_multiplier = maxf(buff_multiplier, 1.0 + clampf(poder / 500.0, 0.05, 0.4))
	buff_turns_remaining = 3
	changed.emit()

func avancar_buff() -> void:
	if buff_turns_remaining <= 0:
		return
	buff_turns_remaining -= 1
	if buff_turns_remaining == 0:
		buff_multiplier = 1.0
	changed.emit()

func tem_custo(tipo: String, valor: float) -> bool:
	return mp >= valor if tipo == "MP" else sp >= valor

func pagar_custo(tipo: String, valor: float) -> bool:
	if not tem_custo(tipo, valor): return false
	if tipo == "MP": mp -= valor
	else: sp -= valor
	changed.emit()
	return true

func curar(valor: float) -> float:
	var antes := hp
	hp = clampf(hp + valor, 0.0, hp_max)
	changed.emit()
	return hp - antes

func receber_dano(valor: float) -> float:
	last_evasion = false
	if evasion_ready:
		evasion_ready = false
		last_evasion = true
		changed.emit()
		return 0.0
	var final := valor * 100.0 / (100.0 + def) # DEF reduz o dano
	var absorvido := minf(escudo, final)
	escudo -= absorvido
	final -= absorvido
	hp = maxf(hp - final, 0.0)
	changed.emit()
	if hp <= 0.0: died.emit()
	return final

func regenerar(delta: float, mp_s: float = 2.0, sp_s: float = 5.0) -> void:
	var mp_antes := mp
	var sp_antes := sp
	mp = clampf(mp + mp_s * delta, 0.0, mp_max)
	sp = clampf(sp + sp_s * delta, 0.0, sp_max)
	if mp != mp_antes or sp != sp_antes:
		changed.emit()

func rolar_critico() -> bool:
	return randf() * 100.0 < cri + sor * 0.2 # CRI + bônus de SOR

func multiplicador_critico() -> float:
	return 1.5 + sor * 0.01
