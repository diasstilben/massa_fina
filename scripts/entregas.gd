class_name Entregas
extends Node
## Pizza por telefone. Alguém liga, ele assa e leva até a porta, de bicicleta.
## É o melhor disfarce do bairro: com a pizza na mão, a polícia desconfia menos da
## mochila, e tem freguês que pede a "borda caprichada", com um pacote dentro da caixa.
## A de agora fica em Estado.entrega.

## Mesmos dados de Avisos.avisar().
signal avisou(texto: String, tempo: float, icone: String, tom: String)
signal quer_conversar(quem: Pessoa)
signal mandou_mensagem(de: String, texto: String)

## Quem liga e a porta de cada um. O da delegacia nunca pede borda.
const FREGUESES := {
	Gente.NOVOS: ["na casa da Kelly", Vector2i(4, 20)],
	Gente.NOVOS + 1: ["na casa do pastor Élio", Vector2i(71, 20)],
	Gente.NOVOS + 2: ["na casa da Neide", Vector2i(59, 43)],
	Gente.NOVOS + 3: ["na pensão do Gringo", Vector2i(73, 43)],
	4: ["na praça, no banco do seu Jorge", Vector2i(53, 37)],
	Gente.CABO + 1: ["na porta da delegacia", Vector2i(54, 21)],
}
const PIZZAS_ANTES_DA_PRIMEIRA := 8
const PAUSA := Vector2(150.0, 280.0) # segundos
const PRESSA_NA_CHUVA := 0.5
const TOCA_POR := 30.0
const TOQUE_A_CADA := 3.2
const PARA_ENTREGAR := 280.0 # minutos do jogo
const TAXA := 6_00
const GORJETA := 0.35 # do preço, se chegar na hora
const CHANCE_DA_BORDA := 0.45
const BORDA_A_MAIS := 1.25
const BEM_ENTREGUE := 2.0
const ATRASOU := -3.0
const POLICIA_ALIMENTADA := -6.0
const CHEIRO_NA_MOCHILA := 12.0
const CHANCE_DO_CHEIRO := 0.4

var pizzaria: Pizzaria
var gente: Gente
var bicicleta: Bicicleta
var _pausa := 40.0
var _toca := 0.0
var _proximo_toque := 0.0
var _quem: Pessoa


static func tem() -> bool:
	return not Estado.entrega.is_empty()


## Ele está com a pizza da entrega na mão?
static func levando() -> bool:
	return Estado.entrega.get("na_mao", false)


static func prazo() -> String:
	var minutos := int(Estado.entrega.ate) % Relogio.MINUTOS_DO_DIA
	return "até as %02d:%02d" % [minutos / 60, minutos % 60]


func tocando() -> bool:
	return _toca > 0.0


## Onde esperam a pizza, para o mapa e a seta. INF se ninguém pediu.
func onde() -> Vector2:
	return _quem.position if tem() and is_instance_valid(_quem) else Vector2.INF


func _process(delta: float) -> void:
	if pizzaria == null:
		return
	if tem():
		Estado.entrega.na_mao = pizzaria.jogador.carregando == Estado.entrega.sabor
		if pizzaria.policia.em_batida:
			avisou.emit("Com a batida, a entrega foi cancelada.", 4.0, "pizza:" + Estado.entrega.sabor, "ruim")
			_encerrar()
		elif Relogio.minutos > Estado.entrega.ate:
			_atrasou()
		return
	if tocando():
		_tocar(delta)
		return
	if not pizzaria.aberta or Estado.contadores.get("pizza", 0) < PIZZAS_ANTES_DA_PRIMEIRA or Metas.no_tutorial():
		return
	_pausa -= delta / (PRESSA_NA_CHUVA if Calendario.chovendo() or Calendario.agora() == "jogo" else 1.0)
	if _pausa <= 0.0 and Relogio.sossegado() and pizzaria.para_atender() <= 1:
		ligar()


## Abriu um jogo salvo no meio de uma entrega: quem pediu volta para a porta, e a pizza que
## estava no forno precisa ser feita de novo.
func retomar() -> void:
	if not tem():
		return
	Estado.entrega.na_mao = false
	_chamar_a_porta(Estado.entrega.quem)
	_esperar_a_pizza()
	pizzaria.acertar_pedidos(Estado.entrega.sabor)


