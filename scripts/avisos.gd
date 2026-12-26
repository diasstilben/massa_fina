class_name Avisos
extends Control
## Cartões que entram pelo canto de cima, à esquerda: o que está acontecendo no jogo
## e as mensagens do celular, com a foto de quem mandou.

const LARGURA := 190.0
const ESPACO := 5.0
## Onde o texto começa, depois do desenho.
const MARGEM := 38.0
const DESENHO := 26.0
## Quantos aparecem de cada vez. Os outros esperam na fila.
const MAXIMO := 2
const FILA := 6
## Mais tempo para ler do que cada aviso pede.
const CALMA := 1.3
## Com gente na fila, os da frente passam mais depressa. E o que esperou tantos segundos já
## não é mais verdade: não aparece.
const PRESSA := 2.0
const VENCE := 9.0
const LINHAS_DA_MENSAGEM := 2
const ENTRADA := 0.18
const SAIDA := 0.3
const LETRA := 10

const COR_FUNDO := Color(0.1, 0.12, 0.17, 0.94)
const COR_CONTORNO := Color("#14151b")
const COR_TEXTO := Color("#f4f1e6")
const COR_FRACO := Color("#9aa6ba")
const TONS := {"": Color("#ffd35a"), "bom": Color("#6fcf6a"), "ruim": Color("#ff5f4c"), "sujo": Color("#b57be0"), "celular": Color("#35a95a")}

## Que som cada aviso faz. Vale o ícone com o tom e, se não tiver, só o tom.
const SONS := {"cliente:ruim": "errado", "queimada:ruim": "queimou", "policia:ruim": "alerta", ":ruim": "errado", ":bom": "certo", ":sujo": "certo", ":": "aviso"}

@export var itens: Texture2D
@export var pizzas: Texture2D
@export var dinheiro: Texture2D
@export var gente: Texture2D
@export var contatos: Texture2D
## arte/tiles.png, e onde está o vaso sanitário nela.
@export var blocos: Texture2D
const BLOCO_DO_VASO := Vector2(0, 352)

## Cada um: texto, icone, tom, fileira, de, tempo (quanto falta), idade e altura.
var _cartoes: Array[Dictionary] = []


## icone: um item, "pizza:sabor", "queimada", "limpo", "sujo", "policia", "cliente",
## "banheiro" ou "gente:numero", o rosto de alguém.
## fileira: itens pequenos embaixo do texto.
func avisar(texto: String, tempo := 3.0, icone := "", tom := "", fileira := []) -> void:
	for c in _cartoes:
		if c.texto == texto and c.de == "":
			# O mesmo aviso de novo só fica mais tempo na tela
			c.tempo = maxf(c.tempo, tempo)
			return
	_por({"texto": texto, "icone": icone, "tom": tom, "fileira": fileira, "de": "", "tempo": tempo * CALMA})
	# Dinheiro entrando e campainha já fazem o próprio barulho
	if not "+R$" in texto and icone + tom != "cliente":
		Som.tocar(SONS.get(icone + ":" + tom, SONS[":" + tom]))


## Mensagem que chegou no celular. Só o começo dela, e só a mais nova.
func mensagem(de: String, texto: String) -> void:
	_cartoes = _cartoes.filter(func(c: Dictionary) -> bool: return c.de == "")
	var inteiro := texto
	while _tamanho_do_texto(texto).y > ThemeDB.fallback_font.get_height(LETRA) * (LINHAS_DA_MENSAGEM + 0.5):
		inteiro = inteiro.left(inteiro.rfind(" "))
		texto = inteiro + "..."
	_por({"texto": texto, "icone": "", "tom": "celular", "fileira": [], "de": de, "tempo": 9.0})
	Som.tocar("mensagem")


func _por(cartao: Dictionary) -> void:
	cartao.idade = 0.0
	cartao.espera = 0.0
	var linhas := _tamanho_do_texto(cartao.texto).y
	cartao.altura = maxf(32.0, linhas + 11.0 + (20.0 if cartao.fileira else 0.0) + (15.0 if cartao.de else 0.0))
	# Perigo passa na frente do que ainda não apareceu
	var vez := _cartoes.size()
	while cartao.tom == "ruim" and vez > MAXIMO and _cartoes[vez - 1].tom != "ruim":
		vez -= 1
	_cartoes.insert(vez, cartao)
	if _cartoes.size() > FILA:
		var sai := _cartoes.rfind_custom(func(c: Dictionary) -> bool: return c.tom != "ruim" and c != cartao)
		_cartoes.remove_at(sai if sai >= MAXIMO else MAXIMO)


func _tamanho_do_texto(texto: String) -> Vector2:
	return ThemeDB.fallback_font.get_multiline_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, LARGURA - MARGEM - 8.0, LETRA)


func _process(delta: float) -> void:
	if _cartoes.is_empty():
		return
	var pressa := PRESSA if _cartoes.size() > MAXIMO else 1.0
	for i in _cartoes.size():
		if i < MAXIMO:
			_cartoes[i].idade += delta
			_cartoes[i].tempo -= delta * pressa
		else:
			_cartoes[i].espera += delta
	_cartoes = _cartoes.filter(func(c: Dictionary) -> bool: return c.tempo > 0.0 and c.espera < VENCE)
	queue_redraw()


