class_name Forno
extends Node2D
## Assa uma pizza por vez, com os ingredientes que ele traz da geladeira. Passou do
## ponto, queima e chama atenção.

const TEMPO_PARA_ASSAR := 10.0
## Depois de pronta, quanto aguenta antes de queimar.
const TEMPO_PARA_QUEIMAR := 20.0
const SUSPEITA_DA_FUMACA := 3.0

@export var pizzaria: Pizzaria
@export var pizzas: Texture2D
## O segundo forno só existe depois da obra.
@export var ligado := true

## Sabor que está no forno, ou vazio.
var sabor := ""
var tempo := 0.0
## Foi o cozinheiro que pôs: é ele que tira.
var do_cozinheiro := false
var _marcado := false
var _queimou := false


func _physics_process(delta: float) -> void:
	if quebrado() or _marcado:
		_marcado = quebrado()
		queue_redraw()
	if sabor == "" or pizzaria.sem_luz():
		return
	var estava_pronta := pronta()
	tempo += delta
	if pronta() and not estava_pronta:
		Som.tocar_perto("forno_pronto", global_position)
	Som.laco("laco_fogo", Som.perto(global_position))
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


## Só o primeiro gasta: o segundo forno quebra o galho.
func quebrado() -> bool:
	return name == &"Forno" and Defeitos.quebrado("forno")


func disponivel() -> bool:
	return ligado and dica() != ""


func dica() -> String:
	if quebrado():
		return Defeitos.dica("forno")
	if pizzaria.sem_luz() and (sabor or pizzaria.jogador.ingredientes) and not pronta():
		return "Sem luz! Religue o disjuntor, lá fora"
	if _e_sobra():
		return "E: guardar a sobra"
	if sabor == "":
		if pizzaria.jogador.ingredientes:
			return "E: assar " + Pizzaria.CARDAPIO[pizzaria.jogador.ingredientes].nome
		if pizzaria.pedidos.is_empty() or not pizzaria.jogador.maos_livres():
			return ""
		if pizzaria.qual_da_para_fazer() < 0:
			return "Falta " + Itens.LISTA[pizzaria.falta_para(pizzaria.pedidos[0])].nome.to_lower()
		return "Pegue os ingredientes na geladeira"
	var com_crua := pizzaria.jogador.ingredientes != ""
	if queimada():
		return "E: jogar a queimada fora e assar a sua" if com_crua else "E: jogar a queimada fora"
	if pronta():
		return "Mãos ocupadas" if pizzaria.jogador.carregando else "E: tirar a pronta e assar a sua" if com_crua else "E: tirar do forno"
	return "Assando... a crua pode voltar para a geladeira" if com_crua and pizzaria.forno_livre() == null else "Assando..."


func interagir() -> void:
	if quebrado():
		Defeitos.consertar("forno")
		queue_redraw()
	elif _e_sobra():
		pizzaria.jogador.carregando = ""
		pizzaria.avisou.emit("Virou pizza de ontem." if Estado.guardar("pizza") else "Mochila cheia: foi para o lixo.", 3.0, "pizza")
	elif sabor == "":
		if pizzaria.jogador.ingredientes:
			_por_a_da_mao()
		elif pizzaria.pedidos and pizzaria.qual_da_para_fazer() < 0:
			pizzaria.avisou.emit("Compre no mercadinho,\nou no Feirão, pelo celular.", 4.0, "caixa_pizza")
	elif queimada():
		jogar_fora()
		_por_a_da_mao()
	elif pronta() and pizzaria.jogador.carregando == "":
		pizzaria.jogador.carregando = tirar()
		Estado.contar("tirar")
		_por_a_da_mao()


## Com uma crua na mão, ela entra no lugar da que saiu.
func _por_a_da_mao() -> void:
	if pizzaria.jogador.ingredientes:
		por(pizzaria.jogador.ingredientes)
		pizzaria.jogador.ingredientes = ""


func por(qual: String) -> void:
	sabor = qual
	Som.tocar_perto("forno_poe", global_position)
	_limpar_tempo()


func tirar() -> String:
	var saiu := sabor
	sabor = ""
	Som.tocar_perto("forno_poe", global_position)
	_limpar_tempo()
	if name == &"Forno":
		Defeitos.usar("forno")
	return saiu


## Queimou. Quem pediu continua esperando: assa outra.
func jogar_fora() -> void:
	var era := sabor
	sabor = ""
	_limpar_tempo()
	pizzaria.acertar_pedidos(era)


func _limpar_tempo() -> void:
	tempo = 0.0
	_queimou = false
	do_cozinheiro = false
	queue_redraw()


## Barra em cima do forno: laranja assando, verde pronta, vermelha quase queimando.
func _draw() -> void:
	if quebrado():
		Defeitos.desenhar(self, Vector2(0, -52))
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
