class_name Bau
extends Node2D
## Um lugar de guardar itens: o baú de casa, a despensa da cozinha, e a estante, o
## baú de sementes e o baú dele no bunker. O conteúdo fica em Estado, na lista com o nome de "lugar".

signal abriu(lista: Array[Dictionary], titulo: String)

@export var lugar := "bau"
@export var titulo := "Baú de casa"
@export var texto_da_dica := "E: abrir baú"


func interagir() -> void:
	abriu.emit(Estado.get(lugar), titulo)


func dica() -> String:
	return texto_da_dica
