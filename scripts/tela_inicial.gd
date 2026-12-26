class_name TelaInicial
extends MenuDeLinhas
## A primeira tela: novo jogo, continuar um dos jogos salvos, opções e sair.

const JOGO := "res://cenas/cidade.tscn"
## O desenho tem 456x256 e aparece com o dobro do tamanho. Tudo aqui usa essa medida.
const DESENHO := Vector2(912, 512)
const CAIXA := Rect2(20, 352, 372, 148)
const NEON := Rect2(778, 186, 42, 42)
const CHAMINE := Vector2(780, 94)
## A ponta acesa do baseado do letreiro, em pontos do desenho dele. Quem diz é arte_inicio.py.
const BRASA := Vector2(45, 47)
const SAIDA := 0.7 # segundos até escurecer tudo
const VOLTA_DO_CARRO := 13.0 # segundos

@export var fundo: Texture2D
@export var logo: Texture2D
@export var carro: Texture2D

var _saindo := -1.0
## A página dos jogos salvos é para continuar, e não para começar um novo?
var _continuando := false
var _tem_jogo := false


func _ready() -> void:
	Som.musica("tema")
	_vagas = Saves.resumos()
	_tem_jogo = _vagas.any(func(v: Dictionary) -> bool: return not v.is_empty())
	if _tem_jogo:
		escolhido = 1


## Troca a pergunta do Menu: aqui não tem personagem para deixar parado.
func fechar() -> void:
	pass


func _principais() -> Array:
	return [["Novo jogo", ""], ["Continuar", "" if _tem_jogo else "nenhum jogo salvo"], ["Opções", ""], ["Sair", ""]]


func _apagada(i: int) -> bool:
	return i == 1 and not _tem_jogo


func _vaga_serve(qual: int) -> bool:
	return not _continuando or not _vagas[qual - 1].is_empty()


func _de_onde_veio() -> int:
	return 2 if _pagina == Pagina.OPCOES else 1 if _continuando else 0


func _process(delta: float) -> void:
	super(delta)
	if _saindo >= 0.0:
		_saindo += delta
		if _saindo >= SAIDA:
			set_process(false)
			if not _continuando:
				Saves.novo(escolhido + 1)
			elif not Saves.abrir(escolhido + 1):
				# O arquivo sumiu ou estragou bem agora
				_saindo = -1.0
				set_process(true)
				_abrir(Pagina.VAGAS)
				recado = "Não deu para abrir esse jogo."
				return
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


func _fazer(i: int) -> void:
	match i:
		0, 1:
			if _apagada(i):
				recado = "Nenhum jogo salvo ainda. Comece um novo!"
				Som.tocar("errado")
				return
			Som.tocar("abrir")
			_continuando = i == 1
			_abrir(Pagina.VAGAS, _primeira_vaga())
		2:
			Som.tocar("abrir")
			_abrir(Pagina.OPCOES)
		3:
			get_tree().quit()


## Para continuar, o jogo salvo por último; para começar, o primeiro espaço vazio.
func _primeira_vaga() -> int:
	var qual := 0
	for i in _vagas.size():
		if _continuando:
			if _vagas[i] and (_vagas[qual].is_empty() or _vagas[i].quando > _vagas[qual].quando):
				qual = i
		elif _vagas[i].is_empty():
			return i
	return qual


## Sem nenhum jogo para continuar, volta para o começo do menu.
func _excluiu() -> void:
	_tem_jogo = _vagas.any(func(v: Dictionary) -> bool: return not v.is_empty())
	if _continuando and not _tem_jogo:
		_abrir(Pagina.PRINCIPAL)


func _usar_vaga(qual: int) -> void:
	if not _vaga_serve(qual):
		recado = "Esse espaço está vazio."
		Som.tocar("errado")
	elif _continuando or _confirmou(qual):
		_saindo = 0.0
		Som.tocar("novo_jogo")
		Som.musica("")


# --- onde fica cada coisa ---

## O desenho cobre a tela toda, encostado no canto de baixo, à esquerda.
func _escala() -> float:
	return maxf(size.x / DESENHO.x, size.y / DESENHO.y)


func _origem() -> Vector2:
	return Vector2(0, size.y - DESENHO.y * _escala())


func _painel() -> Rect2:
	return Rect2(Vector2.ZERO, size)


func _caixa() -> Rect2:
	return CAIXA


func _no_desenho(ponto: Vector2) -> Vector2:
	return (ponto - _origem()) / _escala()


# --- desenho ---

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#15163a"))
	draw_set_transform(_origem(), 0.0, Vector2.ONE * _escala())
	draw_texture_rect(fundo, Rect2(Vector2.ZERO, DESENHO), false)
	_desenhar_ceu()
	_desenhar_neon()
	_desenhar_carro()
	_desenhar_letreiro()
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


## O letreiro balança devagar, com o baseado aceso no lugar do I.
func _desenhar_letreiro() -> void:
	var onde := Vector2(30, 22 + roundf(sin(_idade * 1.6) * 3.0))
	draw_texture_rect(logo, Rect2(onde, logo.get_size() * 2.0), false)
	var brasa := onde + BRASA * 2.0
	var puxou := maxf(sin(_idade * 0.9), 0.0)
	draw_rect(Rect2(brasa + Vector2(-10, -4), Vector2(22, 12)), Color(1.0, 0.6, 0.15, 0.1 + 0.3 * puxou))
	for i in 7:
		var idade := fmod(_idade * 0.3 + i / 7.0, 1.0)
		var lado := 4.0 + idade * 12.0
		var ponto := brasa + Vector2(sin(idade * 6.0 + _idade * 0.7) * 9.0 * idade, -4.0 - idade * 64.0)
		draw_rect(Rect2(((ponto - Vector2.ONE * lado / 2.0) / 2.0).round() * 2.0, Vector2.ONE * roundf(lado / 2.0) * 2.0), Color(0.92, 0.92, 0.96, 0.5 * (1.0 - idade)))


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
	_desenhar_linhas()
	_desenhar_teclas(Vector2(CAIXA.get_center().x, CAIXA.position.y - 24))
