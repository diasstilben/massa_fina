class_name Celular
extends Menu
## O celular (tecla C): conversas, compras, banco, metas, obras e garagem.
## O que se compra chega no baú de casa; ingrediente vai para a despensa da pizzaria,
## e semente, para o bunker.

signal chegou_mensagem(de: String, texto: String)

enum Tela { INICIO, MENSAGENS, FEIRAO, BECO, BANCO, AJUDA, CONVERSA, METAS, OBRAS, GARAGEM }

const TAMANHO := Vector2(264, 476)
const MOLDURA := 8.0
const BARRA := 22.0 # a da hora e da bateria
const PE := 14.0 # onde fica o risco de voltar para o início
const TITULO := 38.0
const ABAS := 27.0
const LINHA := 46.0
const DETALHE := 112.0
const COLUNAS := 3
const ABRIR := 0.14 # segundos para o aplicativo crescer do ícone até a tela toda
const DEMORA_DA_RESPOSTA := 2.5
const MAXIMO_DO_BALAO := 172.0

## Na ordem de arte/apps.png.
const APPS: Array[String] = ["Zipzop", "Feirão", "Zé do Beco", "Banco", "Lanterna", "Ajuda", "Metas", "Obras", "Garagem"]
## Na ordem de arte/contatos.png.
const CONTATOS: Array[String] = ["Mãe", "Zé do Beco", "Seu Oswaldo", "Dona Cida", "Grupo da Família"]
## Qual ícone abre cada tela.
const APP_DA_TELA := {Tela.INICIO: 0, Tela.MENSAGENS: 0, Tela.CONVERSA: 0, Tela.FEIRAO: 1, Tela.BECO: 2, Tela.BANCO: 3, Tela.AJUDA: 5, Tela.METAS: 6, Tela.OBRAS: 7, Tela.GARAGEM: 8}
const TEMAS := {
	Tela.MENSAGENS: {"cor": Color("#1f7a45"), "fundo": Color("#f6f3ec"), "cartao": Color("#ffffff"), "texto": Color("#24302a"), "fraco": Color("#849088")},
	Tela.CONVERSA: {"cor": Color("#1f7a45"), "fundo": Color("#e9dfce"), "cartao": Color("#ffffff"), "texto": Color("#24302a"), "fraco": Color("#849088")},
	Tela.FEIRAO: {"cor": Color("#d9581f"), "fundo": Color("#f6efe3"), "cartao": Color("#ffffff"), "texto": Color("#33261e"), "fraco": Color("#93877a"), "preco": Color("#26803f"), "marcado": Color("#ffe6b0")},
	Tela.BECO: {"cor": Color("#4c2670"), "fundo": Color("#16111e"), "cartao": Color("#272033"), "texto": Color("#efe6f7"), "fraco": Color("#9284a5"), "preco": Color("#dba8ea"), "marcado": Color("#4a3566")},
	Tela.BANCO: {"cor": Color("#1f4f98"), "fundo": Color("#edf1f8"), "cartao": Color("#ffffff"), "texto": Color("#1f2a3c"), "fraco": Color("#7f8ba0")},
	Tela.METAS: {"cor": Color("#c98a12"), "fundo": Color("#f7f2e4"), "cartao": Color("#ffffff"), "texto": Color("#33291a"), "fraco": Color("#918670")},
	Tela.OBRAS: {"cor": Color("#8a5a34"), "fundo": Color("#f3ece2"), "cartao": Color("#ffffff"), "texto": Color("#33291f"), "fraco": Color("#93877a"), "preco": Color("#26803f"), "marcado": Color("#ffe6b0")},
	Tela.GARAGEM: {"cor": Color("#2b6f7a"), "fundo": Color("#e9f0f1"), "cartao": Color("#ffffff"), "texto": Color("#1f2c30"), "fraco": Color("#7d8c90"), "preco": Color("#26803f"), "marcado": Color("#c9ecf0")},
	Tela.AJUDA: {"cor": Color("#566176"), "fundo": Color("#eceef2"), "cartao": Color("#ffffff"), "texto": Color("#262b35"), "fraco": Color("#7f8794")},
}
const SECOES := {
	Tela.FEIRAO: [["Comida", "comida"], ["Cozinha", "cozinha"], ["Coisas", "coisa"]],
	Tela.BECO: [["Sementes", "semente"], ["Esquemas", "ilegal"], ["Armas", "arma"]],
	Tela.OBRAS: [["Pizzaria", ""], ["Bunker", "sujo"], ["Espaço", "espaco"]],
	Tela.GARAGEM: [["Veículos", ""]],
}
## Dia, hora, quem mandou, o texto e o que dá para responder: resposta, o que a pessoa
## diz de volta e quanto isso muda a suspeita. Em ordem de chegada.
const MENSAGENS := [
	[1, 8.2, "Mãe", "Bom dia! Já comeu? Deixei marmita na sua geladeira.",
		[["Comi sim, mãe!", "Esse é o meu orgulho! Come mais um pouco.", 0], ["Tô sem tempo, mãe.", "Sem tempo para comer? Tá bom. TÁ BOM.", 0]]],
	[1, 8.6, "Zé do Beco", "Deixei duas mudas no seu bunker. Desce pelo alçapão dos fundos, enche o regador e cuida delas.",
		[["Deixa comigo.", "Boa. Planta com sede não dá lucro.", 0], ["Que bunker?", "Isso. É assim que se fala.", 0]]],
	[1, 9.5, "Seu Oswaldo", "O aluguel da pizzaria vence no fim do mês, hein.",
		[["Pode deixar, seu Oswaldo.", "Palavra de pizzaiolo, hein.", 0], ["Aceita em pizza?", "Só se for de calabresa. Brincadeira, quero em dinheiro.", 0]]],
	[1, 10.5, "Zé do Beco", "Pacote pronto se vende aí no balcão. Vou mandar uns fregueses de capuz. Conversa, negocia e passa por baixo do balcão.",
		[["Entendi.", "E olho no salão: com guarda sentado, não entrega.", 0], ["Isso não vai dar ruim?", "Só se você for lerdo.", 0]]],
	[1, 12.0, "Zé do Beco", "Tenho três tipos de semente. A cara demora mais, mas o pacote vale muito mais. Só aceito daquele dinheiro."],
	[1, 14.0, "Zé do Beco", "Dica de amigo: cadeado na porta dos fundos. E deixa sempre uns duzentos do outro dinheiro para o guarda.",
		[["Valeu pelo toque.", "Tamo junto. Apaga essa conversa.", 0], ["E se ele não aceitar?", "Todo mundo aceita. Alguns só demoram mais.", 0]]],
	[1, 16.0, "Zé do Beco", "Esse dinheiro aí está sujo. Bota na máquina de lavar do bunker. Quanto mais pizza vender, mais dá para lavar sem ninguém estranhar.",
		[["Lavar na máquina? Sério?", "Sério. Sai até cheiroso.", 0], ["E se eu lavar demais?", "Aí o caixa não explica, e o guarda aparece.", 0]]],
	[1, 18.0, "Dona Cida", "Vizinho, que cheiro é esse vindo dos seus fundos? É orégano?",
		[["É orégano da pizza!", "Ah, bom. Guarda uma fatia para mim.", -4], ["A senhora está sonhando.", "Sonhando nada. Estou de olho, viu?", 4]]],
	[2, 7.0, "Grupo da Família", "Tia Neide mandou uma imagem: BOM DIA com flor e glitter.",
		[["Bom dia, família!", "Tia Neide mandou 14 corações.", 0], ["Quem me pôs nesse grupo?", "Sua mãe está digitando há 5 minutos.", 0]]],
	[2, 19.0, "Dona Cida", "Passou uma viatura bem devagar aqui na rua. Só avisando.",
		[["Valeu pelo aviso!", "Vizinho é para essas coisas.", -3], ["Não é comigo.", "Eu não disse que era...", 3]]],
	[3, 10.0, "Mãe", "Você nunca responde. Está trabalhando demais?",
		[["Te amo, mãe!", "Também te amo. Vem almoçar domingo!", 0], ["Muito trabalho, mãe.", "Trabalho honesto, espero.", 0]]],
	[4, 15.0, "Seu Oswaldo", "Ouvi dizer que a pizzaria vai bem. Vou rever esse aluguel.",
		[["O movimento caiu muito...", "Sei. E essa fila na porta?", 0], ["Vamos conversar.", "Passa aqui. Com uma pizza.", 0]]],
]
const AJUDA := [
	["WASD", "Andar"], ["E", "Usar, abrir e comer"], ["Q", "Levar, aumentar o baú"], ["1 a 6", "Usar item da mochila"],
	["C", "Celular"], ["H", "Esconder as dicas"], ["F11", "Tela cheia"], ["Esc", "Voltar"],
]

