class_name Bicicleta
extends Node2D
## Bicicleta parada. O personagem sobe com E, desce com E, e ela fica onde ele parou.

signal subiram(bicicleta: Bicicleta)

@onready var _uso: Area2D = $AreaDeUso


func interagir() -> void:
	subiram.emit(self)


func dica() -> String:
	return "E: subir na bicicleta"


func guardar() -> void:
	hide()
	_uso.monitorable = false


func largar(onde: Vector2) -> void:
	position = onde
	show()
	_uso.monitorable = true
