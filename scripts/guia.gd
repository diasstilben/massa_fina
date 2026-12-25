class_name Guia
extends Node2D
## A seta amarela que mostra aonde ir: em cima do lugar certo e, se ele está fora da
## tela, em volta do personagem, apontando o caminho. Quem decide o lugar é Metas.alvo().

const LONGE := Vector2(400, 210)
const VOLTA := 52.0
const COR := Color("#ffd35a")
const COR_CONTORNO := Color("#14151b")

var metas: Metas
var barra: BarraDicas


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if metas == null or barra.escondida or metas.pizzaria.jogador.ocupado:
		return
	var alvo := metas.alvo()
	if alvo == Vector2.INF:
		return
	var dele := metas.pizzaria.jogador.position
	var falta := alvo - dele
	var pulo := absf(sin(Time.get_ticks_msec() / 240.0)) * 7.0
	if absf(falta.x) < LONGE.x and absf(falta.y) < LONGE.y:
		_seta(alvo + Vector2(0, -44 - pulo), PI / 2.0, 1.0)
	else:
		_seta(dele + Vector2(0, -14) + falta.normalized() * (VOLTA + pulo), falta.angle(), 0.9)


## Uma seta gordinha, com a ponta em "ponta".
func _seta(ponta: Vector2, angulo: float, tamanho: float) -> void:
	draw_set_transform(ponta, angulo, Vector2(tamanho, tamanho))
	for camada: Array in [[3.0, COR_CONTORNO], [0.0, COR]]:
		var g: float = camada[0]
		draw_colored_polygon(PackedVector2Array([Vector2(g * 1.5, 0), Vector2(-14 - g, -12 - g * 1.4), Vector2(-14 - g, 12 + g * 1.4)]), camada[1])
		draw_rect(Rect2(-26 - g, -5 - g, 14 + g, 10 + g * 2), camada[1])
	draw_rect(Rect2(-24, -4, 12, 2), Color(1, 1, 1, 0.55))
	draw_set_transform(Vector2.ZERO)
