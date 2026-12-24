class_name Celular
extends Menu
## O celular (tecla C): mensagens, compras, banco, lanterna e ajuda.
## O que se compra chega no baú de casa; ingrediente vai para a despensa da pizzaria,
## e semente, para o bunker.

signal chegou_mensagem(de: String, texto: String)

enum Tela { INICIO, MENSAGENS, FEIRAO, BECO, BANCO, AJUDA }

const TAMANHO := Vector2(256, 440)
const TELA_MARGEM := Vector2(10, 12)
const CABECALHO := 22.0
const TITULO := 30.0
const LINHA := 44.0
const COLUNAS := 3

## Nome, cor e desenho (um item, ou uma letra) de cada aplicativo.
const APPS := [
	["Zipzop", "#35a95a", "Z"], ["Feirão", "#e0802c", "caixa_pizza"], ["Zé do Beco", "#6b3f8c", "pacote"],
	["Banco", "#2f6fb5", "R$"], ["Lanterna", "#3b4252", "lanterna"], ["Ajuda", "#7a8494", "?"],
]
const SECOES := {
	Tela.FEIRAO: [["Comida", "comida"], ["Cozinha", "cozinha"], ["Coisas", "coisa"]],
	Tela.BECO: [["Sementes", "semente"], ["Esquemas", "ilegal"], ["Armas", "arma"]],
}
## Dia, hora, quem mandou e o texto. Em ordem de chegada.
const MENSAGENS := [
	[1, 8.2, "Mãe", "Bom dia! Já comeu? Deixei marmita na sua geladeira."],
	[1, 8.6, "Zé do Beco", "Deixei duas mudas no seu bunker. Desce pelo alçapão dos fundos, enche o regador e cuida delas."],
	[1, 9.5, "Seu Oswaldo", "O aluguel da pizzaria vence no fim do mês, hein."],
	[1, 12.0, "Zé do Beco", "Tenho três tipos de semente. A cara demora mais, mas o pacote vale muito mais. Só aceito daquele dinheiro."],
	[1, 14.0, "Zé do Beco", "Dica de amigo: cadeado na porta dos fundos. E deixa sempre uns duzentos do outro dinheiro para o guarda."],
	[1, 18.0, "Dona Cida", "Vizinho, que cheiro é esse vindo dos seus fundos? É orégano?"],
	[2, 7.0, "Grupo da Família", "Tia Neide mandou uma imagem: BOM DIA com flor e glitter."],
	[2, 19.0, "Dona Cida", "Passou uma viatura bem devagar aqui na rua. Só avisando."],
	[3, 10.0, "Mãe", "Você nunca responde. Está trabalhando demais?"],
	[4, 15.0, "Seu Oswaldo", "Ouvi dizer que a pizzaria vai bem. Vou rever esse aluguel."],
]
const AJUDA := [
	["WASD", "Andar"], ["E", "Usar, abrir, comer"], ["Q", "Levar, aumentar o baú"], ["1 a 6", "Usar item da mochila"],
	["C", "Celular"], ["F11", "Tela cheia"], ["Esc", "Voltar"],
]

var _tela := Tela.INICIO
var _secao := 0
var _rolagem := 0
var _recebidas := 0
var _lidas := 0


func _process(delta: float) -> void:
	super(delta)
	while _recebidas < MENSAGENS.size() and _ja_chegou(MENSAGENS[_recebidas]):
		_recebidas += 1
		chegou_mensagem.emit(MENSAGENS[_recebidas - 1][2], MENSAGENS[_recebidas - 1][3])
	if visible and _tela == Tela.MENSAGENS:
		_lidas = _recebidas


func nao_lidas() -> int:
	return _recebidas - _lidas


func abrir_em(tela: Tela) -> void:
	_tela = tela
	_secao = 0
	_rolagem = 0
	escolhido = 0
	recado = ""


func _ja_chegou(m: Array) -> bool:
	return Relogio.dia() > m[0] or Relogio.dia() == m[0] and Relogio.hora() >= m[1]


func _unhandled_input(event: InputEvent) -> void:
	if not visible and jogador and not jogador.ocupado and event.is_action_pressed("celular"):
		mostrar()
		abrir_em(Tela.INICIO)
		get_viewport().set_input_as_handled()


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("celular"):
		fechar()
		get_viewport().set_input_as_handled()
	else:
		super(event)


