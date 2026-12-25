class_name Veiculo
extends Node2D
## Bicicleta, moto ou carro parado na rua. O personagem sobe com E, desce com E, e
## o veículo fica onde ele parou. Os que ainda não foram comprados ficam escondidos.

signal subiram(veiculo: Veiculo)

## preco em centavos, em dinheiro limpo. A bicicleta já é dele.
const TIPOS := {
	"bicicleta": {"preco": 0, "velocidade": 320.0, "nome": "Bicicleta", "a": "na bicicleta", "texto": "Velha de guerra. O freio é o chinelo."},
	"moto": {"preco": 1500_00, "velocidade": 400.0, "nome": "Moto de entrega", "a": "na moto", "texto": "Usada, com baú e tudo. Pega de primeira, às vezes."},
	"besouro": {"preco": 6000_00, "velocidade": 460.0, "nome": "Besouro 78", "a": "no Besouro", "texto": "Azul, redondinho, e o motor fica atrás."},
	"picape": {"preco": 18000_00, "velocidade": 520.0, "nome": "Picape da firma", "a": "na picape", "texto": "Cabe pizza que não acaba mais na caçamba."},
	"carrao": {"preco": 90000_00, "velocidade": 600.0, "nome": "Carrão importado", "a": "no carrão", "texto": "Difícil explicar isso com uma portinha de pizza."},
}

@export var tipo := "bicicleta"
## Ele em cima, ou dentro: 4 passos por 4 lados.
@export var folha: Texture2D
## A mesma, com a roupa de casa. Em carro não precisa: ele não aparece.
@export var folha_de_casa: Texture2D
## Tamanho do corpo na rua enquanto dirige.
@export var corpo := Vector2(18, 10)
## Carro parado usa a mesma folha, virado para onde estava indo.
@export var e_carro := false

## Para que lado ficou virado ao parar, ou -1 se ninguém mexeu nele.
var lado := -1

@onready var _uso: Area2D = $AreaDeUso
@onready var _sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	if tipo not in Estado.veiculos:
		guardar()
	Estado.comprou_veiculo.connect(func(qual: String) -> void:
		if qual == tipo:
			largar(position, Jogador.Lado.ESQUERDA))


func velocidade() -> float:
	return TIPOS[tipo].velocidade


func interagir() -> void:
	subiram.emit(self)


func dica() -> String:
	return ("E: entrar " if e_carro else "E: subir ") + TIPOS[tipo].a


func guardar() -> void:
	hide()
	_uso.monitorable = false


func largar(onde: Vector2, virado: Jogador.Lado) -> void:
	position = onde
	lado = virado
	if e_carro:
		_sprite.frame_coords = Vector2i(0, lado)
	show()
	_uso.monitorable = true
