class_name Pizzaria
extends Node2D
## O atendimento: abre e fecha, chama clientes, guarda os pedidos e cobra.
## Também cuida do que levanta suspeita lá dentro.

## Mesmos dados de Avisos.avisar().
signal avisou(texto: String, tempo: float, icone: String, tom: String, fileira: Array)
## O jogador foi falar com quem está no balcão.
signal quer_conversar(cliente: Pessoa)

## Horário de funcionamento.
const ABRE := 10
const FECHA := 23
## O que a segunda geladeira acrescenta em cada pizza.
const BEBIDA := 5_00

## libera: com quantas pizzas vendidas a casa aprende o sabor.
const CARDAPIO := {
	"mucarela": {"quadro": 0, "nome": "muçarela", "preco": 24_00, "leva": ["farinha", "molho", "queijo", "manjericao"]},
	"calabresa": {"quadro": 1, "nome": "calabresa", "preco": 26_00, "leva": ["farinha", "molho", "queijo", "calabresa"]},
	"portuguesa": {"libera": 5, "quadro": 2, "nome": "portuguesa", "preco": 28_00, "leva": ["farinha", "molho", "queijo", "presunto"]},
	"frango": {"libera": 15, "quadro": 3, "nome": "frango com catupiry", "preco": 30_00, "leva": ["farinha", "molho", "queijo", "frango"]},
	"quatro_queijos": {"libera": 35, "quadro": 6, "nome": "quatro queijos", "preco": 34_00, "leva": ["farinha", "molho", "queijo", "requeijao"]},
	"romeu": {"libera": 60, "quadro": 7, "nome": "Romeu e Julieta", "preco": 32_00, "leva": ["farinha", "queijo", "goiabada"]},
	"verde": {"libera": 90, "quadro": 8, "nome": "verde da casa", "preco": 38_00, "leva": ["farinha", "molho", "queijo", "rucula"]},
}
## O cheiro da pizza verde disfarça o da plantação: a Dona Cida esquece um pouco.
const CHEIRO_DA_VERDE := -4.0
const QUADRO_QUEIMADA := 4
const QUADRO_CRUA := 5

## Onde o cliente para na frente do balcão, em quadros do mapa.
const BALCAO: Array[Vector2i] = [Vector2i(18, 15), Vector2i(17, 15), Vector2i(20, 15)]
## A cadeira, por onde se chega nela e para que lado fica a mesa.
const CADEIRAS := [
	[Vector2i(14, 17), Vector2i(14, 16), Jogador.Lado.DIREITA], [Vector2i(16, 17), Vector2i(16, 16), Jogador.Lado.ESQUERDA],
	[Vector2i(19, 17), Vector2i(19, 16), Jogador.Lado.DIREITA], [Vector2i(21, 17), Vector2i(21, 16), Jogador.Lado.ESQUERDA],
	# As da varanda, que aparecem com a obra
	[Vector2i(27, 17), Vector2i(27, 18), Jogador.Lado.DIREITA], [Vector2i(29, 17), Vector2i(29, 18), Jogador.Lado.ESQUERDA],
	[Vector2i(27, 15), Vector2i(27, 16), Jogador.Lado.DIREITA], [Vector2i(29, 15), Vector2i(29, 16), Jogador.Lado.ESQUERDA],
	[Vector2i(27, 13), Vector2i(27, 14), Jogador.Lado.DIREITA], [Vector2i(29, 13), Vector2i(29, 14), Jogador.Lado.ESQUERDA],
	# As do salão novo, quatro em cada nível
	[Vector2i(8, 17), Vector2i(8, 16), Jogador.Lado.DIREITA], [Vector2i(10, 17), Vector2i(10, 16), Jogador.Lado.ESQUERDA],
	[Vector2i(8, 14), Vector2i(8, 15), Jogador.Lado.DIREITA], [Vector2i(10, 14), Vector2i(10, 15), Jogador.Lado.ESQUERDA],
	[Vector2i(3, 17), Vector2i(3, 16), Jogador.Lado.DIREITA], [Vector2i(5, 17), Vector2i(5, 16), Jogador.Lado.ESQUERDA],
	[Vector2i(3, 14), Vector2i(3, 15), Jogador.Lado.DIREITA], [Vector2i(5, 14), Vector2i(5, 15), Jogador.Lado.ESQUERDA],
	[Vector2i(3, 11), Vector2i(3, 12), Jogador.Lado.DIREITA], [Vector2i(5, 11), Vector2i(5, 12), Jogador.Lado.ESQUERDA],
	[Vector2i(8, 11), Vector2i(8, 12), Jogador.Lado.DIREITA], [Vector2i(10, 11), Vector2i(10, 12), Jogador.Lado.ESQUERDA],
]
const CADEIRAS_DO_SALAO := 4
const SALAO := Rect2i(13, 15, 11, 4)
## O que o salão ganha para o lado, com as paredes, em cada nível da obra.
const SALOES: Array[Rect2i] = [Rect2i(6, 11, 7, 9), Rect2i(1, 11, 12, 9), Rect2i(1, 8, 12, 12)]
const COZINHA := Rect2i(17, 11, 7, 4)
## O prédio inteiro, sem as obras.
const DENTRO := Rect2i(12, 9, 13, 11)
const ALCANCE_DO_CADEADO := 70.0
const ALCANCE_DO_POLICIAL := 100.0

