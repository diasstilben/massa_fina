extends Node2D
## A caixa registradora: abre e fecha a pizzaria.

@export var pizzaria: Pizzaria


func interagir() -> void:
	pizzaria.alternar()


func dica() -> String:
	if pizzaria.interditada():
		return "Lacrada pela polícia"
	return "E: fechar a pizzaria" if pizzaria.aberta else "E: abrir a pizzaria"
