class_name Encomendas
extends Node
## As encomendas do Paulinho: ele manda pelo celular um pedido para entregar em mãos, em algum
## canto do bairro e com hora marcada. Paga mais do que o balcão, mas é preciso andar na
## rua com a mercadoria. A de agora fica em Estado.encomenda.
##
## Às vezes quem espera é um policial disfarçado. Ele se entrega no jeito de falar, e dá para
## testar o freguês antes de mostrar a mercadoria.

## Mesmos dados de Avisos.avisar().
signal avisou(texto: String, tempo: float, icone: String, tom: String)
signal mandou_mensagem(de: String, texto: String)
signal quer_conversar(quem: Pessoa)

## Onde o freguês espera: o quadro do mapa e por quanto multiplica o pagamento. Perto da
## delegacia paga mais, porque ninguém quer ir.
const PONTOS := {
	"na praça": [Vector2i(46, 38), 1.0],
	"no orelhão da rua de baixo": [Vector2i(57, 44), 1.0],
	"no fim da rua": [Vector2i(4, 27), 1.0],
	"perto do portão da Dona Cida": [Vector2i(6, 43), 1.0],
	"do lado da delegacia": [Vector2i(43, 20), 1.4],
}
const PONTO_DA_PRIMEIRA := "na praça"
## Quanto a encomenda paga a mais do que no balcão, de noite e depois da meia-noite, quando
## ele devia estar dormindo.
const A_MAIS := 1.4
const DE_NOITE := 1.2
const DE_MADRUGADA := 1.6
## Minutos do jogo: para responder, para entregar e de folga entre uma e outra.
const PARA_RESPONDER := 600.0
## A primeira faz parte do tutorial: espera um dia inteiro.
const PARA_A_PRIMEIRA := 1440.0
const PARA_ENTREGAR := 780.0
const FOLGA := 300.0
const CHANCE_POR_HORA := 0.3
const RESPEITO := 2 # mais um por pacote
const RESPEITO_PERDIDO := -4
## Policial a esta distância vê a entrega.
const VISTA_DO_POLICIAL := 170.0
const SUSPEITA_SE_VIU := 25.0

## A chance de o freguês ser da polícia: a de sempre e o que a suspeita em 100 soma. As
## primeiras entregas são tranquilas, e o Paulinho avisa antes da primeira armadilha.
const CHANCE_DE_DISFARCE := 0.15
const DISFARCE_POR_SUSPEITA := 0.3
const ENTREGAS_TRANQUILAS := 3
## A esta distância, o freguês solta uma frase.
const PUXA_ASSUNTO := 110.0
## A chance de correr depois da voz de prisão, e o que custa conseguir.
const CHANCE_DE_CORRER := 0.35
const SUSPEITA_DE_CORRER := 20.0
## Largar um freguês de verdade esperando.
const RESPEITO_DA_DESCONFIANCA := -2

var gente: Gente
var policia: Policia
var bicicleta: Bicicleta
var _fregues: Pessoa
var _folga_ate := 0.0
var _ja_falou := false
var _testou := false
## Enquanto ele dorme, ninguém propõe nada.
var dormindo := false


func _ready() -> void:
	Relogio.mudou_hora.connect(_ao_mudar_hora)


static func tem() -> bool:
	return not Estado.encomenda.is_empty()


static func fechada() -> bool:
	return tem() and Estado.encomenda.fechada


static func a_mais_da_hora() -> float:
	return DE_MADRUGADA if Relogio.hora() < 5.0 else DE_NOITE if Relogio.hora() >= 20.0 else 1.0


## Já dá para entregar com o que ele leva na mochila?
static func na_mochila() -> bool:
	return fechada() and Estado.quantos_tem(Estado.encomenda.item) >= Estado.encomenda.quantos


## O que ela paga se for entregue agora.
static func pagamento() -> int:
	return roundi(Estado.encomenda.paga * a_mais_da_hora() / 5_00) * 5_00


## "2 de Prensado"
static func o_que() -> String:
	return "%d de %s" % [Estado.encomenda.quantos, Itens.LISTA[Estado.encomenda.item].nome.trim_prefix("Pacote de ")]


## "até as 18:30"
static func prazo() -> String:
	var minutos := int(Estado.encomenda.ate) % Relogio.MINUTOS_DO_DIA
	return "até as %02d:%02d" % [minutos / 60, minutos % 60]


## Onde está o freguês, para o mapa e a seta. INF se não tem ninguém esperando.
func onde() -> Vector2:
	return _fregues.position if is_instance_valid(_fregues) and _fregues.fase == Pessoa.Fase.VISITA else Vector2.INF


