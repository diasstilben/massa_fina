class_name Varanda
extends Node2D
## A expansão da pizzaria para o gramado do lado: cada nível da obra põe um pedaço de
## deck e mais uma mesa no mapa, e um varal de luzes por cima.

const LADO := 32
const COLUNAS := Vector2i(26, 30)
const ULTIMA_LINHA := 18
## Linha da mesa e primeira linha do deck, em cada nível.
const FILEIRAS := [[17, 16], [15, 14], [13, 13]]
const CADEIRA_E := 27
const MESA := 28
const CADEIRA_D := 29
## De onde copiar cada desenho: o piso da casa e uma mesa do salão.
const PISOS: Array[Vector2i] = [Vector2i(15, 36), Vector2i(18, 36)]
const MODELO := {CADEIRA_E: Vector2i(14, 17), MESA: Vector2i(15, 17), CADEIRA_D: Vector2i(16, 17)}
const LUZES: Array[Color] = [Color("#ffe25a"), Color("#ff7a5a"), Color("#7ad0ff"), Color("#9ae07a")]

var _nivel := 0


## Onde é o deck agora, em pontos do mapa.
func area() -> Rect2:
	if _nivel == 0:
		return Rect2()
	var topo: int = FILEIRAS[_nivel - 1][1]
	return Rect2(COLUNAS.x * LADO, topo * LADO, (COLUNAS.y - COLUNAS.x + 1) * LADO, (ULTIMA_LINHA - topo + 1) * LADO)


func montar(nivel: int, chao: TileMapLayer, moveis: TileMapLayer, enfeites: Array[TileMapLayer], gente: Gente) -> void:
	_nivel = nivel
	queue_redraw()
	if nivel == 0:
		return
	for y in range(FILEIRAS[nivel - 1][1], ULTIMA_LINHA + 1):
		for x in range(COLUNAS.x, COLUNAS.y + 1):
			var celula := Vector2i(x, y)
			chao.set_cell(celula, 0, chao.get_cell_atlas_coords(PISOS[(x + y) % 2]))
			for camada in enfeites:
				camada.erase_cell(celula)
	for i in nivel:
		for x: int in MODELO:
			var celula := Vector2i(x, FILEIRAS[i][0])
			moveis.set_cell(celula, 0, moveis.get_cell_atlas_coords(MODELO[x]))
			gente.ocupar(celula)


func _draw() -> void:
	if _nivel == 0:
		return
	var deck := area()
	# Beirada do deck e os dois postes do varal
	draw_rect(Rect2(deck.position.x, deck.end.y - 3, deck.size.x, 5), Color("#5a3a22"))
	for x: float in [deck.position.x + 3, deck.end.x - 6]:
		draw_rect(Rect2(x, deck.position.y - 40, 3, 44), Color("#3a2618"))
	var a := deck.position + Vector2(4, -36)
	var b := Vector2(deck.end.x - 4, a.y)
	var fio := PackedVector2Array()
	for i in 13:
		var t := i / 12.0
		fio.append(a.lerp(b, t) + Vector2(0, sin(t * PI) * 16.0))
	draw_polyline(fio, Color("#14151b"), 1.0)
	for i in range(1, 12):
		var cor := LUZES[i % LUZES.size()]
		draw_circle(fio[i] + Vector2(0, 3), 5.0, Color(cor, 0.25))
		draw_circle(fio[i] + Vector2(0, 3), 2.2, cor)
