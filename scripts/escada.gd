extends Node2D
## O alçapão da sala dos fundos e a escada do bunker: um desce, a outra sobe.

signal usada(desce: bool)

@export var desce := false


func interagir() -> void:
	usada.emit(desce)


func dica() -> String:
	return "E: descer para o bunker" if desce else "E: subir para a pizzaria"
