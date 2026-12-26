class_name Celular
extends Menu
## O celular (tecla C): conversas, compras, banco, metas e obras.
## O que se compra chega no baú de casa; ingrediente vai para a despensa da pizzaria,
## e semente, para o bunker. Cada aplicativo imita uma coisa do bairro: o Feirão é um
## encarte de mercado, o do Paulinho é um muro rubro-negro, Obras é uma planta e Metas é
## uma comanda.

signal chegou_mensagem(de: String, texto: String)

enum Tela { INICIO, MENSAGENS, FEIRAO, BECO, BANCO, AJUDA, CONVERSA, METAS, OBRAS }

const TAMANHO := Vector2(324, 492)
const MOLDURA := 8.0
const BARRA := 22.0 # a da hora e da bateria
const PE := 14.0 # onde fica o risco de voltar para o início
const TITULO := 42.0
const ABAS := 30.0
const PRODUTO := 69.0 # a altura de cada linha das lojas
const DETALHE := 92.0
const LARGURA_DO_NOME := 122.0
const COLUNAS_DO_INICIO := 4
const ABRIR := 0.14 # segundos para o aplicativo crescer do ícone até a tela toda
const DEMORA_DA_RESPOSTA := 2.5
## Segundos entre uma mensagem e outra, para dar tempo de ler, e quanto ela espera por
## um momento de sossego antes de chegar assim mesmo.
const ENTRE_MENSAGENS := 60.0
const PACIENCIA := 60.0
const MAXIMO_DO_BALAO := 206.0
const LINHAS_DA_COMANDA := 8

## Na ordem de arte/apps.png.
const APPS: Array[String] = ["Zipzop", "Feirão", "Paulinho 24 Horas", "Banco", "Lanterna", "Ajuda", "Metas", "Obras"]
const DO_ZE := 2
const DA_LANTERNA := 4
## Na ordem de arte/contatos.png.
const CONTATOS: Array[String] = ["Mãe", "Paulinho 24 Horas", "Seu Oswaldo", "Dona Cida", "Grupo da Família"]
## Qual ícone abre cada tela.
const APP_DA_TELA := {Tela.INICIO: 0, Tela.MENSAGENS: 0, Tela.CONVERSA: 0, Tela.FEIRAO: 1, Tela.BECO: 2, Tela.BANCO: 3, Tela.AJUDA: 5, Tela.METAS: 6, Tela.OBRAS: 7}
## cor: título e botões. etiqueta e preco: o fundo e a letra dos preços. barra: a cor da
## hora e da bateria. topo: a faixa do título.
const TEMAS := {
	Tela.MENSAGENS: {"cor": Color("#12804a"), "topo": Color("#12804a"), "fundo": Color("#ffffff"), "cartao": Color("#dcf3e4"), "texto": Color("#17231d"), "fraco": Color("#6d7a73"), "barra": Color.WHITE},
	Tela.CONVERSA: {"cor": Color("#12804a"), "topo": Color("#12804a"), "fundo": Color("#d9e6dc"), "cartao": Color("#ffffff"), "texto": Color("#17231d"), "fraco": Color("#6d7a73"), "barra": Color.WHITE},
	Tela.FEIRAO: {"cor": Color("#c4161c"), "topo": Color("#c4161c"), "fundo": Color("#ffd21f"), "cartao": Color("#ffffff"), "texto": Color("#2a1a12"), "fraco": Color("#7a6630"), "barra": Color.WHITE, "etiqueta": Color("#d81e25"), "preco": Color("#ffffff"), "marca": Color("#1546a0")},
	Tela.BECO: {"cor": Color("#e2384a"), "topo": Color("#b81a28"), "fundo": Color("#19141a"), "cartao": Color("#2c2229"), "texto": Color("#f8eeee"), "fraco": Color("#b5a0a6"), "barra": Color.WHITE, "etiqueta": Color("#e2384a"), "preco": Color.WHITE, "marca": Color("#ffc933")},
	Tela.BANCO: {"cor": Color("#1f4f98"), "topo": Color("#1f4f98"), "fundo": Color("#e6edf9"), "cartao": Color("#ffffff"), "texto": Color("#182338"), "fraco": Color("#64718a"), "barra": Color.WHITE},
	Tela.METAS: {"cor": Color("#b8302a"), "fundo": Color("#b8302a"), "cartao": Color("#fdf0a6"), "texto": Color("#2c2a44"), "fraco": Color("#6f6a5c"), "barra": Color("#ffffff")},
	Tela.OBRAS: {"cor": Color("#ffffff"), "topo": Color("#123561"), "fundo": Color("#1c4c8c"), "cartao": Color("#28609f"), "texto": Color("#ffffff"), "fraco": Color("#a9c6e8"), "barra": Color("#ffffff"), "etiqueta": Color("#ffd84f"), "preco": Color("#1c2c46"), "marca": Color("#ffffff")},
	Tela.AJUDA: {"cor": Color("#3d4658"), "topo": Color("#3d4658"), "fundo": Color("#dfe4ec"), "cartao": Color("#ffffff"), "texto": Color("#232936"), "fraco": Color("#6b7487"), "barra": Color.WHITE},
}
const COR_DO_CARTAO := Color(0.05, 0.07, 0.13, 0.55)
const COR_SUJO := Color("#c98cf0")
const COR_BOTAO_BOM := Color("#1f8a47")
const COR_BOTAO_RUIM := Color("#b8372b")
const SECOES := {
	Tela.FEIRAO: [["Comida", "comida"], ["Cozinha", "cozinha"], ["Coisas", "coisa"]],
	Tela.BECO: [["Corres", "corres"], ["Sementes", "semente"], ["Esquemas", "ilegal"], ["Armas", "arma"]],
	Tela.OBRAS: [["Pizzaria", ""], ["Bunker", ""], ["Espaço", "espaco"], ["Equipe", "equipe"]],
}
const OPCOES_DO_CORRE: Array[String] = ["Fechar o corre", "Deixar passar"]
## Dia, hora, quem mandou, o texto e o que dá para responder: resposta, o que a pessoa
## diz de volta e quanto isso muda a suspeita. Em ordem de chegada.
const MENSAGENS := [
	[1, 9.3, "Mãe", "Bom dia meu amor! Já comeu? Abri tua geladeira ontem e só tinha leite vencido, menino",
		[["Comi sim, mãe!", "Comeu o quê, o leite? Compra comida, pelo amor de Deus", 0], ["Tô sem tempo, mãe.", "Sem tempo pra comer? Ah tá. Tá bom. TÁ BOM.", 0]]],
	[1, 15.0, "Seu Oswaldo", "Ó, segunda que vem vence o aluguel: R$ 500. E toda vez que vence, sobe mais R$ 120. Já tô avisando pra não ter chororô.",
		[["Pode deixar, seu Oswaldo.", "Palavra de pizzaiolo, hein.", 0], ["Aceita em pizza?", "Só se for de calabresa. Tô zoando, quero é dinheiro.", 0]]],
	[2, 11.0, "Dona Cida", "Vizinho do céu, que cheiro é esse aí nos teus fundos? É orégano?",
		[["É orégano da pizza, ué!", "Ah bom! Guarda uma fatia pra mim então", -4], ["A senhora tá sonhando.", "Sonhando o quê! Tô de olho, viu?", 4]]],
	[3, 10.0, "Grupo da Família", "Tia Neide mandou uma imagem: BOM DIA com flor e glitter.",
		[["Bom dia, família!", "Tia Neide mandou 14 corações e um áudio de 6 minutos.", 0], ["Quem me pôs nesse grupo?", "Sua mãe tá digitando faz 5 minutos.", 0]]],
	[4, 12.0, "Dona Cida", "Menino, passou uma viatura beeem devagar aqui na rua. Só tô avisando, tá?",
		[["Valeu pelo aviso!", "Vizinho é pra essas coisas", -3], ["Não é comigo.", "Ué, eu nem falei que era...", 3]]],
	[5, 12.0, "Mãe", "Nunca mais me respondeu. Tá trabalhando demais, é?",
		[["Te amo, mãe!", "Também te amo! Vem almoçar domingo, vai ter lasanha", 0], ["Muito trabalho, mãe.", "Trabalho honesto, eu espero, né.", 0]]],
	[6, 15.0, "Seu Oswaldo", "Tão falando por aí que a pizzaria tá bombando...",
		[["Que nada, tá fraco demais...", "Aham, sei. E essa fila na porta é o quê?", 0], ["Vamos conversar.", "Passa aqui então. Com uma pizza na mão.", 0]]],
]
## As do Paulinho acompanham o que ele já fez: o contador do Estado, até quanto, o texto e as
## respostas.
const MENSAGENS_DO_ZE := [
	["especial", 5, "Papo reto: comigo agora é só dinheiro limpo, tá ligado? Nota suja dá B.O. Passa na máquina do bunker antes de vir comprar.",
		[["Até tu, Paulinho?!", "Negócio é negócio, cria. Kkkk", 0], ["Fechou.", "É isso. Limpinho e cheiroso.", 0]]],
	["especial", 11, "Tá quebrado, né? No app Obras tem a aba Equipe. O Tonho, meu primo, cuida das planta pra tu. O salário dele é no dinheiro sujo.",
		[["O cara é de confiança?", "É primo, né... então mais ou menos kkkk", 0], ["Vou ver.", "Só não vacila: cozinheiro e garçonete não sabem do bunker, hein? Fundos fechados!", 0]]],
	["colher", 2, "Aí, colheita braba! Só fica ligado em praga: trava a planta e passa pras outra. Mete o chinelo que resolve.",
		[["Chinelo?!", "Minha coroa resolvia tudo no chinelo.", 0], ["Anotado.", "Tem um no teu baú, que eu já dei uma olhada kkkk", 0]]],
	["especial", 6, "Se liga na Dona Cida: a véia é gente boa, mas filma tudo. Fecha os fundos e leva um docinho pra ela de vez em quando.",
		[["Qual doce?", "Pudim, pô. Sempre pudim.", 0], ["Ela me adora.", "Me amava também. Até me ver correndo dos cana.", 0]]],
	["especial", 1, "Primeira venda, moleque! Agora atividade com os cana: nada de ficar de bobeira na rua com pacote na mochila.",
		[["Pode deixar.", "É isso. Fica na atividade.", 0], ["E se me pararem?", "Aí já era, não corre. Desenrola na conversa. Melhor é passar longe deles.", 0]]],
	["especial", 3, "Papo reto: de noite tão metendo a mão em quem anda com pacote. Pega um taco de beisebol no meu app, em Armas.",
		[["E como eu uso?", "O cara colou em tu, aperta o número do espaço da mochila. Tchau e bença.", 0], ["Sei me virar.", "Todo mundo fala isso. Aí perde o tênis.", 0]]],
	["especial", 2, "Tenho umas semente muito mais braba, mas só passo pra quem tem respeito. Vende, entrega e teu nome vai subindo.",
		[["Como eu ganho respeito?", "Encomenda na hora certa. É o que mais conta na rua.", 0], ["Deixa comigo.", "Assim que eu gosto, cria.", 0]]],
	["especial", 4, "Visão de amigo: mete um cadeado na porta dos fundos. E deixa sempre uns duzentos do sujo separado pros cana.",
		[["Valeu pelo toque.", "Tamo junto. Agora apaga essa conversa, doido.", 0], ["E se ele não aceitar?", "Todo mundo aceita, pô. Uns só fazem charme.", 0]]],
	["encomenda", 2, "Vai rodar com pacote na rua? Joga uma caixa de pizza na mochila. Quem é que desconfia de entregador?",
		[["Genial.", "Eu sei, eu sei. Sou brabo.", 0], ["E se me pararem?", "Fala que é orégano, sei lá. Correr não dá.", 0]]],
	["lavar", 2, "Não vai com muita sede na lavagem, não. Quanto mais pizza tu vender, mais dá pra lavar sem ninguém crescer o olho.",
		[["Botar na máquina ainda me assusta.", "Relaxa, sai até cheirosinho.", 0], ["E se eu lavar demais?", "Aí o caixa não explica, os cana brota e babou.", 0]]],
	["encomenda", 2, "Visão: na delegacia tem uma caixa com as provas contra tu. Pega um kit some-provas comigo, espera a delegada ir tomar café e dá um sumiço. Se ela te ver, é flagrante.",
		[["Como eu sei que ela saiu?", "Ela avisa em voz alta, pô. Educada, a mulher.", 0], ["Tu é maluco.", "Maluco e solto, cria. Kkkk", 0]]],
	["encomenda", 3, "Atividade, hein: tem cana à paisana fazendo pedido na rua. Repara no papo do cara. Falou bonito demais, some.",
		[["Como eu vou saber?", "Pergunta quem mandou ele. Cana não sabe mentir, só sabe multar.", 0], ["E se eu já tiver mostrado?", "Aí é correr ou rodar, cria.", 0]]],
]
const AJUDA := [
	["WASD", "Andar e escolher"], ["E", "Usar, abrir, subir na bicicleta"], ["Q", "Levar, trocar de aba"], ["1 a 6", "Usar item da mochila"],
	["C", "Celular"], ["H", "Esconder as dicas"], ["P", "Pular o tutorial"], ["F11", "Tela cheia"], ["Esc", "Voltar, pausa e salvar"],
]