func _chamar_a_porta(quem: int) -> void:
	_quem = gente.criar_visita(gente.livre_perto(FREGUESES[quem][1]), quem)
	_quem.fase = Pessoa.Fase.VISITA
	# Quem é do bairro volta a passear no fim
	_quem.suspeito = quem == Gente.CABO + 1


func _esperar_a_pizza() -> void:
	_quem.conversa = Callable()
	_quem.ao_falar = entregar
	_quem.dica_da_visita = "E: entregar a pizza"


func ligar() -> void:
	_toca = TOCA_POR
	_proximo_toque = 0.0
	Relogio.aconteceu()
	avisou.emit("O telefone da pizzaria está tocando!", 5.0, "pizza:mucarela", "")


func _tocar(delta: float) -> void:
	_toca -= delta
	_proximo_toque -= delta
	if _proximo_toque <= 0.0:
		_proximo_toque = TOQUE_A_CADA
		Som.tocar("telefone", -8.0 if Bunker.fica_em(pizzaria.jogador.position) else 0.0)
	if _toca <= 0.0 or not pizzaria.aberta:
		_descansar()


func _descansar() -> void:
	_toca = 0.0
	_pausa = randf_range(PAUSA.x, PAUSA.y)


## Atendeu: a conversa mostra quem ligou, na porta de casa.
func atender(aparencia := -1) -> void:
	_descansar()
	var quem: int = aparencia if aparencia >= 0 else FREGUESES.keys().pick_random()
	var da_lei := quem == Gente.CABO + 1
	_chamar_a_porta(quem)
	var sabores := pizzaria.sabores_possiveis()
	var sabor: String = Fregues.de_sempre(quem) if Fregues.de_sempre(quem) in sabores else sabores.pick_random()
	var pacotes := pizzaria.pacotes_a_venda()
	var borda: String = pacotes.pick_random() if pacotes and Estado.no_esquema and not da_lei and randf() < CHANCE_DA_BORDA else ""
	_quem.conversa = _ligacao.bind(quem, sabor, borda)
	quer_conversar.emit(_quem)


func _ligacao(tela: TelaConversa, quem: int, sabor: String, borda: String) -> void:
	tela.no_telefone = true
	# Desligar na cara também é não
	tela.ao_desistir = _recusar
	var onde_mora: String = FREGUESES[quem][0]
	var pizza: String = Pizzaria.CARDAPIO[sabor].nome
	var nao := ["Hoje não tô entregando.", tela.encerrar.bind(_recusar)]
	if quem == Gente.CABO + 1:
		tela.dizer("Opa, aqui é da delegacia. O plantão tá morrendo de fome!\nManda uma de %s, no capricho." % pizza, [
			["Sim, senhor! Já tô levando.", tela.encerrar.bind(_aceitar.bind(quem, sabor, ""))], nao])
	elif borda:
		tela.dizer("Alô! Manda uma de %s, %s.\nE com aquela borda caprichada, tá ligado? Tá ligado, né?" % [pizza, onde_mora], [
			["Entendi. Borda caprichada, já é. (leve 1 %s)" % Itens.LISTA[borda].nome, tela.encerrar.bind(_aceitar.bind(quem, sabor, borda))],
			["Só a pizza. Borda tá em falta.", tela.encerrar.bind(_aceitar.bind(quem, sabor, ""))], nao])
	else:
		tela.dizer("Alô, é da Massa Fina?\nMe vê uma de %s, %s." % [pizza, onde_mora], [
			["Anotado! Chega quentinha.", tela.encerrar.bind(_aceitar.bind(quem, sabor, ""))], nao])


func _recusar() -> void:
	if is_instance_valid(_quem):
		_quem.sair()
	_quem = null


func _aceitar(quem: int, sabor: String, borda: String) -> void:
	Estado.entrega = {"quem": quem, "sabor": sabor, "borda": borda, "ponto": FREGUESES[quem][0], "comecou": Relogio.minutos, "ate": Relogio.minutos + PARA_ENTREGAR, "na_mao": false}
	if pizzaria.pedidos.count(sabor) + pizzaria.em_preparo(sabor) < pizzaria.esperando(sabor):
		pizzaria.pedidos.append(sabor)
	_esperar_a_pizza()
	avisou.emit("Entrega: uma de %s, %s, %s.\nLeve de bicicleta!" % [Pizzaria.CARDAPIO[sabor].nome, Estado.entrega.ponto, prazo()], 6.0, "pizza:" + sabor, "")