func _voltar() -> void:
	if _tela == Tela.INICIO:
		fechar()
	else:
		abrir_em(Tela.INICIO)


## O que está à venda na seção aberta.
func _produtos() -> Array[String]:
	return Itens.a_venda(SECOES[_tela][_secao][1])


func _e_loja() -> bool:
	return SECOES.has(_tela)


func _linhas_visiveis() -> int:
	return int((_conteudo().size.y - TITULO - 24 - 50) / LINHA)


func _mover(x: int, y: int) -> void:
	if _tela == Tela.INICIO:
		var novo := Vector2i(escolhido % COLUNAS + x, escolhido / COLUNAS + y)
		if novo.x >= 0 and novo.x < COLUNAS and novo.y >= 0 and novo.y < APPS.size() / COLUNAS:
			_escolher(novo.y * COLUNAS + novo.x)
	elif _e_loja():
		if x != 0:
			_secao = posmod(_secao + x, SECOES[_tela].size())
			_rolagem = 0
			_escolher(0)
		else:
			_escolher(clampi(escolhido + y, 0, _produtos().size() - 1))
			_rolagem = clampi(_rolagem, escolhido - _linhas_visiveis() + 1, escolhido)


func _usar() -> void:
	if _tela == Tela.INICIO:
		match escolhido:
			0: abrir_em(Tela.MENSAGENS)
			1: abrir_em(Tela.FEIRAO)
			2: abrir_em(Tela.BECO)
			3: abrir_em(Tela.BANCO)
			4: jogador.alternar_lanterna(Jogador.LUZ_DO_CELULAR)
			5: abrir_em(Tela.AJUDA)
	elif _e_loja():
		_comprar(_produtos()[escolhido])


func _comprar(item: String) -> void:
	var sujo := _tela == Tela.BECO
	var preco: int = Itens.LISTA[item].preco
	if preco > (Estado.dinheiro_sujo if sujo else Estado.dinheiro_limpo):
		recado = "Falta dinheiro " + ("sujo!" if sujo else "limpo!")
		return
	var onde := Estado.destino(item)
	var quantos: int = Itens.LISTA[item].get("porcoes", 1)
	if Estado.quantos_cabem(item, onde) < quantos:
		recado = "Não cabe mais lá!"
		return
	Estado.pagar(preco, sujo)
	for i in quantos:
		Estado.guardar(item, onde)
	if is_same(onde, Estado.bau):
		recado = "Chegou no baú!"
	else:
		recado = "Chegou na despensa!" if is_same(onde, Estado.despensa) else "Chegou no bunker!"


func _painel() -> Rect2:
	return Rect2(((size - TAMANHO) / 2.0).round(), TAMANHO)


## Área da tela do aparelho, sem a barra da hora.
func _conteudo() -> Rect2:
	var painel := _painel()
	return Rect2(painel.position + TELA_MARGEM + Vector2(0, CABECALHO), painel.size - TELA_MARGEM * 2 - Vector2(0, CABECALHO))


func _app(i: int) -> Rect2:
	var area := _conteudo()
	return Rect2(area.position + Vector2(10 + i % COLUNAS * 74, 60 + i / COLUNAS * 92), Vector2(68, 80))


func _linha(i: int) -> Rect2:
	var area := _conteudo()
	return Rect2(area.position + Vector2(4, TITULO + 24 + (i - _rolagem) * LINHA), Vector2(area.size.x - 8, LINHA - 3))


func _indice_em(ponto: Vector2) -> int:
	if _tela == Tela.INICIO:
		for i in APPS.size():
			if _app(i).has_point(ponto):
				return i
	elif _e_loja():
		for i in range(_rolagem, mini(_rolagem + _linhas_visiveis(), _produtos().size())):
			if _linha(i).has_point(ponto):
				return i
	return -1


