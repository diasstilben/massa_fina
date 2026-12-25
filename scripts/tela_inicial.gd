class_name TelaInicial
extends Menu
## A primeira tela: novo jogo, continuar, opções e sair. Continuar fica apagado até o
## jogo ter como salvar.

enum Pagina { PRINCIPAL, OPCOES }

const JOGO := "res://cenas/cidade.tscn"
## O desenho tem 456x256 e aparece com o dobro do tamanho. Tudo aqui usa essa medida.
const DESENHO := Vector2(912, 512)
const LINHA := 33.0
const CAIXA := Rect2(20, 352, 372, 148)
const NEON := Rect2(778, 186, 42, 42)
const CHAMINE := Vector2(780, 94)
const SAIDA := 0.7 # segundos até escurecer tudo
const VOLTA_DO_CARRO := 13.0 # segundos

@export var fundo: Texture2D
@export var logo: Texture2D
@export var pizzas: Texture2D
@export var carro: Texture2D

var _pagina := Pagina.PRINCIPAL
var _saindo := -1.0


func _ready() -> void:
	Som.musica("tema")


## Troca a pergunta do Menu: aqui não tem personagem para deixar parado.
func fechar() -> void:
	pass


## O nome de cada linha e o valor dela, nas opções.
func linhas() -> Array:
	if _pagina == Pagina.PRINCIPAL:
		return [["Novo jogo", ""], ["Continuar", "em breve"], ["Opções", ""], ["Sair", ""]]
	return [["Música", Som.volume_da_musica], ["Efeitos", Som.volume_dos_efeitos], ["Tela cheia", "sim" if Janela.tela_cheia() else "não"], ["Voltar", ""]]


func _process(delta: float) -> void:
	super(delta)
	if _saindo >= 0.0:
		_saindo += delta
		if _saindo >= SAIDA:
			set_process(false)
			Estado.recomecar()
			Relogio.minutos = Relogio.INICIO
			get_tree().change_scene_to_file(JOGO)


func _input(event: InputEvent) -> void:
	if _saindo >= 0.0 or not event is InputEventKey:
		return
	if event.is_action_pressed("ui_accept"):
		_usar()
		get_viewport().set_input_as_handled()
	elif _pagina == Pagina.PRINCIPAL and event.is_action_pressed("ui_cancel"):
		# Quem cuida do Esc é a Janela, que sai da tela cheia
		return
	else:
		super(event)


func _gui_input(event: InputEvent) -> void:
	if _saindo < 0.0:
		super(event)


func _mover(x: int, y: int) -> void:
	if y != 0:
		_escolher(posmod(escolhido + y, linhas().size()))
	elif _pagina == Pagina.OPCOES:
		_mudar(x)


func _voltar() -> void:
	_abrir(Pagina.PRINCIPAL, 2)


func _abrir(pagina: Pagina, linha: int) -> void:
	_pagina = pagina
	escolhido = linha
	recado = ""


func _usar() -> void:
	if _pagina == Pagina.OPCOES:
		if escolhido == 3:
			Som.tocar("fechar")
			_voltar()
		else:
			_mudar(1)
		return
	match escolhido:
		0:
			_saindo = 0.0
			Som.tocar("novo_jogo")
			Som.musica("")
		1:
			recado = "O jogo ainda não salva. Vem aí!"
			Som.tocar("errado")
		2:
			Som.tocar("abrir")
			_abrir(Pagina.OPCOES, 0)
		3:
			get_tree().quit()


## Aumenta ou diminui a opção. Passando do máximo, volta para o zero.
func _mudar(quanto: int) -> void:
	match escolhido:
		0: Som.volume_da_musica = posmod(Som.volume_da_musica + quanto, Som.MAXIMO + 1)
		1: Som.volume_dos_efeitos = posmod(Som.volume_dos_efeitos + quanto, Som.MAXIMO + 1)
		2: Janela.usar_tela_cheia(not Janela.tela_cheia())
		_: return
	Som.mudo = false
	Som.guardar_opcoes()
	Som.tocar("clique")


# --- onde fica cada coisa ---

## O desenho cobre a tela toda, encostado no canto de baixo, à esquerda.
func _escala() -> float:
	return maxf(size.x / DESENHO.x, size.y / DESENHO.y)


func _origem() -> Vector2:
	return Vector2(0, size.y - DESENHO.y * _escala())


func _painel() -> Rect2:
	return Rect2(Vector2.ZERO, size)


func _linha(i: int) -> Rect2:
	return Rect2(CAIXA.position + Vector2(6, 6 + i * LINHA), Vector2(CAIXA.size.x - 12, LINHA - 3))


func _indice_em(ponto: Vector2) -> int:
	for i in linhas().size():
		if _linha(i).has_point((ponto - _origem()) / _escala()):
			return i
	return -1


# --- desenho ---

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#15163a"))
	draw_set_transform(_origem(), 0.0, Vector2.ONE * _escala())
	draw_texture_rect(fundo, Rect2(Vector2.ZERO, DESENHO), false)
	_desenhar_ceu()
	_desenhar_neon()
	_desenhar_carro()
	draw_texture_rect(logo, Rect2(Vector2(30, 22 + roundf(sin(_idade * 1.6) * 3.0)), logo.get_size() * 2.0), false)
	_desenhar_menu()
	draw_set_transform(Vector2.ZERO)
	# Entra e sai escurecendo
	var escuro := 1.0 - clampf(_idade / 0.6, 0.0, 1.0)
	if _saindo >= 0.0:
		escuro = clampf(_saindo / SAIDA, 0.0, 1.0)
	if escuro > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, escuro))