@export var apps: Texture2D
@export var contatos: Texture2D
@export var papel: Texture2D
@export var cartao: Texture2D
@export var desenhos_das_obras: Texture2D

var metas: Metas

var _tela := Tela.INICIO
var _secao := 0
var _rolagem := 0
var _recebidas := 0
## Por contato: linhas (texto, minha, dia, hora), novas (sem ler) e opcoes de resposta.
var _conversas: Dictionary[String, Dictionary] = {}
## Contatos com conversa, o mais recente primeiro.
var _ordem: Array[String] = []
var _aberta := ""
## Quem está digitando: de, texto e quanto falta.
var _digitando: Array[Dictionary] = []
var _deu_certo := false
var _origem := Rect2()
var _idade_da_tela := 0.0


func _process(delta: float) -> void:
	super(delta)
	_idade_da_tela += delta
	while _recebidas < MENSAGENS.size() and _ja_chegou(MENSAGENS[_recebidas]):
		var m: Array = MENSAGENS[_recebidas]
		_recebidas += 1
		_receber(m[2], m[3], m[0], m[1], m[4] if m.size() > 4 else [])
	for d in _digitando:
		d.falta -= delta
		if d.falta <= 0.0:
			_receber(d.de, d.texto, Relogio.dia(), Relogio.hora(), _conversas[d.de].opcoes)
	_digitando = _digitando.filter(func(d: Dictionary) -> bool: return d.falta > 0.0)


func _receber(de: String, texto: String, dia: int, hora: float, opcoes: Array) -> void:
	if not _conversas.has(de):
		_conversas[de] = {"linhas": [], "novas": 0, "opcoes": []}
	var c := _conversas[de]
	c.opcoes = opcoes
	_anotar(de, texto, false, dia, hora)
	if _lendo(de):
		Som.tocar("mensagem", -4.0)
		return
	c.novas += 1
	chegou_mensagem.emit(de, texto)


func _anotar(de: String, texto: String, minha: bool, dia: int, hora: float) -> void:
	_conversas[de].linhas.append({"texto": texto, "minha": minha, "dia": dia, "hora": hora})
	# O cursor da lista continua na mesma pessoa
	var marcado := _ordem[escolhido] if _tela == Tela.MENSAGENS and escolhido < _ordem.size() else ""
	_ordem.erase(de)
	_ordem.push_front(de)
	if marcado:
		escolhido = _ordem.find(marcado)


func _lendo(de: String) -> bool:
	return visible and _tela == Tela.CONVERSA and _aberta == de


func nao_lidas() -> int:
	var total := 0
	for de in _conversas:
		total += _conversas[de].novas
	return total


func _ja_chegou(m: Array) -> bool:
	return Relogio.dia() > m[0] or Relogio.dia() == m[0] and Relogio.hora() >= m[1]


func abrir_em(tela: Tela) -> void:
	_origem = _icone_do_app(APP_DA_TELA[tela]) if _tela == Tela.INICIO and tela != Tela.INICIO else Rect2()
	# Ao voltar, o cursor fica no aplicativo que estava aberto
	escolhido = APP_DA_TELA[_tela] if tela == Tela.INICIO else 0
	_tela = tela
	_secao = 0
	_rolagem = 0
	_idade_da_tela = 0.0
	recado = ""


func _abrir_conversa(de: String) -> void:
	abrir_em(Tela.CONVERSA)
	_aberta = de
	_conversas[de].novas = 0


func _responder(i: int) -> void:
	var c := _conversas[_aberta]
	var opcao: Array = c.opcoes[i]
	c.opcoes = []
	Som.tocar("mensagem_sai")
	_rolagem = 0
	escolhido = 0
	_anotar(_aberta, opcao[0], true, Relogio.dia(), Relogio.hora())
	Estado.suspeitar(opcao[2])
	_digitando.append({"de": _aberta, "texto": opcao[1], "falta": DEMORA_DA_RESPOSTA})


func _unhandled_input(event: InputEvent) -> void:
	if not visible and jogador and not jogador.ocupado and event.is_action_pressed("celular"):
		mostrar()
		_tela = Tela.INICIO
		abrir_em(Tela.INICIO)
		get_viewport().set_input_as_handled()


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("celular"):
		fechar()
		get_viewport().set_input_as_handled()
	else:
		super(event)