@export var apps: Texture2D
@export var contatos: Texture2D
@export var papel: Texture2D
@export var cartao: Texture2D
@export var desenhos_das_obras: Texture2D

var metas: Metas
var encomendas: Encomendas

var _tela := Tela.INICIO
var _secao := 0
## Em linhas.
var _rolagem := 0
## Quantas de MENSAGENS já foram para a fila, e quais das do Paulinho.
var _recebidas := 0
var _do_ze: Array[int] = []
## As que esperam a vez de chegar: de, texto e opcoes.
var _fila: Array[Dictionary] = []
var _intervalo := 0.0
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
var _negrito := FontVariation.new()


func _ready() -> void:
	_negrito.base_font = ThemeDB.fallback_font
	_negrito.variation_embolden = 0.9


func _process(delta: float) -> void:
	super(delta)
	_idade_da_tela += delta
	_juntar_mensagens()
	_intervalo -= delta
	# Não chega nada no meio de uma conversa cara a cara
	if _fila and _intervalo <= 0.0 and jogador and (visible or not jogador.ocupado) and (Relogio.sossegado() or _intervalo < -PACIENCIA):
		var m: Dictionary = _fila.pop_front()
		_intervalo = ENTRE_MENSAGENS
		Relogio.aconteceu()
		_receber(m.de, m.texto, Relogio.dia(), Relogio.hora(), m.opcoes)
	for d in _digitando:
		d.falta -= delta
		if d.falta <= 0.0:
			_receber(d.de, d.texto, Relogio.dia(), Relogio.hora(), _conversas[d.de].opcoes)
	_digitando = _digitando.filter(func(d: Dictionary) -> bool: return d.falta > 0.0)


func _juntar_mensagens() -> void:
	while _recebidas < MENSAGENS.size() and _ja_chegou(MENSAGENS[_recebidas]):
		var m: Array = MENSAGENS[_recebidas]
		_recebidas += 1
		mandar(m[2], m[3], m[4])
	if not Estado.no_esquema:
		return
	for i in MENSAGENS_DO_ZE.size():
		var m: Array = MENSAGENS_DO_ZE[i]
		if i not in _do_ze and Estado.contadores.get(m[0], 0) >= m[1]:
			_do_ze.append(i)
			mandar("Paulinho 24 Horas", m[2], m[3])


## Alguém escreveu. Chega na vez dela.
func mandar(de: String, texto: String, opcoes: Array = []) -> void:
	_fila.append({"de": de, "texto": texto, "opcoes": opcoes})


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
	if _aberta == "Dona Cida":
		Estado.bisbilhotar(opcao[2] * 4.0)
	_digitando.append({"de": _aberta, "texto": opcao[1], "falta": DEMORA_DA_RESPOSTA})


func _unhandled_input(event: InputEvent) -> void:
	if not visible and jogador and not jogador.ocupado and not Prisao.preso() and event.is_action_pressed("celular"):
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


## O título volta uma tela, como a seta desenhada nele, o risco de baixo vai ao início e
## a aba abre a seção.
func _gui_input(event: InputEvent) -> void:
	if _tela != Tela.INICIO and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var area := _conteudo()
		if Rect2(area.position, Vector2(area.size.x, TITULO)).has_point(event.position):
			_voltar()
			return
		if Rect2(area.position.x, area.end.y, area.size.x, PE).has_point(event.position):
			abrir_em(Tela.INICIO)
			return
		if _e_loja():
			for s in SECOES[_tela].size():
				if _aba(s).has_point(event.position):
					_abrir_secao(s)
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


# --- as lojas ---

func _e_loja() -> bool:
	return SECOES.has(_tela)


## A aba das encomendas do Paulinho, que não é uma loja.
func _nos_corres() -> bool:
	return _tela == Tela.BECO and _secao == 0


## O que está à venda na seção aberta.
func _produtos() -> Array[String]:
	return Itens.a_venda(SECOES[_tela][_secao][1]).filter(Pizzaria.ja_usa)


## O que aparece em cada quadro das lojas e das obras. preco -1: já tem.
## trava: por que ainda não dá para comprar.
func _ofertas() -> Array:
	match _tela:
		Tela.OBRAS:
			return Obras.LISTA.keys().filter(func(o: String) -> bool: return Obras.secao(o) == _secao).map(_oferta_de_obra)
	return [] if _nos_corres() else _produtos().map(_oferta_de_item)


