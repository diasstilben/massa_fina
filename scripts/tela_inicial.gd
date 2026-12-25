class_name TelaInicial
extends MenuDeLinhas
## A primeira tela: novo jogo, continuar um dos jogos salvos, opções e sair.

const JOGO := "res://cenas/cidade.tscn"
## O desenho tem o dobro disto, para ficar nítido em tela cheia. Tudo aqui usa essa medida.
const DESENHO := Vector2(912, 512)
const CAIXA := Rect2(20, 352, 372, 148)
## Onde ficou cada coisa no desenho. Quem diz é ferramentas/arte_inicio_3d.gd.
const NEON := Vector2(732, 217)
const CHAMINE := Vector2(717, 92)
const POSTE := Vector2(430, 115)
const LAMPADAS: Array[Vector2] = [Vector2(656, 400), Vector2(714, 400), Vector2(773, 400), Vector2(831, 400)]
const LETREIRO := Vector2(8, 2)
## A ponta acesa do baseado, a partir do canto do letreiro. Quem diz é arte_logo_3d.gd.
const BRASA := Vector2(93.4, 87.2)
const SAIDA := 0.7 # segundos até escurecer tudo

@export var fundo: Texture2D
@export var logo: Texture2D

var _saindo := -1.0
## A página dos jogos salvos é para continuar, e não para começar um novo?
var _continuando := false
var _tem_jogo := false
var _macio := _nuvem()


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
	_desenhar_fumaca(CHAMINE, 84.0, 9, 17.0, false, Color(0.62, 0.58, 0.70, 0.30))
	_desenhar_luzes()
	_desenhar_letreiro()
	_desenhar_menu()
	draw_set_transform(Vector2.ZERO)
	# Entra e sai escurecendo
	var escuro := 1.0 - clampf(_idade / 0.6, 0.0, 1.0)
	if _saindo >= 0.0:
		escuro = clampf(_saindo / SAIDA, 0.0, 1.0)
	if escuro > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, escuro))


## Uma nuvenzinha macia, para a fumaça e o brilho das luzes.
static func _nuvem() -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	g.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.45), Color(1, 1, 1, 0)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 64
	t.height = 64
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	return t


func _brilho(onde: Vector2, raio: float, cor: Color) -> void:
	draw_texture_rect(_macio, Rect2(onde - Vector2.ONE * raio, Vector2.ONE * raio * 2.0), false, cor)


## Sobe fazendo curva, abre e some. fino: começa como um fio, como a de cigarro.
func _desenhar_fumaca(de: Vector2, alto: float, quantas: int, raio: float, fino: bool, cor: Color) -> void:
	for i in quantas:
		var idade := fmod(_idade * (0.16 if fino else 0.12) + float(i) / quantas, 1.0)
		var abre := idade * idade if fino else idade
		var lado := sin(idade * 7.0 - _idade * 0.9) * 16.0 * abre + sin(idade * 15.0 - _idade * 1.7) * 5.0 * abre
		var forca := smoothstep(0.0, 0.06, idade) * pow(1.0 - idade, 1.4)
		_brilho(de + Vector2(lado + idade * alto * 0.22, -idade * alto), lerpf(raio * (0.22 if fino else 0.5), raio * 1.9, abre), Color(cor, cor.a * forca))


## O neon zumbe e, de vez em quando, falha. O poste também treme um pouco.
func _desenhar_luzes() -> void:
	if fmod(_idade, 7.0) > 6.6 and int(_idade * 22.0) % 2 == 0:
		draw_circle(NEON, 24.0, Color(0.05, 0.02, 0.05, 0.72))
	else:
		_brilho(NEON, 62.0, Color(1.0, 0.3, 0.16, 0.16 + 0.03 * sin(_idade * 9.0)))
	_brilho(POSTE, 34.0, Color(1.0, 0.72, 0.36, 0.22 + 0.02 * sin(_idade * 13.0)))
	for i in LAMPADAS.size():
		_brilho(LAMPADAS[i], 44.0, Color(0.78, 0.38, 1.0, 0.10 + 0.02 * sin(_idade * 2.0 + i)))


## O letreiro balança devagar, com o baseado aceso: a brasa respira e a fumaça sobe.
func _desenhar_letreiro() -> void:
	var onde := LETREIRO + Vector2(0, sin(_idade * 1.1) * 2.0)
	draw_texture_rect(logo, Rect2(onde, logo.get_size() / 2.0), false)
	var puxou := pow(maxf(sin(_idade * 0.9), 0.0), 3.0)
	_brilho(onde + BRASA, 9.0 + puxou * 5.0, Color(1.0, 0.42, 0.08, 0.35 + puxou * 0.55))
	_brilho(onde + BRASA, 30.0, Color(1.0, 0.35, 0.10, 0.10 + puxou * 0.16))
	_desenhar_fumaca(onde + BRASA + Vector2(0, -3), 96.0, 46, 11.0, true, Color(0.90, 0.90, 0.96, 0.34))


func _desenhar_menu() -> void:
	_redondo(CAIXA.grow(3), Color(COR_ESCURO, 0.9), 12)
	_redondo(CAIXA, Color(0.14, 0.1, 0.13, 0.92), 10)
	_desenhar_linhas()
	_desenhar_teclas(Vector2(CAIXA.get_center().x, CAIXA.position.y - 24))