# Suspeita, por segundo
const POLICIAL_VE_OS_FUNDOS := 8.0
const CLIENTE_VE_OS_FUNDOS := 1.0
const POLICIAL_PERTO_DE_ILEGAL := 3.0
const ESQUECIMENTO := 0.06
## Quem deve multa fica na lembrança da polícia: a suspeita desce nesta fração da velocidade.
const DEVENDO := 0.5
# Suspeita, de uma vez
const CLIENTE_IRRITADO := 5.0
const POLICIAL_SATISFEITO := -5.0
const POLICIAL_VE_A_ENTREGA := 25.0
# Popularidade, de uma vez
const BEM_SERVIDO := 0.7
const SERVIDO_RAPIDO := 0.3
const BEM_TRATADO := 0.5
const MAL_TRATADO := -1.5
const CLIENTE_PERDIDO := -5.0
const LACRADA := -10.0
## Por hora de porta fechada, no dia em que ele não abre na hora certa. A polícia estranha: o
## negócio está sempre fechado, e o dono não passa aperto.
const ATRASO_NA_FAMA := -2.5
const ATRASO_NA_SUSPEITA := 6.0
## Minutos de porta aberta para o dia contar como trabalhado.
const DIA_TRABALHADO := 60.0
## Todo dia a fama esfria um pouco, até este ponto.
const ESFRIA := -1.5
const FAMA_QUE_FICA := 20.0
## De quanto em quanto a popularidade traz mais um cliente ao mesmo tempo.
const POPULARIDADE_POR_CLIENTE := 25.0
## Segundos de descanso depois que a casa enche ou alguém é servido.
const RESPIRO := 20.0
## Com a casa famosa, o cliente espera menos pelo sossego: esta parte dele, no máximo.
const PRESSA_DA_FAMA := 0.6
## Segundos entre um comprador e outro, enquanto houver pacote para vender. Os
## primeiros vêm logo, para ele aprender.
const ESPERA_DO_COMPRADOR := Vector2(55.0, 95.0)
const PRIMEIROS_COMPRADORES := 12.0
const APRENDENDO := 3

var aberta := false
## Sabores anotados que ainda não foram para o forno, em ordem.
var pedidos: Array[String] = []
## Pizzas no passa-prato, esperando quem leve.
var prontas: Array[String] = []
var jogador: Jogador
var policia: Policia
var disjuntor: Disjuntor
## Onde mais pode ter pizza sendo feita, para acertar_pedidos().
var fornos: Array[Forno] = []
var equipe: Equipe
var porta_da_frente: Porta
var salao_novo := Rect2i()
## Lacrada pela polícia até este minuto do Relogio.
var interditada_ate := 0.0

var _gente: Gente
var _porta_dos_fundos: Porta
var _proximo_cliente := 0.0
var _proximo_comprador := PRIMEIROS_COMPRADORES
var _abri_sozinha := false
var _silencio := 0.0
## Quantos minutos a casa ficou aberta hoje.
var _aberta_hoje := 0.0


func preparar(dono: Jogador, gente: Gente, frente: Porta, fundos: Porta) -> void:
	jogador = dono
	_gente = gente
	porta_da_frente = frente
	_porta_dos_fundos = fundos
	Estado.usou.connect(_por_cadeado)
	Relogio.mudou_hora.connect(_ao_mudar_hora)
	Relogio.novo_dia.connect(_esfriar.unbind(1))


