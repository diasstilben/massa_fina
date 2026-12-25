class_name TelaAbertura
extends Menu
## Como ele foi parar nessa: quatro cenas curtas quando começa um jogo novo, da inauguração
## até o Zé reparar na loja vazia. Enquanto isso, o jogo espera.

signal acabou

enum Cena { INAUGURACAO, MOSCAS, CONTAS, DE_OLHO }

## O tamanho de cada cena em arte/abertura.png, uma embaixo da outra.
const QUADRO := Vector2(304, 128)
## Altura da faixa de baixo, onde fica o texto.
const FAIXA := 118.0
const LETRAS_POR_SEGUNDO := 42.0
const CLAREIA := 0.45

@export var desenhos: Texture2D
@export var gente: Texture2D

var _cena := Cena.INAUGURACAO


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func passar() -> void:
	_cena = Cena.INAUGURACAO
	mostrar()
	Som.musica("tema")
	get_tree().paused = true


func fechar() -> void:
	if not visible:
		return
	get_tree().paused = false
	super()
	acabou.emit()


## Os valores são os do jogo: o primeiro aluguel e o que ele tem na conta.
func texto() -> String:
	match _cena:
		Cena.INAUGURACAO:
			return "Você juntou cada centavo que tinha e abriu o seu sonho:\numa pizzaria só sua."
		Cena.MOSCAS:
			return "Só que o bairro não apareceu.\nOntem entrou um cliente. Era pra usar o banheiro."
		Cena.CONTAS:
			return "O aluguel é %s por semana, e na conta tem %s.\nResumindo: você tá ferrado." % [_curto(Historia.aluguel()), _curto(Estado.dinheiro_limpo)]
	return "Toda noite você fecha o caixa vazio.\nE faz tempo que tem alguém reparando nisso."


static func _curto(centavos: int) -> String:
	return Estado.em_reais(centavos).trim_suffix(",00")


func _escreveu_tudo() -> bool:
	return _idade * LETRAS_POR_SEGUNDO >= texto().length()


## Tecla E: termina de escrever, depois passa para a próxima.
func _usar() -> void:
	if not _escreveu_tudo():
		_idade = maxf(_idade, texto().length() / LETRAS_POR_SEGUNDO)
	elif _cena == Cena.DE_OLHO:
		fechar()
	else:
		_cena = (_cena + 1) as Cena
		_idade = 0.0
		match _cena:
			Cena.MOSCAS: Som.tocar("porta_fecha")
			Cena.CONTAS: Som.tocar("mensagem")
			Cena.DE_OLHO: Som.tocar("passo")


func _painel() -> Rect2:
	return Rect2(Vector2.ZERO, size)


## Clicar em qualquer lugar é o mesmo que apertar E.
func _indice_em(_ponto: Vector2) -> int:
	return 0


# --- desenho ---

func _draw() -> void:
	if jogador == null:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color("#0b0a10"))
	var escala := minf(size.x / QUADRO.x, (size.y - FAIXA) / QUADRO.y)
	var canto := Vector2((size.x - QUADRO.x * escala) / 2.0, size.y - FAIXA - QUADRO.y * escala).round()
	# Daqui até voltar, tudo na medida do desenho
	draw_set_transform(canto, 0.0, Vector2.ONE * escala)
	draw_texture_rect_region(desenhos, Rect2(Vector2.ZERO, QUADRO), Rect2(Vector2(0, _cena * QUADRO.y), QUADRO))
	match _cena:
		Cena.INAUGURACAO: _confete()
		Cena.MOSCAS: _relogio_e_mosca()
		Cena.DE_OLHO: _ze_na_esquina()
	draw_set_transform(Vector2.ZERO)
	if _cena == Cena.CONTAS:
		_papeis(canto, escala)
	var escuro := 1.0 - _idade / CLAREIA
	if escuro > 0.0:
		draw_rect(Rect2(0, 0, size.x, size.y - FAIXA), Color(0, 0, 0, escuro))
	_legenda()


func _legenda() -> void:
	var topo := size.y - FAIXA
	draw_rect(Rect2(0, topo, size.x, 3), Color("#c4402f"))
	var letras := int(_idade * LETRAS_POR_SEGUNDO)
	var linhas := texto().split("\n")
	for i in linhas.size():
		if letras > 0:
			_escrever(linhas[i].left(letras), Vector2((size.x - _largura(linhas[i], 19)) / 2.0, topo + 40 + i * 27), -1, 19, COR_TEXTO if i == 0 else COR_ESCOLHIDO, HORIZONTAL_ALIGNMENT_LEFT, false)
		letras -= linhas[i].length()
	for i in Cena.size():
		draw_circle(Vector2(26 + i * 14, size.y - 20), 4, COR_ESCOLHIDO if i == _cena else Color("#3a3d49"))
	_teclas([["E", "começar" if _cena == Cena.DE_OLHO else "continuar"], ["Esc", "pular"]], Vector2(size.x - 104, size.y - 28), COR_TEXTO)


