class_name TeamManager
extends RefCounted

const TAMANHO_MAX := 4
var time: Array = []

func adicionar(personagem) -> bool:
	if time.size() >= TAMANHO_MAX:
		return false
	time.append(personagem)
	return true

func remover(indice: int) -> void:
	if indice >= 0 and indice < time.size():
		time.remove_at(indice)

func limpar() -> void:
	time.clear()

func tamanho() -> int:
	return time.size()
