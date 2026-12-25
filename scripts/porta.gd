class_name Porta
extends StaticBody2D
## Porta que abre e fecha. Fechada, bloqueia a passagem.

signal mudou(aberta: bool)

@export var aberta := false

## Com cadeado, só abre depois de tirar.
var trancada := false:
	set(valor):
		trancada = valor
		_sprite.queue_redraw()

## Se outra pessoa manda nesta porta, como na cela: o que o E faz, e a dica.
var quem_manda := Callable()
var dica_de_quem_manda := ""

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _colisao: CollisionShape2D = $CollisionShape2D
@onready var _vao: Area2D = $Vao


func _ready() -> void:
	_sprite.draw.connect(_desenhar_cadeado)
	_aplicar()


func interagir() -> void:
	if quem_manda.is_valid():
		quem_manda.call()
		return
	if trancada:
		# O cadeado volta para a mochila; sem espaço, fica onde está
		trancada = not Estado.guardar("cadeado")
		Som.tocar("cadeado")
		return
	# Não fecha em cima de quem está passando
	if aberta and _vao.has_overlapping_bodies():
		return
	aberta = not aberta
	Som.tocar_perto("porta_abre" if aberta else "porta_fecha", global_position)
	_aplicar()
	mudou.emit(aberta)


func dica() -> String:
	if quem_manda.is_valid():
		return dica_de_quem_manda
	if trancada:
		return "E: tirar o cadeado" if Estado.quantos_cabem("cadeado") else "Abra espaço na mochila para o cadeado"
	return "E: fechar a porta" if aberta else "E: abrir a porta"


func _desenhar_cadeado() -> void:
	if trancada:
		_sprite.draw_arc(Vector2(0, -1), 3.0, PI, TAU, 8, Color("#d5dadb"), 2.0)
		_sprite.draw_rect(Rect2(-5, -1, 10, 8), Color("#14151b"))
		_sprite.draw_rect(Rect2(-4, 0, 8, 6), Color("#e2c04a"))


func _aplicar() -> void:
	_sprite.frame = 1 if aberta else 0
	_colisao.set_deferred("disabled", aberta)