## Estrelas piscando e a fumaça da chaminé.
func _desenhar_ceu() -> void:
	for i in 14:
		var onde := Vector2(fmod(i * 197.0, 900.0), 12.0 + fmod(i * 53.0, 96.0))
		var brilho := maxf(sin(_idade * (0.7 + i % 5 * 0.22) + i * 1.9), 0.0)
		if onde.x < 370.0 or onde.x > 850.0:
			continue
		draw_rect(Rect2((onde / 2.0).floor() * 2.0, Vector2(2, 2)), Color(1, 1, 1, brilho))
		if brilho > 0.9:
			draw_rect(Rect2((onde / 2.0).floor() * 2.0 - Vector2(2, 0), Vector2(6, 2)), Color(1, 1, 1, 0.5))
			draw_rect(Rect2((onde / 2.0).floor() * 2.0 - Vector2(0, 2), Vector2(2, 6)), Color(1, 1, 1, 0.5))
	for i in 5:
		var idade := fmod(_idade * 0.24 + i / 5.0, 1.0)
		var lado := 10.0 + idade * 22.0
		var onde := CHAMINE + Vector2(sin(idade * 5.0 + i) * 8.0 + idade * 34.0, -idade * 82.0)
		draw_rect(Rect2(((onde - Vector2.ONE * lado / 2.0) / 2.0).round() * 2.0, Vector2.ONE * roundf(lado / 2.0) * 2.0), Color(0.86, 0.82, 0.9, 0.38 * (1.0 - idade)))


## A placa de pizza na parede. De vez em quando ela falha, como todo neon.
func _desenhar_neon() -> void:
	var falha := fmod(_idade, 7.0) > 6.6 and int(_idade * 22.0) % 2 == 0
	if falha:
		return
	draw_rect(NEON.grow(8), Color(1.0, 0.45, 0.3, 0.1 + 0.03 * sin(_idade * 5.0)))
	draw_texture_rect_region(pizzas, NEON.grow(-2), Rect2(32, 0, 32, 32))
	draw_rect(NEON.grow(-1), Color("#ff7a5a"), false, 2.0)


## Um carro passa na rua de tempos em tempos.
func _desenhar_carro() -> void:
	var parte := fmod(_idade, VOLTA_DO_CARRO) / 5.0
	if parte > 1.0:
		return
	var quadro := carro.get_size() / 4.0
	var tamanho := quadro * 1.15
	var x := lerpf(-tamanho.x, DESENHO.x + 20.0, parte)
	# Só acima do asfalto: o que passar disso está dentro da terra
	draw_texture_rect_region(carro, Rect2(Vector2(roundf(x / 2.0) * 2.0, 338.0 - tamanho.y * 0.86), tamanho), Rect2(Vector2(quadro.x * (int(_idade * 8.0) % 4), quadro.y * 3.0), quadro))


func _desenhar_menu() -> void:
	_redondo(CAIXA.grow(3), Color(COR_ESCURO, 0.9), 12)
	_redondo(CAIXA, Color(0.14, 0.1, 0.13, 0.92), 10)
	var todas := linhas()
	for i in todas.size():
		var area := _linha(i)
		var marcada := i == escolhido
		var apagada: bool = _pagina == Pagina.PRINCIPAL and i == 1
		if marcada:
			_redondo(area, Color("#5a4a48") if apagada else Color("#a8442f"), 7)
			var pulo := roundf(absf(sin(_idade * 4.0)) * 3.0)
			draw_texture_rect_region(pizzas, Rect2(area.position + Vector2(5, 2 - pulo / 2.0), Vector2(26, 26)), Rect2(0, 0, 32, 32))
		_escrever(todas[i][0], area.position + Vector2(40, 21), 180, 17, COR_FRACO if apagada else COR_TEXTO, HORIZONTAL_ALIGNMENT_LEFT, marcada and not apagada)
		if todas[i][1] is int:
			_desenhar_volume(todas[i][1], area)
		elif todas[i][1]:
			_escrever(todas[i][1], area.position + Vector2(180, 20), area.size.x - 192, 13, COR_FRACO if apagada else COR_ESCOLHIDO, HORIZONTAL_ALIGNMENT_RIGHT, false)
	var embaixo := Vector2(CAIXA.get_center().x, CAIXA.position.y - 24)
	if recado:
		var largura := _largura(recado, 13) + 24.0
		_redondo(Rect2(embaixo.x - largura / 2.0, embaixo.y - 4, largura, 22), Color(COR_ESCURO, 0.92), 8)
		_escrever(recado, Vector2(embaixo.x - largura / 2.0, embaixo.y + 12), largura, 13, COR_ESCOLHIDO, HORIZONTAL_ALIGNMENT_CENTER, false)
	else:
		var teclas := [["W", ""], ["S", "escolher"], ["E", "entrar"], ["M", "ligar o som" if Som.mudo else "sem som"]]
		if _pagina == Pagina.OPCOES:
			teclas = [["A", ""], ["D", "mudar"], ["Esc", "voltar"], ["M", "ligar o som" if Som.mudo else "sem som"]]
		_redondo(Rect2(CAIXA.position.x, embaixo.y - 4, CAIXA.size.x, 23), Color(COR_ESCURO, 0.7), 8)
		_teclas(teclas, embaixo, COR_TEXTO)


func _desenhar_volume(valor: int, area: Rect2) -> void:
	for i in Som.MAXIMO:
		var ponto := Rect2(area.end.x - 142 + i * 13, area.position.y + 9, 9, 12)
		draw_rect(ponto, COR_ESCOLHIDO if i < valor else Color(1, 1, 1, 0.16))
