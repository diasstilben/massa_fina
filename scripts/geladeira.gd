class_name Geladeira
extends Node2D
## Geladeira que abre na tela para o personagem escolher o que comer.

signal abriu(geladeira: Geladeira)

## Enquanto não existe mercado para comprar comida, a geladeira se repõe
## sozinha: um item a cada tantos segundos.
const TEMPO_DE_REPOSICAO := 90.0

@export var titulo := "Geladeira"
## Quantidade de cada comida. Os nomes são os de Comidas.LISTA.
@export var estoque: Dictionary[String, int] = {}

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


func interagir() -> void:
	abriu.emit(self)


func dica() -> String:
	return "E: abrir geladeira"


## Come uma unidade. Devolve o recado que aparece na tela.
func comer(comida: String) -> String:
	if estoque.get(comida, 0) <= 0:
		return "Acabou!"
	if not Estado.cheio():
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
		if _cheia[comida] - estoque[comida] > falta:
			falta = _cheia[comida] - estoque[comida]
			escolhida = comida
	if escolhida:
		estoque[escolhida] += 1