func _oferta_de_item(item: String) -> Dictionary:
	var dados: Dictionary = Itens.LISTA[item]
	var destino := Estado.destino(item)
	var tem := Estado.quantos_tem(item, destino) + (Estado.quantos_tem(item) if is_same(destino, Estado.bau) else 0)
	var nota := Itens.efeito(item)
	if dados.has("porcoes"):
		nota = "vêm %d porções" % dados.porcoes
	elif dados.tipo == "semente":
		nota = "%s minutos, pacote a %s" % [Obras.curto(Canteiro.tempo_de(item) / 60.0), _curto(Estado.preco_do_pacote(Itens.LISTA[dados.folha].pacote))]
	return {"id": item, "nome": dados.nome, "texto": dados.texto, "preco": -1 if Estado.ja_tem(item) else dados.preco, "nota": nota, "fim": "Já tem",
		"trava": "" if Estado.liberado(item) else "Só para %s" % Estado.NIVEIS[dados.respeito][1],
		"tem": "%d a caminho" % Estado.a_caminho(item) if Estado.a_caminho(item) else "você tem %d" % tem if tem else "", "folha": icones, "regiao": Itens.regiao(item)}


func _oferta_de_obra(obra: String) -> Dictionary:
	var dados: Dictionary = Obras.LISTA[obra]
	var antes := Obras.falta_antes(obra)
	return {"id": obra, "nome": dados.nome, "texto": dados.texto, "preco": -1 if Obras.no_maximo(obra) else Obras.preco(obra),
		"trava": "Antes, faça: %s" % antes if antes else "", "nota": Obras.efeito(obra).replace(" (hoje", "\n(hoje"), "tem": "nível %d" % Obras.nivel(obra) if Obras.nivel(obra) and not dados.has("equipe") else "",
		"fim": "Contratado" if dados.has("equipe") else "Pronta" if dados.get("maximo") == 1 else "Nível máximo", "folha": desenhos_das_obras, "regiao": Obras.regiao(obra)}


static func _da_para_pagar(oferta: Dictionary) -> bool:
	return oferta.preco >= 0 and not oferta.trava and oferta.preco <= Estado.dinheiro_limpo


func _linhas_visiveis() -> int:
	return int((_conteudo().size.y - TITULO - ABAS - DETALHE) / PRODUTO)


func _mover(x: int, y: int) -> void:
	match _tela:
		Tela.INICIO:
			var novo := Vector2i(escolhido % COLUNAS_DO_INICIO + x, escolhido / COLUNAS_DO_INICIO + y)
			if novo.x >= 0 and novo.x < COLUNAS_DO_INICIO and novo.y >= 0 and novo.y * COLUNAS_DO_INICIO < APPS.size():
				_escolher(mini(novo.y * COLUNAS_DO_INICIO + novo.x, APPS.size() - 1))
		Tela.FEIRAO, Tela.BECO, Tela.OBRAS:
			_andar_na_loja(x, y)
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


## Para cima e para baixo na lista; para os lados, troca de aba. Os dois botões da
## encomenda ficam lado a lado, e a aba só troca depois do último.
func _andar_na_loja(x: int, y: int) -> void:
	if _nos_corres():
		var opcoes := _opcoes_do_corre()
		if opcoes and (y or escolhido + x in range(opcoes)):
			_escolher(clampi(escolhido + x + y, 0, opcoes - 1))
			return
	if x:
		_abrir_secao(posmod(_secao + x, SECOES[_tela].size()))
	elif not _nos_corres():
		_escolher(clampi(escolhido + y, 0, _ofertas().size() - 1))
		_rolagem = clampi(_rolagem, escolhido - _linhas_visiveis() + 1, escolhido)


func _abrir_secao(qual: int) -> void:
	_secao = qual
	_rolagem = 0
	Som.tocar("tique")
	_escolher(0)


## Q passa para a próxima aba.
func _segunda() -> void:
	if _e_loja() and SECOES[_tela].size() > 1:
		_abrir_secao((_secao + 1) % SECOES[_tela].size())


func _usar() -> void:
	match _tela:
		Tela.INICIO:
			match escolhido:
				0: abrir_em(Tela.MENSAGENS)
				1: abrir_em(Tela.FEIRAO)
				DO_ZE:
					if Estado.no_esquema:
						abrir_em(Tela.BECO)
					else:
						recado = "Número desconhecido. Ainda."
						Som.tocar("errado")
				3: abrir_em(Tela.BANCO)
				DA_LANTERNA: jogador.alternar_lanterna(Jogador.LUZ_DO_CELULAR)
				5: abrir_em(Tela.AJUDA)
				6: abrir_em(Tela.METAS)
				7: abrir_em(Tela.OBRAS)
		Tela.FEIRAO, Tela.BECO:
			if _nos_corres():
				_resolver_corre()
				return
			_comprar(_produtos()[escolhido])
			if not _deu_certo:
				Som.tocar("errado")
		Tela.OBRAS:
			_investir(_ofertas()[escolhido])
			if not _deu_certo:
				Som.tocar("errado")
		Tela.MENSAGENS:
			if _ordem:
				_abrir_conversa(_ordem[escolhido])
		Tela.CONVERSA:
			if _conversas[_aberta].opcoes:
				_responder(escolhido)


## Quantos botões a encomenda mostra: só enquanto ele não respondeu.
func _opcoes_do_corre() -> int:
	return OPCOES_DO_CORRE.size() if Encomendas.tem() and not Encomendas.fechada() else 0


func _resolver_corre() -> void:
	if not _opcoes_do_corre():
		return
	if escolhido == 0:
		encomendas.aceitar()
		Som.tocar("certo")
	else:
		encomendas.recusar()
	escolhido = 0


## Paga uma obra ou contrata alguém.
func _investir(oferta: Dictionary) -> void:
	_deu_certo = false
	if oferta.preco < 0:
		recado = oferta.fim + "!"
	elif Obras.falta_antes(oferta.id):
		recado = "Antes, faça: %s" % Obras.falta_antes(oferta.id)
	elif oferta.preco > Estado.dinheiro_limpo:
		recado = "Falta dinheiro limpo!"
	else:
		_deu_certo = Obras.melhorar(oferta.id)
		recado = "Contratado! Já vem aí." if Obras.LISTA[oferta.id].has("equipe") else "Obra pronta! Nível %d" % Obras.nivel(oferta.id)


func _comprar(item: String) -> void:
	var do_ze := _tela == Tela.BECO
	var preco: int = Itens.LISTA[item].preco
	_deu_certo = false
	if not Estado.liberado(item):
		recado = "O Paulinho só vende pra quem tem respeito."
		return
	if Estado.ja_tem(item):
		recado = "Você já tem um. Use primeiro!"
		return
	if preco > Estado.dinheiro_limpo:
		recado = "Falta dinheiro limpo!"
		return
	var quantos: int = Itens.LISTA[item].get("porcoes", 1)
	if quantos > 1 and Estado.quantos_cabem(item, Estado.despensa) - Estado.a_caminho(item) < quantos:
		recado = "A despensa está cheia!"
		return
	Estado.pagar(preco, false, "Material de jardinagem" if do_ze else Itens.LISTA[item].nome)
	_deu_certo = true
	# Nada chega na hora: o Feirão manda de caminhão, e o Paulinho entrega na esquina
	var quando := Relogio.minutos + Parceiro.DEMORA if do_ze else Caminhao.previsao()
	Estado.encomendar(item, quantos, "ze" if do_ze else "feirao", quando)
	recado = ("Pega comigo na esquina, às %s." if do_ze else "O caminhão chega às %s!") % _as_horas(quando)


static func _as_horas(quando: float) -> String:
	var minutos := int(quando) % Relogio.MINUTOS_DO_DIA
	return "%02d:%02d" % [minutos / 60, minutos % 60]


# --- onde fica cada coisa ---

func _painel() -> Rect2:
	return Rect2(((size - TAMANHO) / 2.0).round(), TAMANHO)


func _tela_toda() -> Rect2:
	return _painel().grow(-MOLDURA)


## Área da tela do aparelho, sem a barra da hora e sem o risco de baixo.
func _conteudo() -> Rect2:
	return _tela_toda().grow_individual(0, -BARRA, 0, -PE)


func _app(i: int) -> Rect2:
	return Rect2(_conteudo().position + Vector2(10 + i % COLUNAS_DO_INICIO * 72.5, 190 + i / COLUNAS_DO_INICIO * 80), Vector2(70, 76))


func _icone_do_app(i: int) -> Rect2:
	return Rect2(_app(i).position + Vector2(11, 6), Vector2(48, 48))


