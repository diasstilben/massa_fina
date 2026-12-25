extends Node2D
## O tanque de água do bunker.


func disponivel() -> bool:
	return visible


func interagir() -> void:
	Estado.agua = Estado.agua_maxima()
	Estado.contar("encher")
	Som.tocar("encher")


func dica() -> String:
	return "E: encher o regador (%d de %d)" % [Estado.agua, Estado.agua_maxima()]
