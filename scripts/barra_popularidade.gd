class_name BarraPopularidade
extends Control
## Cinco estrelas embaixo da suspeita. Quanto mais cheias, mais gente vem comer.

const ESTRELAS := 5
const COR_CONTORNO := Color("#14151b")
const COR_VAZIA := Color("#3a4356")
const COR_CHEIA := Color("#ffd35a")
const COR_CAIU := Color("#ff6a55")
const BRILHO := 0.9 # segundos

var _mostrada := -1.0
var _brilho := 0.0
var _subiu := true


func _process(delta: float) -> void:
	if _brilho > 0.0:
		_brilho -= delta
		queue_redraw()
	if Estado.popularidade != _mostrada:
		if _mostrada >= 0.0:
			_brilho = BRILHO
			_subiu = Estado.popularidade > _mostrada
		_mostrada = Estado.popularidade
		queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.09, 0.11, 0.16, 0.75))
	draw_string(ThemeDB.fallback_font, Texto.no_pixel(self, Vector2(6, size.y / 2.0 + 4)), "Popularidade", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#ece6d6"))
	var forca := clampf(_brilho / BRILHO, 0.0, 1.0)
	var cor := COR_CHEIA.lerp(Color.WHITE if _subiu else COR_CAIU, forca)
	for i in ESTRELAS:
		var parte := clampf(_mostrada / Estado.MAXIMO * ESTRELAS - i, 0.0, 1.0)
		var pulo := forca * 1.5 if parte > 0.0 else 0.0
		desenhar_estrela(self, Vector2(94 + i * 16.5, size.y / 2.0 + 0.5), 6.0 + pulo, parte, cor)


static func desenhar_estrela(onde: CanvasItem, centro: Vector2, raio: float, parte := 1.0, cor := COR_CHEIA) -> void:
	onde.draw_colored_polygon(_pontos(centro, raio + 1.8), Color(COR_CONTORNO, cor.a))
	if parte > 0.95:
		onde.draw_colored_polygon(_pontos(centro, raio), cor)
		return
	onde.draw_colored_polygon(_pontos(centro, raio), COR_VAZIA)
	if parte > 0.08:
		var canto := centro - Vector2.ONE * raio
		var fim := canto + Vector2(raio * 2.0 * parte, raio * 2.0)
		var corte := PackedVector2Array([canto, Vector2(fim.x, canto.y), fim, Vector2(canto.x, fim.y)])
		for pedaco in Geometry2D.intersect_polygons(_pontos(centro, raio), corte):
			onde.draw_colored_polygon(pedaco, cor)


static func _pontos(centro: Vector2, raio: float) -> PackedVector2Array:
	var pontos := PackedVector2Array()
	for i in 10:
		pontos.append(centro + Vector2.from_angle(-PI / 2.0 + i * PI / 5.0) * raio * (1.0 if i % 2 == 0 else 0.5))
	return pontos