func _esfriar() -> void:
	_aberta_hoje = 0.0
	if Estado.popularidade > FAMA_QUE_FICA:
		Estado.agradar(ESFRIA)


## Os sabores que a casa já sabe fazer.
static func cardapio() -> Array:
	return CARDAPIO.keys().filter(func(s: String) -> bool: return CARDAPIO[s].get("libera", 0) <= Estado.contadores.get("pizza", 0))


## Ingrediente de sabor que ainda não chegou não aparece nas lojas.
static func ja_usa(item: String) -> bool:
	return not Itens.LISTA[item].has("sabor") or Itens.LISTA[item].sabor in cardapio()


## O pedido é um pacote do bunker? Esse se paga em dinheiro sujo.
static func e_especial(pedido: String) -> bool:
	return Itens.LISTA.has(pedido) and Itens.LISTA[pedido].has("venda")


## As cadeiras que já existem: as do começo, as da varanda e as do salão novo.
static func cadeiras_prontas() -> Array:
	return range(CADEIRAS_DO_SALAO) + range(4, 4 + Obras.nivel("varanda") * 2) + range(10, 10 + Obras.nivel("salao") * 4)


static func quantas_cadeiras() -> int:
	return cadeiras_prontas().size()


func no_salao(celula: Vector2i) -> bool:
	return SALAO.has_point(celula) or salao_novo.has_point(celula)


func dentro(celula: Vector2i) -> bool:
	return DENTRO.has_point(celula) or salao_novo.has_point(celula) or Obras.nivel("cozinha") > 0 and Rect2i(16, 5, 9, 4).has_point(celula)


func policial_no_salao() -> bool:
	return policiais().any(func(p: Pessoa) -> bool: return no_salao(Vector2i(p.position / 32.0)))


## Com a receita melhor, a pizza vale mais. Arredonda em 50 centavos.
static func preco_de(sabor: String) -> int:
	return roundi(CARDAPIO[sabor].preco * Obras.fator("receita") / 50.0) * 50


## Segundos até o próximo cliente. A popularidade traz mais gente, e de noite o
## movimento é maior.
func espera_do_cliente() -> float:
	var espera := lerpf(80.0, 30.0, Estado.popularidade / Estado.MAXIMO) * randf_range(0.8, 1.2)
	if Relogio.hora() >= 18.0:
		espera *= 0.75
	return maxf(espera * Obras.fator("fama") * Calendario.espera_do_cliente(), 1.5)


## Quantos clientes para atender ao mesmo tempo. No começo, é um de cada vez.
static func movimento() -> int:
	return 1 + int(Estado.popularidade / POPULARIDADE_POR_CLIENTE)


## Quem ainda vai pedir ou espera a comida.
func para_atender() -> int:
	return clientes().filter(func(p: Pessoa) -> bool: return p.fase != Pessoa.Fase.COMENDO).size()


func policiais() -> Array[Pessoa]:
	return _gente.policiais()


## Os tipos de pacote que ele tem para vender, na estante, na mochila ou nos baús.
func pacotes_a_venda() -> Array:
	return Itens.LISTA.keys().filter(func(item: String) -> bool:
		return e_especial(item) and quantos_pacotes(item) > 0)


func quantos_pacotes(item: String) -> int:
	return Estado.quantos_tem(item, Estado.estante) + Estado.quantos_tem(item) + Estado.quantos_tem(item, Estado.bau) + Estado.quantos_tem(item, Estado.bau_do_bunker)


func tem_pacote() -> bool:
	return not pacotes_a_venda().is_empty()


static func no_horario() -> bool:
	return Relogio.hora() >= ABRE and Relogio.hora() < FECHA


func alternar() -> void:
	if policia.em_batida:
		avisou.emit("Agora não, a polícia está aqui!", 3.0, "policia", "ruim")
	elif interditada():
		avisou.emit("Lacrada pela polícia. Espere liberarem.", 3.0, "policia", "ruim")
	elif aberta:
		fechar("Pizzaria fechada.")
	elif not no_horario():
		avisou.emit("A pizzaria funciona das %dh às %dh." % [ABRE, FECHA], 4.0, "pizza:mucarela", "ruim")
	else:
		aberta = true
		Estado.contar("abrir")
		_proximo_cliente = 5.0
		avisou.emit("Pizzaria aberta!", 3.0, "pizza:mucarela", "bom")
		queue_redraw()


