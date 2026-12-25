class_name Menu
extends Control
## Base das telas que abrem por cima do jogo (geladeira, baú e celular). Cuida do
## teclado, do mouse e de deixar o personagem parado. O jogo continua correndo.

const COR_ESCURO := Color("#14151b")
const COR_FUNDO := Color("#23262f")
const COR_TEXTO := Color("#ece6d6")
const COR_FRACO := Color("#8d99ae")
const COR_ESCOLHIDO := Color("#ffd35a")
const COR_BOM := Color("#a5e39a")
const COR_ILEGAL := Color("#ff6a55")
const ENTRADA := 0.16 # segundos para a tela aparecer

## Folha de 32x32 com todos os itens (arte/itens.png).
@export var icones: Texture2D

var jogador: Jogador
var escolhido := 0
var recado := ""
var _idade := 0.0


func preparar(dono: Jogador) -> void:
	jogador = dono
	hide()


func mostrar() -> void:
	escolhido = 0
	recado = ""
	_idade = 0.0
	jogador.ocupado = true
	Som.tocar("abrir")
	show()
	queue_redraw()


func fechar() -> void:
	if visible:
		Som.tocar("fechar")
	hide()
	jogador.ocupado = false


func _process(delta: float) -> void:
	if visible:
		_idade += delta
		queue_redraw()


func _input(event: InputEvent) -> void:
	if not visible or not event is InputEventKey:
		return
	if event.is_action_pressed("ui_cancel"):
		_voltar()
	elif event.is_action_pressed("interagir"):
		Som.tocar("clique")
		_usar()
	elif event.is_action_pressed("pegar"):
		_segunda()
	elif event.is_action_pressed("andar_direita", true):
		_mover(1, 0)
	elif event.is_action_pressed("andar_esquerda", true):
		_mover(-1, 0)
	elif event.is_action_pressed("andar_baixo", true):
		_mover(0, 1)
	elif event.is_action_pressed("andar_cima", true):
		_mover(0, -1)
	else:
		return
	get_viewport().set_input_as_handled()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var i := _indice_em(event.position)
		if i >= 0 and i != escolhido:
			_escolher(i)
	elif event is InputEventMouseButton and event.pressed:
		var i := _indice_em(event.position)
		match event.button_index:
			MOUSE_BUTTON_LEFT:
				if not _painel().has_point(event.position):
					fechar()
				elif i >= 0:
					_escolher(i)
					Som.tocar("clique")
					_usar()
			MOUSE_BUTTON_RIGHT:
				if i >= 0:
					_escolher(i)
					_segunda()
			MOUSE_BUTTON_WHEEL_DOWN:
				_mover(0, 1)
			MOUSE_BUTTON_WHEEL_UP:
				_mover(0, -1)


func _escolher(i: int) -> void:
	if i != escolhido:
		Som.tocar("tique")
	escolhido = i
	recado = ""


# --- cada tela troca o que precisar ---

## Tecla E ou clique.
func _usar() -> void:
	pass


## Tecla Q ou clique com o botão direito.
func _segunda() -> void:
	pass


## Tecla Esc.
func _voltar() -> void:
	fechar()


func _mover(_x: int, _y: int) -> void:
	pass


func _painel() -> Rect2:
	return Rect2()


## Qual opção está embaixo do ponto, ou -1.
func _indice_em(_ponto: Vector2) -> int:
	return -1


# --- desenho ---

## Escurece o jogo atrás e põe a tela no lugar, com o movimento de abrir.
func _escurecer() -> void:
	var quanto := ease(clampf(_idade / ENTRADA, 0.0, 1.0), 0.3)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.55 * quanto))
	draw_set_transform_matrix(_entrada(quanto))


## Cresce um pouquinho a partir do meio.
func _entrada(quanto: float) -> Transform2D:
	var escala := lerpf(0.9, 1.0, quanto)
	return Transform2D(0.0, Vector2(escala, escala), 0.0, _painel().get_center() * (1.0 - escala))


func _redondo(area: Rect2, cor: Color, raio: int) -> void:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = cor
	estilo.set_corner_radius_all(raio)
	draw_style_box(estilo, area)


## Janela com sombra, borda clara e o título em cima.
func _moldura(painel: Rect2, cor: Color, titulo: String, cor_do_titulo := COR_TEXTO) -> void:
	_redondo(Rect2(painel.position + Vector2(0, 7), painel.size).grow(6), Color(0, 0, 0, 0.35), 16)
	_redondo(painel.grow(5), COR_ESCURO, 14)
	_redondo(painel.grow(3), cor.lightened(0.3), 12)
	_redondo(painel.grow_individual(3, 0, 3, 3), cor.darkened(0.25), 11)
	_redondo(painel.grow_individual(1, 1, 1, 0), cor, 10)
	_escrever(titulo, painel.position + Vector2(0, 23), painel.size.x, 16, cor_do_titulo, HORIZONTAL_ALIGNMENT_CENTER, cor_do_titulo.get_luminance() > 0.5)


