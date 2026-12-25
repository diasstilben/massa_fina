extends Control
## Barra de suspeita, embaixo do minimapa. Vai de verde a vermelho e pisca
## enquanto está subindo.

const COR_CONTORNO := Color("#14151b")

var _mostrada := -1.0
var _subindo := 0.0


func _process(delta: float) -> void:
	_subindo -= delta
	if Estado.suspeita != _mostrada:
		if Estado.suspeita > _mostrada and _mostrada >= 0.0:
			_subindo = 0.3
		_mostrada = Estado.suspeita
		queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.09, 0.11, 0.16, 0.75))
	var parte := clampf(_mostrada / Estado.MAXIMO, 0.0, 1.0)
	var cor := Color("#5cba5a").lerp(Color("#f0b93c"), minf(parte * 2.0, 1.0)).lerp(Color("#e2473a"), maxf(parte * 2.0 - 1.0, 0.0))
	if _subindo > 0.0 and Time.get_ticks_msec() / 150 % 2 == 0:
		cor = cor.lightened(0.5)
	var barra := Rect2(62, 5, size.x - 68, size.y - 10)
	draw_rect(barra, COR_CONTORNO)
	draw_rect(Rect2(barra.position + Vector2.ONE, Vector2((barra.size.x - 2) * parte, barra.size.y - 2)), cor)
	draw_string(ThemeDB.fallback_font, Texto.no_pixel(self, Vector2(6, size.y / 2.0 + 4)), "Suspeita", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#ece6d6"))
