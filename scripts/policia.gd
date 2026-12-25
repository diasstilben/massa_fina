class_name Policia
extends Node
## O que a polícia faz quando a suspeita sobe: primeiro um policial entra para
## olhar, e com a barra cheia vem a batida.

## Acharam a plantação: fim de jogo.
signal flagrante
## O jogador puxou conversa com um policial.
signal quer_subornar(policial: Pessoa)

const SUSPEITA_DA_VISITA := 50.0
## Um pouco abaixo de 100, porque a barra desce sozinha a cada instante.
const SUSPEITA_DA_BATIDA := 99.5
## Segundos de folga entre uma visita e outra.
const FOLGA := 120.0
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
const INTERDICAO := 180.0
const PRESSA := 2.2

var em_batida := false

var _gente: Gente
var _pizzaria: Pizzaria
var _fundos: Porta
var _visitante: Pessoa
var _folga := 0.0


func preparar(gente: Gente, pizzaria: Pizzaria, fundos: Porta) -> void:
	_gente = gente
	_pizzaria = pizzaria
	_fundos = fundos


func _physics_process(delta: float) -> void:
	if _gente == null or em_batida:
		return
	_folga -= delta
	if Estado.suspeita >= SUSPEITA_DA_BATIDA:
		comecar_batida()
	elif Estado.suspeita >= SUSPEITA_DA_VISITA and _folga <= 0.0 and _visitante == null:
		_comecar_visita()


# --- visita ---

func _comecar_visita() -> void:
	var porta := _pizzaria.porta_da_frente.position
	for p in _gente.policiais():
		if p.fase == Pessoa.Fase.PASSEANDO and (_visitante == null
				or p.position.distance_squared_to(porta) < _visitante.position.distance_squared_to(porta)):
			_visitante = p
	if _visitante:
		_visitante.mandar(Pessoa.Fase.INVESTIGANDO, RONDA, 2.0, _fim_da_visita)
		_pizzaria.avisou.emit("Um policial vem dar uma olhada. Feche os fundos!", 5.0, "policia", "ruim")


func _fim_da_visita(policial: Pessoa) -> void:
	_visitante = null
	_folga = FOLGA
	Estado.suspeitar(ALIVIO_DA_VISITA)
	_pizzaria.avisou.emit("\"Tudo certo por aqui... por enquanto.\"", 4.0, "policia", "bom")
	policial.sair()


# --- suborno na rua ---

static func chance(oferta: int) -> float:
	return OFERTAS[oferta].chance - MEDO * Estado.suspeita / Estado.MAXIMO


## Oferece o dinheiro. Sorte vai de 0 a 1. Só perde o dinheiro se ele aceitar.
func tentar_suborno(policial: Pessoa, oferta: int, sorte: float) -> bool:
	var dados := OFERTAS[oferta]
	if em_batida or Estado.dinheiro_sujo < dados.valor:
		return false
	policial.sem_conversa = SEM_CONVERSA
	if sorte >= chance(oferta):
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
	_pizzaria.esvaziar()
	for p in _gente.policiais():
		p.mandar(Pessoa.Fase.BATIDA, NA_PORTA, 0.5, _chegou_na_porta, PRESSA)
	_pizzaria.avisou.emit("BATIDA! Tranque os fundos ou pague o suborno!", 6.0, "policia", "ruim")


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
	Estado.perder_ilegais()
	_pizzaria.interditar(INTERDICAO)
	_encerrar(SUSPEITA_DEPOIS_DA_BATIDA)
	_pizzaria.avisou.emit("O cadeado segurou! Mas lacraram a pizzaria por 3 horas.", 6.0, "cadeado", "ruim")


func _achou(policial: Pessoa) -> void:
	# em_batida continua valendo: daqui só se sai recomeçando
	for p in _gente.policiais():
		p.parar()
	policial.parar()
	flagrante.emit()


func _encerrar(suspeita: float) -> void:
	em_batida = false
	_folga = FOLGA
	Estado.suspeita = suspeita
	for p in _gente.policiais():
		p.sair()
