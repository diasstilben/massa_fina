extends Control
## Com sono, os olhos do personagem vão fechando: a tela pisca, cada vez mais.

const PISCADA := 0.9
const INTERVALO := Vector2(3.5, 10.0) # quase apagando, e só com sono

var _falta := 2.0
var _piscando := 0.0


func _process(delta: float) -> void:
	if not Estado.com_sono():
		if _piscando > 0.0:
			_piscando = 0.0
			queue_redraw()
		return
	if _piscando > 0.0:
		_piscando -= delta
		queue_redraw()
		return
	_falta -= delta
	if _falta <= 0.0:
		_piscando = PISCADA
		_falta = lerpf(INTERVALO.x, INTERVALO.y, Estado.energia / Estado.SONO)


func _draw() -> void:
	if _piscando <= 0.0:
		return
	var fechada := sin(PI * _piscando / PISCADA) * size.y * 0.42
	draw_rect(Rect2(0, 0, size.x, fechada), Color(0, 0, 0, 0.92))
	draw_rect(Rect2(0, size.y - fechada, size.x, fechada), Color(0, 0, 0, 0.92))
