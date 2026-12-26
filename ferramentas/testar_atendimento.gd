extends SceneTree
# Testa a pizzaria funcionando: clientes, forno, pagamento, policia e suspeita. Sem janela.

const T := 32
var falhas := 0
var j: Node2D
var cena: Node2D
var piz: Node2D
var gente: Node2D
var forno: Node2D
var est: Node


func _initialize() -> void:
	seed(7)
	_rodar()


## Se algo travar, encerra em vez de esperar para sempre.
func _process(_delta: float) -> bool:
	if Time.get_ticks_msec() > 50000:
		print("FALHA tempo esgotado")
		quit(99)
	return false


func _conferir(nome: String, certo: bool, info: Variant = "") -> void:
	print("%s %s %s" % ["OK   " if certo else "FALHA", nome, info])
	if not certo:
		falhas += 1


func _quadros(n: int) -> void:
	for i in n:
		await physics_frame


func _apertar_e() -> void:
	for apertada in [true, false]:
		var ev := InputEventKey.new()
		ev.physical_keycode = KEY_E
		ev.keycode = KEY_E
		ev.pressed = apertada
		Input.parse_input_event(ev)
		await _quadros(3)


func _ir(x: float, y: float) -> void:
	j.position = Vector2(x, y) * T
	await _quadros(4)


## Espera ate a condicao, no maximo tantos segundos de jogo.
func _ate(condicao: Callable, segundos: float) -> bool:
	for i in int(segundos * 60):
		if condicao.call():
			return true
		await physics_frame
	return false


func _dica() -> String:
	return j.get_node("Dica").text if j.get_node("Dica").visible else ""


func _cliente(policial: bool) -> Node2D:
	for p in gente.pessoas():
		p.descanso = 0.0 if p.policial == policial else 999.0
	var c: Node2D = piz.chamar_cliente()
	# Os outros voltam ao normal; descanso so conta para quem ja comeu
	for p in gente.pessoas():
		p.descanso = 0.0
	# Comeca na calcada em frente, para o teste nao esperar a caminhada inteira
	c.position = Vector2(24.5, 20.5) * T
	c.ir_para(piz.BALCAO[c.balcao])
	return c


## Do pedido anotado ate a pizza no forno: geladeira e depois forno.
func _montar_e_assar() -> void:
	await _ir(23.5, 12.7)
	await _apertar_e()
	await _ir(20.2, 12.7)
	await _apertar_e()


