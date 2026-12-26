class_name Bunker
extends Node2D
## O andar de baixo da pizzaria, onde fica a plantação. No mapa ele está bem longe,
## para baixo; o alçapão e a escada levam de um para o outro.

## Mesmos dados de Avisos.avisar().
signal avisou(texto: String, tempo: float, icone: String, tom: String)
signal quer_plantar(canteiro: Canteiro)

## Quanto o bunker fica abaixo da pizzaria, no mapa. Descontando isso, cada ponto
## dele cai bem embaixo do ponto igual da pizzaria.
const DESCIDA := 70 * 32.0
const POSICAO := Vector2(12 * 32.0, 9 * 32.0 + DESCIDA)
## Onde o jogador aparece ao descer, a partir do canto do bunker.
const CHEGADA := Vector2(1.5, 3.4) * 32.0
const COR_DO_AMBIENTE := Color("#8f8aa0")
const COR_NO_ESCURO := Color("#4a4668")
## A da escada vem lá de cima e nunca apaga.
const LAMPADAS: Array[String] = ["LuzMesa", "LuzPlantasA", "LuzPlantasB", "LuzPlantasC", "LuzPlantasD"]

## O que muda no mapa em cada nível da obra. Vem de ferramentas/montar_cidade.gd.
@export var etapas: Array[Dictionary] = []

## Segundos entre uma praga e outra, com planta crescendo, e a partir de quantas colheitas.
const PRAGA_A_CADA := Vector2(420.0, 800.0)
const COLHEITAS_SEM_PRAGA := 2
const ALCANCE_DO_ADUBO := 70.0

var jogador: Jogador
var _praga_em := randf_range(PRAGA_A_CADA.x, PRAGA_A_CADA.y)


func _ready() -> void:
	Relogio.novo_dia.connect(_ajuda_do_ze.unbind(1))
	Estado.usou.connect(_adubar)


func _process(delta: float) -> void:
	var crescendo := canteiros().filter(func(c: Canteiro) -> bool: return c.fase == Canteiro.Fase.CRESCENDO)
	var sadias := crescendo.filter(func(c: Canteiro) -> bool: return not c.com_praga())
	for c: Canteiro in crescendo:
		if c.praga >= Canteiro.PRAGA_ESPALHA and not c.espalhou and sadias:
			c.espalhou = true
			sadias.pick_random().pegar_praga()
			avisou.emit("A praga passou para outra planta!", 4.0, "folha", "ruim")
			return
	if crescendo.is_empty() or sadias.size() < crescendo.size() or Estado.contadores.get("colher", 0) < COLHEITAS_SEM_PRAGA:
		return
	_praga_em -= delta
	if _praga_em <= 0.0 and Relogio.sossegado():
		_praga_em = randf_range(PRAGA_A_CADA.x, PRAGA_A_CADA.y)
		sadias.pick_random().pegar_praga()
		Relogio.aconteceu()
		avisou.emit("Praga no bunker! Desce lá com um chinelo.", 5.0, "chinelo", "ruim")


func com_praga() -> bool:
	return canteiros().any(func(c: Canteiro) -> bool: return c.com_praga())


func _adubar(item: String) -> void:
	if item != "adubo" or jogador == null:
		return
	for c in canteiros():
		if c.global_position.distance_to(jogador.global_position) < ALCANCE_DO_ADUBO and c.adubar():
			Estado.gastar("adubo")
			Som.tocar("plantar")
			Estado.resposta = "Adubada! Cresce mais rápido e dá 2 folhas a mais."
			return


static func fica_em(posicao: Vector2) -> bool:
	return posicao.y > DESCIDA


func canteiros() -> Array[Canteiro]:
	var lista: Array[Canteiro] = []
	lista.assign($Canteiros.get_children().filter(func(c: Canteiro) -> bool: return c.visible))
	return lista


## Cava para o lado: mais chão, mais canteiros e outro tanque.
func ampliar(nivel: int) -> void:
	Ampliacao.aplicar(etapas[nivel - 1], self)
	for c: Canteiro in $Canteiros.get_children():
		c.visible = c.nivel <= nivel
	$Tanque2.show()
	$LuzPlantasC.show()
	$LuzPlantasD.visible = nivel > 1


## A polícia levou as plantas e o que estava na máquina.
func perder_tudo() -> void:
	for c in canteiros():
		c._esvaziar()
		c.queue_redraw()
	lavadora().valor = 0
	lavadora().resta = 0.0


func quadro_de_luz() -> QuadroDeLuz:
	return $QuadroDeLuz


func acertar_luzes() -> void:
	for nome in LAMPADAS:
		get_node(nome).enabled = quadro_de_luz().ligado


func tem_planta_crescendo() -> bool:
	return canteiros().any(func(c: Canteiro) -> bool: return c.fase == Canteiro.Fase.CRESCENDO)


## Tem planta parada por falta de luz?
func no_escuro() -> bool:
	return not quadro_de_luz().ligado and tem_planta_crescendo()


func lavadora() -> Lavadora:
	return $Lavadora


func com_sede() -> int:
	return canteiros().filter(func(c: Canteiro) -> bool: return c.com_sede()).size()


func prontas() -> int:
	return canteiros().filter(func(c: Canteiro) -> bool: return c.fase == Canteiro.Fase.PRONTO).size()


## Ele foi dormir: tudo aqui embaixo anda esse tempo.
func passar_a_noite(segundos: float) -> void:
	quadro_de_luz().gastar(segundos)
	for c in canteiros():
		c.passar_a_noite(segundos)
	if lavadora().lavando():
		lavadora().resta = minf(lavadora().resta, 0.1)


## Quem perdeu tudo não fica travado: sem planta, sem nada para vender e sem dinheiro
## para semente, o Paulinho deixa duas das baratas.
func _ajuda_do_ze() -> void:
	if not Estado.no_esquema:
		return
	if canteiros().any(func(c: Canteiro) -> bool: return c.fase in [Canteiro.Fase.CRESCENDO, Canteiro.Fase.PRONTO]):
		return
	if maxi(Estado.dinheiro_limpo, Lavadora.limpo_de(Estado.dinheiro_sujo)) >= Itens.LISTA.semente.preco or Estado.tem_da_plantacao():
		return
	for i in 2:
		Estado.guardar("semente", Estado.sementes)
	avisou.emit("O Paulinho deixou 2 sementes no bunker, por conta da casa.", 6.0, "semente", "sujo")