## Ninguém novo entra. Quem já entrou ainda é servido, e quem vinha pela rua desiste.
func fechar(motivo: String) -> void:
	aberta = false
	for p in clientes():
		if p.fase == Pessoa.Fase.INDO_PEDIR:
			p.sair()
	avisou.emit(motivo + (" Falta servir quem já entrou." if para_atender() else ""), 4.0, "pizza:mucarela")
	queue_redraw()


func _ao_mudar_hora(hora: int) -> void:
	queue_redraw()
	if hora == ABRE and not aberta and not interditada():
		avisou.emit("São %dh: já dá para abrir a pizzaria!" % ABRE, 5.0, "pizza:mucarela", "bom")
	elif hora == FECHA - 1 and aberta:
		avisou.emit("Falta uma hora para fechar.", 4.0, "pizza:mucarela")
	if hora > ABRE and hora <= FECHA and atrasada():
		mudar_popularidade(ATRASO_NA_FAMA)
		Estado.suspeitar(ATRASO_NA_SUSPEITA)
		# De hora em hora cansa: avisa na primeira e, depois, de três em três
		if (hora - ABRE) % 3 == 1:
			avisou.emit("%dh, e a pizzaria não abriu!\nA fama cai, e a polícia estranha." % hora, 5.0, "pizza:mucarela", "ruim")


## Era para estar aberta, e ele não abriu hoje. No primeiro dia, preso ou com a casa lacrada
## não conta.
func atrasada() -> bool:
	return not aberta and _aberta_hoje < DIA_TRABALHADO and Relogio.hora() >= ABRE and Relogio.dia() > 1 and not interditada() and not Prisao.preso() and not policia.em_batida


func interditada() -> bool:
	return interditada_ate > 0.0


func interditar(minutos: float) -> void:
	interditada_ate = Relogio.minutos + minutos
	Estado.agradar(LACRADA)
	queue_redraw()


## Todo mundo para fora, e a pizzaria fecha.
func esvaziar() -> void:
	aberta = false
	for p in clientes():
		p.sair()
	pedidos.clear()
	prontas.clear()
	# A entrega por telefone continua valendo
	if Entregas.tem():
		acertar_pedidos(Estado.entrega.sabor)
	queue_redraw()


func _por_cadeado(item: String) -> void:
	if item != "cadeado" or _porta_dos_fundos.aberta or _porta_dos_fundos.trancada:
		return
	if jogador.position.distance_to(_porta_dos_fundos.position) < ALCANCE_DO_CADEADO:
		Estado.gastar(item)
		_porta_dos_fundos.trancada = true
		Som.tocar("cadeado")
		Estado.resposta = "Fundos trancados!"


## O primeiro ingrediente que falta para esse sabor, ou vazio. Vale o que está na
## despensa e o que ele leva na mochila. A que já está montada na geladeira não gasta nada.
func falta_para(sabor: String) -> String:
	if sabor in Estado.montadas:
		return ""
	for item: String in CARDAPIO[sabor].leva:
		if not Estado.tem(item, Estado.despensa) and not Estado.tem(item):
			return item
	return ""


## Primeiro a pizza já montada, depois o que tem na despensa e por último na mochila.
func gastar_ingredientes(sabor: String) -> void:
	if sabor in Estado.montadas:
		Estado.montadas.erase(sabor)
		return
	for item: String in CARDAPIO[sabor].leva:
		if not Estado.gastar(item, Estado.despensa):
			Estado.gastar(item)


func clientes() -> Array[Pessoa]:
	return _gente.pessoas().filter(func(p: Pessoa) -> bool: return p.cadeira >= 0)


func _physics_process(delta: float) -> void:
	if _gente == null:
		return
	if interditada() and Relogio.minutos >= interditada_ate:
		interditada_ate = 0.0
		queue_redraw()
		avisou.emit("A polícia liberou a pizzaria.", 4.0, "policia", "bom")
	if aberta and not no_horario():
		fechar("Deu %dh: fim de expediente." % FECHA)
	if aberta:
		_aberta_hoje += delta * Relogio.MINUTOS_POR_SEGUNDO
	_esperar_comprador(delta)
	_proximo_cliente -= delta
	if aberta and _proximo_cliente <= 0.0 and _pode_chegar() and not sem_luz():
		if para_atender() < movimento():
			_proximo_cliente = espera_do_cliente()
			if chamar_cliente():
				Relogio.aconteceu()
		else:
			_proximo_cliente = RESPIRO
	_cuidar_da_porta()
	_vigiar(delta)


