extends Control
## Os pingos na frente de tudo, menos dos painéis, para quem está na rua.

const PINGOS := 150
const TAMANHO := Vector2(-6.0, 21.0)

## Quem diz se ele está ao ar livre é a cidade.
var na_rua := false
var _forca := 0.0


func _process(delta: float) -> void:
	_forca = move_toward(_forca, 1.0 if na_rua and Calendario.chovendo() else 0.0, delta * 1.5)
	visible = _forca > 0.0
	if visible:
		queue_redraw()


## Cada pingo tem o seu lugar e a sua pressa, tirados do número dele.
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.16, 0.22, 0.34, 0.2 * _forca))
	var t := Time.get_ticks_msec() / 1000.0
	for i in PINGOS:
		var pressa := 520.0 + i * 97 % 260
		var y := fmod(i * 173.0 + t * pressa, size.y + 40.0) - 20.0
		var x := fposmod(i * 311.0 - y * 0.3 + int(t * pressa / size.y) * 57.0, size.x)
		draw_line(Vector2(x, y), Vector2(x, y) + TAMANHO, Color(0.78, 0.87, 1.0, 0.6 * _forca), 1.5)
	for i in 26:
		var fase := fmod(t * 2.2 + i * 0.37, 1.0)
		var volta := int(t * 2.2 + i * 0.37)
		draw_arc(Vector2(fposmod(i * 193.0 + volta * 131.0, size.x), fposmod(i * 127.0 + volta * 89.0, size.y)), 1.0 + fase * 5.0, 0.0, TAU, 10, Color(0.78, 0.87, 1.0, 0.35 * (1.0 - fase) * _forca), 1.0)
