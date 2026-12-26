extends Control
## Os pingos na frente de tudo, menos dos painéis. Caem na rua, e não dentro das paredes: de
## dentro da pizzaria, dá para ver a chuva lá fora.

const PINGOS := 190
const TAMANHO := Vector2(-6.0, 21.0)
const COR := Color(0.78, 0.87, 1.0)

## Quem diz é a cidade: do bunker não se vê a rua, e onde tem teto, em pontos do mapa.
var da_para_ver := false
var cobertos: Array[Rect2] = []
var _forca := 0.0


func _process(delta: float) -> void:
	_forca = move_toward(_forca, 1.0 if da_para_ver and Calendario.chovendo() else 0.0, delta * 1.5)
	visible = _forca > 0.0 and da_para_ver
	if visible:
		queue_redraw()


## Onde os cômodos aparecem na tela agora.
func na_tela() -> Array[Rect2]:
	var lista: Array[Rect2] = []
	var do_mapa := get_viewport().get_canvas_transform()
	for c in cobertos:
		var r := do_mapa * c
		if r.intersects(Rect2(Vector2.ZERO, size)):
			lista.append(r)
	return lista


static func no_seco(ponto: Vector2, tetos: Array[Rect2]) -> bool:
	for r in tetos:
		if r.has_point(ponto):
			return true
	return false


## Cada pingo tem o seu lugar e a sua pressa, tirados do número dele.
func _draw() -> void:
	var tetos := na_tela()
	_escurecer(tetos)
	var t := Time.get_ticks_msec() / 1000.0
	for i in PINGOS:
		var pressa := 520.0 + i * 97 % 260
		var y := fmod(i * 173.0 + t * pressa, size.y + 40.0) - 20.0
		var x := fposmod(i * 311.0 - y * 0.3 + int(t * pressa / size.y) * 57.0, size.x)
		if no_seco(Vector2(x, y), tetos) or no_seco(Vector2(x, y) + TAMANHO, tetos):
			continue
		draw_line(Vector2(x, y), Vector2(x, y) + TAMANHO, Color(COR, 0.6 * _forca), 1.5)
	for i in 34:
		var fase := fmod(t * 2.2 + i * 0.37, 1.0)
		var volta := int(t * 2.2 + i * 0.37)
		var onde := Vector2(fposmod(i * 193.0 + volta * 131.0, size.x), fposmod(i * 127.0 + volta * 89.0, size.y))
		if not no_seco(onde, tetos):
			draw_arc(onde, 1.0 + fase * 5.0, 0.0, TAU, 10, Color(COR, 0.35 * (1.0 - fase) * _forca), 1.0)


## O cinza do céu fechado, só lá fora: corta a tela nas beiradas dos cômodos e pinta os
## pedaços que sobram.
func _escurecer(tetos: Array[Rect2]) -> void:
	var xs := [0.0, size.x]
	var ys := [0.0, size.y]
	for r in tetos:
		xs.append_array([clampf(r.position.x, 0.0, size.x), clampf(r.end.x, 0.0, size.x)])
		ys.append_array([clampf(r.position.y, 0.0, size.y), clampf(r.end.y, 0.0, size.y)])
	xs.sort()
	ys.sort()
	for a in ys.size() - 1:
		for b in xs.size() - 1:
			var pedaco := Rect2(xs[b], ys[a], xs[b + 1] - xs[b], ys[a + 1] - ys[a])
			if pedaco.has_area() and not no_seco(pedaco.get_center(), tetos):
				draw_rect(pedaco, Color(0.16, 0.22, 0.34, 0.2 * _forca))
