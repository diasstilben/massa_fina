class_name Parceiro
extends Enredo
## O Paulinho 24 Horas na calçada, na esquina da pizzaria, a qualquer hora: ele não dorme.
## Tudo do esquema se resolve com ele: o toque do dia, o que fazer agora e um minuto de rua
## sem polícia. O que ele vende se escolhe no celular e se pega aqui, na mão dele.

const ESQUINA := Vector2i(28, 21)
## Minutos do jogo até ele separar o que foi comprado no app.
const DEMORA := 20.0
const DESPISTE := 60_00
## Aonde os cria levam os policiais, e por quantos segundos.
const LONGE: Array[Vector2i] = [Vector2i(4, 50)]
const PROCURANDO := 60.0

var _ele: Pessoa
var _dia_do_toque := 0
var _dia_do_despiste := 0


func _physics_process(_delta: float) -> void:
	if gente == null:
		return
	var deve := Estado.no_esquema and not policia.em_batida
	# Espera ele sair da pizzaria, no começo da história: Paulinho só tem um
	if deve and not _aqui(_ele) and not gente.pessoas().any(func(p: Pessoa) -> bool: return p.aparencia() == Gente.ZE):
		var canto := gente.livre_perto(ESQUINA)
		_ele = _receber(Gente.ZE, canto, [canto] as Array[Vector2i], _conversar, "E: falar com o Paulinho")
	for compra in Estado.compras_prontas("ze"):
		if not compra.has("avisou"):
			compra.avisou = true
			avisou.emit("O Paulinho já tá com a tua parada.\nPega com ele na esquina da pizzaria.", 5.0, "gente:%d" % Gente.ZE, "sujo")
	if not deve and _aqui(_ele) and not _ele.conversando:
		_ele.sair()
		_ele = null


func _conversar(tela: TelaConversa) -> void:
	var respostas := []
	if Estado.compras_prontas("ze"):
		respostas.append(["Vim buscar a minha parada.", _entregar.bind(tela)])
	if _dia_do_toque != Relogio.dia():
		respostas.append(["Toca aqui, cria! (o toque do dia)", _toque.bind(tela)])
	respostas.append(["Dá a visão: que que eu faço agora?", _dar_a_visao.bind(tela)])
	if _dia_do_despiste != Relogio.dia() and Estado.dinheiro_limpo >= DESPISTE:
		respostas.append(["Tira os cana da rua um minutinho? (%s)" % _reais(DESPISTE), _despistar.bind(tela)])
	respostas.append(["Tamo junto. Fui!", tela.encerrar])
	tela.dizer("Coé, meu sócio! Paulinho 24 Horas, nem piscar eu pisco.\nManda o papo.", respostas)


func _entregar(tela: TelaConversa) -> void:
	var pegou := Estado.receber_compras("ze")
	if pegou.is_empty():
		tela.dizer("Tua mochila tá entupida, mermão.\nEsvazia isso aí e volta, que eu seguro pra tu.", [["Já volto.", tela.encerrar]])
		return
	Som.tocar("embalar")
	tela.dizer("Na mão: %s.\n%s" % [Estado.lista_de_compras(pegou), "O resto não coube, eu seguro aqui." if Estado.compras_prontas("ze") else "Guarda isso e não dá mole na rua."], [["Fechou!", _conversar.bind(tela)]])


## Para o mapa: só quando ele tem algo para entregar.
func onde() -> Vector2:
	return _ele.position if _aqui(_ele) and Estado.compras_prontas("ze") else Vector2.INF


## Aperto de mão, soquinho e estalo. A rua vê, e isso vale.
func _toque(tela: TelaConversa) -> void:
	_dia_do_toque = Relogio.dia()
	Estado.respeitar(1)
	Som.tocar("certo")
	tela.dizer("Palma, soquinho, estalo... aí, moleque, aprendeu!\nA rua toda viu que tu é dos meus. (+1 respeito)", [["É nóis!", _conversar.bind(tela)]])


func _dar_a_visao(tela: TelaConversa) -> void:
	tela.dizer(visao(), [["Valeu pela visão.", _conversar.bind(tela)], ["Fui!", tela.encerrar]])


## O mais urgente do esquema agora, na boca dele.
func visao() -> String:
	if Encomendas.fechada():
		return "Tu fechou um corre comigo, esqueceu?\nSão %s, %s, %s." % [Encomendas.o_que(), Estado.encomenda.ponto, Encomendas.prazo()]
	if Encomendas.tem():
		return "Tem corre novo te esperando no meu app.\nAbre o celular e vê lá em Corres."
	if Estado.suspeita >= 50.0:
		return "Tu tá muito visado, mermão. Segura as vendas.\nPega o kit comigo e dá um sumiço naquelas provas da delegacia."
	if Estado.multa > 0:
		return "Paga logo essa multa da delegacia, pô.\nEnquanto tu deve, a suspeita custa a baixar."
	if Estado.curiosidade >= 45.0:
		return "A Dona Cida tá farejando os teus fundos.\nLeva um pudim pra velha antes que ela ligue pros cana."
	if Estado.rival >= 30.0:
		return "O Marreco já tá com %d%% da praça.\nCola lá de tarde e desenrola com ele." % roundi(Estado.rival)
	if Estado.dinheiro_sujo >= 300_00:
		return "Tu tá cheio de dinheiro sujo parado, cria.\nLava isso, que sujo não compra nem bala."
	if not Estado.tem_da_plantacao():
		return "Canteiro vazio não dá grana.\nPega umas sementes comigo e bota pra crescer."
	return "Tá tudo nos conformes, moleque.\nVende pizza, rega as plantas e fica na encolha."


func _despistar(tela: TelaConversa) -> void:
	if not Estado.pagar(DESPISTE, false, "Material de jardinagem"):
		return
	_dia_do_despiste = Relogio.dia()
	for p in gente.policiais():
		if p.fase == Pessoa.Fase.PASSEANDO:
			p.mandar(Pessoa.Fase.INVESTIGANDO, LONGE, PROCURANDO, func(quem: Pessoa) -> void: quem.sair())
	tela.dizer("Já é. Os cria vão soltar uns fogos lá na rua de baixo.\nTu tem um minutinho. Corre!", [["Partiu!", tela.encerrar]])
