class_name CommonRoster
extends RefCounted

const NOMES := [
	"Arin", "Bora", "Cael", "Dara", "Eron", "Fina", "Garo", "Hana", "Ivo", "Juno",
	"Kael", "Lira", "Mako", "Nira", "Orin", "Pela", "Quin", "Rona", "Sven", "Tara",
	"Ulla", "Vero", "Wren", "Xara", "Yago", "Zara", "Alix", "Bren", "Cora", "Dex",
	"Elia", "Finn", "Gwen", "Hugo", "Iris", "Jett", "Kira", "Leo", "Maya", "Nico",
	"Olga", "Pax", "Ria", "Sam", "Tia", "Ugo", "Val", "Wes", "Xia", "Yuri",
]

static func gerar(quantidade: int = 50) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var lista := []
	for i in range(quantidade):
		var nome: String = NOMES[rng.randi() % NOMES.size()]
		lista.append({
			"nome": nome,
			"nivel": 1,
			"raridade": "comum",
			"hp": 300.0 + rng.randf() * 200.0,
			"mp": 80.0 + rng.randf() * 40.0,
			"sp": 80.0 + rng.randf() * 40.0,
			"atk": 15.0 + rng.randf() * 10.0,
			"def": 8.0 + rng.randf() * 6.0,
			"mag": 12.0 + rng.randf() * 8.0,
			"intel": 10.0 + rng.randf() * 6.0,
			"sor": 6.0 + rng.randf() * 4.0,
			"cri": 3.0 + rng.randf() * 2.0,
			"habilidades_max": 4,
			"habilidades": [],
		})
	return lista
