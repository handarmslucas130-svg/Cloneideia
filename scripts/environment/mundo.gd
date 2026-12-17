extends Node2D
## Gera o mapa: posiciona as árvores sobre a grama.

const CENA_ARVORE := preload("res://scenes/environment/arvore.tscn")

const TEXTURAS_ARVORES := [
	"res://assets/environment/trees/arvores_1/arvore_amarela.png",
	"res://assets/environment/trees/arvores_1/carvalho_frondoso.png",
	"res://assets/environment/trees/arvores_1/pinheiro_alto.png",
	"res://assets/environment/trees/arvores_2/carvalho.png",
	"res://assets/environment/trees/arvores_2/macieira.png",
	"res://assets/environment/trees/arvores_2/pinheiro.png",
	"res://assets/environment/trees/arvores_3/abeto.png",
	"res://assets/environment/trees/arvores_3/cerejeira_em_flor.png",
	"res://assets/environment/trees/arvores_3/salgueiro_chorao.png",
]


func _ready() -> void:
	var vp := get_viewport_rect().size
	var cols := 7
	var rows := 4
	var margem_x := 110.0
	var margem_y := 90.0
	var passo_x := (vp.x - 2.0 * margem_x) / float(cols - 1)
	var passo_y := (vp.y - 2.0 * margem_y) / float(rows - 1)

	var i := 0
	for r in range(rows):
		for c in range(cols):
			var pos := Vector2(margem_x + c * passo_x, margem_y + r * passo_y)
			var arvore := CENA_ARVORE.instantiate()
			arvore.position = pos
			var tex_path: String = TEXTURAS_ARVORES[i % TEXTURAS_ARVORES.size()]
			arvore.textura_arvore = load(tex_path)
			arvore.textura_toco = load("res://assets/environment/trees/toco_raiz.png")
			add_child(arvore)
			i += 1