## A linha de um produto.
func _linha(i: int) -> Rect2:
	var area := _conteudo()
	return Rect2(area.position + Vector2(7, TITULO + ABAS + (i - _rolagem) * PRODUTO), Vector2(area.size.x - 18, PRODUTO - 4))


func _aba(i: int) -> Rect2:
	var area := _conteudo()
	# Cada aba do tamanho do seu nome, com a mesma folga em volta
	var larguras: Array = SECOES[_tela].map(func(s: Array) -> float: return _largura(s[0], 12))
	var folga: float = (area.size.x - 34.0 - larguras.reduce(func(a: float, b: float) -> float: return a + b)) / larguras.size()
	var x: float = larguras.slice(0, i).reduce(func(a: float, b: float) -> float: return a + b, 0.0)
	return Rect2(area.position + Vector2(4 + x + i * folga, TITULO - 2), Vector2(larguras[i] + folga, ABAS - 4))


func _linha_da_conversa(i: int) -> Rect2:
	var area := _conteudo()
	return Rect2(area.position + Vector2(6, TITULO + 4 + i * 62), Vector2(area.size.x - 12, 58))


func _opcao(i: int) -> Rect2:
	var area := _conteudo()
	var quantas: int = _conversas[_aberta].opcoes.size()
	return Rect2(area.position.x + 10, area.end.y - 6 - (quantas - i) * 33, area.size.x - 20, 29)


func _opcao_do_corre(i: int) -> Rect2:
	var area := _conteudo()
	return Rect2(area.position.x + 18 + i * 138, area.position.y + 322, 134, 34)


func _botao() -> Rect2:
	var area := _conteudo()
	return Rect2(area.position.x + 14, area.end.y - 36, area.size.x - 28, 30)


func _indice_em(ponto: Vector2) -> int:
	match _tela:
		Tela.INICIO:
			for i in APPS.size():
				if _app(i).has_point(ponto):
					return i
		Tela.FEIRAO, Tela.BECO, Tela.OBRAS:
			for i in _opcoes_do_corre() if _nos_corres() else 0:
				if _opcao_do_corre(i).has_point(ponto):
					return i
			var total := _ofertas().size()
			for i in range(_rolagem, mini(_rolagem + _linhas_visiveis(), total)):
				if _linha(i).has_point(ponto):
					return i
			if total and _botao().has_point(ponto):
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


