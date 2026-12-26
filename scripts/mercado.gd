class_name Mercado
extends Node2D
## Onde se compra em pessoa: o mercadinho do seu Manoel e a barraca da feira. É mais barato
## que o Feirão, e leva na hora.

signal abriu(mercado: Mercado)

const LOJAS := {
	"mercadinho": {"titulo": "Mercadinho do seu Manoel", "fator": 0.7, "das": 7.0, "ate": 21.0, "cor": Color("#2f7a5a"),
		"itens": ["farinha", "molho", "queijo", "manjericao", "calabresa", "presunto", "frango", "requeijao", "goiabada", "rucula", "caixa_pizza", "cafezinho", "guarana", "banana", "miojo",
			"pao_de_queijo", "pudim", "agua_de_coco", "chinelo", "vassoura", "cadeado", "fita", "adubo"]},
	"feira": {"titulo": "Barraca da feira", "fator": 0.5, "das": 0.0, "ate": 24.0, "cor": Color("#a8502e"),
		"itens": ["queijo", "manjericao", "calabresa", "presunto", "frango", "requeijao", "goiabada", "rucula", "molho", "pastel", "caldo_de_cana", "banana", "espetinho", "adubo", "agua_de_coco"]},
}

@export var loja := "mercadinho"


func _dados() -> Dictionary:
	return LOJAS[loja]


func aberto() -> bool:
	return (loja != "feira" or Calendario.agora() == "feira") and Relogio.hora() >= _dados().das and Relogio.hora() < _dados().ate


## Preço de um item, arredondado em 10 centavos.
func preco(item: String) -> int:
	return maxi(roundi(Itens.LISTA[item].preco * _dados().fator / 10.0) * 10, 10)


## Quem zerou o dinheiro ainda consegue trabalhar: o ingrediente que acabou, seu Manoel anota.
func vende_fiado(item: String) -> bool:
	return loja == "mercadinho" and Estado.dinheiro_limpo < preco(item) and Itens.LISTA[item].has("porcoes") and not Estado.tem(item, Estado.despensa) and not Estado.tem(item)


## Compra um. Ingrediente vai para a despensa da pizzaria; o resto, para a mochila. Devolve o
## recado, e certo diz se comprou.
func comprar(item: String) -> Dictionary:
	var dados: Dictionary = Itens.LISTA[item]
	var onde := Estado.despensa if dados.has("porcoes") else Estado.mochila
	var quantos: int = dados.get("porcoes", 1)
	if Estado.ja_tem(item):
		return {"certo": false, "recado": "Você já tem um. Use primeiro!"}
	if Estado.quantos_cabem(item, onde) < quantos:
		return {"certo": false, "recado": "Mochila cheia!" if is_same(onde, Estado.mochila) else "A despensa está cheia!"}
	var fiado := vende_fiado(item)
	if fiado:
		Estado.divida += preco(item)
	elif not Estado.pagar(preco(item), false, dados.nome):
		return {"certo": false, "recado": "Falta dinheiro limpo!"}
	for i in quantos:
		Estado.guardar(item, onde)
	Estado.contar("mercado")
	if fiado:
		return {"certo": true, "recado": "Anotei no fiado! Vai saindo das pizzas."}
	return {"certo": true, "recado": "Na mochila!" if is_same(onde, Estado.mochila) else "O rapaz já leva para a pizzaria!"}


func disponivel() -> bool:
	return loja != "feira" or aberto()


func dica() -> String:
	return "E: comprar na feira" if loja == "feira" else "E: entrar no mercadinho" if aberto() else "O mercadinho abre das 7h às 21h"


func interagir() -> void:
	if aberto():
		abriu.emit(self)
	else:
		Som.tocar("errado")


## A placa em cima do toldo.
func _draw() -> void:
	if loja == "feira":
		return
	var placa := Rect2(-50, -46, 100, 17)
	draw_rect(placa.grow(1.5), Color("#14151b"))
	draw_rect(placa, Color("#1f8a55"))
	draw_rect(Rect2(placa.position, Vector2(placa.size.x, 2)), Color("#5fd08f"))
	draw_string(ThemeDB.fallback_font, placa.position + Vector2(0, 13), "MERCADINHO", HORIZONTAL_ALIGNMENT_CENTER, placa.size.x, 12, Color("#fff6d8"))
