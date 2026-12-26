class_name Policia
extends Node
## O que a polícia faz quando a suspeita sobe: primeiro um policial entra para
## olhar, e com a barra cheia vem a batida. E, na rua, quem anda com coisa ilegal perto
## deles pode ser revistado.

## Acharam a plantação: fim de jogo.
signal flagrante
## Levaram ele para a delegacia. motivo: um de Prisao.MOTIVOS.
signal prendeu(motivo: String, itens: int)
## Alcançaram o jogador na rua, para revistar.
signal quer_revistar(policial: Pessoa)
## O jogador puxou conversa com um policial.
signal quer_subornar(policial: Pessoa)

const SUSPEITA_DA_VISITA := 50.0
## Um pouco abaixo de 100, porque a barra desce sozinha a cada instante.
const SUSPEITA_DA_BATIDA := 99.5
## Segundos de folga entre uma visita e outra.
const FOLGA := 240.0
## E quantos a mais ele espera por um momento de sossego.
const PACIENCIA := 60.0
const ALIVIO_DA_VISITA := -15.0
## Por onde o policial passa olhando: salão, balcão, cozinha e porta dos fundos.
const RONDA: Array[Vector2i] = [Vector2i(18, 16), Vector2i(22, 15), Vector2i(22, 13), Vector2i(18, 13)]
const NA_PORTA: Array[Vector2i] = [Vector2i(17, 12)]
const LA_DENTRO: Array[Vector2i] = [Vector2i(14, 13)]
const SUBORNO := 200_00
const SUSPEITA_DEPOIS_DA_BATIDA := 40.0
## Para subornar um policial na rua: valor em dinheiro sujo, chance de aceitar e quanto
## a suspeita desce.
const OFERTAS: Array[Dictionary] = [
	{"valor": 50_00, "chance": 0.45, "alivio": 10.0},
	{"valor": 100_00, "chance": 0.65, "alivio": 20.0},
	{"valor": 200_00, "chance": 0.85, "alivio": 35.0},
]
## Quanto a suspeita sobe se ele recusar.
const OFENSA := 12.0
## O que a chance perde com a suspeita em 100: ninguém quer se queimar.
const MEDO := 0.25
## Segundos até o mesmo policial aceitar conversar de novo.
const SEM_CONVERSA := 90.0
## Minutos do jogo com a pizzaria lacrada.
const INTERDICAO := 240.0
const PRESSA := 2.2
## Revista: a que distância eles reparam e em quantos segundos decidem. Quem ele manda parar
## não anda mais: ele chega em no máximo tantos segundos.
const REPARA := 140.0
const DEMORA_PARA_REPARAR := 0.5
const CHEGA := 6.0
const ENCOSTOU := 30.0
const FOLGA_DA_REVISTA := 90.0
## A chance de mandarem parar: o começo, cada coisa ilegal na mochila e o três-oitão. A caixa
## de pizza disfarça.
const CISMA := 0.3
## Sem nada ilegal, às vezes param mesmo assim, ainda mais quem já está na mira.
const CISMA_LIMPO := 0.1
const CISMA_DA_SUSPEITA := 0.15
const LIMPINHO := -3.0
const RECLAMOU := 6.0
## O Cabo Nunes gosta de um cafezinho. O Sargento Lima, quase nada.
const DO_CABO := 0.08
const DO_SARGENTO := -0.12
const CISMA_POR_ITEM := 0.1
const CISMA_DO_TRES_OITAO := 0.2
const CISMA_NO_DISFARCE := 0.4
const CISMA_MAXIMA := 0.95
## Se deixou passar, este policial não olha de novo por estes segundos.
const DISTRAIDO := 25.0
const SUSPEITA_DA_REVISTA := 12.0
const RESPEITO_DA_REVISTA := -2
const SUSPEITA_DAS_PROVAS := 15.0
## Até este tanto de coisa ilegal, só levam. Passou disso, ou com o três-oitão, é cadeia.
const LIMITE := 3
## Depois de acharem a plantação pela primeira vez, a suspeita que fica e a parte do
## dinheiro sujo que vai embora.
const SUSPEITA_DEPOIS_DO_FLAGRANTE := 20.0
const DINHEIRO_DO_FLAGRANTE := 0.5
const CAFEZINHO := 1 # a oferta do meio