func _draw() -> void:
	if jogador == null:
		return
	_escurecer()
	var painel := _painel()
	_redondo(painel.grow(3), COR_ESCURO, 22)
	_redondo(painel, Color("#3a3f4c"), 20)
	var tela := Rect2(painel.position + TELA_MARGEM, painel.size - TELA_MARGEM * 2)
	_redondo(tela, Color("#1d2430"), 12)
	_escrever(Relogio.texto(), tela.position + Vector2(10, 16), 100, 12, COR_TEXTO)
	_escrever("%s, dia %d" % [Relogio.dia_da_semana(), Relogio.dia()], tela.position + Vector2(0, 16), tela.size.x - 10, 11, COR_FRACO, HORIZONTAL_ALIGNMENT_RIGHT)
	match _tela:
		Tela.INICIO: _desenhar_inicio()
		Tela.MENSAGENS: _desenhar_mensagens()
		Tela.FEIRAO, Tela.BECO: _desenhar_loja()
		Tela.BANCO: _desenhar_banco()
		Tela.AJUDA: _desenhar_ajuda()


func _redondo(area: Rect2, cor: Color, raio: int) -> void:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = cor
	estilo.set_corner_radius_all(raio)
	draw_style_box(estilo, area)


func _titulo(texto: String, cor: Color) -> void:
	var area := _conteudo()
	draw_rect(Rect2(area.position, Vector2(area.size.x, TITULO)), cor)
	_escrever(texto, area.position + Vector2(10, 21), area.size.x, 15, Color.WHITE)


