extends RefCounted
class_name GachaSystem

const DATA_PATH := "res://data/nft_profiles.json"
const ATTRIBUTE_MIN := 100
const ATTRIBUTE_MAX := 1000
const ATTRIBUTE_VARIATION_MIN := 0.9
const HP_MIN := 1000
const HP_MAX := 100000
const MP_MIN := 1000
const MP_MAX := 10000
const CRIT_MIN := 0.1
const CRIT_MAX := 100.0
const ATTRIBUTE_KEYS := [
	"atk_fisico",
	"atk_magico",
	"def_fisica",
	"def_magica",
	"int",
	"mag",
	"sor",
]

var classes: Dictionary = {}
var rarities: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()


func _init() -> void:
	rng.randomize()
	_load_data()


func _load_data() -> void:
	var file := FileAccess.open(DATA_PATH, FileAccess.READ)
	if file == null:
		push_error("Não foi possível abrir os dados do gacha: " + DATA_PATH)
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		push_error("Formato inválido nos dados do gacha: " + DATA_PATH)
		return

	var rarity_data = parsed.get("rarities", [])
	var class_data = parsed.get("classes", [])
	if not rarity_data is Array or rarity_data.size() != 4:
		push_error("O gacha precisa de quatro raridades configuradas.")
		return
	if not class_data is Array or class_data.size() != 50:
		push_error("O gacha precisa dos perfis base das 50 classes.")
		return

	for rarity: Dictionary in rarity_data:
		rarities.append(rarity)
	for class_profile: Dictionary in class_data:
		if class_profile.get("base", []).size() != ATTRIBUTE_KEYS.size():
			push_error("Perfil de atributos inválido para: " + String(class_profile.get("nome", "")))
			return
		classes[String(class_profile.get("nome", "")).to_lower()] = class_profile


func generate_card(profile: Dictionary, nft_id: int) -> Dictionary:
	if classes.is_empty() or rarities.is_empty():
		push_error("Gacha não inicializado com dados válidos.")
		return {}
	var character_class := String(profile.get("classe", ""))
	var class_profile: Dictionary = classes.get(character_class.to_lower(), {})
	if class_profile.is_empty():
		push_error("Classe sem atributos de gacha: " + character_class)
		return {}

	var rarity := _roll_rarity()
	if rarity.is_empty():
		push_error("Não foi possível sortear uma raridade.")
		return {}
	var attributes := _roll_attributes(class_profile, rarity)
	var attack_magic := int(round(
		float(attributes.atk_magico) * (1.0 + float(attributes.int) / 1000.0)
	))
	var defense_magic := int(round(
		float(attributes.def_magica) * (1.0 + float(attributes.mag) / 1000.0)
	))
	var hp := int(round(
		HP_MIN
		+ ((float(attributes.def_fisica) + float(attributes.def_magica)) / 2.0 - ATTRIBUTE_MIN)
		* float(HP_MAX - HP_MIN) / float(ATTRIBUTE_MAX - ATTRIBUTE_MIN)
	))
	var mp := MP_MIN + (float(attributes.mag) - ATTRIBUTE_MIN) \
		* float(MP_MAX - MP_MIN) / float(ATTRIBUTE_MAX - ATTRIBUTE_MIN)
	var crit := CRIT_MIN + (float(attributes.sor) - ATTRIBUTE_MIN) \
		* (CRIT_MAX - CRIT_MIN) / float(ATTRIBUTE_MAX - ATTRIBUTE_MIN)

	return {
		"id": nft_id,
		"nome": String(profile.get("nome", "Personagem")),
		"classe": character_class,
		"grupo": String(class_profile.get("grupo", "")),
		"raridade": String(rarity.get("nome", "")),
		"tier": String(rarity.get("tier", rarity.get("especialidade", ""))),
		"especialidade": String(rarity.get("especialidade", "")),
		"fracao": float(rarity.get("fracao", 0.0)),
		"portrait_path": String(profile.get("portrait_path", "")),
		"sprite_sheet": String(profile.get("sprite_sheet", "")),
		"status": {
			"atk_fisico": int(attributes.atk_fisico),
			"atk_magico": int(attributes.atk_magico),
			"atk_magico_final": attack_magic,
			"def_fisica": int(attributes.def_fisica),
			"def_magica": int(attributes.def_magica),
			"def_magica_final": defense_magic,
			"int": int(attributes.int),
			"mag": int(attributes.mag),
			"sor": int(attributes.sor),
			"hp": hp,
			"mp": mp,
			"crit": crit,
		},
		"habilidades": profile.get("habilidades", []).duplicate(true),
	}


func _roll_rarity() -> Dictionary:
	var roll := rng.randf() * 100.0
	for rarity: Dictionary in rarities:
		var chance := float(rarity.get("chance", 0.0))
		if roll < chance:
			return rarity
		roll -= chance
	return rarities.back()


func _roll_attributes(class_profile: Dictionary, rarity: Dictionary) -> Dictionary:
	var attributes: Dictionary = {}
	var base: Array = class_profile.get("base", [])
	var fraction := float(rarity.get("fracao", 0.0))
	for index in range(ATTRIBUTE_KEYS.size()):
		var ceiling := float(base[index]) * fraction
		var minimum := maxi(ATTRIBUTE_MIN, ceili(ceiling * ATTRIBUTE_VARIATION_MIN))
		var maximum := mini(ATTRIBUTE_MAX, floori(ceiling))
		if minimum > maximum:
			push_error("Faixa de atributos inválida para %s (%s)." % [
				String(class_profile.get("nome", "")),
				String(rarity.get("nome", "")),
			])
			return {}
		attributes[ATTRIBUTE_KEYS[index]] = rng.randi_range(minimum, maximum)
	return attributes
