class_name Rival
extends Enredo
## O Marreco, que vende na praça e rouba os fregueses. Quanto mais da praça ele tem, menos
## se paga pelo pacote e mais o comprador demora. Vendendo muito, negociando, botando medo
## ou entregando ele para a polícia, dá para tirar ele de lá. O quanto ele tem fica em
## Estado.rival, de 0 a 100; o preço muda em Estado.preco_do_pacote().

const VENDAS := 8
const COMECA := 40.0
const VOLTA := 30.0
const DIAS_FORA := 10
const POR_DIA := 9.0
const POR_VENDA := -2.0
const PERTO_DE := Vector2i(52, 33) # um canto da praça
const DAS := 14.0
const ATE := 23.0
const TREGUA := 250_00
const DIAS_DE_TREGUA := 5
const RESPEITO_AO_EXPULSAR := 6
const DANO := 20.0

var _ele: Pessoa
## Já resolveram o assunto hoje: ele volta só amanhã.
var _hoje_nao := 0
var _vendidos := 0


func _ready() -> void:
	Relogio.novo_dia.connect(_ao_virar_o_dia)


## Por quanto multiplicar a espera do comprador.
static func na_espera() -> float:
	return 1.0 + Estado.rival / Estado.MAXIMO


func _ao_virar_o_dia(dia: int) -> void:
	var vendidos: int = Estado.contadores.get("especial", 0)
	var hoje := vendidos - _vendidos
	_vendidos = vendidos
	if not Estado.no_esquema:
		return
	if Estado.rival <= 0.0:
		if vendidos >= VENDAS and dia >= Estado.rival_volta:
			var primeira := Estado.rival_volta == 0
			Estado.rival = COMECA if primeira else VOLTA
			mandou_mensagem.emit(ZE, "Deu ruim: brotou um tal de Marreco vendendo na praça. O cara tá roubando freguês e jogando o preço lá embaixo. Cola lá de tarde e desenrola com ele." if primeira
				else "Ih, o Marreco voltou pra praça. Esse mané não aprende.")
		return
	if dia <= Estado.tregua_ate:
		return
	mexer(POR_DIA + POR_VENDA * hoje)
	if Estado.rival > 0.0:
		avisou.emit("O Marreco tem %d%% da praça." % roundi(Estado.rival), 5.0, "gente:%d" % Gente.MARRECO, "ruim" if hoje * -POR_VENDA < POR_DIA else "bom")


## Muda quanto da praça é dele. Em zero, ele vai embora.
func mexer(quanto: float) -> void:
	if Estado.rival <= 0.0:
		return
	Estado.rival = clampf(Estado.rival + quanto, 0.0, Estado.MAXIMO)
	if Estado.rival > 0.0:
		return
	Estado.rival_volta = Relogio.dia() + DIAS_FORA
	Estado.contar("rival")
	Estado.respeitar(RESPEITO_AO_EXPULSAR)
	avisou.emit("A praça é sua! O Marreco sumiu do bairro.", 6.0, "gente:%d" % Gente.MARRECO, "sujo")
	_ir()


func onde() -> Vector2:
	return _ele.position if _aqui(_ele) else Vector2.INF


func _physics_process(_delta: float) -> void:
	if gente == null:
		return
	var deve := Estado.rival > 0.0 and _entre(DAS, ATE) and _hoje_nao != Relogio.dia()
	if deve and not _aqui(_ele):
		var canto := gente.livre_perto(PERTO_DE)
		_ele = _receber(Gente.MARRECO, canto, [canto] as Array[Vector2i], _conversar, "E: falar com o Marreco")
	elif not deve and _aqui(_ele) and not _ele.conversando:
		_ir()


static func chance_de_assustar() -> float:
	var arma := Assaltantes.melhor_arma()
	return clampf(0.15 + 0.12 * Estado.nivel_de_respeito() + (0.35 * Itens.LISTA[arma].acerta if arma else 0.0), 0.0, 0.95)


func _conversar(tela: TelaConversa) -> void:
	var respostas := []
	if Estado.dinheiro_sujo >= TREGUA:
		respostas.append(["Toma %s, e cada um fica na sua por %d dias." % [_reais(TREGUA), DIAS_DE_TREGUA], tela.encerrar.bind(fazer_tregua)])
	respostas.append(["Vaza da minha praça. (chance %d%%)" % roundi(chance_de_assustar() * 100), tela.encerrar.bind(func() -> void: assustar(randf()))])
	respostas.append(["Um passarinho vai cantar pros cana. (perde respeito)", tela.encerrar.bind(entregar)])
	respostas.append(["Só tava passando.", tela.encerrar])
	tela.dizer("Alá, o pizzaiolo! Veio comprar ou veio chorar, mané?\n%d%% dessa praça já é minha, tá ligado?" % roundi(Estado.rival), respostas)


func fazer_tregua() -> void:
	if Estado.pagar(TREGUA, true):
		Estado.tregua_ate = Relogio.dia() + DIAS_DE_TREGUA
		Estado.rival = minf(Estado.rival, 25.0)
		avisou.emit("Trégua com o Marreco por %d dias." % DIAS_DE_TREGUA, 5.0, "gente:%d" % Gente.MARRECO, "sujo")
		_acabou_por_hoje()


## Sorte vai de 0 a 1.
func assustar(sorte: float) -> void:
	if sorte < chance_de_assustar():
		Estado.respeitar(3)
		mexer(-35.0)
		if Estado.rival > 0.0:
			avisou.emit("\"Calma, calma! Vou ali para o outro lado.\"\nAgora ele tem %d%% da praça." % roundi(Estado.rival), 5.0, "gente:%d" % Gente.MARRECO, "bom")
	else:
		Som.tocar("pancada")
		Estado.machucar(DANO)
		Estado.respeitar(-2)
		avisou.emit("Os amigos do Marreco apareceram. Doeu, e a rua viu.", 5.0, "gente:%d" % Gente.MARRECO, "ruim")
		mexer(10.0)
	_acabou_por_hoje()


## Resolve, mas dedo-duro ninguém respeita, e a polícia vai querer saber como ele sabe.
func entregar() -> void:
	Estado.respeitar(-8)
	Estado.suspeitar(10.0)
	Som.tocar("sirene", -8.0)
	avisou.emit("A polícia levou parte da turma dele.\nVocê perdeu respeito, e a suspeita subiu.", 6.0, "policia", "ruim")
	mexer(-50.0)
	_acabou_por_hoje()


func _acabou_por_hoje() -> void:
	_hoje_nao = Relogio.dia()
	_ir()


func _ir() -> void:
	if is_instance_valid(_ele) and _ele.fase == Pessoa.Fase.VISITA:
		_ele.sair()
	_ele = null
