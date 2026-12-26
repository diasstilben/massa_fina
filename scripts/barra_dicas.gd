class_name BarraDicas
extends Control
## No alto da tela: a meta de agora, com o que fazer e quanto falta. Embaixo dela, o
## perigo do momento ou uma dica. A tecla H esconde a meta e as dicas; perigo aparece
## sempre. Depois do acordo, quem fala da pizzaria e do esquema é o Paulinho, com o rosto
## dele; fome, sono e o resto do jogo não têm dono. No tutorial, a tecla P pula tudo.

const LETRA := 10
const COR_FUNDO := Color(0.1, 0.12, 0.17, 0.92)
const COR_CONTORNO := Color("#14151b")
const COR_TEXTO := Color("#f4f1e6")
const COR_META := Color("#ffd35a")
const COR_FEITO := Color("#6fcf6a")
const COR_PERIGO := Color("#ff5f4c")
const COR_DICA := Color("#6ec3ff")
## Segundos para apertar P de novo e pular mesmo.
const CONFIRMAR := 3.0
const COR_DO_ZE := Color("#c98cf0")
const ENTRADA := 6.0 # quanto mais alto, mais rápido o cartão de baixo aparece

@export var itens: Texture2D
@export var obras: Texture2D
@export var contatos: Texture2D

var metas: Metas
var escondida := false
var _de_baixo := {}
var _forca := 0.0
var _confirmando := 0.0


func _process(delta: float) -> void:
	if metas == null:
		return
	# Com um menu aberto, sai da frente
	visible = not metas.pizzaria.jogador.ocupado
	_confirmando -= delta
	var novo := metas.perigo()
	if novo:
		novo.cor = COR_PERIGO
		novo.rotulo = "CUIDADO"
	elif not escondida and not Metas.no_tutorial() and metas.agora():
		novo = metas.agora()
		novo.cor = COR_FEITO
		novo.rotulo = "AGORA"
	elif not escondida and metas.dica():
		novo = {"texto": "", "dica": metas.dica(), "icone": "dica", "cor": COR_DICA, "rotulo": "DICA"}
	if novo:
		if Estado.no_esquema and not novo.get("do_jogo", novo.dica in Metas.DICAS_DO_JOGO):
			novo.do_ze = true
			if novo.rotulo != "CUIDADO":
				novo.cor = COR_DO_ZE
				novo.rotulo = "PAULINHO"
		_de_baixo = novo
	_forca = move_toward(_forca, 1.0 if novo else 0.0, delta * ENTRADA)
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("dicas"):
		escondida = not escondida
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("pular") and visible and Metas.no_tutorial():
		get_viewport().set_input_as_handled()
		if _confirmando > 0.0:
			Metas.pular_tutorial()
			Som.tocar("certo")
		else:
			_confirmando = CONFIRMAR
			Som.tocar("tique")


func _draw() -> void:
	if metas == null:
		return
	var y := 0.0
	if escondida:
		_tecla("H", Vector2(size.x / 2.0 - 34, 0))
		_escrever("mostrar dicas", Vector2(size.x / 2.0 - 14, 12), 90, 10, Color(COR_TEXTO, 0.8))
		y = 24.0
	else:
		var meta := metas.da_vez()
		var fez: int = meta.quanto if metas.festejando() else metas.feito()
		var do_ze := Metas.no_tutorial()
		var cor := COR_FEITO if metas.festejando() else COR_DO_ZE if do_ze else COR_META
		var cartao := {"texto": "Feito! " + meta.texto if metas.festejando() else meta.texto, "dica": meta.dica, "icone": meta.icone, "cor": cor,
			"rotulo": "%d/%d" % [fez, meta.quanto], "parte": float(fez) / meta.quanto, "premio": meta.premio}
		cartao.do_ze = Estado.no_esquema
		y = _cartao(cartao, 0.0, 1.0) + 6.0
		if do_ze:
			_tecla("P", Vector2(size.x / 2.0 - 52, y - 2))
			_escrever("aperte de novo para pular" if _confirmando > 0.0 else "pular o tutorial", Vector2(size.x / 2.0 - 32, y + 10), 160, 10, COR_META if _confirmando > 0.0 else Color(COR_TEXTO, 0.8))
			y += 20.0
	if _forca > 0.0 and _de_baixo:
		_cartao(_de_baixo, y - (1.0 - _forca) * 10.0, _forca)