var em_batida := false
## Responde se o jogador está na rua, onde dá para ser revistado.
var na_rua := func() -> bool: return false

## Na visita de agora, ele deu com a porta dos fundos aberta. Quem repara é a pizzaria.
var viu_os_fundos := false

var _gente: Gente
var _pizzaria: Pizzaria
var _fundos: Porta
var _visitante: Pessoa
var _folga := 0.0
var _atras: Pessoa # quem está correndo atrás dele
var _reparou := 0.0
var _correndo := 0.0
var _folga_da_revista := 0.0


func preparar(gente: Gente, pizzaria: Pizzaria, fundos: Porta) -> void:
	_gente = gente
	_pizzaria = pizzaria
	_fundos = fundos


func _physics_process(delta: float) -> void:
	if perseguindo():
		_pizzaria.jogador.parar(0.1)
	if _gente == null or em_batida:
		return
	_folga -= delta
	if _visitante != null and (not is_instance_valid(_visitante) or _visitante.fase != Pessoa.Fase.INVESTIGANDO):
		# Foi chamado para outra coisa no meio do caminho
		_visitante = null
		_folga = FOLGA
	_vigiar_a_rua(delta)
	if Estado.suspeita >= SUSPEITA_DA_BATIDA and not Prisao.preso():
		comecar_batida()
	elif Estado.suspeita >= SUSPEITA_DA_VISITA and not Prisao.preso() and not Estado.protegido() and _folga <= 0.0 and _visitante == null and (Relogio.sossegado() or _folga < -PACIENCIA):
		Relogio.aconteceu()
		_comecar_visita()


# --- visita ---

func _comecar_visita() -> void:
	var porta := _pizzaria.porta_da_frente.position
	for p in _gente.policiais():
		if p.fase == Pessoa.Fase.PASSEANDO and (_visitante == null
				or p.position.distance_squared_to(porta) < _visitante.position.distance_squared_to(porta)):
			_visitante = p
	if _visitante:
		viu_os_fundos = false
		_visitante.mandar(Pessoa.Fase.INVESTIGANDO, RONDA, 2.0, _fim_da_visita)
		_pizzaria.avisou.emit("Um policial vem dar uma olhada. Feche os fundos!", 5.0, "policia", "ruim")


func _fim_da_visita(policial: Pessoa) -> void:
	_visitante = null
	_folga = FOLGA
	if viu_os_fundos:
		_pizzaria.avisou.emit("\"Interessante, essa sala dos fundos...\"\nEle saiu mais desconfiado do que entrou.", 5.0, "policia", "ruim")
	else:
		Estado.suspeitar(ALIVIO_DA_VISITA)
		_pizzaria.avisou.emit("\"Tudo certo por aqui... por enquanto.\"\nA suspeita desceu.", 4.0, "policia", "bom")
	policial.sair()


# --- revista na rua ---

func perseguindo() -> bool:
	return is_instance_valid(_atras) and _atras.fase == Pessoa.Fase.ABORDANDO


## Com uma caixa de pizza na mochila, ou fazendo mesmo uma entrega, ninguém desconfia tanto.
static func disfarcado() -> bool:
	return Estado.tem("caixa_pizza") or Entregas.levando()


