extends Node2D
## A caixa registradora: abre e fecha a pizzaria.

@export var pizzaria: Pizzaria


func interagir() -> void:
	Som.tocar("caixa")
	pizzaria.alternar()


func dica() -> String:
	if pizzaria.interditada():
		return "Lacrada pela polícia"
	if not pizzaria.aberta and not Pizzaria.no_horario():
		return "A pizzaria abre às %dh" % Pizzaria.ABRE
	return "E: fechar a pizzaria" if pizzaria.aberta else "E: abrir a pizzaria"
