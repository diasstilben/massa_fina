class_name Geladeira
extends Node2D
## Geladeira que abre na tela para o personagem escolher o que comer. Nas da pizzaria,
## com pedido esperando, ela dá os ingredientes da próxima pizza, e guarda de volta a crua.

signal abriu(geladeira: Geladeira)

## Enquanto não existe mercado para comprar comida, a geladeira se repõe
## sozinha: um item a cada tantos segundos.
const TEMPO_DE_REPOSICAO := 90.0
## O leite que já estava lá quando a história começa. Desse, ninguém compra outro.
const UMA_VEZ_SO := "leite_estragado"

@export var titulo := "Geladeira"
## Quantidade de cada comida. Os nomes são os de Itens.LISTA.
@export var estoque: Dictionary[String, int] = {}

## Só nas da pizzaria.
@export var pizzaria: Pizzaria
## A segunda só existe depois da obra.
@export var ligada := true

var _cheia: Dictionary[String, int] = {}
var _tempo := 0.0


func _ready() -> void:
	# Cópia, para uma geladeira não mexer no estoque guardado na cena
	estoque = estoque.duplicate()
	_cheia = estoque.duplicate()


func _process(delta: float) -> void:
	_tempo += delta
	if _tempo >= TEMPO_DE_REPOSICAO:
		_tempo = 0.0
		repor_um()


func disponivel() -> bool:
	return ligada


func tem_pizza_para_montar() -> bool:
	return pizzaria != null and pizzaria.jogador.maos_livres() and pizzaria.qual_da_para_fazer() >= 0


func recebe_crua() -> bool:
	return pizzaria != null and pizzaria.jogador.ingredientes != ""


func interagir() -> void:
	Som.tocar("geladeira")
	if recebe_crua():
		pizzaria.guardar_crua()
	elif tem_pizza_para_montar():
		pizzaria.jogador.ingredientes = pizzaria.separar_ingredientes()
	else:
		abriu.emit(self)


func dica() -> String:
	if recebe_crua():
		return "E: guardar a pizza crua"
	if tem_pizza_para_montar():
		return "E: pegar a massa e o recheio (%s)" % Pizzaria.CARDAPIO[pizzaria.pedidos[pizzaria.qual_da_para_fazer()]].nome
	return "E: abrir geladeira"


## Come uma unidade. Devolve o recado que aparece na tela.
func comer(comida: String) -> String:
	if estoque.get(comida, 0) <= 0:
		return "Acabou!"
	if not Estado.recusa(comida):
		estoque[comida] -= 1
	return Estado.comer_item(comida)


## Passa uma unidade para a mochila. Devolve o recado que aparece na tela.
func pegar(comida: String) -> String:
	if estoque.get(comida, 0) <= 0:
		return "Acabou!"
	if not Estado.guardar(comida):
		return "Mochila cheia!"
	estoque[comida] -= 1
	return "Peguei!"


## Repõe uma unidade do que mais está faltando.
func repor_um() -> void:
	var escolhida := ""
	var falta := 0
	for comida in _cheia:
		var some: int = _cheia[comida] - estoque.get(comida, 0)
		if some > falta and comida != UMA_VEZ_SO:
			falta = some
			escolhida = comida
	if escolhida:
		estoque[escolhida] = estoque.get(escolhida, 0) + 1