func _confete() -> void:
	var cores := ["#e2473a", "#ffd35a", "#3f8fd0", "#5cba5a", "#f08ac0"]
	for i in 34:
		var x := fmod(i * 61.0 + sin(_idade * 2.0 + i) * 5.0, QUADRO.x)
		var y := fmod(i * 37.0 + _idade * (16.0 + i % 4 * 5.0), 112.0)
		draw_rect(Rect2(Vector2(x, y).round(), Vector2(2, 1 + i % 2)), Color(cores[i % 5]))


## As horas voam, e a mosca também.
func _relogio_e_mosca() -> void:
	var meio := Vector2(152, 16)
	draw_circle(meio, 11, COR_ESCURO)
	draw_circle(meio, 9, Color("#f4f1e6"))
	draw_line(meio, meio + Vector2.UP.rotated(_idade * 7.0) * 7.0, COR_ESCURO, 1.0)
	draw_line(meio, meio + Vector2.UP.rotated(_idade * 7.0 / 12.0) * 5.0, Color("#b8302a"), 1.5)
	var mosca := (Vector2(150, 62) + Vector2(sin(_idade * 1.7) * 62.0, sin(_idade * 3.1) * 20.0 + sin(_idade * 11.0) * 3.0)).round()
	draw_rect(Rect2(mosca, Vector2(2, 2)), COR_ESCURO)
	if int(_idade * 24.0) % 2:
		draw_rect(Rect2(mosca - Vector2(1, 1), Vector2(4, 1)), Color(1, 1, 1, 0.8))


## O aluguel, a luz e o extrato caem na mesa, um depois do outro.
func _papeis(canto: Vector2, escala: float) -> void:
	var contas := [["ALUGUEL", _curto(Historia.aluguel()), "toda segunda", -0.09, Color("#b8302a")],
		["CONTA DE LUZ", "chegou", "e chega todo dia", 0.06, Color("#b8302a")],
		["EXTRATO", _curto(Estado.dinheiro_limpo), "é tudo que tem", -0.03, Color("#1f8a47")]]
	for i in contas.size():
		var parte := clampf((_idade - 0.35 - i * 0.55) / 0.25, 0.0, 1.0)
		if parte <= 0.0:
			continue
		var c: Array = contas[i]
		var meio := canto + Vector2(74 + i * 74, 62 + (i % 2) * 10 - (1.0 - parte) * 60.0) * escala
		draw_set_transform(meio, c[3] + (1.0 - parte) * 0.5, Vector2.ONE * lerpf(1.35, 1.0, parte))
		var folha := Rect2(-92, -112, 184, 224)
		draw_rect(Rect2(folha.position + Vector2(5, 7), folha.size), Color(0, 0, 0, 0.35))
		draw_rect(folha, Color("#f4f1e6"))
		draw_rect(Rect2(folha.position, Vector2(folha.size.x, 34)), c[4])
		_escrever(c[0], folha.position + Vector2(0, 23), folha.size.x, 16, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, false)
		_escrever(c[1], folha.position + Vector2(0, 84), folha.size.x, 32, COR_ESCURO, HORIZONTAL_ALIGNMENT_CENTER, false)
		_escrever(c[2], folha.position + Vector2(0, 112), folha.size.x, 14, Color("#6d6a62"), HORIZONTAL_ALIGNMENT_CENTER, false)
		for k in 4:
			draw_rect(Rect2(folha.position + Vector2(20, 136 + k * 14), Vector2([144, 120, 132, 70][k], 4)), Color("#cfc9ba"))
	draw_set_transform(Vector2.ZERO)


## Sai do escuro, para na beira da luz do poste e olha para a pizzaria.
func _ze_na_esquina() -> void:
	var x := minf(_idade * 34.0, 92.0) - 26.0
	var andando := x < 66.0
	var passo := int(_idade * 7.0) % 4 if andando else 0
	var claro := clampf((x - 30.0) / 50.0, 0.0, 1.0)
	draw_texture_rect_region(gente, Rect2(roundf(x), 68, 32, 44), Rect2(Vector2(Gente.ZE * 4 + passo, Jogador.Lado.DIREITA) * Gente.QUADRO, Gente.QUADRO), Color("#2a2444").lerp(Color("#d8cde0"), claro))