## O título volta uma tela, como a seta desenhada nele, e o risco de baixo vai ao início.
func _gui_input(event: InputEvent) -> void:
	if _tela != Tela.INICIO and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var area := _conteudo()
		if Rect2(area.position, Vector2(area.size.x, TITULO)).has_point(event.position):
			_voltar()
			return
		if Rect2(area.position.x, area.end.y, area.size.x, PE).has_point(event.position):
			abrir_em(Tela.INICIO)
			return
	super(event)


func _voltar() -> void:
	match _tela:
		Tela.INICIO:
			fechar()
		Tela.CONVERSA:
			abrir_em(Tela.MENSAGENS)
			escolhido = maxi(_ordem.find(_aberta), 0)
		_:
			abrir_em(Tela.INICIO)


## O que está à venda na seção aberta.
func _produtos() -> Array[String]:
	return Itens.a_venda(SECOES[_tela][_secao][1])


## O que aparece em cada linha das lojas, das obras e da garagem. preco -1: já tem.
func _ofertas() -> Array:
	match _tela:
		Tela.OBRAS:
			return Obras.LISTA.keys().filter(func(o: String) -> bool: return Obras.secao(o) == _secao).map(_oferta_de_obra)
		Tela.GARAGEM:
			return Veiculo.TIPOS.keys().map(_oferta_de_veiculo)
	return _produtos().map(_oferta_de_item)


func _oferta_de_item(item: String) -> Dictionary:
	var dados: Dictionary = Itens.LISTA[item]
	var tem := Estado.quantos_tem(item, Estado.destino(item))
	var nota := Itens.efeito(item)
	if dados.has("porcoes"):
		nota = "vem %d" % dados.porcoes
	elif dados.tipo == "semente":
		nota = "%s min, pacote %s" % [Obras.curto(Canteiro.tempo_de(item) / 60.0), Estado.em_reais(Itens.LISTA[Itens.LISTA[dados.folha].pacote].venda)]
	return {"id": item, "nome": dados.nome, "texto": dados.texto, "preco": dados.preco, "sujo": _tela == Tela.BECO, "nota": nota,
		"tem": "você tem %d" % tem if tem else "", "folha": icones, "regiao": Itens.regiao(item)}


func _oferta_de_obra(obra: String) -> Dictionary:
	var dados: Dictionary = Obras.LISTA[obra]
	return {"id": obra, "nome": dados.nome, "texto": dados.texto, "preco": -1 if Obras.no_maximo(obra) else Obras.preco(obra), "sujo": dados.has("sujo"),
		"nota": Obras.efeito(obra), "tem": "nível %d" % Obras.nivel(obra), "fim": "Pronta" if dados.get("maximo") == 1 else "Nível máximo", "folha": desenhos_das_obras, "regiao": Obras.regiao(obra)}


func _oferta_de_veiculo(tipo: String) -> Dictionary:
	var dados: Dictionary = Veiculo.TIPOS[tipo]
	return {"id": tipo, "nome": dados.nome, "texto": dados.texto, "preco": -1 if tipo in Estado.veiculos else dados.preco, "sujo": false,
		"nota": "%d%% mais rápido que a pé" % roundi((dados.velocidade / jogador.velocidade - 1.0) * 100), "tem": "", "fim": "Já é seu", "folha": desenhos_das_obras, "regiao": Obras.regiao(tipo)}


func _e_loja() -> bool:
	return SECOES.has(_tela)


func _linhas_visiveis() -> int:
	return int((_conteudo().size.y - TITULO - ABAS - DETALHE) / LINHA)


func _mover(x: int, y: int) -> void:
	match _tela:
		Tela.INICIO:
			var novo := Vector2i(escolhido % COLUNAS + x, escolhido / COLUNAS + y)
			if novo.x >= 0 and novo.x < COLUNAS and novo.y >= 0 and novo.y < APPS.size() / COLUNAS:
				_escolher(novo.y * COLUNAS + novo.x)
		Tela.FEIRAO, Tela.BECO, Tela.OBRAS, Tela.GARAGEM:
			if x != 0:
				_abrir_secao(posmod(_secao + x, SECOES[_tela].size()))
			else:
				_escolher(clampi(escolhido + y, 0, _ofertas().size() - 1))
				_rolagem = clampi(_rolagem, escolhido - _linhas_visiveis() + 1, escolhido)
		Tela.MENSAGENS:
			_escolher(clampi(escolhido + y, 0, maxi(_ordem.size() - 1, 0)))
		Tela.CONVERSA:
			# Subindo da primeira resposta, passa a rolar a conversa
			var c := _conversas[_aberta]
			if y < 0 and escolhido == 0:
				_rolagem = mini(_rolagem + 1, c.linhas.size() - 1)
			elif y > 0 and _rolagem > 0:
				_rolagem -= 1
			else:
				_escolher(clampi(escolhido + y, 0, maxi(c.opcoes.size() - 1, 0)))
		Tela.BANCO:
			_rolagem = clampi(_rolagem + y, 0, maxi(Estado.extrato.size() - 1, 0))


func _abrir_secao(qual: int) -> void:
	_secao = qual
	_rolagem = 0
	_escolher(0)


func _usar() -> void:
	match _tela:
		Tela.INICIO:
			match escolhido:
				0: abrir_em(Tela.MENSAGENS)
				1: abrir_em(Tela.FEIRAO)
				2: abrir_em(Tela.BECO)
				3: abrir_em(Tela.BANCO)
				4: jogador.alternar_lanterna(Jogador.LUZ_DO_CELULAR)
				5: abrir_em(Tela.AJUDA)
				6: abrir_em(Tela.METAS)
				7: abrir_em(Tela.OBRAS)
				8: abrir_em(Tela.GARAGEM)
		Tela.FEIRAO, Tela.BECO:
			_comprar(_produtos()[escolhido])
			if not _deu_certo:
				Som.tocar("errado")
		Tela.OBRAS, Tela.GARAGEM:
			_investir(_ofertas()[escolhido])
			if not _deu_certo:
				Som.tocar("errado")
		Tela.MENSAGENS:
			if _ordem:
				_abrir_conversa(_ordem[escolhido])
		Tela.CONVERSA:
			if _conversas[_aberta].opcoes:
				_responder(escolhido)