func entregar(quem: Pessoa) -> void:
	var e := Estado.entrega
	if pizzaria.jogador.carregando != e.sabor:
		quem.falar(["Cadê a minha pizza?", "Veio só me visitar?", "Uai, e a pizza?"].pick_random())
		return
	if not bicicleta.perto(quem.position):
		quem.falar(["Veio a pé? Cadê a bicicleta?", "Entrega a pé? Assim a pizza esfria!"].pick_random())
		avisou.emit("As entregas são de bicicleta. Vá buscar a sua!", 4.0, "pizza:" + e.sabor, "ruim")
		return
	pizzaria.jogador.carregando = ""
	var preco := Pizzaria.preco_de(e.sabor) + TAXA
	# Chegou na primeira metade do prazo, gorjeta cheia; depois, vai caindo
	var no_prazo := clampf((e.ate - Relogio.minutos) / (e.ate - e.comecou) * 2.0, 0.0, 1.0)
	var gorjeta := roundi(preco * GORJETA * no_prazo / 50.0) * 50
	Estado.ganhar(preco + gorjeta, false, "Entrega de %s" % Pizzaria.CARDAPIO[e.sabor].nome)
	var ficou := pizzaria.registrar_venda(e.sabor, preco)
	pizzaria.mudar_popularidade(BEM_ENTREGUE)
	Fregues.lembrar(e.quem, Fregues.MUITO_BEM_SERVIDO)
	Estado.contar("entrega")
	quem.mostrar_pagamento(preco + gorjeta)
	pizzaria.avisar_venda(preco + gorjeta, gorjeta > 0, ficou)
	quem.falar(["Chegou quentinha!", "Que cheiro bom!", "Salvou a minha noite!"].pick_random())
	if e.quem == Gente.CABO + 1:
		_na_delegacia(quem)
	elif e.borda:
		_entregar_a_borda(quem, e.borda)
	if Estado.contadores.entrega == 1 and Estado.no_esquema:
		mandou_mensagem.emit("Paulinho 24 Horas", "Kkkk te vi de entregador! Com a pizza na mão, os cana quase nem olha a mochila. Já aproveita a viagem, tá ligado?")
	_encerrar()


func _na_delegacia(quem: Pessoa) -> void:
	if Estado.carrega_ilegal() and randf() < CHANCE_DO_CHEIRO:
		quem.falar("Esse cheiro na mochila... é orégano?", 4.0)
		Estado.suspeitar(CHEIRO_NA_MOCHILA)
		avisou.emit("O sargento sentiu o cheiro da mochila!", 5.0, "policia", "ruim")
	else:
		Estado.suspeitar(POLICIA_ALIMENTADA)
		avisou.emit("Polícia de barriga cheia desconfia menos.", 4.0, "policia", "bom")


func _entregar_a_borda(quem: Pessoa, borda: String) -> void:
	if not Estado.gastar(borda):
		quem.falar("Ué, e a borda? Que decepção...", 4.0)
		avisou.emit("Faltou o pacote da borda na mochila.", 4.0, borda, "ruim")
		return
	var valor := roundi(Estado.preco_do_pacote(borda) * BORDA_A_MAIS / 5_00) * 5_00
	Estado.ganhar(valor, true)
	Estado.contar("especial")
	Estado.respeitar(1)
	quem.falar("Essa borda tá uma loucura!", 4.0)
	avisou.emit("Borda caprichada:\n+%s em dinheiro sujo" % Estado.em_reais(valor), 5.0, "sujo", "sujo")


func _atrasou() -> void:
	Fregues.lembrar(Estado.entrega.quem, Fregues.MAL_TRATADO)
	pizzaria.mudar_popularidade(ATRASOU)
	avisou.emit("A entrega passou da hora. Pediram um lanche.", 5.0, "pizza:" + Estado.entrega.sabor, "ruim")
	_encerrar()


func _encerrar() -> void:
	var sabor: String = Estado.entrega.sabor
	Estado.entrega = {}
	pizzaria.acertar_pedidos(sabor)
	_descansar()
	if is_instance_valid(_quem):
		_quem.sair()
	_quem = null
