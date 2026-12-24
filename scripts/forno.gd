class_name Forno
extends Node2D
## Assa uma pizza por vez. Passou do ponto, queima e chama atenção.

const TEMPO_PARA_ASSAR := 10.0
## Depois de pronta, quanto aguenta antes de queimar.
const TEMPO_PARA_QUEIMAR := 12.0
const SUSPEITA_DA_FUMACA := 3.0

@export var pizzaria: Pizzaria
@export var pizzas: Texture2D

## Sabor que está no forno, ou vazio.
var sabor := ""
var tempo := 0.0
var _queimou := false


func _physics_process(delta: float) -> void:
	if sabor == "":
		return
	tempo += delta
	if queimada() and not _queimou:
		_queimou = true
		Estado.suspeitar(SUSPEITA_DA_FUMACA)
		pizzaria.avisou.emit("A pizza queimou!", 3.0, "queimada", "ruim")
	queue_redraw()


## A obra no forno diminui um e aumenta o outro.
func tempo_para_assar() -> float:
	return maxf(TEMPO_PARA_ASSAR * Obras.fator("forno"), 1.5)


func tempo_para_queimar() -> float:
	return TEMPO_PARA_QUEIMAR + minf(Obras.nivel("forno"), 20) * 1.0


## De 1, recém-pronta, até 0, queimada.
func falta_para_queimar() -> float:
	return 1.0 - (tempo - tempo_para_assar()) / tempo_para_queimar()


func pronta() -> bool:
	return sabor != "" and tempo >= tempo_para_assar()


func queimada() -> bool:
	return tempo >= tempo_para_assar() + tempo_para_queimar()


## Pizza na mão que ninguém mais está esperando.
func _e_sobra() -> bool:
	var na_mao := pizzaria.jogador.carregando
	return na_mao != "" and not pizzaria.alguem_espera(na_mao)


## O primeiro pedido que os ingredientes permitem, ou -1.
func _qual() -> int:
	return pizzaria.pedidos.find_custom(func(s: String) -> bool: return pizzaria.falta_para(s) == "")


func disponivel() -> bool:
	return dica() != ""


func dica() -> String:
	if _e_sobra():
		return "E: guardar a sobra"
	if sabor == "":
		if pizzaria.pedidos.is_empty():
			return ""
		if _qual() < 0:
			return "Falta " + Itens.LISTA[pizzaria.falta_para(pizzaria.pedidos[0])].nome.to_lower()
		return "E: assar " + Pizzaria.CARDAPIO[pizzaria.pedidos[_qual()]].nome
	if queimada():
		return "E: jogar a queimada fora"
	if pronta():
		return "E: tirar do forno" if pizzaria.jogador.carregando == "" else "Mãos ocupadas"
	return "Assando..."


func interagir() -> void:
	if _e_sobra():
		pizzaria.jogador.carregando = ""
		pizzaria.avisou.emit("Virou pizza de ontem." if Estado.guardar("pizza") else "Mochila cheia: foi para o lixo.", 3.0, "pizza")
	elif sabor == "":
		if _qual() >= 0:
			sabor = pizzaria.pedidos.pop_at(_qual())
			pizzaria.gastar_ingredientes(sabor)
			_limpar_tempo()
		elif pizzaria.pedidos:
			pizzaria.avisou.emit("Compre no celular: Feirão, em Cozinha.", 4.0, "caixa_pizza")
	elif queimada():
		# Quem pediu continua esperando: assa outra
		if pizzaria.alguem_espera(sabor):
			pizzaria.pedidos.push_front(sabor)
		sabor = ""
		_limpar_tempo()
	elif pronta() and pizzaria.jogador.carregando == "":
		pizzaria.jogador.carregando = sabor
		Estado.contar("tirar")
		sabor = ""
		_limpar_tempo()


func _limpar_tempo() -> void:
	tempo = 0.0
	_queimou = false
	queue_redraw()


## Barra em cima do forno: laranja assando, verde pronta, vermelha quase queimando.
func _draw() -> void:
	if sabor == "":
		return
	var quadro: int = Pizzaria.QUADRO_QUEIMADA if queimada() else Pizzaria.CARDAPIO[sabor].quadro
	var caixa := Rect2(-17, -76, 34, 36)
	draw_rect(caixa.grow(1.5), Color("#14151b"))
	draw_rect(caixa, Color("#f4f1e6"))
	draw_texture_rect_region(pizzas, Rect2(-14, -77, 28, 28), Rect2(quadro * 32, 0, 32, 32))
	var parte := tempo / tempo_para_assar()
	var cor := Color("#f0922c")
	if pronta():
		parte = falta_para_queimar()
		cor = Color("#5cba5a") if parte > 0.4 else Color("#e2473a")
	draw_rect(Rect2(-14, -46, 28, 4), Color("#b9b3a6"))
	draw_rect(Rect2(-14, -46, 28 * clampf(parte, 0.0, 1.0), 4), cor)
