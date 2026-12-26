extends Control
## Canto de baixo, à esquerda: vida, fome, energia e dinheiro em números pequenos e, embaixo
## deles, os espaços da mochila. As teclas de 1 a 6 usam o item de cada espaço.

const ESPACO := 42.0
const VAO := 4.0
const LINHA := 18.0
const ICONE := 16.0
const TAMANHO := Vector2((ESPACO + VAO) * 7 - VAO, LINHA * 5 + 6 + ESPACO)
const TEMPO_DO_RECADO := 2.0

const COR_FUNDO := Color(0.09, 0.11, 0.16, 0.6)
const COR_BORDA := Color(0.82, 0.88, 0.96, 0.75)
const COR_CONTORNO := Color("#14151b")
const COR_TEXTO := Color("#f4f1e6")
const COR_ALERTA := Color("#ff6a55")
const COR_LIMPO := Color("#a5e39a")
const COR_SUJO := Color("#d9a6e8")

## Ícones de 24x24 lado a lado: coração, pizza, nota limpa, nota suja e lua.
@export var icones: Texture2D
## Folha de 32x32 com todos os itens (arte/itens.png).
@export var itens: Texture2D

var _ultimo := []
var _recado := ""
var _tempo_do_recado := 0.0


func _process(delta: float) -> void:
	_tempo_do_recado -= delta
	# Só redesenha quando algo visível muda
	var pisca := Estado.com_fome() and Time.get_ticks_msec() / 400 % 2 == 0
	var agora := [roundi(Estado.vida), roundi(Estado.barriga), Estado.dinheiro_limpo, Estado.dinheiro_sujo,
		pisca, _recado if _tempo_do_recado > 0 else "", Estado.mochila.hash(), ceili(Estado.energia), Estado.bolsa.hash()]
	if agora != _ultimo:
		_ultimo = agora
		queue_redraw()


## Recado curto em cima dos itens, de quem usou um deles. O resto vai em Avisos.
func avisar(texto: String, tempo := TEMPO_DO_RECADO) -> void:
	_recado = texto
	_tempo_do_recado = tempo


func _unhandled_input(event: InputEvent) -> void:
	# Escondida, no meio de uma conversa, ninguém come sem ver
	if not visible:
		return
	for i in Estado.ESPACOS:
		if event.is_action_pressed("item_%d" % (i + 1)):
			avisar(Estado.usar(i))
			get_viewport().set_input_as_handled()


func _draw() -> void:
	if _ultimo.is_empty():
		return
	_numero(0, str(_ultimo[0]), COR_ALERTA if _ultimo[0] <= 25 else COR_TEXTO)
	_numero(1, str(_ultimo[1]), COR_ALERTA if _ultimo[4] else COR_TEXTO)
	_numero(2, str(_ultimo[7]), COR_ALERTA if _ultimo[7] < Estado.SONO else COR_TEXTO, 4)
	_numero(3, Estado.em_reais(_ultimo[2]), COR_LIMPO, 2)
	_numero(4, Estado.em_reais(_ultimo[3]), COR_SUJO, 3)
	for i in Estado.ESPACOS:
		_espaco(i)
	if Estado.bolsa:
		_mochila_grande()
	_escrever(_ultimo[5], Vector2(110, size.y - ESPACO - 8), 400, 12, COR_TEXTO, HORIZONTAL_ALIGNMENT_LEFT)


func _numero(linha: int, texto: String, cor: Color, icone := linha) -> void:
	var y := linha * LINHA
	var largura := ThemeDB.fallback_font.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	draw_rect(Rect2(8, y + 1, maxf(largura + 18, 44), LINHA - 2), COR_FUNDO)
	draw_texture_rect_region(icones, Rect2(0, y + 1, ICONE, ICONE), Rect2(icone * 24, 0, 24, 24))
	_escrever(texto, Vector2(21, y + 13), -1, 12, cor, HORIZONTAL_ALIGNMENT_LEFT)


func _espaco(i: int) -> void:
	var area := Rect2(i * (ESPACO + VAO), size.y - ESPACO, ESPACO, ESPACO)
	draw_rect(area, COR_FUNDO)
	var a := area.position
	var b := Vector2(area.end.x, a.y)
	var c := area.end
	var d := Vector2(a.x, c.y)
	for lado: Array in [[a, b], [b, c], [c, d], [d, a]]:
		draw_dashed_line(lado[0], lado[1], COR_BORDA, 1.5, 6.0)
	var guardado: Dictionary = Estado.mochila[i]
	if not guardado.is_empty():
		draw_texture_rect_region(itens, Rect2(a + Vector2(5, 6), Vector2(32, 32)), Itens.regiao(guardado.item))
		if Itens.LISTA[guardado.item].has("ilegal"):
			draw_circle(Vector2(b.x - 7, b.y + 7), 3.5, COR_ALERTA)
		if guardado.quantos > 1:
			_escrever("x%d" % guardado.quantos, Vector2(a.x, c.y - 3), ESPACO - 3, 10, COR_TEXTO, HORIZONTAL_ALIGNMENT_RIGHT)
	_escrever(str(i + 1), a + Vector2(4, 11), -1, 10, COR_TEXTO, HORIZONTAL_ALIGNMENT_LEFT)


## A mochila grande, ao lado: a tecla e quantos lugares estão ocupados.
func _mochila_grande() -> void:
	var a := Vector2(Estado.ESPACOS * (ESPACO + VAO), size.y - ESPACO)
	draw_rect(Rect2(a, Vector2(ESPACO, ESPACO)), COR_FUNDO)
	draw_rect(Rect2(a, Vector2(ESPACO, ESPACO)), COR_BORDA, false, 1.5)
	draw_texture_rect_region(itens, Rect2(a + Vector2(5, 5), Vector2(32, 32)), Itens.regiao("mochila_grande"))
	var ocupados := Estado.bolsa.filter(func(e: Dictionary) -> bool: return not e.is_empty())
	if ocupados.any(func(e: Dictionary) -> bool: return Itens.LISTA[e.item].has("ilegal")):
		draw_circle(a + Vector2(ESPACO - 7, 7), 3.5, COR_ALERTA)
	_escrever("%d/%d" % [ocupados.size(), Estado.bolsa.size()], a + Vector2(0, ESPACO - 3), ESPACO - 3, 10, COR_TEXTO, HORIZONTAL_ALIGNMENT_RIGHT)
	_escrever("F", a + Vector2(4, 11), -1, 10, COR_TEXTO, HORIZONTAL_ALIGNMENT_LEFT)


func _escrever(texto: String, onde: Vector2, largura: float, tamanho: int, cor: Color, lado: HorizontalAlignment) -> void:
	var fonte := ThemeDB.fallback_font
	onde = Texto.no_pixel(self, onde)
	draw_string_outline(fonte, onde, texto, lado, largura, tamanho, 4, COR_CONTORNO)
	draw_string(fonte, onde, texto, lado, largura, tamanho, cor)