## Caiu o disjuntor. Freguês novo não entra no escuro; comprador, sim.
func sem_luz() -> bool:
	return disjuntor != null and not disjuntor.ligado


func _pode_chegar() -> bool:
	return Relogio.calma <= Relogio.SOSSEGO * PRESSA_DA_FAMA * Estado.popularidade / Estado.MAXIMO


## Quem vem pelo produto tem o relógio dele, separado do dos clientes da pizza: com a casa
## aberta e pacote para vender, ele sempre aparece.
func _esperar_comprador(delta: float) -> void:
	if not aberta or not Estado.no_esquema or not tem_pacote() or clientes().any(func(p: Pessoa) -> bool: return p.suspeito):
		return
	_proximo_comprador -= delta
	if _proximo_comprador <= 0.0 and _pode_chegar() and chamar_cliente(true):
		_proximo_comprador = PRIMEIROS_COMPRADORES if Estado.contadores.get("especial", 0) < APRENDENDO else randf_range(ESPERA_DO_COMPRADOR.x, ESPERA_DO_COMPRADOR.y) * Rival.na_espera()
		Relogio.aconteceu()


## Reserva um lugar no balcão e uma cadeira. Devolve quem vem, ou null. O comprador só vem
## se houver pacote, e um de cada vez.
func chamar_cliente(comprador := false) -> Pessoa:
	var atuais := clientes()
	var no_balcao := range(BALCAO.size()).filter(func(i: int) -> bool: return not atuais.any(func(p: Pessoa) -> bool: return p.balcao == i))
	var cadeiras := cadeiras_prontas().filter(func(i: int) -> bool: return not atuais.any(func(p: Pessoa) -> bool: return p.cadeira == i))
	if no_balcao.is_empty() or cadeiras.is_empty():
		return null
	var quem: Pessoa
	if comprador and tem_pacote() and not atuais.any(func(p: Pessoa) -> bool: return p.suspeito):
		quem = _gente.criar_suspeito()
	else:
		quem = _gente.quem_quer_pizza()
	if quem:
		quem.virar_cliente(no_balcao[0], cadeiras.pick_random())
	return quem


## O que esse cliente vai pedir: um sabor ou, para o suspeito, um tipo de pacote. Vazio
## quando o suspeito chegou tarde e não sobrou nada.
func sortear_vontade(cliente: Pessoa) -> String:
	if cliente.suspeito:
		return pacotes_a_venda().pick_random() if tem_pacote() else ""
	# De preferência, algo que ainda dá para fazer
	return sabores_possiveis().pick_random()


## Do cardápio, o que os ingredientes permitem. Se não der nenhum, todos.
func sabores_possiveis() -> Array:
	var da := cardapio().filter(func(s: String) -> bool: return falta_para(s) == "")
	return da if da else cardapio()


func anotar(cliente: Pessoa) -> void:
	Estado.contar("anotar")
	if cliente.vontade == "":
		cliente.vontade = sortear_vontade(cliente)
	cliente.pedido = cliente.vontade
	if e_especial(cliente.pedido):
		avisou.emit("Ele espera na mesa:\n%d × %s" % [cliente.quantos, Itens.LISTA[cliente.pedido].nome], 5.0, cliente.pedido, "sujo")
		return
	pedidos.append(cliente.pedido)
	avisou.emit("Uma de %s!" % CARDAPIO[cliente.pedido].nome, 5.0, "pizza:" + cliente.pedido, "", CARDAPIO[cliente.pedido].leva)


## O primeiro pedido que os ingredientes permitem, ou -1.
func qual_da_para_fazer() -> int:
	return pedidos.find_custom(func(s: String) -> bool: return falta_para(s) == "")


## Tira da geladeira o que o próximo pedido leva. Devolve o sabor.
func separar_ingredientes() -> String:
	var sabor: String = pedidos.pop_at(qual_da_para_fazer())
	gastar_ingredientes(sabor)
	return sabor


## A pizza crua sai da mão e fica montada na geladeira. Se ainda esperam por ela, volta
## para a lista.
func guardar_crua() -> void:
	var sabor := jogador.ingredientes
	jogador.ingredientes = ""
	Estado.montadas.append(sabor)
	acertar_pedidos(sabor)


