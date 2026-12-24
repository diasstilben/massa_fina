class_name Pizzaria
extends Node2D
## O atendimento: abre e fecha, chama clientes, guarda os pedidos e cobra.
## Também cuida do que levanta suspeita lá dentro.

## Mesmos dados de Avisos.avisar().
signal avisou(texto: String, tempo: float, icone: String, tom: String, fileira: Array)

const CARDAPIO := {
	"mucarela": {"quadro": 0, "nome": "muçarela", "preco": 35_00, "leva": ["farinha", "molho", "queijo", "manjericao"]},
	"calabresa": {"quadro": 1, "nome": "calabresa", "preco": 38_00, "leva": ["farinha", "molho", "queijo", "calabresa"]},
	"portuguesa": {"quadro": 2, "nome": "portuguesa", "preco": 42_00, "leva": ["farinha", "molho", "queijo", "presunto"]},
	"frango": {"quadro": 3, "nome": "frango com catupiry", "preco": 45_00, "leva": ["farinha", "molho", "queijo", "frango"]},
}
const QUADRO_QUEIMADA := 4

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
]
const CADEIRAS_DO_SALAO := 4
const SALAO := Rect2i(13, 15, 11, 4)
const COZINHA := Rect2i(17, 11, 7, 4)
const ALCANCE_DO_CADEADO := 70.0
const ALCANCE_DO_POLICIAL := 100.0

# Suspeita, por segundo
const POLICIAL_VE_OS_FUNDOS := 8.0
const CLIENTE_VE_OS_FUNDOS := 1.0
const POLICIAL_PERTO_DE_ILEGAL := 3.0
const ESQUECIMENTO := 0.1
# Suspeita, de uma vez
const CLIENTE_IRRITADO := 2.0
const POLICIAL_SATISFEITO := -5.0
const POLICIAL_VE_A_ENTREGA := 25.0

var aberta := false
## Sabores anotados que ainda não foram para o forno, em ordem.
var pedidos: Array[String] = []
var jogador: Jogador
var policia: Policia
var porta_da_frente: Porta
var atendidos := 0
## De cada cliente, quando há pacote para vender.
var chance_especial := 0.3
## Lacrada pela polícia até este minuto do Relogio.
var interditada_ate := 0.0

var _gente: Gente
var _porta_dos_fundos: Porta
var _proximo_cliente := 0.0
var _abri_sozinha := false
var _silencio := 0.0


func preparar(dono: Jogador, gente: Gente, frente: Porta, fundos: Porta) -> void:
	jogador = dono
	_gente = gente
	porta_da_frente = frente
	_porta_dos_fundos = fundos
	Estado.usou.connect(_por_cadeado)


## O pedido é um pacote do bunker? Esse se paga em dinheiro sujo.
static func e_especial(pedido: String) -> bool:
	return Itens.LISTA.has(pedido) and Itens.LISTA[pedido].has("venda")


static func quantas_cadeiras() -> int:
	return CADEIRAS_DO_SALAO + Obras.nivel("varanda") * 2


## Com a receita melhor, a pizza vale mais. Arredonda em 50 centavos.
static func preco_de(sabor: String) -> int:
	return roundi(CARDAPIO[sabor].preco * Obras.fator("receita") / 50.0) * 50


## Segundos até o próximo cliente. De noite o movimento é maior.
func espera_do_cliente() -> float:
	var espera := randf_range(8.0, 14.0) if Relogio.hora() >= 18.0 else randf_range(14.0, 24.0)
	return maxf(espera * Obras.fator("fama"), 1.5)


func policiais() -> Array[Pessoa]:
	return _gente.policiais()


## Os tipos de pacote que ele tem para vender, na estante ou na mochila.
func _pacotes_a_venda() -> Array:
	return Itens.LISTA.keys().filter(func(item: String) -> bool:
		return e_especial(item) and (Estado.tem(item, Estado.estante) or Estado.tem(item)))


func tem_pacote() -> bool:
	return not _pacotes_a_venda().is_empty()


func alternar() -> void:
	if policia.em_batida:
		avisou.emit("Agora não, a polícia está aqui!", 3.0, "policia", "ruim")
		return
	if interditada():
		avisou.emit("Lacrada pela polícia. Espere liberarem.", 3.0, "policia", "ruim")
		return
	aberta = not aberta
	if aberta:
		Estado.contar("abrir")
	_proximo_cliente = 2.0
	avisou.emit("Pizzaria aberta!" if aberta else "Pizzaria fechada. Falta servir quem já entrou." if clientes() else "Pizzaria fechada.", 3.0, "pizza:mucarela", "bom" if aberta else "")
	queue_redraw()