func _desenhar_inicio() -> void:
	var area := _conteudo()
	_escrever(Relogio.periodo(), area.position + Vector2(0, 38), area.size.x, 20, COR_TEXTO, HORIZONTAL_ALIGNMENT_CENTER)
	for i in APPS.size():
		var app := _app(i)
		if i == escolhido:
			_redondo(app.grow(2), Color(COR_ESCOLHIDO, 0.35), 10)
		var icone := Rect2(app.position + Vector2(10, 4), Vector2(48, 48))
		_redondo(icone, Color(APPS[i][1]), 11)
		if Itens.LISTA.has(APPS[i][2]):
			_item(APPS[i][2], icone.grow(-8))
		else:
			_escrever(APPS[i][2], icone.position + Vector2(0, 33), 48, 24, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
		_escrever(APPS[i][0], app.position + Vector2(-4, 69), app.size.x + 8, 11, COR_TEXTO, HORIZONTAL_ALIGNMENT_CENTER)
	if nao_lidas() > 0:
		var canto := _app(0).position + Vector2(57, 7)
		draw_circle(canto, 9, COR_ILEGAL)
		_escrever(str(nao_lidas()), canto + Vector2(-9, 4), 18, 11, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, false)
	if jogador.lanterna_acesa():
		draw_circle(_app(4).position + Vector2(57, 7), 6, COR_ESCOLHIDO)
	_escrever("E: abrir    C: guardar", Vector2(area.position.x, area.end.y - 12), area.size.x, 11, COR_FRACO, HORIZONTAL_ALIGNMENT_CENTER)


func _desenhar_mensagens() -> void:
	_titulo("Zipzop", Color(APPS[0][1]))
	var area := _conteudo()
	var fonte := ThemeDB.fallback_font
	var y := area.position.y + TITULO + 8
	# A mais nova em cima; as que não couberem ficam de fora
	for i in range(_recebidas - 1, -1, -1):
		var m: Array = MENSAGENS[i]
		var largura := area.size.x - 32
		var altura := fonte.get_multiline_string_size(m[3], HORIZONTAL_ALIGNMENT_LEFT, largura, 11).y + 28
		if y + altura > area.end.y - 20:
			break
		_redondo(Rect2(area.position.x + 8, y, area.size.x - 16, altura), Color("#2f3b4d"), 8)
		_escrever(m[2], Vector2(area.position.x + 16, y + 15), largura, 12, COR_BOM)
		_escrever("dia %d, %02d:%02d" % [m[0], int(m[1]), roundi(fmod(m[1], 1.0) * 60)], Vector2(area.position.x + 16, y + 15), largura, 9, COR_FRACO, HORIZONTAL_ALIGNMENT_RIGHT)
		draw_multiline_string(fonte, Vector2(area.position.x + 16, y + 31), m[3], HORIZONTAL_ALIGNMENT_LEFT, largura, 11, -1, COR_TEXTO)
		y += altura + 6
	if _recebidas == 0:
		_escrever("Nenhuma mensagem ainda.", area.position + Vector2(0, 80), area.size.x, 12, COR_FRACO, HORIZONTAL_ALIGNMENT_CENTER)


func _desenhar_loja() -> void:
	var area := _conteudo()
	var sujo := _tela == Tela.BECO
	_titulo(APPS[2 if sujo else 1][0], Color(APPS[2 if sujo else 1][1]))
	_escrever(Estado.em_reais(Estado.dinheiro_sujo if sujo else Estado.dinheiro_limpo), area.position + Vector2(0, 21), area.size.x - 10, 12, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
	var secoes: Array = SECOES[_tela]
	var largura := area.size.x / secoes.size()
	for s in secoes.size():
		var cor := COR_ESCOLHIDO if s == _secao else COR_FRACO
		_escrever(secoes[s][0], area.position + Vector2(s * largura, TITULO + 15), largura, 12, cor, HORIZONTAL_ALIGNMENT_CENTER)
	draw_rect(Rect2(area.position + Vector2(_secao * largura + 8, TITULO + 19), Vector2(largura - 16, 2)), COR_ESCOLHIDO)

	var produtos := _produtos()
	for i in range(_rolagem, mini(_rolagem + _linhas_visiveis(), produtos.size())):
		var dados: Dictionary = Itens.LISTA[produtos[i]]
		var linha := _linha(i)
		_redondo(linha, Color("#4a4432") if i == escolhido else Color("#28313f"), 6)
		_item(produtos[i], Rect2(linha.position + Vector2(5, 4), Vector2(32, 32)))
		_escrever(dados.nome, linha.position + Vector2(43, 17), linha.size.x - 48, 11, COR_ESCOLHIDO if i == escolhido else COR_TEXTO)
		_escrever(Estado.em_reais(dados.preco), linha.position + Vector2(43, 33), linha.size.x - 48, 11, Color("#d9a6e8") if sujo else COR_BOM)
		var nota := Itens.efeito(produtos[i])
		if dados.has("porcoes"):
			nota = "tem %d, vem %d" % [Estado.quantos_tem(produtos[i], Estado.despensa), dados.porcoes]
		elif dados.tipo == "semente":
			nota = "tem %d" % Estado.quantos_tem(produtos[i], Estado.sementes)
		_escrever(nota, linha.position + Vector2(43, 33), linha.size.x - 50, 9, COR_FRACO, HORIZONTAL_ALIGNMENT_RIGHT)
	_escrever(Itens.LISTA[produtos[escolhido]].texto, Vector2(area.position.x + 6, area.end.y - 30), area.size.x - 12, 10, COR_TEXTO)
	var ajuda := "%d de %d    E: comprar    Esc: voltar" % [escolhido + 1, produtos.size()]
	_escrever(recado if recado else ajuda, Vector2(area.position.x + 6, area.end.y - 12), area.size.x - 12, 13 if recado else 10, COR_ESCOLHIDO if recado else COR_FRACO)


func _desenhar_banco() -> void:
	_titulo("Banco", Color(APPS[3][1]))
	var area := _conteudo()
	var x := area.position.x + 14
	var y := area.position.y + TITULO
	_escrever("Dinheiro limpo", Vector2(x, y + 32), 200, 12, COR_FRACO)
	_escrever(Estado.em_reais(Estado.dinheiro_limpo), Vector2(x, y + 58), 220, 22, COR_BOM)
	_escrever("Dinheiro sujo", Vector2(x, y + 98), 200, 12, COR_FRACO)
	_escrever(Estado.em_reais(Estado.dinheiro_sujo), Vector2(x, y + 124), 220, 22, Color("#d9a6e8"))
	draw_multiline_string(ThemeDB.fallback_font, Vector2(x, y + 164), "O dinheiro sujo não aparece no extrato. Para usar em loja de verdade, precisa lavar antes.", HORIZONTAL_ALIGNMENT_LEFT, area.size.x - 28, 11, -1, COR_FRACO)


func _desenhar_ajuda() -> void:
	_titulo("Ajuda", Color(APPS[5][1]))
	var area := _conteudo()
	for i in AJUDA.size():
		var y := area.position.y + TITULO + 30 + i * 28
		_escrever(AJUDA[i][0], Vector2(area.position.x + 14, y), 60, 13, COR_ESCOLHIDO)
		_escrever(AJUDA[i][1], Vector2(area.position.x + 74, y), area.size.x - 80, 12, COR_TEXTO)