func _vigiar_a_rua(delta: float) -> void:
	_folga_da_revista -= delta
	var jogador := _pizzaria.jogador
	if perseguindo():
		if _atras.conversando:
			return
		_correndo += delta
		if _atras.position.distance_to(jogador.position) < ENCOSTOU or _correndo > CHEGA:
			quer_revistar.emit(_atras)
		return
	if Estado.protegido() or _folga_da_revista > 0.0 or jogador.ocupado or not (Estado.carrega_ilegal() or _para_qualquer_um()) or not na_rua.call():
		_reparou = 0.0
		return
	var perto: Pessoa = null
	for p in _gente.policiais():
		if p.fase == Pessoa.Fase.PASSEANDO and p.sem_conversa <= 0.0 and p.distraido <= 0.0 and p.position.distance_to(jogador.position) < REPARA * Calendario.olho_da_policia() * (BIGODE if Usos.de_bigode() else 1.0):
			perto = p
	if perto == null:
		_reparou = maxf(_reparou - delta, 0.0)
		return
	_reparou += delta
	if _reparou >= DEMORA_PARA_REPARAR:
		olhar(perto, randf())


## No primeiro dia, e com outra coisa acontecendo, só param quem leva algo.
func _para_qualquer_um() -> bool:
	return Estado.no_esquema and Relogio.dia() > 1 and Relogio.sossegado()


## Quanto mais coisa ilegal ele leva, mais o policial cisma.
static func chance_de_parar() -> float:
	if not Estado.carrega_ilegal():
		return (CISMA_LIMPO + CISMA_DA_SUSPEITA * Estado.suspeita / Estado.MAXIMO) * (CISMA_NO_DISFARCE if disfarcado() else 1.0)
	var cisma := CISMA + CISMA_POR_ITEM * Estado.quantos_ilegais() + (CISMA_DO_TRES_OITAO if Estado.tem("tres_oitao") else 0.0)
	return minf(cisma, CISMA_MAXIMA) * (CISMA_NO_DISFARCE if disfarcado() else 1.0)


## O policial olha para ele. Sorte vai de 0 a 1. Devolve se mandou parar.
func olhar(policial: Pessoa, sorte: float) -> bool:
	_reparou = 0.0
	if sorte < chance_de_parar():
		_mandar_parar(policial)
		return true
	policial.distraido = DISTRAIDO
	if Estado.carrega_ilegal():
		policial.falar("Tô de olho, hein...", 2.0)
	return false


func _mandar_parar(policial: Pessoa) -> void:
	_atras = policial
	_correndo = 0.0
	_reparou = 0.0
	Relogio.aconteceu()
	policial.abordar()
	_pizzaria.jogador.parar(0.1)
	policial.falar("Parado aí, cidadão!", 2.0)
	Som.tocar("alerta")


func _liberar(policial: Pessoa) -> void:
	_atras = null
	_folga_da_revista = FOLGA_DA_REVISTA
	policial.sem_conversa = SEM_CONVERSA
	if policial.fase == Pessoa.Fase.ABORDANDO:
		policial.sair()


static func chance_de_enganar() -> float:
	return clampf(0.4 + (0.35 if disfarcado() else 0.0) + (0.15 if Usos.de_bigode() else 0.0) - 0.3 * Estado.suspeita / Estado.MAXIMO, 0.05, 0.95)


## Quanto o bigode falso encurta a vista da polícia.
const BIGODE := 0.55


static func da_cadeia() -> bool:
	return Estado.quantos_ilegais() > LIMITE or Estado.tem("tres_oitao")


## Deixa olhar a mochila: perde tudo o que é ilegal e, se for muito, vai preso.
func deixar_revistar(policial: Pessoa) -> void:
	if not Estado.carrega_ilegal():
		Estado.suspeitar(LIMPINHO)
		_pizzaria.avisou.emit("\"Limpo. Pode ir, pizzaiolo.\"\nA suspeita desceu um pouco.", 4.0, "policia", "bom")
		_liberar(policial)
		return
	_perder_tudo(policial, SUSPEITA_DA_REVISTA, "mochila" if da_cadeia() else "")


