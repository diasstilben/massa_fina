extends Control
## Embaixo da suspeita, o que está acontecendo no outro andar. De cima se vê cada
## canteiro do bunker; do bunker, o forno, os clientes e a água do regador. Antes do
## acordo com o Zé não tem o que mostrar do bunker.

const COLUNAS := 4
const QUADRO := 38.0
const VAO := 4.0
const TOPO := 22.0
const MARGEM := 6.0

const COR_FUNDO := Color(0.09, 0.11, 0.16, 0.82)
const COR_QUADRO := Color("#2c3442")
const COR_CONTORNO := Color("#14151b")
const COR_TEXTO := Color("#ece6d6")
const COR_FRACO := Color("#8d99ae")
const COR_BOM := Color("#5cba5a")
const COR_MEIO := Color("#f0b93c")
const COR_RUIM := Color("#e2473a")
const COR_PRONTO := Color("#ffd35a")
const COR_AGUA := Color("#6ec3ff")

@export var itens: Texture2D
@export var pizzas: Texture2D
@export var plantas: Texture2D

var pizzaria: Pizzaria
var fornos: Array[Forno] = []
var bunker: Bunker


func _ready() -> void:
	# As plantas e as pizzas aparecem menores do que o desenho
	texture_filter = TEXTURE_FILTER_LINEAR


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if pizzaria == null:
		return
	if Bunker.fica_em(pizzaria.jogador.position):
		_da_pizzaria()
	elif Estado.no_esquema:
		_do_bunker()


func _do_bunker() -> void:
	var canteiros := bunker.canteiros()
	var prontas := bunker.prontas()
	var escuro := bunker.no_escuro()
	_caixa("Bunker", "no escuro!" if escuro else "%d no ponto" % prontas if prontas else "%d com sede" % bunker.com_sede() if bunker.com_sede() else "tudo certo",
		(COR_RUIM if _pisca() else COR_PRONTO) if escuro else COR_PRONTO if prontas else COR_AGUA if bunker.com_sede() else COR_FRACO, ceili(canteiros.size() / float(COLUNAS)), 20.0)
	var maquina := bunker.lavadora()
	var y := _area(canteiros.size() - 1).end.y + 14
	_escrever("Lavadora", Vector2(MARGEM, y + 3), 60, 11, COR_FRACO)
	if maquina.lavando():
		var barra := Rect2(66, y - 4, size.x - 66 - MARGEM, 6)
		draw_rect(barra, COR_CONTORNO)
		draw_rect(Rect2(barra.position, Vector2(barra.size.x * (1.0 - maquina.resta / Lavadora.TEMPO), 6)), COR_AGUA)
	else:
		_escrever("pegue o dinheiro!" if maquina.pronta() else "parada", Vector2(66, y + 3), size.x - 66 - MARGEM, 11, COR_PRONTO if maquina.pronta() and _pisca() else COR_FRACO, HORIZONTAL_ALIGNMENT_RIGHT)
	for i in canteiros.size():
		var c := canteiros[i]
		var area := _area(i)
		var borda := COR_CONTORNO
		if c.fase == Canteiro.Fase.PRONTO:
			borda = COR_PRONTO
		elif c.com_praga() and _pisca():
			borda = COR_RUIM
		elif c.com_sede() and _pisca():
			borda = COR_AGUA
		_quadro(area, borda)
		if c.fase == Canteiro.Fase.SEM_CANTEIRO:
			_escrever("+", area.position + Vector2(0, 26), QUADRO, 20, Color(COR_FRACO, 0.5), HORIZONTAL_ALIGNMENT_CENTER)
			continue
		for quadro in c.quadros():
			# Só a parte de cima do canteiro, para caber
			draw_texture_rect_region(plantas, Rect2(area.position + Vector2(6, 1), Vector2(26, 32)), Rect2(quadro * 64, 2, 64, 80), Color("#6a6488") if escuro else Color.WHITE)
		if c.fase == Canteiro.Fase.CRESCENDO:
			_barra(area, c.quanto_cresceu(), COR_BOM)
		if c.com_sede():
			Canteiro.desenhar_gota(self, area.position + Vector2(30, 11), 4.0)
		if c.com_praga():
			Canteiro.desenhar_lagarta(self, area.position + Vector2(10, 10), 1.0)