func _draw() -> void:
	var y := 0.0
	for c in _cartoes.slice(0, MAXIMO):
		var entrou := ease(clampf(c.idade / ENTRADA, 0.0, 1.0), 0.4)
		var fica := clampf(c.tempo / SAIDA, 0.0, 1.0)
		draw_set_transform(Vector2((entrou - 1.0) * (LARGURA + 20.0), y))
		_cartao(c, fica)
		y += (c.altura + ESPACO) * fica
	draw_set_transform(Vector2.ZERO)


func _cartao(c: Dictionary, forca: float) -> void:
	var tom: Color = TONS[c.tom]
	var tudo := Rect2(0, 0, LARGURA, c.altura)
	_redondo(tudo.grow(2), Color(COR_CONTORNO, forca), 9)
	_redondo(tudo, Color(tom, forca), 7)
	_redondo(Rect2(4, 0, LARGURA - 4, c.altura), Color(COR_FUNDO, COR_FUNDO.a * forca), 6)
	var branco := Color(1, 1, 1, forca)
	var x := MARGEM
	var y := 5.0
	if c.de:
		draw_texture_rect_region(contatos, Rect2(8, 6, DESENHO, DESENHO), Rect2(Celular.CONTATOS.find(c.de) * 32, 0, 32, 32), branco)
		_escrever(c.de, Vector2(x, 15), LARGURA - MARGEM - 48, 11, Color(tom.lightened(0.35), forca))
		_tecla("C", "ler", forca)
		y = 18.0
	else:
		_redondo(Rect2(8, c.altura / 2.0 - DESENHO / 2.0, DESENHO, DESENHO), Color(tom, 0.22 * forca), 6)
		_icone(c.icone, Rect2(10, c.altura / 2.0 - 11, 22, 22), branco)
	var texto := _tamanho_do_texto(c.texto)
	if not c.de and not c.fileira:
		y = (c.altura - texto.y) / 2.0
	Texto.varias_linhas(self, Vector2(x, y + 10), c.texto, HORIZONTAL_ALIGNMENT_LEFT, LARGURA - MARGEM - 8.0, LETRA, -1, Color(COR_TEXTO, forca))
	for i in c.fileira.size():
		draw_texture_rect_region(itens, Rect2(x + i * 22, y + texto.y + 1, 19, 19), Itens.regiao(c.fileira[i]), branco)


## Desenho de uma tecla, com o que ela faz do lado.
func _tecla(letra: String, faz: String, forca: float) -> void:
	var tecla := Rect2(LARGURA - 20, 5, 13, 13)
	_redondo(tecla.grow_individual(0, 0, 0, 2), Color(Color("#8d99ae"), forca), 4)
	_redondo(tecla, Color(COR_TEXTO, forca), 4)
	draw_string(ThemeDB.fallback_font, tecla.position + Vector2(0, 10), letra, HORIZONTAL_ALIGNMENT_CENTER, 13, 10, Color(COR_CONTORNO, forca))
	_escrever(faz, tecla.position + Vector2(-31, 10), 28, 9, Color(COR_FRACO, forca), HORIZONTAL_ALIGNMENT_RIGHT)


func _icone(icone: String, onde: Rect2, cor: Color) -> void:
	if icone.begins_with("pizza:"):
		draw_texture_rect_region(pizzas, onde, Rect2(Pizzaria.CARDAPIO[icone.get_slice(":", 1)].quadro * 32, 0, 32, 32), cor)
	elif icone == "queimada":
		draw_texture_rect_region(pizzas, onde, Rect2(Pizzaria.QUADRO_QUEIMADA * 32, 0, 32, 32), cor)
	elif icone == "banheiro":
		draw_texture_rect_region(blocos, onde.grow(2), Rect2(BLOCO_DO_VASO, Vector2(32, 32)), cor)
	elif icone in ["limpo", "sujo"]:
		draw_texture_rect_region(dinheiro, onde.grow(-3), Rect2(48 if icone == "limpo" else 72, 0, 24, 24), cor)
	elif icone in ["policia", "cliente"]:
		# Só o rosto, do primeiro quadro da pessoa
		draw_texture_rect_region(gente, onde, Rect2((Gente.CIVIS if icone == "policia" else 0) * 128 + 2, 2, 28, 28), cor)
	elif icone.begins_with("gente:"):
		draw_texture_rect_region(gente, onde, Rect2(int(icone.get_slice(":", 1)) * 128 + 2, 2, 28, 28), cor)
	elif Itens.LISTA.has(icone):
		draw_texture_rect_region(itens, onde, Itens.regiao(icone), cor)
	else:
		_escrever("!", onde.position + Vector2(0, 21), onde.size.x, 20, cor, HORIZONTAL_ALIGNMENT_CENTER)


func _redondo(area: Rect2, cor: Color, raio: int) -> void:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = cor
	estilo.set_corner_radius_all(raio)
	draw_style_box(estilo, area)


func _escrever(texto: String, onde: Vector2, largura: float, tamanho: int, cor: Color, lado := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	draw_string(ThemeDB.fallback_font, Texto.no_pixel(self, onde), texto, lado, largura, tamanho, cor)