func interditada() -> bool:
	return interditada_ate > 0.0


func interditar(minutos: float) -> void:
	interditada_ate = Relogio.minutos + minutos
	queue_redraw()


## Todo mundo para fora, e a pizzaria fecha.
func esvaziar() -> void:
	aberta = false
	for p in clientes():
		p.sair()
	pedidos.clear()
	queue_redraw()


func _por_cadeado(item: String) -> void:
	if item != "cadeado" or _porta_dos_fundos.aberta or _porta_dos_fundos.trancada:
		return
	if jogador.position.distance_to(_porta_dos_fundos.position) < ALCANCE_DO_CADEADO:
		Estado.gastar(item)
		_porta_dos_fundos.trancada = true
		Estado.resposta = "Fundos trancados!"


## O primeiro ingrediente que falta para esse sabor, ou vazio.
func falta_para(sabor: String) -> String:
	for item: String in CARDAPIO[sabor].leva:
		if not Estado.tem(item, Estado.despensa):
			return item
	return ""


func gastar_ingredientes(sabor: String) -> void:
	for item: String in CARDAPIO[sabor].leva:
		Estado.gastar(item, Estado.despensa)


func clientes() -> Array[Pessoa]:
	return _gente.pessoas().filter(func(p: Pessoa) -> bool: return p.cadeira >= 0)


func _physics_process(delta: float) -> void:
	if _gente == null:
		return
	if interditada() and Relogio.minutos >= interditada_ate:
		interditada_ate = 0.0
		queue_redraw()
		avisou.emit("A polícia liberou a pizzaria.", 4.0, "policia", "bom")
	_proximo_cliente -= delta
	if aberta and _proximo_cliente <= 0.0:
		_proximo_cliente = espera_do_cliente()
		chamar_cliente()
	_cuidar_da_porta()
	_vigiar(delta)


## Reserva um lugar no balcão e uma cadeira. Devolve quem vem, ou null.
func chamar_cliente() -> Pessoa:
	var atuais := clientes()
	var no_balcao := range(BALCAO.size()).filter(func(i: int) -> bool: return not atuais.any(func(p: Pessoa) -> bool: return p.balcao == i))
	var cadeiras := range(quantas_cadeiras()).filter(func(i: int) -> bool: return not atuais.any(func(p: Pessoa) -> bool: return p.cadeira == i))
	var quem := _gente.quem_quer_pizza()
	if quem == null or no_balcao.is_empty() or cadeiras.is_empty():
		return null
	quem.virar_cliente(no_balcao[0], cadeiras.pick_random())
	return quem


func anotar(cliente: Pessoa) -> void:
	Estado.contar("anotar")
	var pacotes := _pacotes_a_venda()
	if not cliente.policial and pacotes and randf() < chance_especial:
		cliente.pedido = pacotes.pick_random()
		avisou.emit("\"Me vê a especial da casa...\"\n%s" % Itens.LISTA[cliente.pedido].nome, 5.0, cliente.pedido, "sujo")
		return
	# De preferência, algo que ainda dá para fazer
	var da := CARDAPIO.keys().filter(func(s: String) -> bool: return falta_para(s) == "")
	cliente.pedido = (da if da else CARDAPIO.keys()).pick_random()
	pedidos.append(cliente.pedido)
	avisou.emit("Uma de %s!" % CARDAPIO[cliente.pedido].nome, 5.0, "pizza:" + cliente.pedido, "", CARDAPIO[cliente.pedido].leva)


## O cliente recebeu o pedido e paga na hora. Rapidez vai de 0 a 1, e quem foi
## atendido rápido dá gorjeta. Devolve quanto entrou.
func cobrar(cliente: Pessoa, rapidez: float) -> int:
	if e_especial(cliente.pedido):
		var venda: int = Itens.LISTA[cliente.pedido].venda
		Estado.ganhar(venda, true)
		Estado.contar("especial")
		avisou.emit("+%s em dinheiro sujo" % Estado.em_reais(venda), 3.0, "sujo", "sujo")
		return venda
	var preco := preco_de(cliente.pedido)
	var gorjeta := roundi(preco * 0.1) if rapidez > 0.5 else 0
	Estado.ganhar(preco + gorjeta, false, "Pizza de %s" % CARDAPIO[cliente.pedido].nome)
	# O que entra de verdade ajuda a explicar o que sai da máquina de lavar
	Estado.espaco_no_caixa += roundi(preco * Obras.fator("contador"))
	atendidos += 1
	Estado.contar("entregar")
	Estado.contar("pizza")
	if cliente.policial:
		Estado.suspeitar(POLICIAL_SATISFEITO)
	avisou.emit("+%s%s" % [Estado.em_reais(preco + gorjeta), " com gorjeta" if gorjeta else ""], 3.0, "limpo", "bom")
	return preco + gorjeta