## Um forno vazio, ou null.
func forno_livre() -> Forno:
	for f in fornos:
		if f.ligado and f.sabor == "" and not f.quebrado():
			return f
	return null


## O cliente recebeu o pedido e paga na hora. Rapidez vai de 0 a 1: ser rápido dá
## gorjeta, ser simpático dá mais, e quem foi maltratado não deixa nada. Devolve quanto
## entrou.
func cobrar(cliente: Pessoa, rapidez: float) -> int:
	if e_especial(cliente.pedido):
		var venda: int = cliente.preco_combinado if cliente.preco_combinado else Estado.preco_do_pacote(cliente.pedido) * cliente.quantos
		Estado.ganhar(venda, true)
		Estado.respeitar(cliente.quantos)
		Estado.contar("especial", cliente.quantos)
		avisou.emit("+%s em dinheiro sujo" % Estado.em_reais(venda), 3.0, "sujo", "sujo")
		return venda
	var preco := preco_de(cliente.pedido) + (BEBIDA if Obras.nivel("geladeira2") else 0)
	var parte := (0.1 if rapidez > 0.5 else 0.0) + (0.1 if cliente.humor > 0 else 0.0) + (Fregues.GORJETA if Fregues.nivel(cliente.aparencia()) >= Fregues.Nivel.FREGUES else 0.0)
	var gorjeta := roundi(preco * parte) if cliente.humor >= 0 else 0
	Estado.ganhar(preco + gorjeta, false, "Pizza de %s" % CARDAPIO[cliente.pedido].nome)
	var ficou := registrar_venda(cliente.pedido, preco)
	Estado.contar("entregar")
	_lembrar(cliente, Fregues.MAL_TRATADO if cliente.humor < 0 else Fregues.MUITO_BEM_SERVIDO if cliente.humor > 0 and rapidez > 0.5 else Fregues.BEM_SERVIDO)
	_proximo_cliente = maxf(_proximo_cliente, RESPIRO)
	mudar_popularidade(MAL_TRATADO if cliente.humor < 0 else BEM_SERVIDO + BEM_TRATADO * cliente.humor + (SERVIDO_RAPIDO if rapidez > 0.5 else 0.0))
	if cliente.policial:
		Estado.suspeitar(POLICIAL_SATISFEITO)
	avisar_venda(preco + gorjeta, gorjeta > 0, ficou)
	return preco + gorjeta


## Quanto entrou e, com dívida, quem já levou uma parte.
func avisar_venda(valor: int, com_gorjeta: bool, ficou: String) -> void:
	avisou.emit("+%s%s%s" % [Estado.em_reais(valor), " com gorjeta" if com_gorjeta else "", ficou], 5.0 if ficou else 3.0, "limpo", "bom")


## Cada pizza explica um pouco mais do que ela mesma: tem a bebida, a gorjeta, o troco...
const NO_CAIXA := 1.5


## Uma pizza a mais vendida, no balcão ou por telefone. Metade paga as dívidas: primeiro o
## aluguel atrasado, depois a multa da delegacia. Devolve o que contar disso para o jogador.
func registrar_venda(sabor: String, preco: int) -> String:
	var do_aluguel := _descontar_divida(preco / 2)
	var da_multa := _descontar_multa(preco / 2 - do_aluguel)
	# O que entra de verdade ajuda a explicar o que sai da máquina de lavar
	Estado.espaco_no_caixa += roundi(preco * NO_CAIXA * Obras.fator("contador"))
	Estado.contar("pizza")
	if sabor == "verde":
		Estado.bisbilhotar(CHEIRO_DA_VERDE)
	for novo: String in CARDAPIO:
		if CARDAPIO[novo].get("libera", -1) == Estado.contadores.pizza:
			avisou.emit("Sabor novo no cardápio: %s!%s" % [CARDAPIO[novo].nome, "\nOs ingredientes estão no Feirão, em Cozinha." if falta_para(novo) else ""], 6.0, "pizza:" + novo, "bom", CARDAPIO[novo].leva)
	return ("\n%s foram para a dívida." % Estado.em_reais(do_aluguel) if do_aluguel else "") + ("\nA delegacia ficou com %s da multa." % Estado.em_reais(da_multa) if da_multa else "")


