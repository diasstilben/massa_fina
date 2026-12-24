class_name Porta
extends StaticBody2D
## Porta que abre e fecha. Fechada, bloqueia a passagem.

signal mudou(aberta: bool)

@export var aberta := false

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _colisao: CollisionShape2D = $CollisionShape2D
@onready var _vao: Area2D = $Vao


func _ready() -> void:
	_aplicar()


func interagir() -> void:
	# Não fecha em cima de quem está passando
	if aberta and _vao.has_overlapping_bodies():
		return
	aberta = not aberta
	_aplicar()
	mudou.emit(aberta)


func dica() -> String:
	return "E: fechar a porta" if aberta else "E: abrir a porta"


func _aplicar() -> void:
	_sprite.frame = 1 if aberta else 0
	_colisao.set_deferred("disabled", aberta)