## Letra mais grossa, para títulos, nomes e valores.
func _forte(texto: String, onde: Vector2, largura: float, tamanho: int, cor: Color, lado := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	draw_string(_negrito, Texto.no_pixel(self, onde), texto, lado, largura, tamanho, cor)


func _paragrafo(texto: String, onde: Vector2, largura: float, tamanho: int, linhas: int, cor: Color) -> void:
	Texto.varias_linhas(self, onde, texto, HORIZONTAL_ALIGNMENT_LEFT, largura, tamanho, linhas, cor)


func _contorno(area: Rect2, cor: Color, raio: int, grossura := 2) -> void:
	var estilo := StyleBoxFlat.new()
	estilo.draw_center = false
	estilo.border_color = cor
	estilo.set_border_width_all(grossura)
	estilo.set_corner_radius_all(raio)
	draw_style_box(estilo, area)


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
		_redondo(Rect2(_origem.position.lerp(tudo.position, t), _origem.size.lerp(tudo.size, t)), TEMAS[_tela].fundo, 18)
	elif _tela != Tela.INICIO:
		_desenhar_fundo()
		match _tela:
			Tela.MENSAGENS: _desenhar_lista()
			Tela.CONVERSA: _desenhar_conversa()
			Tela.FEIRAO, Tela.BECO, Tela.OBRAS: _desenhar_loja()
			Tela.METAS: _desenhar_metas()
			Tela.BANCO: _desenhar_banco()
			Tela.AJUDA: _desenhar_ajuda()
	_desenhar_barra()


## Cada aplicativo com o seu papel: tijolo, planta de obra, asfalto...
func _desenhar_fundo() -> void:
	var tudo := _tela_toda()
	_redondo(tudo, TEMAS[_tela].fundo, 18)
	if TEMAS[_tela].has("topo"):
		_faixa_do_topo(tudo, TEMAS[_tela].topo)
	# Longe das pontas, para não sair dos cantos redondos
	var meio := tudo.grow_individual(0, -20, 0, -20)
	match _tela:
		Tela.BECO:
			var massa := Color(1, 1, 1, 0.045)
			for i in int(meio.size.y / 18) + 1:
				var y := meio.position.y + i * 18.0
				draw_rect(Rect2(meio.position.x, y, meio.size.x, 2), massa)
				if y + 18 <= meio.end.y:
					for x in range(22 if i % 2 else 44, int(meio.size.x), 44):
						draw_rect(Rect2(meio.position.x + x, y + 2, 2, 16), massa)
		Tela.OBRAS:
			for i in int(meio.size.y / 14) + 1:
				draw_rect(Rect2(meio.position.x, meio.position.y + i * 14, meio.size.x, 1), Color(1, 1, 1, 0.13 if i % 4 == 0 else 0.05))
			for i in range(1, int(meio.size.x / 14) + 1):
				draw_rect(Rect2(meio.position.x + i * 14, meio.position.y, 1, meio.size.y), Color(1, 1, 1, 0.13 if i % 4 == 0 else 0.05))


## A faixa colorida atrás da hora e do título.
func _faixa_do_topo(tudo: Rect2, cor: Color) -> void:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = cor
	estilo.corner_radius_top_left = 18
	estilo.corner_radius_top_right = 18
	draw_style_box(estilo, Rect2(tudo.position, Vector2(tudo.size.x, _alto_do_topo())))


func _alto_do_topo() -> float:
	return BARRA + TITULO - 6.0


## Hora, câmera, sinal e bateria, e o risco embaixo.
func _desenhar_barra() -> void:
	var tudo := _tela_toda()
	var cor: Color = Color.WHITE if _tela == Tela.INICIO else TEMAS[_tela].barra
	_forte(Relogio.texto(), tudo.position + Vector2(18, 17), 60, 12, cor)
	draw_circle(Vector2(tudo.get_center().x, tudo.position.y + 12), 5.0, Color("#0c0d11"))
	draw_circle(Vector2(tudo.get_center().x - 1, tudo.position.y + 11), 1.6, Color("#33415e"))
	for i in 4:
		draw_rect(Rect2(tudo.end.x - 60 + i * 4, tudo.position.y + 14 - i * 2, 3, 3 + i * 2), cor)
	# Gasta durante o dia e carrega de madrugada
	var carga := clampf(1.0 - (Relogio.hora() - 7.0) / 20.0, 0.12, 1.0) if Relogio.hora() >= 7.0 else 1.0
	var pilha := Rect2(tudo.end.x - 39, tudo.position.y + 8, 20, 9)
	_redondo(pilha, Color(cor, 0.35), 2)
	_redondo(Rect2(pilha.position, Vector2(pilha.size.x * carga, 9)), cor if carga > 0.2 else COR_ILEGAL, 2)
	draw_rect(Rect2(pilha.end.x + 1, pilha.position.y + 3, 2, 3), Color(cor, 0.6))
	_redondo(Rect2(tudo.get_center().x - 40, tudo.end.y - 9, 80, 4), Color(cor, 0.55), 2)


func _desenhar_inicio() -> void:
	var tudo := _tela_toda()
	var hora := Relogio.hora()
	var ceu := 0 if hora >= 6.0 and hora < 16.5 else 1 if hora >= 16.5 and hora < 19.0 or hora >= 5.0 and hora < 6.0 else 2
	draw_texture_rect_region(papel, tudo, Rect2(ceu * 124, 0, 124, 230))
	var area := _conteudo()
	_forte(Relogio.texto(), area.position + Vector2(0, 40), area.size.x, 42, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	_letra("%s, dia %d, %s" % [Relogio.dia_da_semana(), Relogio.dia(), Relogio.periodo().to_lower()], area.position + Vector2(0, 58), area.size.x, 13, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)

	_desenhar_resumo(area)
	_desenhar_novidade(Rect2(area.position + Vector2(10, 132), Vector2(area.size.x - 20, 53)))
	_desenhar_agenda(Rect2(area.position + Vector2(10, 352), Vector2(area.size.x - 20, 52)))

	var marcado: int = escolhido if _tela == Tela.INICIO else APP_DA_TELA[_tela]
	for i in APPS.size():
		var app := _app(i)
		var icone := _icone_do_app(i)
		var trancado := i == DO_ZE and not Estado.no_esquema
		if i == marcado:
			_redondo(app, Color(0.05, 0.06, 0.1, 0.45), 12)
			_redondo(icone.grow(3), COR_ESCOLHIDO, 15)
		if i == DA_LANTERNA and jogador.lanterna_acesa():
			_redondo(icone.grow(5), Color(1.0, 0.9, 0.4, 0.7), 17)
		draw_texture_rect_region(apps, icone, Rect2(i * 24, 0, 24, 24), Color(0.25, 0.25, 0.3) if trancado else Color.WHITE)
		if trancado:
			_forte("?", icone.position + Vector2(0, 35), 48, 30, Color(1, 1, 1, 0.85), HORIZONTAL_ALIGNMENT_CENTER)
		_forte("???" if trancado else APPS[i].get_slice(" ", 0), app.position + Vector2(-2, 69), app.size.x + 4, 11, COR_ESCOLHIDO if i == marcado else Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	if nao_lidas() > 0:
		_contador(nao_lidas(), _icone_do_app(0).position + Vector2(47, 2))
	if Encomendas.tem() and not Encomendas.fechada():
		_contador(1, _icone_do_app(DO_ZE).position + Vector2(47, 2))
	_teclas([["E", "abrir"], ["C", "guardar"]], Vector2(area.get_center().x, area.end.y - 21), Color.WHITE)


## Os dois cartões do início: quanto ele tem e quando vence o aluguel.
func _desenhar_resumo(area: Rect2) -> void:
	var fundo := COR_DO_CARTAO
	var caixa := Rect2(area.position + Vector2(10, 70), Vector2(150, 56))
	_redondo(caixa, fundo, 10)
	_letra("Limpo", caixa.position + Vector2(10, 22), 60, 11, Color(1, 1, 1, 0.75))
	_forte(Estado.em_reais(Estado.dinheiro_limpo), caixa.position + Vector2(0, 23), caixa.size.x - 10, 14, COR_BOM, HORIZONTAL_ALIGNMENT_RIGHT)
	_letra("Sujo", caixa.position + Vector2(10, 44), 60, 11, Color(1, 1, 1, 0.75))
	_forte(Estado.em_reais(Estado.dinheiro_sujo), caixa.position + Vector2(0, 45), caixa.size.x - 10, 14, COR_SUJO, HORIZONTAL_ALIGNMENT_RIGHT)

	var casa := Rect2(caixa.end.x + 8, caixa.position.y, area.size.x - 178, 56)
	var devendo := Estado.divida > 0
	_redondo(casa, Color("#8f241c") if devendo else fundo, 10)
	_letra("Dívida" if devendo else "Aluguel", casa.position + Vector2(10, 17), 120, 11, Color(1, 1, 1, 0.8))
	_forte(Estado.em_reais(Estado.divida if devendo else Historia.aluguel()), casa.position + Vector2(10, 34), 120, 15, Color.WHITE)
	_letra(_quando_vence(), casa.position + Vector2(10, 48), 120, 11, COR_ESCOLHIDO)


static func _quando_vence() -> String:
	var dias := Historia.dia_do_aluguel() - Relogio.dia()
	return "vence amanhã" if dias == 1 else "vence em %d dias" % dias


## Embaixo dos aplicativos: a casa está aberta? E o próximo compromisso.
func _desenhar_agenda(caixa: Rect2) -> void:
	_redondo(caixa, COR_DO_CARTAO, 10)
	var linhas := [_da_pizzaria(), _compromisso()]
	for i in linhas.size():
		var y := caixa.position.y + 21 + i * 21
		draw_circle(Vector2(caixa.position.x + 14, y - 4), 4.0, linhas[i][2])
		_letra(linhas[i][0], Vector2(caixa.position.x + 26, y), 160, 12, Color.WHITE)
		_letra(linhas[i][1], Vector2(caixa.position.x, y), caixa.size.x - 10, 12, Color(1, 1, 1, 0.75), HORIZONTAL_ALIGNMENT_RIGHT)


## O que é, quando, e a cor da bolinha.
func _da_pizzaria() -> Array:
	var casa := metas.pizzaria if metas else null
	if casa and casa.interditada():
		return ["Pizzaria lacrada", "espere liberar", COR_ILEGAL]
	if casa and casa.aberta:
		return ["Pizzaria aberta", "até as %dh" % Pizzaria.FECHA, COR_BOM]
	if casa and casa.atrasada() and Pizzaria.no_horario():
		return ["Pizzaria fechada!", "era às %dh" % Pizzaria.ABRE, COR_ILEGAL]
	return ["Pizzaria fechada", "abre das %dh às %dh" % [Pizzaria.ABRE, Pizzaria.FECHA], Color(1, 1, 1, 0.5)]


func _compromisso() -> Array:
	if Estado.carga:
		return ["%s do Paulinho" % Carga.nome().capitalize(), "agora, até as %s" % Carga.vai_embora() if metas and metas.carga and metas.carga.encostado() else "vem às 18h", COR_ESCOLHIDO]
	if Encomendas.fechada():
		return ["Levar %s" % Encomendas.o_que(), Encomendas.prazo(), COR_ESCOLHIDO]
	if Entregas.tem():
		return ["Entregar uma pizza", Entregas.prazo(), COR_ESCOLHIDO]
	return ["Nada marcado", "", Color(1, 1, 1, 0.5)]


## A última mensagem que ele não leu. Sem nenhuma, a meta de agora.
func _desenhar_novidade(aviso: Rect2) -> void:
	_redondo(aviso, Color("#f4f6fb"), 10)
	var meio := aviso.position + Vector2(48, 0)
	var largura := aviso.size.x - 56
	if recado and _tela == Tela.INICIO:
		_forte(recado, aviso.position + Vector2(0, 27), aviso.size.x, 13, Color("#8f241c"), HORIZONTAL_ALIGNMENT_CENTER)
		return
	for de in _ordem:
		if _conversas[de].novas > 0:
			_foto(de, Rect2(aviso.position + Vector2(8, 9), Vector2(32, 32)))
			_forte(de, meio + Vector2(0, 16), largura, 12, Color("#17231d"))
			_paragrafo(_comeco(_conversas[de].linhas[-1].texto, largura, 11, 2), meio + Vector2(0, 30), largura, 11, 2, Color("#4d5a53"))
			return
	var meta := Metas.atual()
	_desenho(meta.icone, Rect2(aviso.position + Vector2(8, 9), Vector2(32, 32)))
	_letra("Agora", meio + Vector2(0, 19), largura, 11, Color("#6b7487"))
	_forte(_cortar(meta.texto, largura - 34, 13), meio + Vector2(0, 37), largura, 13, Color("#232936"))
	_forte("%d/%d" % [Metas.feito(), meta.quanto], meio + Vector2(0, 37), largura, 13, Color("#b8302a"), HORIZONTAL_ALIGNMENT_RIGHT)


## O que cabe em tantas linhas, sem cortar palavra no meio.
func _comeco(texto: String, largura: float, tamanho: int, linhas: int) -> String:
	var inteiro := texto
	while Texto.quantas_linhas(texto, largura, tamanho) > linhas:
		inteiro = inteiro.left(inteiro.rfind(" "))
		texto = inteiro + "..."
	return texto


func _contador(quantas: int, centro: Vector2) -> void:
	draw_circle(centro, 10.0, Color.WHITE)
	draw_circle(centro, 8.5, Color("#e2372c"))
	_forte(str(quantas), centro + Vector2(-9, 4), 18, 11, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)


func _foto(de: String, onde: Rect2) -> void:
	draw_texture_rect_region(contatos, onde, Rect2(CONTATOS.find(de) * 32, 0, 32, 32))


func _desenho(icone: String, onde: Rect2) -> void:
	if Obras.ICONES.has(icone):
		draw_texture_rect_region(desenhos_das_obras, onde, Obras.regiao(icone))
	else:
		_item(icone, onde)


func _seta_de_voltar(cor: Color) -> void:
	var seta := _conteudo().position + Vector2(14, 21)
	draw_polyline(PackedVector2Array([seta + Vector2(6, -7), seta, seta + Vector2(6, 7)]), cor, 2.5)


func _titulo(texto: String) -> void:
	_seta_de_voltar(Color.WHITE)
	_forte(texto, _conteudo().position + Vector2(30, 26), 200, 20 if texto.length() < 12 else 16, Color.WHITE)


# --- Zipzop ---

static func _hora(linha: Dictionary) -> String:
	return "%02d:%02d" % [int(linha.hora), int(fmod(linha.hora, 1.0) * 60 + 0.01)]


func _desenhar_lista() -> void:
	_titulo("Zipzop")
	var tema: Dictionary = TEMAS[_tela]
	var area := _conteudo()
	if _ordem.is_empty():
		_letra("Nenhuma conversa ainda.", area.position + Vector2(0, 150), area.size.x, 13, tema.fraco, HORIZONTAL_ALIGNMENT_CENTER)
	for i in _ordem.size():
		var c := _conversas[_ordem[i]]
		var ultima: Dictionary = c.linhas[-1]
		var linha := _linha_da_conversa(i)
		if i == escolhido:
			_redondo(linha, tema.cartao, 10)
		_foto(_ordem[i], Rect2(linha.position + Vector2(8, 7), Vector2(44, 44)))
		_forte(_ordem[i], linha.position + Vector2(62, 25), 160, 14, tema.texto)
		var quando := _hora(ultima) if ultima.dia == Relogio.dia() else "dia %d" % ultima.dia
		_letra(quando, linha.position + Vector2(0, 24), linha.size.x - 10, 11, tema.cor if c.novas else tema.fraco, HORIZONTAL_ALIGNMENT_RIGHT)
		var digitando := _esta_digitando(_ordem[i])
		var previa: String = "digitando..." if digitando else ("Você: " if ultima.minha else "") + ultima.texto
		_letra(_cortar(previa, linha.size.x - 102, 12), linha.position + Vector2(62, 43), linha.size.x - 70, 12, tema.cor if digitando else tema.texto if c.novas else tema.fraco)
		if c.novas:
			draw_circle(linha.position + Vector2(linha.size.x - 19, 39), 9.0, tema.cor)
			_forte(str(c.novas), linha.position + Vector2(linha.size.x - 28, 43), 18, 11, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	_teclas([["E", "abrir"], ["Esc", "voltar"]], Vector2(area.get_center().x, area.end.y - 22), tema.fraco)


func _esta_digitando(de: String) -> bool:
	return _digitando.any(func(d: Dictionary) -> bool: return d.de == de)


func _desenhar_conversa() -> void:
	var tema: Dictionary = TEMAS[_tela]
	var area := _conteudo()
	var c := _conversas[_aberta]
	# Estampa de fatias bem clarinhas no fundo
	for i in 42:
		_item("pizza", Rect2(area.position + Vector2(14 + i % 6 * 48 + i / 6 % 2 * 20, TITULO + 16 + i / 6 * 54), Vector2(24, 24)), Color(0.2, 0.4, 0.3, 0.09))
	_seta_de_voltar(Color.WHITE)
	_foto(_aberta, Rect2(area.position + Vector2(30, 1), Vector2(32, 32)))
	_forte(_aberta, area.position + Vector2(70, 15), 200, 15, Color.WHITE)
	_letra("digitando..." if _esta_digitando(_aberta) else "online", area.position + Vector2(70, 29), 200, 11, Color(1, 1, 1, 0.8))

	var opcoes: Array = c.opcoes
	var y := area.end.y - 8.0
	if opcoes:
		y = _opcao(0).position.y - 10.0
		for i in opcoes.size():
			var botao := _opcao(i)
			_redondo(botao, tema.cor if i == escolhido else Color.WHITE, 14)
			_forte(opcoes[i][0], botao.position + Vector2(14, 19), botao.size.x - 44, 12, Color.WHITE if i == escolhido else tema.cor)
			if i == escolhido:
				_tecla("E", botao.position + Vector2(botao.size.x - 26, 6))
	if _esta_digitando(_aberta) and _rolagem == 0:
		_redondo(Rect2(area.position.x + 10, y - 24, 46, 22), Color.WHITE, 10)
		for i in 3:
			draw_circle(Vector2(area.position.x + 23 + i * 10, y - 13 - 2.5 * maxf(0.0, sin(_idade_da_tela * 8.0 - i))), 2.5, tema.fraco)
		y -= 30.0

	var topo := area.position.y + TITULO + 4.0
	var fonte := ThemeDB.fallback_font
	for i in range(c.linhas.size() - 1 - _rolagem, -1, -1):
		var linha: Dictionary = c.linhas[i]
		var texto := fonte.get_multiline_string_size(linha.texto, HORIZONTAL_ALIGNMENT_LEFT, MAXIMO_DO_BALAO, 12)
		var balao := Vector2(maxf(texto.x, 36.0) + 20.0, texto.y + 24.0)
		if y - balao.y < topo:
			break
		var x: float = area.end.x - 12.0 - balao.x if linha.minha else area.position.x + 12.0
		var cor := Color("#b9efc4") if linha.minha else Color.WHITE
		var canto := x + balao.x if linha.minha else x
		var lado := 1.0 if linha.minha else -1.0
		draw_colored_polygon(PackedVector2Array([Vector2(canto - lado * 10, y - balao.y), Vector2(canto + lado * 6, y - balao.y), Vector2(canto - lado * 1, y - balao.y + 9)]), cor)
		_redondo(Rect2(x, y - balao.y, balao.x, balao.y), cor, 9)
		_paragrafo(linha.texto, Vector2(x + 10, y - balao.y + 18), MAXIMO_DO_BALAO, 12, -1, tema.texto)
		_letra(_hora(linha), Vector2(x, y - 6), balao.x - 9, 10, tema.fraco, HORIZONTAL_ALIGNMENT_RIGHT)
		y -= balao.y + 7.0
		# Etiqueta quando muda o dia
		if (i == 0 or c.linhas[i - 1].dia != linha.dia) and y - 18 >= topo:
			var etiqueta := "Hoje" if linha.dia == Relogio.dia() else "Dia %d" % linha.dia
			_letra(etiqueta, Vector2(area.position.x, y - 4), area.size.x, 11, tema.fraco, HORIZONTAL_ALIGNMENT_CENTER)
			y -= 22.0


# --- Feirão, Paulinho 24 Horas e Obras ---

func _desenhar_loja() -> void:
	var area := _conteudo()
	var ofertas := _ofertas()
	var tema: Dictionary = TEMAS[_tela]
	_titulo(APPS[APP_DA_TELA[_tela]])
	_letra("dinheiro limpo", area.position + Vector2(0, 13), area.size.x - 14, 10, Color(1, 1, 1, 0.8), HORIZONTAL_ALIGNMENT_RIGHT)
	_forte(Estado.em_reais(Estado.dinheiro_limpo), area.position + Vector2(0, 30), area.size.x - 14, 15, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
	for s in SECOES[_tela].size():
		var aba := _aba(s)
		if s == _secao:
			_redondo(aba.grow_individual(-1, 0, -1, 0), tema.cor, 13)
		_forte(SECOES[_tela][s][0], aba.position + Vector2(0, 18), aba.size.x, 12, tema.fundo if s == _secao else tema.texto, HORIZONTAL_ALIGNMENT_CENTER)
	if SECOES[_tela].size() > 1:
		_tecla("Q", Vector2(area.end.x - 25, _aba(0).position.y + 5))
	if _nos_corres():
		_desenhar_corres(tema)
		return

	var cabem := _linhas_visiveis()
	for i in range(_rolagem, mini(_rolagem + cabem, ofertas.size())):
		_desenhar_oferta(ofertas[i], _linha(i), i == escolhido, tema)
	var total := ofertas.size()
	if total > cabem:
		var trilho := Rect2(area.end.x - 7, area.position.y + TITULO + ABAS, 4, cabem * PRODUTO - 4)
		_redondo(trilho, Color(tema.texto, 0.18), 1)
		var parte := trilho.size.y * cabem / total
		_redondo(Rect2(trilho.position + Vector2(0, trilho.size.y * _rolagem / total), Vector2(4, parte)), tema.texto, 1)
	_desenhar_detalhe(ofertas[escolhido], tema)


func _desenhar_oferta(oferta: Dictionary, quadro: Rect2, marcado: bool, tema: Dictionary) -> void:
	_redondo(quadro, tema.cartao, 8)
	var apagado := 0.35 if oferta.trava else 1.0
	draw_texture_rect_region(oferta.folha, Rect2(quadro.position + Vector2(3, 0), Vector2(64, 64)), oferta.regiao, Color(1, 1, 1, apagado))
	var nome := _nome_na_lista(oferta)
	var nota: String = oferta.trava if oferta.trava else oferta.nota
	var do_nome := Texto.quantas_linhas(nome, LARGURA_DO_NOME, 13)
	var da_nota := Texto.quantas_linhas(nota, LARGURA_DO_NOME, 11) if nota else 0
	# Nome e nota ficam juntos, no meio da altura
	var y := quadro.position.y + (quadro.size.y - do_nome * 18.0 - da_nota * 15.0) / 2.0 + 14.0
	Texto.varias_linhas(self, Vector2(quadro.position.x + 72, y), nome, HORIZONTAL_ALIGNMENT_LEFT, LARGURA_DO_NOME, 13, 2, Color(tema.texto, maxf(apagado, 0.7)), _negrito)
	_paragrafo(nota, Vector2(quadro.position.x + 72, y + do_nome * 18.0 - 2.0), LARGURA_DO_NOME, 11, 2, tema.marca if oferta.trava else tema.fraco)
	_etiqueta(oferta, Rect2(quadro.end.x - 90, quadro.position.y + (11 if oferta.tem else 20), 82, 25), tema)
	if oferta.tem:
		_letra(oferta.tem, Vector2(quadro.end.x - 90, quadro.position.y + 52), 82, 11, tema.texto, HORIZONTAL_ALIGNMENT_CENTER)
	if marcado:
		_contorno(quadro.grow(1), tema.marca, 9, 3)


## A aba já diz que é semente.
static func _nome_na_lista(oferta: Dictionary) -> String:
	return oferta.nome.trim_prefix("Semente de ")


## "R$ 18.000": nas etiquetas, os centavos só aparecem quando existem.
static func _curto(centavos: int) -> String:
	return Estado.em_reais(centavos).trim_suffix(",00")


## O preço, do jeito de cada lugar: tarja do encarte ou fita.
func _etiqueta(oferta: Dictionary, onde: Rect2, tema: Dictionary) -> void:
	if oferta.preco < 0 or oferta.trava:
		_forte("Trancado" if oferta.trava else oferta.fim, onde.position + Vector2(-6, 16), onde.size.x + 12, 11, tema.fraco, HORIZONTAL_ALIGNMENT_CENTER)
		return
	var fundo: Color = tema.etiqueta
	var letra: Color = tema.preco
	if not _da_para_pagar(oferta):
		fundo = fundo.lerp(tema.cartao, 0.55)
		letra = Color(letra, 0.8)
	_redondo(onde, fundo, 3)
	_forte(_curto(oferta.preco), onde.position + Vector2(0, 17), onde.size.x, 13, letra, HORIZONTAL_ALIGNMENT_CENTER)


## A ficha de baixo: o que é o produto marcado e o botão de comprar.
func _desenhar_detalhe(oferta: Dictionary, tema: Dictionary) -> void:
	var area := _conteudo()
	var caixa := Rect2(area.position.x + 6, area.end.y - DETALHE + 4, area.size.x - 12, DETALHE - 4)
	_redondo(caixa, tema.cartao, 10)
	_paragrafo(oferta.texto, caixa.position + Vector2(10, 18), caixa.size.x - 20, 12, 2, tema.texto)

	var botao := _botao()
	var cor := COR_BOTAO_BOM if _da_para_pagar(oferta) else Color("#6a6f7a")
	if recado:
		cor = COR_BOTAO_BOM if _deu_certo else COR_BOTAO_RUIM
	_redondo(botao, cor, 8)
	var texto: String = "%s por %s" % ["Contratar" if _tela == Tela.OBRAS and _secao == 3 else "Fazer" if _tela == Tela.OBRAS else "Comprar", _curto(maxi(oferta.preco, 0))]
	if recado:
		texto = recado
	elif oferta.preco < 0:
		texto = oferta.fim
	_forte(texto, botao.position + Vector2(0, 20), botao.size.x, 13, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	if not recado and _da_para_pagar(oferta):
		_tecla("E", botao.position + Vector2(botao.size.x - 25, 7))


## Sem encomenda, a ficha mostra a missão de agora e quanto da praça é do rival.
func _desenhar_missao(ficha: Rect2, tema: Dictionary) -> void:
	var missao := Missoes.atual() if Estado.missao_ativa else {}
	var icone: String = missao.get("icone", "pacote")
	_item(icone if Itens.LISTA.has(icone) else "pacote", Rect2(ficha.position + Vector2((ficha.size.x - 64) / 2.0, 12), Vector2(64, 64)), Color.WHITE if missao else Color(1, 1, 1, 0.4))
	_forte("Missão: " + missao.nome if missao else "Nenhum corre agora", ficha.position + Vector2(0, 98), ficha.size.x, 15, tema.marca if missao else tema.texto, HORIZONTAL_ALIGNMENT_CENTER)
	Texto.varias_linhas(self, ficha.position + Vector2(16, 118), Missoes.dica() if missao else "O Paulinho avisa no Zipzop quando aparecer um.", HORIZONTAL_ALIGNMENT_CENTER, ficha.size.x - 32, 12, 4, tema.texto if missao else tema.fraco)
	if Estado.rival <= 0.0:
		return
	var barra := Rect2(ficha.position + Vector2(16, 201), Vector2(ficha.size.x - 32, 10))
	_letra("A praça", barra.position + Vector2(0, -8), 120, 12, tema.fraco)
	_letra("Marreco: %d%%" % roundi(Estado.rival), barra.position + Vector2(0, -8), barra.size.x, 12, Color("#ff9a5c"), HORIZONTAL_ALIGNMENT_RIGHT)
	_redondo(barra, tema.cor, 5)
	_redondo(Rect2(barra.end.x - maxf(barra.size.x * Estado.rival / Estado.MAXIMO, 10.0), barra.position.y, maxf(barra.size.x * Estado.rival / Estado.MAXIMO, 10.0), 10), Color("#ff7a3c"), 5)


## O respeito na rua, a encomenda de agora e o corre grande.
func _desenhar_corres(tema: Dictionary) -> void:
	var area := _conteudo()
	var nivel := Estado.nivel_de_respeito()
	var nome := Rect2(area.position + Vector2(8, TITULO + ABAS), Vector2(area.size.x - 16, 62))
	_redondo(nome, tema.cartao, 9)
	var topo := nome.position + Vector2(10, 0)
	var largura := nome.size.x - 20
	_forte(Estado.NIVEIS[nivel][1], topo + Vector2(0, 21), largura, 16, tema.marca)
	_letra("cada pacote paga +%d%%" % roundi(Estado.PRECO_POR_NIVEL * nivel * 100) if nivel else "seu nome na rua", topo + Vector2(0, 20), largura, 11, tema.fraco, HORIZONTAL_ALIGNMENT_RIGHT)
	var barra := Rect2(topo + Vector2(0, 30), Vector2(largura, 7))
	var ultimo := nivel == Estado.NIVEIS.size() - 1
	var de: int = Estado.NIVEIS[nivel][0]
	var ate: int = Estado.respeito if ultimo else Estado.NIVEIS[nivel + 1][0]
	var parte := 1.0 if ultimo else float(Estado.respeito - de) / (ate - de)
	_redondo(barra, Color(1, 1, 1, 0.14), 3)
	if parte > 0.0:
		_redondo(Rect2(barra.position, Vector2(maxf(barra.size.x * parte, 7.0), 7)), tema.marca, 3)
	_letra("Ninguém está acima de você." if ultimo else "Faltam %d de respeito para %s" % [ate - Estado.respeito, Estado.NIVEIS[nivel + 1][1]], topo + Vector2(0, 53), largura, 11, tema.texto)

	var ficha := Rect2(area.position + Vector2(8, 139), Vector2(area.size.x - 16, 224))
	_redondo(ficha, tema.cartao, 9)
	if Encomendas.tem():
		_desenhar_encomenda(ficha, tema)
	else:
		_desenhar_missao(ficha, tema)

	var grande := Rect2(area.position + Vector2(8, 368), Vector2(area.size.x - 16, 68))
	_redondo(grande, tema.cartao, 9)
	_forte("Corre grande", grande.position + Vector2(10, 17), 200, 13, tema.marca if Estado.carga else tema.texto)
	_paragrafo(Carga.resumo(), grande.position + Vector2(10, 33), largura, 11, 3, tema.texto if Estado.carga else tema.fraco)


func _desenhar_encomenda(ficha: Rect2, tema: Dictionary) -> void:
	var e := Estado.encomenda
	_item(e.item, Rect2(ficha.position + Vector2(12, 12), Vector2(64, 64)))
	_forte(Encomendas.o_que(), ficha.position + Vector2(86, 36), ficha.size.x - 94, 16, tema.texto)
	_forte(Estado.em_reais(Encomendas.pagamento()), ficha.position + Vector2(86, 64), ficha.size.x - 94, 24, tema.cor)
	var linhas := [["Onde", e.ponto], ["Entregar" if e.fechada else "Responder", Encomendas.prazo()],
		["Na mochila", "%d de %d" % [Estado.quantos_tem(e.item), e.quantos]]]
	for i in linhas.size():
		var y := ficha.position.y + 106 + i * 26
		draw_rect(Rect2(ficha.position.x + 12, y - 17, ficha.size.x - 24, 1), Color(1, 1, 1, 0.1))
		_letra(linhas[i][0], Vector2(ficha.position.x + 12, y), 80, 12, tema.fraco)
		_forte(linhas[i][1], Vector2(ficha.position.x + 12, y), ficha.size.x - 24, 12, tema.texto, HORIZONTAL_ALIGNMENT_RIGHT)
	if e.fechada:
		_forte("Corre fechado!", ficha.position + Vector2(0, 194), ficha.size.x, 15, tema.marca, HORIZONTAL_ALIGNMENT_CENTER)
		_letra("O ponto roxo no mapa mostra onde ele espera.", ficha.position + Vector2(0, 212), ficha.size.x, 12, tema.texto, HORIZONTAL_ALIGNMENT_CENTER)
		return
	for i in OPCOES_DO_CORRE.size():
		var botao := _opcao_do_corre(i)
		var este := i == escolhido
		_redondo(botao, (COR_BOTAO_BOM if i == 0 else COR_BOTAO_RUIM) if este else Color(1, 1, 1, 0.1), 8)
		_forte(OPCOES_DO_CORRE[i], botao.position + Vector2(0, 22), botao.size.x - (22 if este else 0), 13, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
		if este:
			_tecla("E", botao.position + Vector2(botao.size.x - 24, 9))


# --- Banco ---

func _desenhar_banco() -> void:
	_titulo("Banco")
	var tema: Dictionary = TEMAS[_tela]
	var area := _conteudo()
	var onde := area.position + Vector2((area.size.x - 232) / 2.0, TITULO)
	draw_texture_rect_region(cartao, Rect2(onde, Vector2(232, 124)), Rect2(0, 0, 116, 62))
	_letra("Saldo em conta", onde + Vector2(16, 64), 200, 12, Color(1, 1, 1, 0.8))
	_forte(Estado.em_reais(Estado.dinheiro_limpo), onde + Vector2(16, 88), 210, 22, Color.WHITE)
	_letra("Massa Fina Pizzaria", onde + Vector2(16, 111), 170, 12, Color(1, 1, 1, 0.85))

	var colchao := Rect2(area.position + Vector2(10, TITULO + 132), Vector2(140, 58))
	_redondo(colchao, Color("#3a2450"), 9)
	_letra("Debaixo do colchão", colchao.position + Vector2(10, 17), 126, 11, Color("#c9b0da"))
	_forte(Estado.em_reais(Estado.dinheiro_sujo), colchao.position + Vector2(10, 34), 126, 15, Color("#efd0fa"))
	_letra("lava %s" % Estado.em_reais(Estado.espaco_no_caixa), colchao.position + Vector2(10, 50), 126, 11, Color("#a5e39a"))
	var casa := Rect2(colchao.end.x + 8, colchao.position.y, area.size.x - 168, 58)
	var devendo := Estado.divida > 0
	_redondo(casa, Color("#8f241c") if devendo else tema.cor, 9)
	_letra("Dívida" if devendo else "Aluguel", casa.position + Vector2(10, 17), 126, 11, Color(1, 1, 1, 0.8))
	_forte(Estado.em_reais(Estado.divida if devendo else Historia.aluguel()), casa.position + Vector2(10, 34), 126, 15, Color.WHITE)
	_letra("metade de cada pizza" if devendo else _quando_vence(), casa.position + Vector2(10, 50), 126, 11, COR_ESCOLHIDO)

	var y := area.position.y + TITULO + 212.0
	if Estado.multa > 0:
		var linha := Rect2(area.position.x + 10, y - 16, area.size.x - 20, 28)
		_redondo(linha, Color("#8f241c"), 9)
		_desenho("cadeado", Rect2(linha.position + Vector2(5, 2), Vector2(24, 24)))
		_letra("Multa da delegacia", linha.position + Vector2(34, 18), 130, 11, Color(1, 1, 1, 0.85))
		_forte(Estado.em_reais(Estado.multa), linha.position + Vector2(0, 19), linha.size.x - 10, 14, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
		y += 34.0
	_forte("Extrato", Vector2(area.position.x + 14, y), 100, 14, tema.texto)
	if Estado.extrato.is_empty():
		_letra("Nada por aqui ainda. Venda uma pizza!", Vector2(area.position.x, y + 60), area.size.x, 12, tema.fraco, HORIZONTAL_ALIGNMENT_CENTER)
	y += 8.0
	for i in range(_rolagem, Estado.extrato.size()):
		if y + 32 > area.end.y - 22:
			break
		var e: Dictionary = Estado.extrato[i]
		var x := area.position.x + 14
		draw_rect(Rect2(x, y, area.size.x - 28, 1), Color(tema.texto, 0.12))
		_letra(_cortar(e.motivo, 170, 12), Vector2(x, y + 15), 176, 12, tema.texto)
		_letra("dia %d, %s" % [e.dia, _hora(e)], Vector2(x, y + 28), 170, 10, tema.fraco)
		_forte(("+" if e.valor > 0 else "") + Estado.em_reais(e.valor), Vector2(x, y + 21), area.size.x - 28, 13, Color("#1b7a3c") if e.valor > 0 else Color("#b8302a"), HORIZONTAL_ALIGNMENT_RIGHT)
		y += 33.0
	_teclas([["W", ""], ["S", "rolar"], ["Esc", "voltar"]], Vector2(area.get_center().x, area.end.y - 18), tema.fraco)


# --- Metas ---

## Uma comanda da pizzaria: o que já saiu, o de agora e o que vem depois.
func _desenhar_metas() -> void:
	_titulo("Metas")
	var tema: Dictionary = TEMAS[_tela]
	var area := _conteudo()
	var folha := Rect2(area.position + Vector2(12, TITULO + 4), Vector2(area.size.x - 24, area.size.y - TITULO - 10))
	draw_rect(folha, tema.cartao)
	# O picotado de cima e as linhas azuis do bloco
	for i in 18:
		draw_circle(folha.position + Vector2(9 + i * 15.6, 0), 3.0, tema.fundo)
	var x := folha.position.x + 12
	var largura := folha.size.x - 24
	_forte(Obras.titulo(), Vector2(x, folha.position.y + 28), largura, 17, tema.texto)
	_letra("%d pizzas vendidas, %d obras" % [Estado.contadores.get("pizza", 0), Obras.total()], Vector2(x, folha.position.y + 44), largura, 11, tema.fraco)
	var falta := Obras.proximo_titulo()
	var barra := Rect2(x, folha.position.y + 51, largura, 6)
	_redondo(barra, Color(tema.texto, 0.15), 3)
	_redondo(Rect2(barra.position, Vector2(maxf(barra.size.x * (float(Obras.total()) / falta if falta > 0 else 1.0), 6.0), 6)), tema.cor, 3)

	var meta := Metas.atual()
	var y := folha.position.y + 70
	draw_rect(Rect2(folha.position.x, y, folha.size.x, 84), Color(1, 1, 1, 0.55))
	_desenho(meta.icone, Rect2(x, y + 9, 32, 32))
	_forte(meta.texto, Vector2(x + 42, y + 22), largura - 76, 13, tema.texto)
	_forte("%d/%d" % [Metas.feito(), meta.quanto], Vector2(x, y + 22), largura, 14, tema.cor, HORIZONTAL_ALIGNMENT_RIGHT)
	_paragrafo(meta.dica, Vector2(x + 42, y + 39), largura - 42, 11, 3, tema.texto)

	y += 84
	var feitas := Metas.PASSOS.filter(func(p: Dictionary) -> bool: return p.conta in Estado.passos)
	var depois := Metas.PASSOS.filter(func(p: Dictionary) -> bool: return p.conta not in Estado.passos and p.conta != meta.conta and Metas.vale(p))
	# As feitas mais recentes completam a folha
	var linhas := feitas.slice(-maxi(LINHAS_DA_COMANDA - depois.size(), 2)).map(func(p: Dictionary) -> Array: return [p.texto, true]) + depois.map(func(p: Dictionary) -> Array: return [p.texto, false])
	for i in mini(linhas.size(), LINHAS_DA_COMANDA):
		var meio := y + 26.0 * i + 13.0
		draw_rect(Rect2(folha.position.x, y + 26.0 * (i + 1), folha.size.x, 1), Color("#8fb0d8"))
		_contorno(Rect2(x, meio - 6, 13, 13), tema.texto, 2, 1)
		if linhas[i][1]:
			draw_polyline(PackedVector2Array([Vector2(x + 2, meio), Vector2(x + 6, meio + 5), Vector2(x + 15, meio - 8)]), tema.cor, 2.5)
		_letra(linhas[i][0], Vector2(x + 24, meio + 5), largura - 24, 12, tema.fraco if linhas[i][1] else tema.texto)


# --- Ajuda ---

func _desenhar_ajuda() -> void:
	_titulo("Ajuda")
	var tema: Dictionary = TEMAS[_tela]
	var area := _conteudo()
	for i in AJUDA.size():
		var y := area.position.y + TITULO + 6 + i * 42
		if i:
			draw_rect(Rect2(area.position.x + 14, y - 2, area.size.x - 28, 1), Color(tema.texto, 0.12))
		_tecla(AJUDA[i][0], Vector2(area.position.x + 16, y + 9), 20.0)
		_letra(AJUDA[i][1], Vector2(area.position.x + 84, y + 25), area.size.x - 90, 13, tema.texto)
