extends Node2D
## Geladeira onde o personagem come.

@export var quanto_alimenta := 40.0


func interagir() -> void:
	if _cabe_mais():
		Estado.comer(quanto_alimenta)


func dica() -> String:
	return "E: comer" if _cabe_mais() else "Barriga cheia"


func _cabe_mais() -> bool:
	return Estado.barriga < 90.0
