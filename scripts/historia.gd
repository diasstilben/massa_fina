class_name Historia
extends Node
## O começo da história e o que aperta o personagem: na primeira vez que ele entra na
## pizzaria, o Paulinho 24 Horas aparece com uma proposta. E toda segunda-feira tem aluguel.

## Mesmos dados de Avisos.avisar().
signal avisou(texto: String, tempo: float, icone: String, tom: String)
signal quer_conversar(quem: Pessoa)
## Para o celular entregar: quem mandou e o texto.
signal mandou_mensagem(de: String, texto: String)

## De onde o Paulinho vem, lá da ponta da rua, e onde ele para, em quadros do mapa.
const RUA := Vector2i(0, 20)
const BALCAO: Array[Vector2i] = [Vector2i(21, 15)]
## A esta distância ele puxa conversa sozinho.
const PERTO := 170.0
## Segundos esperando o primeiro cliente até o Paulinho apontar na rua.
const ESPERA := 6.0

## Em centavos. Sobe um pouco a cada cobrança.
const ALUGUEL := 500_00
const SOBE := 120_00
const DIAS_DO_ALUGUEL := 7

var pizzaria: Pizzaria
var gente: Gente
## Responde em que lugar o jogador está, como Cidade.lugar_em().
var lugar: Callable

var _ze: Pessoa
var _puxou_conversa := false
var _esperando := 0.0


func _ready() -> void:
	Relogio.novo_dia.connect(_ao_virar_o_dia)


func ze() -> Pessoa:
	return _ze if is_instance_valid(_ze) and not _ze.is_queued_for_deletion() else null


func _physics_process(delta: float) -> void:
	if pizzaria == null:
		return
	var quem := ze()
	if quem and quem.fase == Pessoa.Fase.VISITA:
		if quem.conversando:
			return
		if Estado.no_esquema:
			# Já deu o recado
			quem.sair()
		elif not _puxou_conversa and _no_balcao(quem) and not pizzaria.jogador.ocupado and quem.position.distance_to(pizzaria.jogador.position) < PERTO:
			_puxou_conversa = true
			quer_conversar.emit(quem)
		return
	if lugar.call() == "Pizzaria" and not pizzaria.policia.em_batida:
		if not Estado.contadores.has("entrar"):
			Estado.contar("entrar")
	if not Estado.no_esquema and quem == null and Estado.contadores.has("entrar"):
		_esperando += delta
		if _esperando >= ESPERA:
			_chegar()


## O primeiro "cliente" já está no balcão?
func chegou() -> bool:
	return ze() != null and ze().fase == Pessoa.Fase.VISITA and _no_balcao(ze())


func _no_balcao(quem: Pessoa) -> bool:
	return Vector2i(quem.position / 32.0) == BALCAO[0]


func _chegar() -> void:
	_puxou_conversa = false
	_esperando = 0.0
	_ze = gente.criar_visita(RUA, Gente.ZE)
	_ze.ao_falar = quer_conversar.emit
	_ze.dica_da_visita = "E: falar com o Paulinho"
	_ze.mandar(Pessoa.Fase.VISITA, BALCAO, 0.0, func(p: Pessoa) -> void:
		p.parar()
		p.olhar_para_cima()
		Som.tocar("campainha"))


## Fechou com o Paulinho. Ele entrega a chave do alçapão e a primeira muda na mão. Sem espaço, deixa no bunker.
func aceitar(com_tutorial: bool) -> void:
	Estado.contar("ze")
	Estado.entrar_no_esquema()
	var na_mao := Estado.guardar("muda")
	if not na_mao:
		Estado.guardar("muda", Estado.sementes)
	avisou.emit("+1 muda de Prensado%s\ne a chave do alçapão." % (" na mochila" if na_mao else ", no bunker,"), 5.0, "muda", "sujo")
	if not com_tutorial:
		Metas.pular_tutorial()
	Som.tocar("certo")


# --- aluguel ---

static func aluguel() -> int:
	return ALUGUEL + SOBE * Estado.alugueis


## O próximo dia de pagar, sempre uma segunda: 8, 15, 22...
static func dia_do_aluguel() -> int:
	return ((Relogio.dia() - 1) / DIAS_DO_ALUGUEL + 1) * DIAS_DO_ALUGUEL + 1


func _ao_virar_o_dia(dia: int) -> void:
	if (dia - 1) % DIAS_DO_ALUGUEL == 0:
		_cobrar_aluguel()
	elif dia % DIAS_DO_ALUGUEL == 0:
		mandou_mensagem.emit("Seu Oswaldo", "Amanhã é dia de aluguel, hein: %s. Não vem com historinha." % Estado.em_reais(aluguel()))


func _cobrar_aluguel() -> void:
	var valor := aluguel()
	Estado.alugueis += 1
	if Estado.pagar(valor, false, "Aluguel"):
		mandou_mensagem.emit("Seu Oswaldo", "Caiu os %s aqui. Assim que eu gosto!" % Estado.em_reais(valor))
		return
	# Paga o que tem; o resto vira dívida, descontada das próximas pizzas
	var parte := maxi(Estado.dinheiro_limpo, 0)
	if parte:
		Estado.pagar(parte, false, "Parte do aluguel")
	Estado.divida += roundi((valor - parte) * 1.2)
	mandou_mensagem.emit("Seu Oswaldo", "Cadê o resto do aluguel, rapaz?! Vou pegar metade de cada pizza até você me pagar %s." % Estado.em_reais(Estado.divida))
	avisou.emit("Aluguel atrasado: metade de cada pizza vai para o seu Oswaldo.", 6.0, "limpo", "ruim")
