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

func get_stat(chave: String) -> float:
	match chave:
		"ATK": return atk
		"DEF": return def
		"MAG": return mag
		"INT": return intel
		"SOR": return sor
		"CRI": return cri
	return 0.0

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
