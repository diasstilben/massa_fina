class_name TelaFlagrante
extends Menu
## Fim da linha: a polícia achou a plantação. Dá para voltar ao último save ou começar do zero.

signal recomecar
signal voltar_ao_save

const OPCAO := Vector2(330, 30)

var _pizzas := 0
var _save := {}
var _confirmando := false


func mostrar_fim(pizzas: int) -> void:
	_pizzas = pizzas
	_save = Saves.ler(Saves.vaga).get("resumo", {}) if Saves.vaga else {}
	_confirmando = false
	mostrar()
	Som.tocar("flagrante")


func opcoes() -> Array:
	var do_zero := "Começar do zero"
	if _save.is_empty():
		return [do_zero]
	return ["Voltar ao save do dia %d, %s" % [_save.dia, _save.hora], "E de novo: apaga o save deste espaço" if _confirmando else do_zero]


func _usar() -> void:
	if _save and escolhido == 0:
		voltar_ao_save.emit()
	elif _save and not _confirmando:
		_confirmando = true
	else:
		recomecar.emit()


func _escolher(i: int) -> void:
	super(i)
	_confirmando = false


func _mover(_x: int, y: int) -> void:
	_escolher(clampi(escolhido + y, 0, opcoes().size() - 1))


## Esc não escapa da cadeia.
func _voltar() -> void:
	pass


func _painel() -> Rect2:
	return Rect2(Vector2.ZERO, size)


func _opcao(i: int) -> Rect2:
	return Rect2(Vector2((size.x - OPCAO.x) / 2.0, size.y / 2.0 + 48 + i * (OPCAO.y + 6)), OPCAO)


func _indice_em(ponto: Vector2) -> int:
	for i in opcoes().size():
		if _opcao(i).has_point(ponto):
			return i
	return -1


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.04, 0.03, 0.06, 0.88))
	var meio := size.y / 2.0
	_escrever("FLAGRANTE!", Vector2(0, meio - 50), size.x, 44, COR_ILEGAL, HORIZONTAL_ALIGNMENT_CENTER)
	_escrever("A polícia achou a sua plantação.", Vector2(0, meio - 10), size.x, 18, COR_TEXTO, HORIZONTAL_ALIGNMENT_CENTER)
	_escrever("Você chegou ao dia %d e vendeu %d pizza%s." % [Relogio.dia(), _pizzas, "" if _pizzas == 1 else "s"], Vector2(0, meio + 18), size.x, 14, COR_FRACO, HORIZONTAL_ALIGNMENT_CENTER)
	var todas := opcoes()
	for i in todas.size():
		var area := _opcao(i)
		_redondo(area, Color("#a8442f") if i == escolhido else Color(1, 1, 1, 0.1), 7)
		_escrever(todas[i], area.position + Vector2(0, 20), area.size.x, 14, COR_TEXTO, HORIZONTAL_ALIGNMENT_CENTER, false)
	_teclas([["W", ""], ["S", "escolher"], ["E", "confirmar"]] if todas.size() > 1 else [["E", "confirmar"]], Vector2(size.x / 2.0, _opcao(todas.size()).position.y + 4), COR_TEXTO)
