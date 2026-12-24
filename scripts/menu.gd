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

## Folha de 32x32 com todos os itens (arte/itens.png).
@export var icones: Texture2D

var jogador: Jogador
var escolhido := 0
var recado := ""


func preparar(dono: Jogador) -> void:
	jogador = dono
	hide()


func mostrar() -> void:
	escolhido = 0
	recado = ""
	jogador.ocupado = true
	show()
	queue_redraw()


func fechar() -> void:
	hide()
	jogador.ocupado = false


func _process(_delta: float) -> void:
	if visible:
		queue_redraw()


func _input(event: InputEvent) -> void:
	if not visible or not event is InputEventKey:
		return
	if event.is_action_pressed("ui_cancel"):
		_voltar()
	elif event.is_action_pressed("interagir"):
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

func _escurecer() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.55))


func _item(item: String, onde: Rect2, cor := Color.WHITE) -> void:
	draw_texture_rect_region(icones, onde, Itens.regiao(item), cor)


func _escrever(texto: String, onde: Vector2, largura: float, tamanho: int, cor: Color, lado := HORIZONTAL_ALIGNMENT_LEFT, contorno := true) -> void:
	var fonte := ThemeDB.fallback_font
	if contorno:
		draw_string_outline(fonte, onde, texto, lado, largura, tamanho, 4, COR_ESCURO)
	draw_string(fonte, onde, texto, lado, largura, tamanho, cor)