## Paga uma obra ou um veículo.
func _investir(oferta: Dictionary) -> void:
	_deu_certo = false
	if oferta.preco < 0:
		recado = oferta.fim + "!"
	elif _tela == Tela.OBRAS and Obras.falta_antes(oferta.id):
		recado = "Antes, faça: %s" % Obras.falta_antes(oferta.id)
	elif oferta.preco > (Estado.dinheiro_sujo if oferta.sujo else Estado.dinheiro_limpo):
		recado = "Falta dinheiro " + ("sujo!" if oferta.sujo else "limpo!")
	elif _tela == Tela.OBRAS:
		_deu_certo = Obras.melhorar(oferta.id)
		recado = "Obra pronta! Nível %d" % Obras.nivel(oferta.id)
	elif Estado.pagar(oferta.preco, false, oferta.nome):
		_deu_certo = true
		Estado.veiculos.append(oferta.id)
		Estado.contar("veiculo")
		Estado.comprou_veiculo.emit(oferta.id)
		recado = "Está na frente da sua casa!"


func _comprar(item: String) -> void:
	var sujo := _tela == Tela.BECO
	var preco: int = Itens.LISTA[item].preco
	_deu_certo = false
	if preco > (Estado.dinheiro_sujo if sujo else Estado.dinheiro_limpo):
		recado = "Falta dinheiro " + ("sujo!" if sujo else "limpo!")
		return
	var onde := Estado.destino(item)
	var quantos: int = Itens.LISTA[item].get("porcoes", 1)
	if Estado.quantos_cabem(item, onde) < quantos:
		recado = "Não cabe mais lá!"
		return
	Estado.pagar(preco, sujo, Itens.LISTA[item].nome)
	for i in quantos:
		Estado.guardar(item, onde)
	_deu_certo = true
	if is_same(onde, Estado.bau):
		recado = "Chegou no baú!"
	else:
		recado = "Chegou na despensa!" if is_same(onde, Estado.despensa) else "Chegou no bunker!"


# --- onde fica cada coisa ---

func _painel() -> Rect2:
	return Rect2(((size - TAMANHO) / 2.0).round(), TAMANHO)


func _tela_toda() -> Rect2:
	return _painel().grow(-MOLDURA)


## Área da tela do aparelho, sem a barra da hora e sem o risco de baixo.
func _conteudo() -> Rect2:
	return _tela_toda().grow_individual(0, -BARRA, 0, -PE)


func _app(i: int) -> Rect2:
	return Rect2(_conteudo().position + Vector2(10 + i % COLUNAS * 80, 156 + i / COLUNAS * 79), Vector2(68, 75))


func _icone_do_app(i: int) -> Rect2:
	return Rect2(_app(i).position + Vector2(10, 3), Vector2(48, 48))


func _linha(i: int) -> Rect2:
	var area := _conteudo()
	return Rect2(area.position + Vector2(6, TITULO + ABAS + (i - _rolagem) * LINHA), Vector2(area.size.x - 14, LINHA - 4))


func _aba(i: int) -> Rect2:
	var area := _conteudo()
	var largura: float = area.size.x / SECOES[_tela].size()
	return Rect2(area.position + Vector2(i * largura, TITULO), Vector2(largura, ABAS - 3))


func _linha_da_conversa(i: int) -> Rect2:
	var area := _conteudo()
	return Rect2(area.position + Vector2(6, TITULO + 6 + i * 54), Vector2(area.size.x - 12, 50))


func _opcao(i: int) -> Rect2:
	var area := _conteudo()
	var quantas: int = _conversas[_aberta].opcoes.size()
	return Rect2(area.position.x + 8, area.end.y - 6 - (quantas - i) * 29, area.size.x - 16, 25)


func _indice_em(ponto: Vector2) -> int:
	match _tela:
		Tela.INICIO:
			for i in APPS.size():
				if _app(i).has_point(ponto):
					return i
		Tela.FEIRAO, Tela.BECO, Tela.OBRAS, Tela.GARAGEM:
			for i in range(_rolagem, mini(_rolagem + _linhas_visiveis(), _ofertas().size())):
				if _linha(i).has_point(ponto):
					return i
			if _botao().has_point(ponto):
				return escolhido
		Tela.MENSAGENS:
			for i in _ordem.size():
				if _linha_da_conversa(i).has_point(ponto):
					return i
		Tela.CONVERSA:
			for i in _conversas[_aberta].opcoes.size():
				if _opcao(i).has_point(ponto):
					return i
	return -1


# --- desenho ---

## Sobe do bolso.
func _entrada(quanto: float) -> Transform2D:
	return Transform2D(0.0, Vector2(0, (1.0 - quanto) * 120.0))