## Sem nada na mochila, bateu boca com ele.
func reclamar(policial: Pessoa) -> void:
	Estado.suspeitar(RECLAMOU)
	_pizzaria.avisou.emit("\"Tá nervosinho, é? Vou lembrar da tua cara.\"\nA suspeita subiu.", 4.0, "policia", "ruim")
	_liberar(policial)


func _perder_tudo(policial: Pessoa, suspeita: float, motivo: String) -> void:
	var levaram := Estado.perder_ilegais()
	Estado.respeitar(RESPEITO_DA_REVISTA)
	_liberar(policial)
	if motivo:
		# Já pegaram quem procuravam
		Estado.suspeita = minf(Estado.suspeita, SUSPEITA_DEPOIS_DA_BATIDA)
		prendeu.emit(motivo, levaram)
		return
	Estado.suspeitar(suspeita)
	_pizzaria.avisou.emit("Levaram tudo o que era ilegal. Você perdeu respeito.", 5.0, "policia", "ruim")


## Pegaram ele mexendo na caixa de provas: flagrante, e com tudo o que tiver na mochila.
func prender_com_as_provas() -> void:
	Estado.suspeitar(SUSPEITA_DAS_PROVAS)
	Estado.suspeita = minf(Estado.suspeita, SUSPEITA_DEPOIS_DA_BATIDA)
	Estado.respeitar(RESPEITO_DA_REVISTA)
	Som.tocar("alerta")
	prendeu.emit("provas", Estado.perder_ilegais())


## Vendeu para um policial à paisana: não tem conversa, vai preso.
func prender_na_venda(policial: Pessoa) -> void:
	_perder_tudo(policial, 0.0, "paisana")


## Diz que é orégano. Sorte vai de 0 a 1. Devolve se colou.
func enganar(policial: Pessoa, sorte: float) -> bool:
	if sorte >= chance_de_enganar():
		_perder_tudo(policial, 0.0, "mentira")
		return false
	_pizzaria.avisou.emit("\"Cheiro bom, esse orégano. Circulando!\"", 4.0, "policia", "bom")
	_liberar(policial)
	return true


func mostrar_rg(policial: Pessoa) -> void:
	if Estado.gastar("rg_falso"):
		_pizzaria.avisou.emit("\"Tudo certo, senhor... Astolfo. Boa noite.\"", 4.0, "policia", "bom")
		_liberar(policial)


## Um dinheiro na mão, ali mesmo. Se ele recusar, é cadeia.
func pagar_cafezinho(policial: Pessoa, sorte: float) -> void:
	if tentar_suborno(policial, CAFEZINHO, sorte):
		_liberar(policial)
	else:
		_perder_tudo(policial, 0.0, "suborno")


# --- suborno na rua ---

static func chance(oferta: int, quem := -1) -> float:
	var dele := DO_CABO if quem == Gente.CABO else DO_SARGENTO if quem == Gente.CABO + 1 else 0.0
	return OFERTAS[oferta].chance + dele - MEDO * Estado.suspeita / Estado.MAXIMO


## Oferece o dinheiro. Sorte vai de 0 a 1. Só perde o dinheiro se ele aceitar.
func tentar_suborno(policial: Pessoa, oferta: int, sorte: float) -> bool:
	var dados := OFERTAS[oferta]
	if em_batida or Estado.dinheiro_sujo < dados.valor:
		return false
	policial.sem_conversa = SEM_CONVERSA
	if sorte >= chance(oferta, policial.aparencia()):
		Estado.suspeitar(OFENSA)
		_pizzaria.avisou.emit("\"Está me achando com cara de quê?\"\nEle recusou. A suspeita subiu.", 5.0, "policia", "ruim")
		return false
	Estado.pagar(dados.valor, true)
	Estado.suspeitar(-dados.alivio)
	_pizzaria.avisou.emit("\"Não vi nada, não ouvi nada.\"\nEle aceitou. A suspeita desceu.", 5.0, "policia", "bom")
	if policial == _visitante:
		# Estava olhando a pizzaria: vai embora
		_visitante = null
		_folga = FOLGA
		policial.sair()
	return true