func _process(_delta: float) -> void:
	if gente == null or not Estado.no_esquema:
		return
	if tem():
		if Relogio.minutos > Estado.encomenda.ate:
			_passou_da_hora()
		elif not _ja_falou and onde() != Vector2.INF and onde().distance_to(gente.jogador_em()) < PUXA_ASSUNTO:
			_ja_falou = true
			_fregues.falar((Falas.PAISANA if disfarcado() else Falas.FREGUES_DA_RUA).pick_random(), 4.0)
	elif Estado.contadores.get("especial", 0) > 0 and not Estado.contadores.has("oferta"):
		# A primeira vem logo depois da primeira venda
		propor()


func _ao_mudar_hora(hora: int) -> void:
	if Estado.contadores.has("oferta") and not tem() and not dormindo and not Prisao.preso() and Relogio.minutos >= _folga_ate and (hora >= 9 or hora <= 2) and randf() < CHANCE_POR_HORA:
		propor()


## Os pacotes que o Paulinho já confia a ele.
static func tipos() -> Array:
	return Itens.a_venda("semente").filter(func(s: String) -> bool: return Estado.liberado(s)).map(
		func(s: String) -> String: return Itens.LISTA[Itens.LISTA[s].folha].pacote)


func propor() -> void:
	var primeira := not Estado.contadores.has("oferta")
	Estado.contar("oferta")
	var item: String = "pacote" if primeira else tipos().pick_random()
	var ponto: String = PONTO_DA_PRIMEIRA if primeira else PONTOS.keys().pick_random()
	var quantos := 1 if primeira else randi_range(1, 2 + Estado.nivel_de_respeito())
	Estado.encomenda = {"item": item, "quantos": quantos, "ponto": ponto, "fechada": false, "ate": Relogio.minutos + (PARA_A_PRIMEIRA if primeira else PARA_RESPONDER),
		"paga": Estado.preco_do_pacote(item) * quantos * A_MAIS * PONTOS[ponto][1]}
	mandou_mensagem.emit("Paulinho 24 Horas", "Coé, pintou corre: %s, %s. Paga %s. Fecha no meu app, em Corres, %s." % [o_que(), ponto, Estado.em_reais(pagamento()), prazo()])


func aceitar() -> void:
	if not tem() or fechada():
		return
	Estado.encomenda.fechada = true
	Estado.encomenda.ate = Relogio.minutos + PARA_ENTREGAR
	Estado.encomenda.policia = randf() < chance_de_disfarce()
	chamar_o_fregues()


static func disfarcado() -> bool:
	return tem() and Estado.encomenda.get("policia", false)


static func chance_de_disfarce() -> float:
	if Estado.contadores.get("encomenda", 0) < ENTREGAS_TRANQUILAS:
		return 0.0
	return CHANCE_DE_DISFARCE + DISFARCE_POR_SUSPEITA * Estado.suspeita / Estado.MAXIMO


## Quem vai receber já fica esperando no ponto. Também ao abrir um jogo salvo.
func chamar_o_fregues() -> void:
	if not fechada():
		return
	_fregues = gente.criar_visita(gente.livre_perto(PONTOS[Estado.encomenda.ponto][0]), _quem_vem())
	_fregues.fase = Pessoa.Fase.VISITA
	_fregues.ao_falar = _chegou
	_fregues.conversa = _conversar
	_ja_falou = false
	_testou = false
	_fregues.dica_da_visita = "E: entregar a encomenda"


## Fica guardado na encomenda, para ser a mesma pessoa ao abrir um jogo salvo. O policial à
## paisana escolhe entre os mesmos disfarces.
func _quem_vem() -> int:
	if not Estado.encomenda.has("quem"):
		Estado.encomenda.quem = Gente.SUSPEITO if randf() < Gente.COMPRADOR_DE_CAPUZ else gente.de_fora()
	return Estado.encomenda.quem


func recusar() -> void:
	if tem() and not fechada():
		_encerrar()


## As primeiras são direto na mão. Depois, tem conversa antes.
func _chegou(fregues: Pessoa) -> void:
	if not bicicleta.perto(fregues.position):
		fregues.falar(["Veio a pé? Assim os cana te pega. Busca a bike!", "Cadê a bike? O corre é de bike, pô."].pick_random(), 4.0)
		avisou.emit("As entregas são de bicicleta. Vá buscar a sua!", 4.0, Estado.encomenda.item, "ruim")
		return
	if na_mochila() and Estado.contadores.get("encomenda", 0) >= ENTREGAS_TRANQUILAS:
		quer_conversar.emit(fregues)
	else:
		entregar(fregues)


func _conversar(tela: TelaConversa) -> void:
	_oferecer(tela, (Falas.PAISANA if disfarcado() else Falas.FREGUES_DA_RUA).pick_random())


