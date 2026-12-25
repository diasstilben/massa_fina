class_name TelaFlagrante
extends Menu
## Fim da linha: a polícia achou a plantação. Só resta começar de novo.

signal recomecar

var _pizzas := 0


func mostrar_fim(pizzas: int) -> void:
	_pizzas = pizzas
	mostrar()
	Som.tocar("flagrante")


func _usar() -> void:
	recomecar.emit()


## Esc não escapa da cadeia.
func _voltar() -> void:
	pass


func _painel() -> Rect2:
	return Rect2(Vector2.ZERO, size)


func _indice_em(_ponto: Vector2) -> int:
	return 0


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.04, 0.03, 0.06, 0.88))
	var meio := size.y / 2.0
	_escrever("FLAGRANTE!", Vector2(0, meio - 50), size.x, 44, COR_ILEGAL, HORIZONTAL_ALIGNMENT_CENTER)
	_escrever("A polícia achou a sua plantação.", Vector2(0, meio - 10), size.x, 18, COR_TEXTO, HORIZONTAL_ALIGNMENT_CENTER)
	_escrever("Você chegou ao dia %d e vendeu %d pizza%s." % [Relogio.dia(), _pizzas, "" if _pizzas == 1 else "s"], Vector2(0, meio + 18), size.x, 14, COR_FRACO, HORIZONTAL_ALIGNMENT_CENTER)
	_escrever("E: começar de novo", Vector2(0, meio + 62), size.x, 16, COR_ESCOLHIDO, HORIZONTAL_ALIGNMENT_CENTER)
