extends Node2D
## O canto do balcão onde ficam as pizzas prontas: o cozinheiro põe, e leva quem estiver
## livre, a garçonete ou o dono.

@export var pizzaria: Pizzaria
@export var pizzas: Texture2D

var _desenhadas := 0


func _process(_delta: float) -> void:
	if pizzaria.prontas.size() != _desenhadas:
		_desenhadas = pizzaria.prontas.size()
		queue_redraw()


func _draw() -> void:
	for i in pizzaria.prontas.size():
		draw_texture_rect_region(pizzas, Rect2(-13, -22 - i * 5, 26, 26), Rect2(Pizzaria.CARDAPIO[pizzaria.prontas[i]].quadro * 32, 0, 32, 32))


## A da entrega por telefone vem primeiro: dessa, só o dono cuida.
func _qual() -> int:
	return maxi(pizzaria.prontas.find_custom(func(s: String) -> bool: return Estado.entrega.get("sabor", "") == s and not pizzaria.alguem_na_mesa(s)), 0)


func _pode_deixar() -> bool:
	return pizzaria.jogador.carregando != "" and Equipe.tem("garconete")


func disponivel() -> bool:
	return _pode_deixar() or pizzaria.prontas and pizzaria.jogador.maos_livres()


func dica() -> String:
	return "E: deixar para a Jéssica levar" if _pode_deixar() else "E: pegar a pizza de " + Pizzaria.CARDAPIO[pizzaria.prontas[_qual()]].nome


func interagir() -> void:
	Som.tocar("forno_poe", -4.0, 1.25)
	if _pode_deixar():
		pizzaria.prontas.append(pizzaria.jogador.carregando)
		pizzaria.jogador.carregando = ""
	else:
		pizzaria.jogador.carregando = pizzaria.prontas.pop_at(_qual())
