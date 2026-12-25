class_name Minimapa
extends Control
## Relógio e mapa pequeno no canto da tela, que acompanha o jogador. É montado sozinho a
## partir das camadas do cenário: a cor de cada quadro fica no TileSet, no dado
## "cor_mapa". Lugares fora da área visível aparecem na borda, para guiar.

const CELULA := 4
const VISIVEL := Vector2(40, 26) # em quadros do cenário
const BORDA := 6
const RODAPE := 18
const CABECALHO := 20
const COR_FUNDO := Color("#23262f")
const COR_MOLDURA := Color("#59667c")
const COR_CONTORNO := Color("#14151b")

var _textura: ImageTexture
var _origem := Vector2.ZERO
var _tamanho_quadro := 32.0
var _jogador: Node2D
var _lugares := {}
## Onde espera quem fez a encomenda, ou INF.
var encomenda := Vector2.INF
## Outros pontos que se mexem ou aparecem, como o rival e a missão: o lugar e a cor.
var marcas: Array = []
## Lugares pequenos: o ponto, em quadros do mapa, e a cor.
var pontos := {}
var _posicao_desenhada := Vector2.INF
var _hora_desenhada := ""


func preparar(chao: TileMapLayer, moveis: TileMapLayer, jogador: Node2D, lugares: Dictionary) -> void:
	_jogador = jogador
	_lugares = lugares
	_origem = Vector2(chao.get_used_rect().position)
	_tamanho_quadro = float(chao.tile_set.tile_size.x)
	_textura = ImageTexture.create_from_image(gerar_imagem(chao, moveis))
	custom_minimum_size = VISIVEL * CELULA + Vector2(BORDA * 2, BORDA * 2 + RODAPE + CABECALHO)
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


static func nome_do_lugar(lugares: Dictionary, celula: Vector2i) -> String:
	for nome: String in lugares:
		# Primeiro a área, depois a cor, e no fim o que as obras aumentaram
		for parte: Variant in lugares[nome]:
			if parte is Rect2i and parte.has_point(celula):
				return nome
	return "Rua"


func _process(_delta: float) -> void:
	if _jogador and (encomenda != Vector2.INF or marcas or _jogador.global_position != _posicao_desenhada or Relogio.texto() != _hora_desenhada):
		queue_redraw()


func _draw() -> void:
	if _textura == null:
		return
	var tudo := Rect2(Vector2.ZERO, custom_minimum_size)
	draw_rect(tudo, COR_CONTORNO)
	draw_rect(tudo.grow(-1), COR_MOLDURA)
	draw_rect(tudo.grow(-4), COR_FUNDO)

	_posicao_desenhada = _jogador.global_position
	var no_bunker := Bunker.fica_em(_posicao_desenhada)
	# O bunker aparece no lugar da pizzaria, que está logo em cima
	var no_mapa := _posicao_desenhada - Vector2(0, Bunker.DESCIDA if no_bunker else 0.0)
	var celula := no_mapa / _tamanho_quadro - _origem
	var canto := (celula - VISIVEL / 2.0).clamp(Vector2.ZERO, (_textura.get_size() - VISIVEL).max(Vector2.ZERO))
	var tela := Rect2(Vector2(BORDA, BORDA + CABECALHO), VISIVEL * CELULA)
	draw_texture_rect_region(_textura, tela, Rect2(canto, VISIVEL))

	var todos := pontos.values() + _lugares.values().map(func(l: Array) -> Array: return [Vector2(l[0].get_center()), l[1]])
	for l: Array in todos:
		var ponto: Vector2 = tela.position + (l[0] - _origem - canto) * CELULA
		ponto = ponto.clamp(tela.position + Vector2(4, 4), tela.end - Vector2(4, 4))
		draw_rect(Rect2(ponto - Vector2(3.5, 3.5), Vector2(7, 7)), COR_CONTORNO)
		draw_rect(Rect2(ponto - Vector2(2.5, 2.5), Vector2(5, 5)), l[1])

	for m: Array in marcas + [[encomenda, Color("#d28cf0")]]:
		if m[0] == Vector2.INF:
			continue
		# Pisca, e na borda serve de guia
		var ponto: Vector2 = (tela.position + (m[0] / _tamanho_quadro - _origem - canto) * CELULA).clamp(tela.position + Vector2(5, 5), tela.end - Vector2(5, 5))
		var raio := 4.0 + absf(sin(Time.get_ticks_msec() / 260.0)) * 1.6
		draw_circle(ponto, raio + 1.5, COR_CONTORNO)
		draw_circle(ponto, raio, m[1])

	var eu := tela.position + (celula - canto) * CELULA
	draw_circle(eu, 4.5, COR_CONTORNO)
	draw_circle(eu, 3.2, Color.WHITE)

	_hora_desenhada = Relogio.texto()
	var largura := tudo.size.x - BORDA * 2 - 4
	draw_string(ThemeDB.fallback_font, Texto.no_pixel(self, Vector2(BORDA + 2, 20)), "%s, dia %d" % [Relogio.dia_da_semana(), Relogio.dia()],
		HORIZONTAL_ALIGNMENT_LEFT, largura, 12, Color("#ece6d6"))
	draw_string(ThemeDB.fallback_font, Texto.no_pixel(self, Vector2(BORDA + 2, 21)), _hora_desenhada,
		HORIZONTAL_ALIGNMENT_RIGHT, largura, 15, Color("#ffd35a"))

	draw_string(ThemeDB.fallback_font, Texto.no_pixel(self, Vector2(BORDA, tudo.size.y - 9)),
		"Bunker" if no_bunker else nome_do_lugar(_lugares, Vector2i(_posicao_desenhada / _tamanho_quadro)),
		HORIZONTAL_ALIGNMENT_CENTER, tudo.size.x - BORDA * 2, 12, Color("#ece6d6"))