func _oferecer(tela: TelaConversa, fala: String) -> void:
	var fregues := _fregues
	var respostas := [["Tá na mão: %s." % o_que(), _mostrar.bind(tela, fregues)]]
	if not _testou:
		respostas.append(["Antes: quem te mandou aqui?", _testar.bind(tela)])
	respostas.append(["Mercadoria? Eu só vendo pizza. (vai embora)", tela.encerrar.bind(desconfiar)])
	tela.dizer(fala, respostas)


## A resposta dele entrega quem é, para quem presta atenção.
func _testar(tela: TelaConversa) -> void:
	_testou = true
	_oferecer(tela, (Falas.PAISANA_RESPONDE if disfarcado() else Falas.FREGUES_RESPONDE).pick_random())


func _mostrar(tela: TelaConversa, fregues: Pessoa) -> void:
	if not disfarcado():
		tela.encerrar(entregar.bind(fregues))
		return
	Som.tocar("alerta")
	tela.ao_desistir = _render.bind(fregues)
	tela.dizer(Falas.PAISANA_PRENDE.pick_random(), [
		["Perdi, perdi... (vai preso)", tela.encerrar.bind(_render.bind(fregues))],
		["Sair correndo! (chance %d%%, larga a mercadoria)" % roundi(CHANCE_DE_CORRER * 100), tela.encerrar.bind(func() -> void: correr(fregues, randf()))]])


func _render(fregues: Pessoa) -> void:
	_encerrar()
	policia.prender_na_venda(fregues)


## Sorte vai de 0 a 1. Devolve se escapou.
func correr(fregues: Pessoa, sorte: float) -> bool:
	if sorte >= CHANCE_DE_CORRER:
		avisou.emit("Ele correu mais do que você.", 4.0, "policia", "ruim")
		_render(fregues)
		return false
	for i in Estado.encomenda.quantos:
		Estado.gastar(Estado.encomenda.item)
	Estado.suspeitar(SUSPEITA_DE_CORRER)
	avisou.emit("Você escapou! A mercadoria ficou com ele,\ne a suspeita subiu bastante.", 5.0, "policia", "ruim")
	_encerrar()
	return true


## Foi embora sem vender. Se era polícia, o Paulinho reconhece.
func desconfiar() -> void:
	if disfarcado():
		Estado.respeitar(1)
		Estado.contar("paisana")
		mandou_mensagem.emit("Paulinho 24 Horas", "Caraca, moleque, tu tem faro! Era cana à paisana, me confirmaram aqui. Respeito.")
	else:
		Estado.respeitar(RESPEITO_DA_DESCONFIANCA)
		mandou_mensagem.emit("Paulinho 24 Horas", "Pô, tu deixou o cara no vácuo? Era cliente meu, mermão. Mas tá, melhor desconfiar do que rodar.")
	_encerrar()


func entregar(fregues: Pessoa) -> void:
	if not na_mochila():
		fregues.falar(["Cadê? São %s.", "Veio de mão abanando? Quero %s.", "Tô esperando, pô. %s, hein."].pick_random() % o_que())
		return
	if disfarcado():
		_render(fregues)
		return
	var valor := pagamento()
	for i in Estado.encomenda.quantos:
		Estado.gastar(Estado.encomenda.item)
	Estado.ganhar(valor, true)
	Estado.contar("encomenda")
	Estado.vendeu_escondido(Estado.encomenda.quantos)
	Estado.respeitar(RESPEITO + Estado.encomenda.quantos)
	fregues.mostrar_pagamento(valor, true)
	fregues.falar(["Valeu. Tu nem me viu.", "Aí sim. Agora vaza.", "O Paulinho falou que tu era brabo."].pick_random())
	avisou.emit("Encomenda entregue!\n+%s em dinheiro sujo" % Estado.em_reais(valor), 5.0, "sujo", "sujo")
	if gente.policiais().any(func(p: Pessoa) -> bool: return p.position.distance_to(fregues.position) < VISTA_DO_POLICIAL):
		Estado.suspeitar(SUSPEITA_SE_VIU)
		avisou.emit("Um policial viu a entrega!", 4.0, "policia", "ruim")
	_encerrar()


func _passou_da_hora() -> void:
	if fechada():
		Estado.respeitar(RESPEITO_PERDIDO)
		mandou_mensagem.emit("Paulinho 24 Horas", "Pô, vacilou! O cara cansou de esperar. Tá me queimando na rua, mermão!")
		avisou.emit("A encomenda passou da hora. Você perdeu respeito.", 5.0, Estado.encomenda.item, "ruim")
	else:
		mandou_mensagem.emit("Paulinho 24 Horas", "Demorou pra responder, cria. O corre de %s, %s, eu passei pra outro. Já já pinta mais." % [o_que(), Estado.encomenda.ponto])
	_encerrar()


func _encerrar() -> void:
	Estado.encomenda = {}
	_folga_ate = Relogio.minutos + FOLGA
	if is_instance_valid(_fregues):
		_fregues.sair()
	_fregues = null