# --- batida ---

func comecar_batida() -> void:
	em_batida = true
	Som.tocar("sirene")
	_visitante = null
	_atras = null
	_pizzaria.esvaziar()
	for p in _gente.policiais():
		p.mandar(Pessoa.Fase.BATIDA, NA_PORTA, 0.5, _chegou_na_porta, PRESSA)
	_pizzaria.avisou.emit("BATIDA! " + conselho(), 6.0, "policia", "ruim")


## O que dá para fazer na batida, com o que ele tem.
func conselho() -> String:
	if _fundos.trancada:
		return "O cadeado segura, mas vão lacrar a pizzaria e levar o que for ilegal na mochila."
	var paga := Estado.dinheiro_sujo >= SUBORNO
	if Estado.tem("cadeado"):
		return "Feche os fundos e use o cadeado%s!" % (", ou pague o suborno a um policial" if paga else "")
	if paga:
		return "Fale com um policial e pague %s de suborno!" % Estado.em_reais(SUBORNO).trim_suffix(",00")
	return "Sem cadeado e sem %s do dinheiro sujo, eles vão achar tudo!" % Estado.em_reais(SUBORNO).trim_suffix(",00")


func dica_do_suborno() -> String:
	var preco := Estado.em_reais(SUBORNO)
	return "E: subornar (%s)" % preco if Estado.dinheiro_sujo >= SUBORNO else "Suborno: %s em dinheiro sujo" % preco


func subornar() -> void:
	if em_batida and Estado.pagar(SUBORNO, true):
		_encerrar(Estado.suspeita / 2.0)
		_pizzaria.avisou.emit("\"Não vi nada.\" A polícia foi embora.", 4.0, "policia", "bom")


func _chegou_na_porta(policial: Pessoa) -> void:
	if _fundos.trancada:
		_apreender()
		return
	if not _fundos.aberta:
		_fundos.interagir()
	policial.mandar(Pessoa.Fase.BATIDA, LA_DENTRO, 1.0, _achou, PRESSA)


## O cadeado segurou: não viram a plantação, mas levam a mercadoria.
func _apreender() -> void:
	_fundos.trancada = false
	var levaram := Estado.perder_ilegais()
	_pizzaria.interditar(INTERDICAO)
	_encerrar(SUSPEITA_DEPOIS_DA_BATIDA)
	_pizzaria.avisou.emit("O cadeado segurou! Mas lacraram a pizzaria por 4 horas%s." % (" e levaram o que era ilegal da mochila" if levaram else ""), 6.0, "cadeado", "ruim")


func _achou(policial: Pessoa) -> void:
	for p in _gente.policiais():
		p.parar()
	policial.parar()
	flagrante.emit()


## Levam as plantas, a mercadoria e parte do dinheiro sujo, e ele vai preso, com multa.
func levar_a_plantacao(bunker: Bunker) -> void:
	bunker.perder_tudo()
	for onde: Array[Dictionary] in [Estado.mochila, Estado.estante, Estado.sementes, Estado.bau_do_bunker]:
		Estado.perder_ilegais(onde)
	Estado.dinheiro_sujo -= roundi(Estado.dinheiro_sujo * DINHEIRO_DO_FLAGRANTE)
	_pizzaria.interditar(INTERDICAO)
	_encerrar(SUSPEITA_DEPOIS_DO_FLAGRANTE)
	if _fundos.aberta:
		_fundos.interagir()
	prendeu.emit("flagrante", 0)


func _encerrar(suspeita: float) -> void:
	em_batida = false
	_folga = FOLGA
	Estado.suspeita = suspeita
	for p in _gente.policiais():
		p.sair()
