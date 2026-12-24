extends Control
## Embaixo da suspeita, o que está esperando no outro andar: do bunker dá para saber
## do balcão e do forno; de cima, das plantas.

const COR_CONTORNO := Color("#14151b")
const COR_TEXTO := Color("#ece6d6")
const COR_PRESSA := Color("#ffd35a")
const COR_ALERTA := Color("#ff6a55")

var pizzaria: Pizzaria
var forno: Forno
var bunker: Bunker

var _linhas := []


func _process(_delta: float) -> void:
	if pizzaria == null:
		return
	var agora := _do_balcao() if Bunker.fica_em(pizzaria.jogador.position) else _das_plantas()
	if agora != _linhas:
		_linhas = agora
		queue_redraw()


func _do_balcao() -> Array:
	var linhas := [["Água no regador: %d" % Estado.agua, COR_TEXTO]]
	var no_balcao := 0
	var na_mesa := 0
	for p in pizzaria.clientes():
		no_balcao += int(p.fase == Pessoa.Fase.QUER_PEDIR)
		na_mesa += int(p.fase == Pessoa.Fase.ESPERANDO)
	if no_balcao:
		linhas.append(["No balcão: %d" % no_balcao, COR_PRESSA])
	if na_mesa:
		linhas.append(["Esperando na mesa: %d" % na_mesa, COR_PRESSA])
	if forno.queimada():
		linhas.append(["Pizza queimada!", COR_ALERTA])
	elif forno.pronta():
		linhas.append(["Pizza pronta no forno!", COR_ALERTA])
	return linhas


func _das_plantas() -> Array:
	var linhas := []
	if bunker.prontas():
		linhas.append(["Plantas no ponto: %d" % bunker.prontas(), COR_PRESSA])
	if bunker.com_sede():
		linhas.append(["Plantas com sede: %d" % bunker.com_sede(), COR_TEXTO])
	return linhas


func _draw() -> void:
	var fonte := ThemeDB.fallback_font
	for i in _linhas.size():
		var onde := Vector2(0, 14 + i * 18)
		draw_string_outline(fonte, onde, _linhas[i][0], HORIZONTAL_ALIGNMENT_RIGHT, size.x, 12, 4, COR_CONTORNO)
		draw_string(fonte, onde, _linhas[i][0], HORIZONTAL_ALIGNMENT_RIGHT, size.x, 12, _linhas[i][1])