func _letra(texto: String, onde: Vector2, largura: float, tamanho: int, cor: Color, lado := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	_escrever(texto, onde, largura, tamanho, cor, lado, false)


func _draw() -> void:
	if jogador == null:
		return
	_escurecer()
	var painel := _painel()
	_redondo(Rect2(painel.position + Vector2(0, 8), painel.size).grow(6), Color(0, 0, 0, 0.35), 32)
	# Botões do lado, corpo e o brilho na borda
	for b: Array in [[-6.0, 96.0, 34.0], [-6.0, 138.0, 34.0], [painel.size.x + 2.0, 112.0, 48.0]]:
		_redondo(Rect2(painel.position + Vector2(b[0], b[1]), Vector2(4, b[2])), Color("#59617a"), 2)
	_redondo(painel.grow(3), Color("#747d96"), 29)
	_redondo(painel.grow(2), Color("#2b2f3b"), 28)
	_redondo(painel, Color("#0c0d11"), 26)

	var abrindo := _origem.has_area() and _idade_da_tela < ABRIR
	if _tela == Tela.INICIO or abrindo:
		_desenhar_inicio()
	if abrindo:
		var t := ease(_idade_da_tela / ABRIR, 0.4)
		var tudo := _tela_toda()
		_redondo(Rect2(_origem.position.lerp(tudo.position, t), _origem.size.lerp(tudo.size, t)), TEMAS[_tela].cor, 18)
	elif _tela != Tela.INICIO:
		_redondo(_tela_toda(), TEMAS[_tela].fundo, 18)
		match _tela:
			Tela.MENSAGENS: _desenhar_lista()
			Tela.CONVERSA: _desenhar_conversa()
			Tela.FEIRAO, Tela.BECO, Tela.OBRAS, Tela.GARAGEM: _desenhar_loja()
			Tela.METAS: _desenhar_metas()
			Tela.BANCO: _desenhar_banco()
			Tela.AJUDA: _desenhar_ajuda()
	_desenhar_barra()


## Hora, câmera, sinal e bateria, e o risco embaixo.
func _desenhar_barra() -> void:
	var tudo := _tela_toda()
	var claro := _tela == Tela.INICIO or _tela == Tela.BECO
	_letra(Relogio.texto(), tudo.position + Vector2(16, 16), 60, 11, Color.WHITE)
	draw_circle(Vector2(tudo.get_center().x, tudo.position.y + 12), 5.0, Color("#0c0d11"))
	draw_circle(Vector2(tudo.get_center().x - 1, tudo.position.y + 11), 1.6, Color("#33415e"))
	for i in 4:
		draw_rect(Rect2(tudo.end.x - 58 + i * 4, tudo.position.y + 14 - i * 2, 3, 3 + i * 2), Color.WHITE)
	# Gasta durante o dia e carrega de madrugada
	var carga := clampf(1.0 - (Relogio.hora() - 7.0) / 20.0, 0.12, 1.0) if Relogio.hora() >= 7.0 else 1.0
	var pilha := Rect2(tudo.end.x - 37, tudo.position.y + 8, 20, 9)
	_redondo(pilha, Color(1, 1, 1, 0.4), 2)
	_redondo(Rect2(pilha.position, Vector2(pilha.size.x * carga, 9)), Color.WHITE if carga > 0.2 else COR_ILEGAL, 2)
	draw_rect(Rect2(pilha.end.x + 1, pilha.position.y + 3, 2, 3), Color(1, 1, 1, 0.6))
	_redondo(Rect2(tudo.get_center().x - 36, tudo.end.y - 9, 72, 4), Color(1, 1, 1, 0.75) if claro else Color(0, 0, 0, 0.35), 2)


func _desenhar_inicio() -> void:
	var tudo := _tela_toda()
	var hora := Relogio.hora()
	var ceu := 0 if hora >= 6.0 and hora < 16.5 else 1 if hora >= 16.5 and hora < 19.0 or hora >= 5.0 and hora < 6.0 else 2
	draw_texture_rect_region(papel, tudo, Rect2(ceu * 124, 0, 124, 230))
	var area := _conteudo()
	for sombra: Array in [[Vector2(1.5, 2), Color(0, 0, 0, 0.35)], [Vector2.ZERO, Color.WHITE]]:
		_letra(Relogio.texto(), area.position + Vector2(0, 52) + sombra[0], area.size.x, 46, sombra[1], HORIZONTAL_ALIGNMENT_CENTER)
		_letra("%s, dia %d  ·  %s" % [Relogio.dia_da_semana(), Relogio.dia(), Relogio.periodo()], area.position + Vector2(0, 74) + sombra[0], area.size.x, 13, sombra[1], HORIZONTAL_ALIGNMENT_CENTER)

	# A última que ele ainda não leu
	for de in _ordem:
		if _conversas[de].novas > 0:
			var aviso := Rect2(area.position + Vector2(10, 92), Vector2(area.size.x - 20, 48))
			_redondo(aviso, Color(0.98, 0.98, 1.0, 0.92), 12)
			_foto(de, Rect2(aviso.position + Vector2(8, 8), Vector2(32, 32)))
			_letra(de, aviso.position + Vector2(48, 19), 150, 12, Color("#24302a"))
			_letra("agora" if _conversas[de].novas == 1 else "%d novas" % _conversas[de].novas, aviso.position + Vector2(0, 19), aviso.size.x - 10, 10, Color("#1f7a45"), HORIZONTAL_ALIGNMENT_RIGHT)
			_letra(_cortar(_conversas[de].linhas[-1].texto, aviso.size.x - 58, 11), aviso.position + Vector2(48, 36), aviso.size.x - 52, 11, Color("#5d6a62"))
			break

	_redondo(Rect2(area.position + Vector2(6, 148), Vector2(area.size.x - 12, 246)), Color(0.06, 0.07, 0.12, 0.5), 18)
	var marcado: int = escolhido if _tela == Tela.INICIO else APP_DA_TELA[_tela]
	for i in APPS.size():
		var app := _app(i)
		var icone := _icone_do_app(i)
		if i == marcado:
			_redondo(app.grow_individual(2, 1, 2, -1), Color(1, 1, 1, 0.2), 12)
			icone = icone.grow(2)
			_redondo(icone.grow(2), COR_ESCOLHIDO, 15)
		if i == 4 and jogador.lanterna_acesa():
			_redondo(icone.grow(4), Color(1.0, 0.9, 0.4, 0.6), 17)
		draw_texture_rect_region(apps, icone, Rect2(i * 24, 0, 24, 24))
		_letra(APPS[i], app.position + Vector2(-6, 66), app.size.x + 12, 11, COR_ESCOLHIDO if i == marcado else Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	if nao_lidas() > 0:
		_contador(nao_lidas(), _app(0).position + Vector2(58, 6))
	_teclas([["E", "abrir"], ["C", "guardar"]], Vector2(area.get_center().x, area.end.y - 22), Color.WHITE)


func _contador(quantas: int, centro: Vector2) -> void:
	draw_circle(centro, 9.5, Color.WHITE)
	draw_circle(centro, 8.0, Color("#e2372c"))
	_letra(str(quantas), centro + Vector2(-9, 4), 18, 11, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)


func _foto(de: String, onde: Rect2) -> void:
	draw_texture_rect_region(contatos, onde, Rect2(CONTATOS.find(de) * 32, 0, 32, 32))


## Faixa colorida do aplicativo, com a seta de voltar.
func _titulo(texto: String, recuo := 26.0) -> void:
	var area := _conteudo()
	var cor: Color = TEMAS[_tela].cor
	var faixa := StyleBoxFlat.new()
	faixa.bg_color = cor
	faixa.corner_radius_top_left = 18
	faixa.corner_radius_top_right = 18
	draw_style_box(faixa, Rect2(area.position - Vector2(0, BARRA), Vector2(area.size.x, BARRA + TITULO)))
	draw_rect(Rect2(area.position + Vector2(0, TITULO), Vector2(area.size.x, 2)), Color(0, 0, 0, 0.14))
	var seta := area.position + Vector2(12, TITULO / 2.0)
	draw_polyline(PackedVector2Array([seta + Vector2(5, -6), seta, seta + Vector2(5, 6)]), Color.WHITE, 2.0)
	_letra(texto, area.position + Vector2(recuo, 25), area.size.x, 16, Color.WHITE)


static func _hora(linha: Dictionary) -> String:
	return "%02d:%02d" % [int(linha.hora), int(fmod(linha.hora, 1.0) * 60 + 0.01)]


func _desenhar_lista() -> void:
	_titulo("Zipzop")
	var tema: Dictionary = TEMAS[_tela]
	var area := _conteudo()
	if _ordem.is_empty():
		_letra("Nenhuma conversa ainda.", area.position + Vector2(0, 110), area.size.x, 12, tema.fraco, HORIZONTAL_ALIGNMENT_CENTER)
	for i in _ordem.size():
		var c := _conversas[_ordem[i]]
		var ultima: Dictionary = c.linhas[-1]
		var linha := _linha_da_conversa(i)
		_redondo(linha, Color("#d5f0dc") if i == escolhido else tema.cartao, 10)
		_foto(_ordem[i], Rect2(linha.position + Vector2(8, 7), Vector2(36, 36)))
		_letra(_ordem[i], linha.position + Vector2(52, 21), 130, 13, tema.texto)
		var quando := _hora(ultima) if ultima.dia == Relogio.dia() else "dia %d" % ultima.dia
		_letra(quando, linha.position + Vector2(0, 20), linha.size.x - 10, 10, tema.cor if c.novas else tema.fraco, HORIZONTAL_ALIGNMENT_RIGHT)
		var previa: String = "digitando..." if _esta_digitando(_ordem[i]) else ("Você: " if ultima.minha else "") + ultima.texto
		_letra(_cortar(previa, linha.size.x - 84, 11), linha.position + Vector2(52, 38), linha.size.x - 60, 11, tema.cor if _esta_digitando(_ordem[i]) else tema.fraco)
		if c.novas:
			draw_circle(linha.position + Vector2(linha.size.x - 18, 34), 8.0, tema.cor)
			_letra(str(c.novas), linha.position + Vector2(linha.size.x - 27, 38), 18, 10, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	_teclas([["E", "abrir"], ["Esc", "voltar"]], Vector2(area.get_center().x, area.end.y - 22), tema.fraco)


func _esta_digitando(de: String) -> bool:
	return _digitando.any(func(d: Dictionary) -> bool: return d.de == de)


func _desenhar_conversa() -> void:
	var tema: Dictionary = TEMAS[_tela]
	var area := _conteudo()
	var c := _conversas[_aberta]
	# Estampa de fatias bem clarinhas no fundo
	for i in 40:
		_item("pizza", Rect2(area.position + Vector2(10 + i % 5 * 48 + i / 5 % 2 * 20, TITULO + 12 + i / 5 * 46), Vector2(24, 24)), Color(0.4, 0.3, 0.2, 0.07))
	_titulo("", 0)
	_foto(_aberta, Rect2(area.position + Vector2(24, 4), Vector2(30, 30)))
	_letra(_aberta, area.position + Vector2(62, 18), 170, 14, Color.WHITE)
	_letra("digitando..." if _esta_digitando(_aberta) else "online", area.position + Vector2(62, 32), 170, 10, Color(1, 1, 1, 0.75))

	var opcoes: Array = c.opcoes
	var y := area.end.y - 8.0
	if opcoes:
		y = _opcao(0).position.y - 8.0
		for i in opcoes.size():
			var botao := _opcao(i)
			_redondo(botao, tema.cor, 12)
			_redondo(botao.grow(-1.5), Color("#d5f0dc") if i == escolhido else Color.WHITE, 11)
			_letra(opcoes[i][0], botao.position + Vector2(12, 17), botao.size.x - 40, 11, tema.cor)
			if i == escolhido:
				_tecla("E", botao.position + Vector2(botao.size.x - 24, 4))
	if _esta_digitando(_aberta) and _rolagem == 0:
		_redondo(Rect2(area.position.x + 10, y - 24, 46, 22), Color.WHITE, 10)
		for i in 3:
			draw_circle(Vector2(area.position.x + 23 + i * 10, y - 13 - 2.5 * maxf(0.0, sin(_idade_da_tela * 8.0 - i))), 2.5, tema.fraco)
		y -= 30.0

	var topo := area.position.y + TITULO + 6.0
	var fonte := ThemeDB.fallback_font
	for i in range(c.linhas.size() - 1 - _rolagem, -1, -1):
		var linha: Dictionary = c.linhas[i]
		var texto := fonte.get_multiline_string_size(linha.texto, HORIZONTAL_ALIGNMENT_LEFT, MAXIMO_DO_BALAO, 11)
		var balao := Vector2(maxf(texto.x, 34.0) + 18.0, texto.y + 22.0)
		if y - balao.y < topo:
			break
		var x: float = area.end.x - 10.0 - balao.x if linha.minha else area.position.x + 10.0
		var cor := Color("#cdf2c0") if linha.minha else Color.WHITE
		var canto := x + balao.x if linha.minha else x
		var lado := 1.0 if linha.minha else -1.0
		draw_colored_polygon(PackedVector2Array([Vector2(canto - lado * 10, y - balao.y), Vector2(canto + lado * 6, y - balao.y), Vector2(canto - lado * 1, y - balao.y + 9)]), cor)
		_redondo(Rect2(x, y - balao.y + 1, balao.x, balao.y), Color(0, 0, 0, 0.1), 9)
		_redondo(Rect2(x, y - balao.y, balao.x, balao.y), cor, 9)
		draw_multiline_string(fonte, Vector2(x + 9, y - balao.y + 17), linha.texto, HORIZONTAL_ALIGNMENT_LEFT, MAXIMO_DO_BALAO, 11, -1, tema.texto)
		_letra(_hora(linha), Vector2(x, y - 5), balao.x - 8, 9, tema.fraco, HORIZONTAL_ALIGNMENT_RIGHT)
		y -= balao.y + 6.0
		# Etiqueta quando muda o dia
		if (i == 0 or c.linhas[i - 1].dia != linha.dia) and y - 18 >= topo:
			var etiqueta := "Hoje" if linha.dia == Relogio.dia() else "Dia %d" % linha.dia
			_redondo(Rect2(area.get_center().x - 26, y - 16, 52, 16), Color(1, 1, 1, 0.75), 8)
			_letra(etiqueta, Vector2(area.get_center().x - 26, y - 4), 52, 10, tema.fraco, HORIZONTAL_ALIGNMENT_CENTER)
			y -= 22.0


func _botao() -> Rect2:
	var area := _conteudo()
	return Rect2(area.position.x + 14, area.end.y - 34, area.size.x - 28, 27)


func _desenhar_loja() -> void:
	var area := _conteudo()
	var ofertas := _ofertas()
	var sujo: bool = ofertas[escolhido].sujo
	var no_beco := _tela == Tela.BECO
	var tema: Dictionary = TEMAS[_tela]
	_titulo(APPS[APP_DA_TELA[_tela]])
	var saldo := Estado.em_reais(Estado.dinheiro_sujo if sujo else Estado.dinheiro_limpo)
	var largura := _largura(saldo, 12) + 18.0
	_redondo(Rect2(area.end.x - largura - 8, area.position.y + 9, largura, 20), Color(0, 0, 0, 0.25), 10)
	_letra(saldo, Vector2(area.end.x - largura - 8, area.position.y + 23), largura, 12, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	for s in SECOES[_tela].size():
		var aba := _aba(s)
		_letra(SECOES[_tela][s][0], aba.position + Vector2(0, 17), aba.size.x, 12, (tema.preco if no_beco else tema.cor) if s == _secao else tema.fraco, HORIZONTAL_ALIGNMENT_CENTER)
		if s == _secao:
			_redondo(Rect2(aba.position + Vector2(14, 21), Vector2(aba.size.x - 28, 3)), tema.preco if no_beco else tema.cor, 1)

	var cabem := _linhas_visiveis()
	for i in range(_rolagem, mini(_rolagem + cabem, ofertas.size())):
		_desenhar_oferta(ofertas[i], _linha(i), i == escolhido, tema)
	if ofertas.size() > cabem:
		var trilho := Rect2(area.end.x - 6, area.position.y + TITULO + ABAS, 3, cabem * LINHA - 4)
		_redondo(trilho, Color(tema.fraco, 0.25), 1)
		var parte := trilho.size.y * cabem / ofertas.size()
		_redondo(Rect2(trilho.position + Vector2(0, (trilho.size.y - parte) * _rolagem / (ofertas.size() - cabem)), Vector2(3, parte)), tema.fraco, 1)
	_desenhar_detalhe(ofertas[escolhido], tema)


func _cor_do_preco(oferta: Dictionary, tema: Dictionary) -> Color:
	return Color("#8a3fb0") if oferta.sujo and _tela != Tela.BECO else tema.preco


func _desenhar_oferta(oferta: Dictionary, linha: Rect2, marcado: bool, tema: Dictionary) -> void:
	_redondo(Rect2(linha.position + Vector2(0, 1), linha.size), Color(0, 0, 0, 0.12), 9)
	_redondo(linha, tema.marcado if marcado else tema.cartao, 9)
	_redondo(Rect2(linha.position + Vector2(4, 4), Vector2(34, 34)), Color(tema.fraco, 0.16), 7)
	draw_texture_rect_region(oferta.folha, Rect2(linha.position + Vector2(5, 5), Vector2(32, 32)), oferta.regiao)
	_letra(oferta.nome, linha.position + Vector2(46, 18), linha.size.x - 50, 12, tema.texto)
	_letra(Estado.em_reais(oferta.preco) if oferta.preco >= 0 else oferta.fim, linha.position + Vector2(46, 35), 110, 12, _cor_do_preco(oferta, tema) if oferta.preco >= 0 else tema.fraco)
	if oferta.tem:
		_letra(oferta.tem, linha.position + Vector2(0, 35), linha.size.x - 8, 10, tema.fraco, HORIZONTAL_ALIGNMENT_RIGHT)


## Cartão de baixo, com o produto marcado e o botão de comprar.
func _desenhar_detalhe(oferta: Dictionary, tema: Dictionary) -> void:
	var area := _conteudo()
	var caixa := Rect2(area.position.x + 6, area.end.y - DETALHE + 2, area.size.x - 12, DETALHE - 4)
	_redondo(Rect2(caixa.position - Vector2(0, 1), caixa.size), Color(0, 0, 0, 0.15), 12)
	_redondo(caixa, tema.cartao, 12)
	draw_texture_rect_region(oferta.folha, Rect2(caixa.position + Vector2(8, 10), Vector2(48, 48)), oferta.regiao)
	draw_multiline_string(ThemeDB.fallback_font, caixa.position + Vector2(64, 21), oferta.texto, HORIZONTAL_ALIGNMENT_LEFT, caixa.size.x - 72, 11, 2, tema.texto)
	_letra(oferta.nota, caixa.position + Vector2(64, 62), caixa.size.x - 72, 11, _cor_do_preco(oferta, tema))

	var botao := _botao()
	var falta: bool = oferta.preco < 0 or oferta.preco > (Estado.dinheiro_sujo if oferta.sujo else Estado.dinheiro_limpo)
	var cor: Color = Color(tema.fraco, 0.55) if falta else tema.cor.lightened(0.12)
	if recado:
		cor = Color("#26803f") if _deu_certo else Color("#b8372b")
	_redondo(Rect2(botao.position + Vector2(0, 2), botao.size), cor.darkened(0.35), 9)
	_redondo(botao, cor, 9)
	_letra(recado if recado else oferta.fim if oferta.preco < 0 else ("Fazer por %s" if _tela == Tela.OBRAS else "Comprar por %s") % Estado.em_reais(oferta.preco), botao.position + Vector2(0, 18), botao.size.x, 13, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	if not recado and oferta.preco >= 0:
		_tecla("E", botao.position + Vector2(botao.size.x - 23, 5))


func _desenhar_banco() -> void:
	_titulo("Banco")
	var tema: Dictionary = TEMAS[_tela]
	var area := _conteudo()
	var onde := area.position + Vector2(8, TITULO + 10)
	draw_texture_rect_region(cartao, Rect2(onde, Vector2(232, 124)), Rect2(0, 0, 116, 62))
	_letra("Saldo em conta", onde + Vector2(16, 64), 200, 11, Color(1, 1, 1, 0.75))
	_letra(Estado.em_reais(Estado.dinheiro_limpo), onde + Vector2(16, 88), 210, 22, Color.WHITE)
	_letra("MASSA FINA PIZZARIA", onde + Vector2(16, 112), 170, 10, Color(1, 1, 1, 0.8))

	var colchao := Rect2(area.position + Vector2(8, TITULO + 142), Vector2(232, 36))
	_redondo(colchao, Color("#3a2450"), 10)
	_item("pacote", Rect2(colchao.position + Vector2(8, 6), Vector2(24, 24)))
	_letra("Debaixo do colchão", colchao.position + Vector2(40, 15), 180, 10, Color("#b79bc9"))
	_letra(Estado.em_reais(Estado.dinheiro_sujo), colchao.position + Vector2(40, 30), 180, 14, Color("#e6bdf2"))
	_letra("O caixa explica", colchao.position + Vector2(0, 15), colchao.size.x - 10, 10, Color("#b79bc9"), HORIZONTAL_ALIGNMENT_RIGHT)
	_letra(Estado.em_reais(Estado.espaco_no_caixa), colchao.position + Vector2(0, 30), colchao.size.x - 10, 12, Color("#a5e39a"), HORIZONTAL_ALIGNMENT_RIGHT)

	var y := area.position.y + TITULO + 198.0
	_letra("Extrato", Vector2(area.position.x + 12, y), 100, 13, tema.texto)
	if Estado.extrato.is_empty():
		_letra("Nada por aqui ainda. Venda uma pizza!", Vector2(area.position.x, y + 50), area.size.x, 11, tema.fraco, HORIZONTAL_ALIGNMENT_CENTER)
	y += 8.0
	for i in range(_rolagem, Estado.extrato.size()):
		if y + 32 > area.end.y - 22:
			break
		var e: Dictionary = Estado.extrato[i]
		var entrou: bool = e.valor > 0
		var cor := Color("#26803f") if entrou else Color("#c0392b")
		var linha := Rect2(area.position.x + 8, y, area.size.x - 16, 30)
		_redondo(linha, tema.cartao, 8)
		var bola := linha.position + Vector2(16, 15)
		draw_circle(bola, 9.0, Color(cor, 0.16))
		var ponta := 4.0 if entrou else -4.0
		draw_line(bola - Vector2(0, ponta), bola + Vector2(0, ponta), cor, 2.0)
		draw_polyline(PackedVector2Array([bola + Vector2(-3.5, ponta * 0.2), bola + Vector2(0, ponta), bola + Vector2(3.5, ponta * 0.2)]), cor, 2.0)
		_letra(_cortar(e.motivo, 112, 11), linha.position + Vector2(32, 13), 116, 11, tema.texto)
		_letra("dia %d, %s" % [e.dia, _hora(e)], linha.position + Vector2(32, 25), 110, 9, tema.fraco)
		_letra(("+" if entrou else "") + Estado.em_reais(e.valor), linha.position + Vector2(0, 19), linha.size.x - 8, 11, cor, HORIZONTAL_ALIGNMENT_RIGHT)
		y += 33.0
	_teclas([["W", ""], ["S", "rolar"], ["Esc", "voltar"]], Vector2(area.get_center().x, area.end.y - 18), tema.fraco)


const NAO_DEIXE := [
	["forno", "Não deixe a pizza queimar", "A fumaça levanta suspeita."],
	["cadeado", "Não deixe os fundos abertos", "Quem vê lá dentro desconfia."],
	["regador", "Não deixe a planta secar", "Ela morre e a semente se perde."],
	["pacote", "Não ande com ilegal perto da polícia", "A suspeita sobe a cada segundo."],
	["marmita", "Não fique de barriga vazia", "A vida vai caindo."],
]


func _desenho(icone: String, onde: Rect2) -> void:
	if Obras.ICONES.has(icone):
		draw_texture_rect_region(desenhos_das_obras, onde, Obras.regiao(icone))
	else:
		_item(icone, onde)


func _desenhar_metas() -> void:
	_titulo("Metas")
	var tema: Dictionary = TEMAS[_tela]
	var area := _conteudo()
	var negocio := Rect2(area.position + Vector2(8, TITULO + 10), Vector2(area.size.x - 16, 62))
	_redondo(negocio, Color("#5a3a1a"), 11)
	_desenho("meta", Rect2(negocio.position + Vector2(9, 15), Vector2(32, 32)))
	_letra(Obras.titulo(), negocio.position + Vector2(50, 22), 176, 15, COR_ESCOLHIDO)
	var falta := Obras.proximo_titulo()
	_letra("%d pizzas vendidas, %d obras" % [Estado.contadores.get("pizza", 0), Obras.total()], negocio.position + Vector2(50, 38), 176, 10, Color("#ead9bd"))
	var barra := Rect2(negocio.position + Vector2(50, 47), Vector2(negocio.size.x - 62, 6))
	_redondo(barra, Color(0, 0, 0, 0.35), 3)
	_redondo(Rect2(barra.position, Vector2(maxf(barra.size.x * (float(Obras.total()) / falta if falta > 0 else 1.0), 6.0), 6)), COR_ESCOLHIDO, 3)

	var meta := metas.atual()
	var agora := Rect2(area.position + Vector2(8, TITULO + 80), Vector2(area.size.x - 16, 72))
	_redondo(agora, tema.cartao, 11)
	_desenho(meta.icone, Rect2(agora.position + Vector2(9, 8), Vector2(32, 32)))
	_letra(meta.texto, agora.position + Vector2(50, 19), 146, 12, tema.texto)
	_letra("%d/%d" % [metas.feito(), meta.quanto], agora.position + Vector2(0, 19), agora.size.x - 10, 13, tema.cor, HORIZONTAL_ALIGNMENT_RIGHT)
	draw_multiline_string(ThemeDB.fallback_font, agora.position + Vector2(50, 34), meta.dica, HORIZONTAL_ALIGNMENT_LEFT, agora.size.x - 58, 10, 3, tema.fraco)

	_letra("Não deixe acontecer", area.position + Vector2(12, TITULO + 172), 200, 13, tema.texto)
	for i in NAO_DEIXE.size():
		var linha := Rect2(area.position + Vector2(8, TITULO + 180 + i * 37), Vector2(area.size.x - 16, 34))
		_redondo(linha, Color("#fbe3dc"), 8)
		_desenho(NAO_DEIXE[i][0], Rect2(linha.position + Vector2(6, 5), Vector2(24, 24)))
		_letra(NAO_DEIXE[i][1], linha.position + Vector2(36, 15), linha.size.x - 38, 11, Color("#8a2a1e"))
		_letra(NAO_DEIXE[i][2], linha.position + Vector2(36, 28), linha.size.x - 38, 10, tema.fraco)


func _desenhar_ajuda() -> void:
	_titulo("Ajuda")
	var tema: Dictionary = TEMAS[_tela]
	var area := _conteudo()
	for i in AJUDA.size():
		var linha := Rect2(area.position + Vector2(8, TITULO + 10 + i * 42), Vector2(area.size.x - 16, 37))
		_redondo(linha, tema.cartao, 9)
		_tecla(AJUDA[i][0], linha.position + Vector2(10, 9), 17.0)
		_letra(AJUDA[i][1], linha.position + Vector2(72, 23), linha.size.x - 76, 12, tema.texto)
