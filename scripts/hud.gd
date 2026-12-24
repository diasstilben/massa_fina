extends Control
## Painel do canto de cima, à esquerda: vida, fome, dinheiro limpo e dinheiro sujo.

const TAMANHO := Vector2(172, 112)
const ICONE := 20.0
const LINHA := 24.0
const COR_FUNDO := Color("#23262f")
const COR_MOLDURA := Color("#59667c")
const COR_CONTORNO := Color("#14151b")
const COR_VAZIO := Color("#3a3f4c")
const COR_VIDA := Color("#d8453c")
const COR_BARRIGA := Color("#e39a35")
const COR_LIMPO := Color("#a5e39a")
const COR_SUJO := Color("#d9a6e8")

## Ícones de 24x24 lado a lado: coração, pizza, nota limpa e nota suja.
@export var icones: Texture2D

var _ultimo := []


func _ready() -> void:
	custom_minimum_size = TAMANHO


func _process(_delta: float) -> void:
	# Só redesenha quando algo visível muda
	var pisca := Estado.com_fome() and Time.get_ticks_msec() / 400 % 2 == 0
	var agora := [roundi(Estado.vida), roundi(Estado.barriga), Estado.dinheiro_limpo, Estado.dinheiro_sujo, pisca]
	if agora != _ultimo:
		_ultimo = agora
		queue_redraw()


func _draw() -> void:
	if _ultimo.is_empty():
		return
	var tudo := Rect2(Vector2.ZERO, TAMANHO)
	draw_rect(tudo, COR_CONTORNO)
	draw_rect(tudo.grow(-1), COR_MOLDURA)
	draw_rect(tudo.grow(-4), COR_FUNDO)
	_barra(0, _ultimo[0], COR_VIDA, str(_ultimo[0]))
	_barra(1, _ultimo[1], Color.WHITE if _ultimo[4] else COR_BARRIGA, "Com fome!" if Estado.com_fome() else str(_ultimo[1]))
	_dinheiro(2, _ultimo[2], COR_LIMPO)
	_dinheiro(3, _ultimo[3], COR_SUJO)


func _icone(linha: int) -> void:
	draw_texture_rect_region(icones, Rect2(9, 8 + linha * LINHA, ICONE, ICONE), Rect2(linha * 24, 0, 24, 24))


func _barra(linha: int, valor: float, cor: Color, texto: String) -> void:
	_icone(linha)
	var area := Rect2(35, 11 + linha * LINHA, 126, 14)
	draw_rect(area, COR_CONTORNO)
	var dentro := area.grow(-2)
	draw_rect(dentro, COR_VAZIO)
	dentro.size.x *= valor / Estado.MAXIMO
	draw_rect(dentro, cor)
	draw_rect(Rect2(dentro.position, Vector2(dentro.size.x, 3)), cor.lightened(0.3))
	_escrever(texto, Vector2(area.position.x, area.end.y - 3), area.size.x, 10, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)


func _dinheiro(linha: int, centavos: int, cor: Color) -> void:
	_icone(linha)
	_escrever(Estado.em_reais(centavos), Vector2(36, 23 + linha * LINHA), 126, 14, cor, HORIZONTAL_ALIGNMENT_LEFT)


func _escrever(texto: String, onde: Vector2, largura: float, tamanho: int, cor: Color, lado: HorizontalAlignment) -> void:
	var fonte := ThemeDB.fallback_font
	draw_string_outline(fonte, onde, texto, lado, largura, tamanho, 4, COR_CONTORNO)
	draw_string(fonte, onde, texto, lado, largura, tamanho, cor)