## O morador guarda como foi tratado.
func _lembrar(cliente: Pessoa, quanto: int) -> void:
	if cliente.policial or cliente.suspeito:
		return
	var quem := cliente.aparencia()
	match Fregues.lembrar(quem, quanto):
		Fregues.Nivel.FREGUES:
			avisou.emit("%s virou freguês da casa!" % Falas.NOMES[quem], 4.0, "gente:%d" % quem, "bom")
		Fregues.Nivel.AMIGO:
			avisou.emit("%s é amigo da casa:\nnão conta nada do que vê nos fundos." % Falas.NOMES[quem], 5.0, "gente:%d" % quem, "bom")


## Aluguel atrasado e fiado do mercadinho: vai uma parte de cada pizza.
func _descontar_divida(ate: int) -> int:
	var parte := mini(Estado.divida, ate)
	if parte <= 0 or not Estado.pagar(parte, false, "Dívida"):
		return 0
	Estado.divida -= parte
	if Estado.divida == 0:
		avisou.emit("Dívida paga!", 4.0, "limpo", "bom")
	return parte


func _descontar_multa(ate: int) -> int:
	var parte := mini(Estado.multa, ate)
	if parte <= 0 or not Estado.pagar(parte, false, "Multa da delegacia"):
		return 0
	Estado.multa -= parte
	if Estado.multa == 0:
		avisou.emit("Multa da delegacia quitada!", 4.0, "limpo", "bom")
	return parte


## Entrega os pacotes, no balcão ou na mesa. Se tiver policial no salão, ele repara.
func entregar_especial(cliente: Pessoa) -> void:
	for i in cliente.quantos:
		Estado.gastar(cliente.pedido)
	Estado.vendeu_escondido(cliente.quantos)
	if policial_no_salao():
		Estado.suspeitar(POLICIAL_VE_A_ENTREGA)
		avisou.emit("O policial viu a entrega!", 4.0, "policia", "ruim")


## Do bunker, dá para ouvir que chegou alguém.
func tocar_campainha() -> void:
	Som.tocar("campainha")
	if Bunker.fica_em(jogador.position):
		avisou.emit("Ding! Cliente no balcão.", 3.0, "cliente")


## Conta para o jogador quando passa a vir mais ou menos gente.
func mudar_popularidade(quanto: float) -> void:
	var antes := movimento()
	Estado.agradar(quanto)
	if movimento() > antes:
		avisou.emit("A pizzaria está mais conhecida: vem mais gente!", 4.0, "cliente", "bom")
	elif movimento() < antes:
		avisou.emit("A fama caiu: vai vir menos gente.", 4.0, "cliente", "ruim")


## Cansou de esperar: sai falando mal, e isso chama atenção.
func perder_cliente(cliente: Pessoa) -> void:
	var pedido := cliente.pedido
	Estado.suspeitar(CLIENTE_IRRITADO)
	if not cliente.suspeito:
		mudar_popularidade(CLIENTE_PERDIDO)
		_lembrar(cliente, Fregues.NAO_FOI_SERVIDO)
	cliente.falar(Falas.DESISTIU.pick_random(), 3.5)
	cliente.estrela(-1)
	avisou.emit("O comprador cansou de esperar e foi embora!" if cliente.suspeito else "Um cliente cansou de esperar!", 3.0, "cliente", "ruim")
	cliente.sair()
	if CARDAPIO.has(pedido):
		acertar_pedidos(pedido)


## Quantos esperam esse sabor, na mesa e no telefone.
func esperando(sabor: String) -> int:
	return clientes().filter(func(p: Pessoa) -> bool: return p.pedido == sabor and p.fase in [Pessoa.Fase.INDO_SENTAR, Pessoa.Fase.ESPERANDO]).size() + int(Estado.entrega.get("sabor", "") == sabor)


## Quantas desse sabor já saíram da geladeira: na mão de alguém, no forno ou no balcão.
func em_preparo(sabor: String) -> int:
	return prontas.count(sabor) + int(jogador.carregando == sabor) + int(jogador.ingredientes == sabor) \
		+ fornos.filter(func(f: Forno) -> bool: return f.sabor == sabor and not f.queimada()).size() + (equipe.na_mao(sabor) if equipe else 0)