func _rodar() -> void:
	cena = load("res://cenas/cidade.tscn").instantiate()
	root.add_child(cena)
	cena.get_node("Metas").process_mode = Node.PROCESS_MODE_DISABLED
	root.get_node("Estado").no_esquema = true
	j = cena.get_node("Jogador")
	piz = cena.get_node("Pizzaria")
	gente = cena.get_node("Gente")
	forno = cena.get_node("Forno")
	est = root.get_node("Estado")
	var frente: Node2D = cena.get_node("Portas/PortaDaPizzaria")
	var fundos: Node2D = cena.get_node("Portas/PortaDosFundos")
	# A Dona Cida tem os testes dela
	cena.get_node("DonaCida").process_mode = Node.PROCESS_MODE_DISABLED
	await _quadros(5)
	# Ao meio-dia a pizzaria pode abrir
	root.get_node("Relogio").minutos = 12 * 60.0

	# --- gente na rua ---
	var policiais: int = gente.pessoas().filter(func(p: Node) -> bool: return p.policial).size()
	_conferir("rua com gente e policia", gente.pessoas().size() in [12, 13] and policiais == 2, gente.pessoas().size())
	var antes := {}
	for p in gente.pessoas():
		antes[p] = p.position
	var em_parede := 0
	for i in 40:
		await _quadros(15)
		for p in gente.pessoas():
			if gente._mapa.is_point_solid(Vector2i(p.position / T)):
				em_parede += 1
	var andaram: int = gente.pessoas().filter(func(p: Node) -> bool: return antes.has(p) and p.position.distance_to(antes[p]) > 20).size()
	_conferir("as pessoas andam", andaram >= 8, andaram)
	_conferir("ninguem atravessa parede", em_parede == 0, em_parede)
	_conferir("fechada, ninguem entra", piz.clientes().is_empty())

	# --- atendimento completo ---
	await _ir(19.5, 13.9)
	_conferir("caixa oferece abrir", _dica() == "E: abrir a pizzaria", _dica())
	await _apertar_e()
	_conferir("pizzaria aberta", piz.aberta)
	root.get_node("Relogio").calma = 0.0
	_conferir("cliente vem sozinho", await _ate(func() -> bool: return piz.clientes().size() > 0, 5))
	for c in piz.clientes():
		c.sair()
	piz._proximo_cliente = 9999.0
	var c := _cliente(false)
	_conferir("cliente chega ao balcao", await _ate(func() -> bool: return c.fase == 2, 30), c.position / T)
	await _ir(c.position.x / T, 13.9)
	_conferir("da para anotar por cima do balcao", _dica() == "E: atender", _dica())
	c.atender()
	_conferir("pedido anotado", piz.pedidos.size() == 1 and c.pedido != "" and c.fase == 3, piz.pedidos)
	_conferir("cliente senta", await _ate(func() -> bool: return c.fase == 4, 20))
	_conferir("porta fecha depois que ele passa", not frente.aberta)
	await _ir(20.2, 12.7)
	_conferir("forno manda buscar os ingredientes", "geladeira" in _dica(), _dica())
	await _ir(23.5, 12.7)
	await _apertar_e()
	await _ir(20.2, 12.7)
	_conferir("forno oferece o pedido", _dica().begins_with("E: assar"), _dica())
	await _apertar_e()
	_conferir("pizza no forno", forno.sabor == c.pedido and piz.pedidos.is_empty())
	await _apertar_e()
	_conferir("crua nao sai", j.carregando == "" and forno.sabor == c.pedido)
	_conferir("fica pronta", await _ate(func() -> bool: return forno.pronta(), 11))
	await _quadros(3)
	await _apertar_e()
	_conferir("pizza na mao", j.carregando == c.pedido and forno.sabor == "" and j.get_node("NaMao").visible)
	await _ir(c.position.x / T, 16.7)
	_conferir("da para entregar", _dica() == "E: entregar", _dica())
	var limpo: int = est.dinheiro_limpo
	await _apertar_e()
	_conferir("entregue", j.carregando == "" and c.fase == 5 and not j.get_node("NaMao").visible)
	var preco: int = piz.CARDAPIO[c.pedido].preco
	_conferir("paga na hora, com gorjeta", est.dinheiro_limpo == limpo + roundi(preco * 1.1), est.dinheiro_limpo - limpo)
	_conferir("a pizza abre espaco no caixa", est.espaco_no_caixa == roundi(preco * 1.5), est.espaco_no_caixa)
	_conferir("come, nao paga de novo e sai", await _ate(func() -> bool: return c.fase == 0, 18) and est.dinheiro_limpo == limpo + roundi(preco * 1.1))
	_conferir("volta para a rua", await _ate(func() -> bool: return c.position.y > 20 * T, 20))

	# --- queimou, cliente irritado e sobra ---
	est.suspeita = 0.0
	c = _cliente(false)
	await _ate(func() -> bool: return c.fase == 2, 30)
	c.atender()
	await _ate(func() -> bool: return c.fase == 4, 20)
	await _montar_e_assar()
	_conferir("esquecida, queima e levanta suspeita", await _ate(func() -> bool: return forno.queimada(), 36) and est.suspeita > 2.0, est.suspeita)
	await _quadros(3)
	await _apertar_e()
	_conferir("queimada vai fora e o pedido volta", forno.sabor == "" and piz.pedidos.size() == 1 and piz.pedidos[0] == c.pedido)
	await _montar_e_assar()
	await _ate(func() -> bool: return forno.pronta(), 11)
	await _quadros(3)
	await _apertar_e()
	var suspeita: float = est.suspeita
	limpo = est.dinheiro_limpo
	c.paciencia = 0.1
	await _quadros(15)
	_conferir("cansou de esperar: nao paga", c.fase == 0 and est.dinheiro_limpo == limpo and est.suspeita > suspeita + 1.5, est.suspeita)
	_conferir("sobra pode ser guardada", _dica() == "E: guardar a sobra", [_dica(), j.carregando, piz.pedidos, forno.sabor, j.ocupado])
	await _apertar_e()
	_conferir("sobra vira pizza de ontem", j.carregando == "" and est.mochila[0].get("item") == "pizza")

	# --- policia ---
	est.suspeita = 20.0
	c = _cliente(true)
	_conferir("policial tambem e cliente", c.policial and await _ate(func() -> bool: return c.fase == 2, 30))
	suspeita = est.suspeita
	await _quadros(60)
	_conferir("fundos fechados: suspeita cai devagar", est.suspeita < suspeita, est.suspeita)
	fundos.interagir()
	suspeita = est.suspeita
	await _quadros(60)
	_conferir("policial vendo os fundos: sobe rapido", est.suspeita > suspeita + 7.0, est.suspeita - suspeita)
	fundos.interagir()
	est.mochila[1] = {"item": "folha", "quantos": 1}
	await _ir(c.position.x / T, 16.9)
	suspeita = est.suspeita
	await _quadros(60)
	_conferir("ilegal na mochila perto dele: sobe", est.suspeita > suspeita + 2.5, est.suspeita - suspeita)
	est.mochila[1].clear()
	c.atender()
	await _ate(func() -> bool: return c.fase == 4, 20)
	piz.pedidos.clear()
	j.carregando = c.pedido
	suspeita = est.suspeita
	c.interagir()
	_conferir("policial satisfeito: suspeita desce", await _ate(func() -> bool: return c.fase == 0, 18) and est.suspeita < suspeita - 4.5, est.suspeita - suspeita)
	est.suspeitar(500)
	_conferir("suspeita para em 100", est.suspeita == 100.0)
	est.suspeita = 0.0 # sem isso comeca uma batida, que tem teste proprio

	# --- lotacao e madrugada ---
	for i in 8:
		for p in gente.pessoas():
			p.descanso = 0.0
		piz.chamar_cliente()
	_conferir("nao passa dos lugares do balcao", piz.clientes().size() == 3, piz.clientes().size())
	for p in piz.clientes():
		p.sair()
	root.get_node("Relogio").minutos = 1440 + 120.0
	_conferir("de madrugada a rua esvazia", await _ate(func() -> bool: return gente.pessoas().size() <= 6, 60), gente.pessoas().size())
	print("FALHAS: %d" % falhas)
	quit(falhas)
