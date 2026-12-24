class_name Minimapa
extends Control
## Mapa pequeno no canto da tela. É montado sozinho a partir das camadas do
## cenário: a cor de cada quadro fica no TileSet, no dado "cor_mapa".

const CELULA := 4
const BORDA := 6
const RODAPE := 18
const COR_FUNDO := Color("#23262f")
const COR_MOLDURA := Color("#59667c")
const COR_CONTORNO := Color("#14151b")
const COR_JOGADOR := Color("#ff5a48")

@export var nome_do_lugar := "Massa Fina"

var _textura: ImageTexture
var _origem := Vector2.ZERO
var _tamanho_quadro := 32.0
var _jogador: Node2D
var _posicao_desenhada := Vector2.INF


func preparar(chao: TileMapLayer, moveis: TileMapLayer, jogador: Node2D) -> void:
	_jogador = jogador
	_origem = Vector2(chao.get_used_rect().position)
	_tamanho_quadro = float(chao.tile_set.tile_size.x)
	var imagem := gerar_imagem(chao, moveis)
	_textura = ImageTexture.create_from_image(imagem)
	var mapa := Vector2(imagem.get_size()) * CELULA
	custom_minimum_size = mapa + Vector2(BORDA * 2, BORDA * 2 + RODAPE)
	# Gruda no canto de cima, à direita
	offset_left = offset_right - custom_minimum_size.x
	offset_bottom = offset_top + custom_minimum_size.y
	queue_redraw()


## Um pixel por quadro do cenário.
static func gerar_imagem(chao: TileMapLayer, moveis: TileMapLayer) -> Image:
	var area := chao.get_used_rect()
	var imagem := Image.create(area.size.x, area.size.y, false, Image.FORMAT_RGBA8)
	for camada: TileMapLayer in [chao, moveis]:
		for celula in camada.get_used_cells():
			if area.has_point(celula):
				var cor: Color = camada.get_cell_tile_data(celula).get_custom_data("cor_mapa")
				imagem.set_pixelv(celula - area.position, cor)
	return imagem


func _process(_delta: float) -> void:
	if _jogador and _jogador.global_position != _posicao_desenhada:
		queue_redraw()


func _draw() -> void:
	if _textura == null:
		return
	var tudo := Rect2(Vector2.ZERO, custom_minimum_size)
	draw_rect(tudo, COR_CONTORNO)
	draw_rect(tudo.grow(-1), COR_MOLDURA)
	draw_rect(tudo.grow(-4), COR_FUNDO)
	var canto := Vector2(BORDA, BORDA)
	draw_texture_rect(_textura, Rect2(canto, _textura.get_size() * CELULA), false)

	_posicao_desenhada = _jogador.global_position
	var ponto := canto + (_posicao_desenhada / _tamanho_quadro - _origem) * CELULA
	draw_circle(ponto, 4.5, COR_CONTORNO)
	draw_circle(ponto, 3.2, COR_JOGADOR)

	draw_string(ThemeDB.fallback_font, Vector2(BORDA, tudo.size.y - 9), nome_do_lugar,
		HORIZONTAL_ALIGNMENT_CENTER, tudo.size.x - BORDA * 2, 12, Color("#ece6d6"))