func _da_pizzaria() -> void:
	var clientes := pizzaria.clientes().filter(func(p: Pessoa) -> bool: return p.fase in [Pessoa.Fase.QUER_PEDIR, Pessoa.Fase.ESPERANDO])
	var ligados := fornos.filter(func(f: Forno) -> bool: return f.ligado)
	# No máximo três fileiras
	var esperando := clientes.size()
	clientes = clientes.slice(0, 12 - ligados.size())
	var linhas := ceili((ligados.size() + clientes.size()) / float(COLUNAS))
	_caixa("Pizzaria", "%d esperando" % esperando if clientes else "aberta" if pizzaria.aberta else "fechada",
		COR_PRONTO if clientes else COR_FRACO, linhas, 20.0)

	for i in ligados.size():
		_do_forno(ligados[i], _area(i))

	for i in clientes.size():
		var p: Pessoa = clientes[i]
		var area := _area(ligados.size() + i)
		var resta := p.paciencia / p.paciencia_total
		_quadro(area, COR_RUIM if resta < 0.25 and _pisca() else COR_CONTORNO)
		var onde := Rect2(area.position + Vector2(5, 1), Vector2(28, 28))
		if p.fase == Pessoa.Fase.QUER_PEDIR:
			_escrever("!", area.position + Vector2(0, 26), QUADRO, 22, COR_PRONTO, HORIZONTAL_ALIGNMENT_CENTER)
		elif Pizzaria.e_especial(p.pedido):
			draw_texture_rect_region(itens, onde, Itens.regiao(p.pedido))
		else:
			draw_texture_rect_region(pizzas, onde, Rect2(Pizzaria.CARDAPIO[p.pedido].quadro * 32, 0, 32, 32))
		_barra(area, resta, COR_BOM if resta > 0.5 else COR_MEIO if resta > 0.25 else COR_RUIM)

	var y := _area((linhas - 1) * COLUNAS).end.y + 13
	_escrever("Regador", Vector2(MARGEM, y + 4), 60, 11, COR_FRACO)
	for i in maxi(Estado.agua_maxima(), Estado.agua):
		Canteiro.desenhar_gota(self, Vector2(66 + i * 13, y + 1), 3.6, i < Estado.agua)


func _do_forno(forno: Forno, area: Rect2) -> void:
	_quadro(area, COR_RUIM if forno.pronta() and _pisca() else COR_CONTORNO)
	if forno.sabor == "":
		_escrever("forno", area.position + Vector2(0, 23), QUADRO, 10, COR_FRACO, HORIZONTAL_ALIGNMENT_CENTER)
		return
	var quadro: int = Pizzaria.QUADRO_QUEIMADA if forno.queimada() else Pizzaria.CARDAPIO[forno.sabor].quadro
	draw_texture_rect_region(pizzas, Rect2(area.position + Vector2(5, 1), Vector2(28, 28)), Rect2(quadro * 32, 0, 32, 32))
	if forno.pronta():
		_barra(area, forno.falta_para_queimar(), COR_RUIM)
	else:
		_barra(area, forno.tempo / forno.tempo_para_assar(), COR_MEIO)


func _pisca() -> bool:
	return Time.get_ticks_msec() / 350 % 2 == 0


func _area(i: int) -> Rect2:
	return Rect2(MARGEM + i % COLUNAS * (QUADRO + VAO), TOPO + i / COLUNAS * (QUADRO + VAO), QUADRO, QUADRO)


func _caixa(titulo: String, situacao: String, cor: Color, linhas: int, extra := 0.0) -> void:
	_redondo(Rect2(0, 0, size.x, TOPO + linhas * (QUADRO + VAO) + 2 + extra), COR_FUNDO, 6)
	_escrever(titulo, Vector2(MARGEM + 1, 15), 80, 12, COR_TEXTO)
	_escrever(situacao, Vector2(0, 15), size.x - MARGEM - 1, 11, cor, HORIZONTAL_ALIGNMENT_RIGHT)


func _quadro(area: Rect2, borda: Color) -> void:
	_redondo(area, borda, 5)
	_redondo(area.grow(-1.5), COR_QUADRO, 4)


func _barra(area: Rect2, quanto: float, cor: Color) -> void:
	var tudo := Rect2(area.position + Vector2(4, QUADRO - 7), Vector2(QUADRO - 8, 4))
	draw_rect(tudo, COR_CONTORNO)
	draw_rect(Rect2(tudo.position, Vector2(tudo.size.x * clampf(quanto, 0.0, 1.0), 4)), cor)


func _redondo(area: Rect2, cor: Color, raio: int) -> void:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = cor
	estilo.set_corner_radius_all(raio)
	draw_style_box(estilo, area)


func _escrever(texto: String, onde: Vector2, largura: float, tamanho: int, cor: Color, lado := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	draw_string(ThemeDB.fallback_font, Texto.no_pixel(self, onde), texto, lado, largura, tamanho, cor)
