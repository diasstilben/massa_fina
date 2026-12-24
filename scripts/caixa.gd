extends Node2D
## A caixa registradora: abre e fecha a pizzaria.

@export var pizzaria: Pizzaria


func interagir() -> void:
	pizzaria.alternar()


func dica() -> String:
	return "E: fechar a pizzaria" if pizzaria.aberta else "E: abrir a pizzaria"
