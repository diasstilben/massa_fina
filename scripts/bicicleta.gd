class_name Bicicleta
extends Node2D
## A bicicleta dele. Sobe com E, desce com E, e ela fica onde ele parou. Não entra em prédio.

signal subiu(bicicleta: Bicicleta)

const VELOCIDADE := 285.0

## Entrega é de bicicleta: ela, ou ele em cima dela, precisa estar a esta distância.
const PERTO := 240.0

var _marcada := false

@onready var _uso: Area2D = $AreaDeUso


func _process(_delta: float) -> void:
	if quebrada() or _marcada:
		_marcada = quebrada()
		queue_redraw()


func quebrada() -> bool:
	return Defeitos.quebrado("bicicleta")


func _draw() -> void:
	if quebrada():
		Defeitos.desenhar(self, Vector2(0, -44))


func interagir() -> void:
	if quebrada():
		Defeitos.consertar("bicicleta")
	else:
		subiu.emit(self)


func dica() -> String:
	return Defeitos.dica("bicicleta") if quebrada() else "E: subir na bicicleta"


func perto(onde: Vector2) -> bool:
	return position.distance_to(onde) < PERTO


## Com ele em cima, quem aparece é o desenho do jogador.
func guardar() -> void:
	hide()
	_uso.monitorable = false


func largar(onde: Vector2) -> void:
	position = onde
	show()
	_uso.monitorable = true