func _largura(texto: String, tamanho: int) -> float:
	return ThemeDB.fallback_font.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x


## O começo do texto, com reticências se não couber.
func _cortar(texto: String, largura: float, tamanho: int) -> String:
	if _largura(texto, tamanho) <= largura:
		return texto
	while texto and _largura(texto + "...", tamanho) > largura:
		texto = texto.left(-1)
	return texto.strip_edges() + "..."


## Desenho de uma tecla. Devolve a largura dela.
func _tecla(letra: String, onde: Vector2, altura := 15.0) -> float:
	var largura := maxf(altura, _largura(letra, 10) + 9.0)
	_redondo(Rect2(onde, Vector2(largura, altura + 2)), Color("#8d99ae"), 4)
	_redondo(Rect2(onde, Vector2(largura, altura)), Color("#f8f5ec"), 4)
	_escrever(letra, onde + Vector2(0, altura / 2.0 + 4), largura, 10, COR_ESCURO, HORIZONTAL_ALIGNMENT_CENTER, false)
	return largura


## Fileira de teclas com o que cada uma faz, centralizada em meio.x.
func _teclas(lista: Array, meio: Vector2, cor := COR_FRACO) -> void:
	var total := -10.0
	for t: Array in lista:
		total += maxf(15.0, _largura(t[0], 10) + 9.0) + 5.0 + _largura(t[1], 11) + (10.0 if t[1] else 0.0)
	var x := meio.x - total / 2.0
	for t: Array in lista:
		x += _tecla(t[0], Vector2(x, meio.y)) + 5.0
		_escrever(t[1], Vector2(x, meio.y + 12), -1, 11, cor, HORIZONTAL_ALIGNMENT_LEFT, false)
		x += _largura(t[1], 11) + (10.0 if t[1] else 0.0)


## Caixa escura de baixo: nome e texto do item, e o recado ou as teclas.
func _ficha(caixa: Rect2, nome: String, texto: String, nota: String, cor_da_nota: Color, teclas: Array) -> void:
	_redondo(caixa.grow(2), COR_ESCURO, 9)
	_redondo(caixa, COR_FUNDO, 8)
	var x := caixa.position.x + 10
	var largura := caixa.size.x - 20
	_escrever(nome, Vector2(x, caixa.position.y + 18), largura, 14, COR_ESCOLHIDO, HORIZONTAL_ALIGNMENT_LEFT, false)
	if nota:
		var tamanho := _largura(nota, 10) + 14.0
		_redondo(Rect2(caixa.end.x - tamanho - 8, caixa.position.y + 6, tamanho, 16), Color(cor_da_nota, 0.2), 8)
		_escrever(nota, Vector2(caixa.end.x - tamanho - 8, caixa.position.y + 18), tamanho, 10, cor_da_nota, HORIZONTAL_ALIGNMENT_CENTER, false)
	_escrever(texto, Vector2(x, caixa.position.y + 35), largura, 11, COR_TEXTO, HORIZONTAL_ALIGNMENT_LEFT, false)
	if recado:
		_escrever(recado, Vector2(x, caixa.end.y - 9), largura, 13, COR_ESCOLHIDO, HORIZONTAL_ALIGNMENT_CENTER, false)
	else:
		_teclas(teclas, Vector2(caixa.get_center().x, caixa.end.y - 22))


## Quantidade no canto de um espaço.
func _quantos(n: int, area: Rect2) -> void:
	var largura := _largura(str(n), 11) + 9.0
	_redondo(Rect2(area.end - Vector2(largura + 1, 16), Vector2(largura, 15)), Color(COR_ESCURO, 0.85), 5)
	_escrever(str(n), area.end - Vector2(largura + 1, 4), largura, 11, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, false)


func _item(item: String, onde: Rect2, cor := Color.WHITE) -> void:
	draw_texture_rect_region(icones, onde, Itens.regiao(item), cor)


func _escrever(texto: String, onde: Vector2, largura: float, tamanho: int, cor: Color, lado := HORIZONTAL_ALIGNMENT_LEFT, contorno := true) -> void:
	var fonte := ThemeDB.fallback_font
	onde = Texto.no_pixel(self, onde)
	if contorno:
		draw_string_outline(fonte, onde, texto, lado, largura, tamanho, 4, COR_ESCURO)
	draw_string(fonte, onde, texto, lado, largura, tamanho, cor)