## Alguém desistiu ou uma pizza se perdeu: na lista fica só o que ainda falta fazer.
func acertar_pedidos(sabor: String) -> void:
	var falta := maxi(esperando(sabor) - em_preparo(sabor), 0)
	while pedidos.count(sabor) > falta:
		pedidos.remove_at(pedidos.rfind(sabor))
	while pedidos.count(sabor) < falta:
		pedidos.push_front(sabor)


## Alguém na mesa ou no telefone ainda espera esse sabor?
func alguem_espera(sabor: String) -> bool:
	return Estado.entrega.get("sabor", "") == sabor or alguem_na_mesa(sabor)


func alguem_na_mesa(sabor: String) -> bool:
	return clientes().any(func(p: Pessoa) -> bool: return p.pedido == sabor and p.fase in [Pessoa.Fase.INDO_SENTAR, Pessoa.Fase.ESPERANDO])


## Cliente abre a porta para passar e fecha depois. Se foi o jogador que abriu, fica.
func _cuidar_da_porta() -> void:
	var perto := _gente.pessoas().any(func(p: Pessoa) -> bool:
		return (p.cadeira >= 0 or p.descanso > 0.0 or p.fase in [Pessoa.Fase.INVESTIGANDO, Pessoa.Fase.BATIDA, Pessoa.Fase.VISITA, Pessoa.Fase.TRABALHANDO, Pessoa.Fase.INDO_EMBORA]) and p.position.distance_squared_to(porta_da_frente.position) < 2000.0)
	if perto and not porta_da_frente.aberta:
		porta_da_frente.interagir()
		_abri_sozinha = true
	elif not perto and _abri_sozinha:
		if porta_da_frente.aberta:
			porta_da_frente.interagir()
		_abri_sozinha = porta_da_frente.aberta


## Ver os fundos abertos levanta suspeita? Quem é do esquema já sabe o que tem lá, e amigo
## da casa não conta nada.
static func estranha_os_fundos(p: Pessoa) -> bool:
	if p.policial:
		return true
	return not p.suspeito and p.aparencia() not in [Gente.SUSPEITO, Gente.ZE, Gente.MADRINHA] and Fregues.nivel(p.aparencia()) < Fregues.Nivel.AMIGO


func _vigiar(delta: float) -> void:
	if policia.em_batida:
		return
	var sobe := 0.0
	var motivo := ""
	var com_ilegal := Estado.carrega_ilegal()
	for p in _gente.pessoas():
		# Funcionário também vê, mas cobra de outro jeito (ver equipe.gd)
		if p.fase == Pessoa.Fase.TRABALHANDO or p.aparencia() in Equipe.APARENCIA.values():
			continue
		var onde := Vector2i(p.position / 32.0)
		if _porta_dos_fundos.aberta and (no_salao(onde) or COZINHA.has_point(onde)) and estranha_os_fundos(p):
			sobe += POLICIAL_VE_OS_FUNDOS if p.policial else CLIENTE_VE_OS_FUNDOS
			if p.fase == Pessoa.Fase.INVESTIGANDO:
				policia.viu_os_fundos = true
			motivo = "O policial está vendo os fundos!" if p.policial else motivo if motivo else "Tem cliente olhando para os fundos!"
		if p.policial and com_ilegal and p.position.distance_to(jogador.position) < ALCANCE_DO_POLICIAL:
			sobe += POLICIAL_PERTO_DE_ILEGAL * (0.5 if Policia.disfarcado() else 1.0)
			motivo = motivo if motivo else "Policial perto, e você com coisa ilegal!"
	Estado.suspeitar((sobe if sobe > 0.0 else -ESQUECIMENTO * Casa.esquecimento() * (DEVENDO if Estado.multa > 0 else 1.0)) * delta)
	_silencio -= delta
	if motivo and _silencio <= 0.0:
		_silencio = 5.0
		avisou.emit(motivo, 3.0, "policia", "ruim")


## A plaquinha na fachada.
func _draw() -> void:
	var placa := Rect2(21 * 32 + 6, 19 * 32 + 8, 52, 15)
	draw_rect(placa.grow(1.5), Color("#14151b"))
	draw_rect(placa, Color("#2f8f4a") if aberta else Color("#a8322a"))
	draw_string(ThemeDB.fallback_font, placa.position + Vector2(0, 11), "ABERTO" if aberta else "LACRADO" if interditada() else "FECHADO" if no_horario() else "ABRE %dH" % ABRE, HORIZONTAL_ALIGNMENT_CENTER, placa.size.x, 10, Color("#f4f1e6"))