## Desenha e devolve onde ele termina.
func _cartao(c: Dictionary, y: float, forca: float) -> float:
	var fonte := ThemeDB.fallback_font
	var largura := size.x - 128.0
	var texto := fonte.get_multiline_string_size(c.dica, HORIZONTAL_ALIGNMENT_LEFT, largura, LETRA)
	var titulo := 16.0 if c.texto else 0.0
	var altura := maxf(36.0, texto.y + titulo + 11.0 + (4.0 if c.has("parte") else 0.0))
	var area := Rect2(0, y, size.x, altura)
	var fundo := COR_FUNDO
	if c.cor == COR_PERIGO:
		# Pulsa, para chamar o olho
		fundo = COR_FUNDO.lerp(Color(0.45, 0.1, 0.1, 0.95), 0.5 + 0.3 * sin(Time.get_ticks_msec() / 160.0))
	_redondo(area.grow(2), Color(COR_CONTORNO, forca), 11)
	_redondo(area, Color(c.cor, forca), 9)
	_redondo(area.grow(-1.5), Color(fundo, fundo.a * forca), 8)
	_redondo(Rect2(7, y + altura / 2.0 - 16, 32, 32), Color(c.cor, 0.2 * forca), 7)
	if c.get("do_ze", false):
		# O rosto de quem fala e, no canto, o assunto
		_icone("ze", Rect2(9, y + altura / 2.0 - 14, 28, 28), forca)
		if c.icone != "dica":
			_redondo(Rect2(25, y + altura / 2.0 + 1, 18, 18), Color(COR_CONTORNO, 0.9 * forca), 5)
			_icone(c.icone, Rect2(26, y + altura / 2.0 + 2, 16, 16), forca)
	else:
		_icone(c.icone, Rect2(9, y + altura / 2.0 - 14, 28, 28), forca)
	if c.texto:
		_escrever(c.texto, Vector2(48, y + 18), size.x - 120, 13, Color(c.cor, forca))
	Texto.varias_linhas(self, Vector2(48, y + titulo + 17), c.dica, HORIZONTAL_ALIGNMENT_LEFT, largura, LETRA, -1, Color(COR_TEXTO, forca))
	_escrever(c.rotulo, Vector2(size.x - 76, y + 18), 66, 12 if c.has("parte") else 10, Color(c.cor, forca), HORIZONTAL_ALIGNMENT_RIGHT)
	if c.has("parte"):
		if c.premio:
			_escrever("+" + Estado.em_reais(c.premio).trim_suffix(",00"), Vector2(size.x - 76, y + 34), 66, 11, Color("#a5e39a"), HORIZONTAL_ALIGNMENT_RIGHT)
		var barra := Rect2(48, area.end.y - 8, size.x - 58, 4)
		_redondo(barra, Color(0, 0, 0, 0.5), 2)
		if c.parte > 0.0:
			_redondo(Rect2(barra.position, Vector2(maxf(barra.size.x * c.parte, 4.0), 4)), c.cor, 2)
	return area.end.y


func _icone(icone: String, onde: Rect2, forca: float) -> void:
	if icone == "ze":
		draw_texture_rect_region(contatos, onde.grow(2), Rect2(32, 0, 32, 32), Color(1, 1, 1, forca))
	elif Obras.ICONES.has(icone):
		draw_texture_rect_region(obras, onde, Obras.regiao(icone), Color(1, 1, 1, forca))
	else:
		draw_texture_rect_region(itens, onde, Itens.regiao(icone), Color(1, 1, 1, forca))


func _tecla(letra: String, onde: Vector2) -> void:
	_redondo(Rect2(onde, Vector2(15, 17)), Color("#8d99ae"), 4)
	_redondo(Rect2(onde, Vector2(15, 15)), COR_TEXTO, 4)
	_escrever(letra, onde + Vector2(0, 12), 15, 11, COR_CONTORNO, HORIZONTAL_ALIGNMENT_CENTER)


func _redondo(area: Rect2, cor: Color, raio: int) -> void:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = cor
	estilo.set_corner_radius_all(raio)
	draw_style_box(estilo, area)


func _escrever(texto: String, onde: Vector2, largura: float, tamanho: int, cor: Color, lado := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	draw_string(ThemeDB.fallback_font, Texto.no_pixel(self, onde), texto, lado, largura, tamanho, cor)