## Entrega o pacote na mesa. Se tiver policial no salão, ele repara.
func entregar_especial(cliente: Pessoa) -> void:
	Estado.gastar(cliente.pedido)
	for p in _gente.policiais():
		if SALAO.has_point(Vector2i(p.position / 32.0)):
			Estado.suspeitar(POLICIAL_VE_A_ENTREGA)
			avisou.emit("O policial viu a entrega!", 4.0, "policia", "ruim")
			return


## Do bunker, dá para ouvir que chegou alguém.
func tocar_campainha() -> void:
	if Bunker.fica_em(jogador.position):
		avisou.emit("Ding! Cliente no balcão.", 3.0, "cliente")


## Cansou de esperar.
func perder_cliente(cliente: Pessoa) -> void:
	pedidos.erase(cliente.pedido)
	Estado.suspeitar(CLIENTE_IRRITADO)
	avisou.emit("Um cliente cansou de esperar!", 3.0, "cliente", "ruim")
	cliente.sair()


## Alguém na mesa ainda espera esse sabor?
func alguem_espera(sabor: String) -> bool:
	return clientes().any(func(p: Pessoa) -> bool: return p.pedido == sabor and p.fase in [Pessoa.Fase.INDO_SENTAR, Pessoa.Fase.ESPERANDO])


## Cliente abre a porta para passar e fecha depois. Se foi o jogador que abriu, fica.
func _cuidar_da_porta() -> void:
	var perto := _gente.pessoas().any(func(p: Pessoa) -> bool:
		return (p.cadeira >= 0 or p.descanso > 0.0 or p.fase in [Pessoa.Fase.INVESTIGANDO, Pessoa.Fase.BATIDA]) and p.position.distance_squared_to(porta_da_frente.position) < 2000.0)
	if perto and not porta_da_frente.aberta:
		porta_da_frente.interagir()
		_abri_sozinha = true
	elif not perto and _abri_sozinha:
		if porta_da_frente.aberta:
			porta_da_frente.interagir()
		_abri_sozinha = porta_da_frente.aberta


func _vigiar(delta: float) -> void:
	if policia.em_batida:
		return
	var sobe := 0.0
	var motivo := ""
	var com_ilegal := Estado.carrega_ilegal()
	for p in _gente.pessoas():
		var onde := Vector2i(p.position / 32.0)
		if _porta_dos_fundos.aberta and (SALAO.has_point(onde) or COZINHA.has_point(onde)):
			sobe += POLICIAL_VE_OS_FUNDOS if p.policial else CLIENTE_VE_OS_FUNDOS
			motivo = "O policial está vendo os fundos!" if p.policial else motivo if motivo else "Tem cliente olhando para os fundos!"
		if p.policial and com_ilegal and p.position.distance_to(jogador.position) < ALCANCE_DO_POLICIAL:
			sobe += POLICIAL_PERTO_DE_ILEGAL
			motivo = motivo if motivo else "Policial perto, e você com coisa ilegal!"
	Estado.suspeitar((sobe if sobe > 0.0 else -ESQUECIMENTO) * delta)
	_silencio -= delta
	if motivo and _silencio <= 0.0:
		_silencio = 5.0
		avisou.emit(motivo, 3.0, "policia", "ruim")


## A plaquinha na fachada.
func _draw() -> void:
	var placa := Rect2(21 * 32 + 6, 19 * 32 + 8, 52, 15)
	draw_rect(placa.grow(1.5), Color("#14151b"))
	draw_rect(placa, Color("#2f8f4a") if aberta else Color("#a8322a"))
	draw_string(ThemeDB.fallback_font, placa.position + Vector2(0, 11), "ABERTO" if aberta else "LACRADO" if interditada() else "FECHADO", HORIZONTAL_ALIGNMENT_CENTER, placa.size.x, 10, Color("#f4f1e6"))
