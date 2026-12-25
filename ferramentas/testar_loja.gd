extends SceneTree
# Testa a conversa no balcao, o horario e as obras que aumentam a loja e o bunker. Sem janela.

const T := 32
var falhas := 0
var j: Node2D
var cena: Node2D
var piz: Node2D
var gente: Node2D
var tela: Control
var est: Node
var rel: Node
var obras: GDScript


func _initialize() -> void:
	seed(21)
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


func _apertar(tecla: int) -> void:
	for apertada in [true, false]:
		var ev := InputEventKey.new()
		ev.physical_keycode = tecla
		ev.keycode = tecla
		ev.pressed = apertada
		Input.parse_input_event(ev)
		await _quadros(3)


func _ir(x: float, y: float) -> void:
	j.position = Vector2(x, y) * T
	await _quadros(4)


func _dica() -> String:
	return j.get_node("Dica").text if j.get_node("Dica").visible else ""


## Alguem parado no balcao, querendo falar.
func _no_balcao(p: Node2D) -> void:
	p.virar_cliente(0, 0)
	p.position = (Vector2(piz.BALCAO[0]) + Vector2(0.5, 0.5)) * T
	p._caminho.clear()
	await _quadros(3)


## A resposta que tem esse trecho, ou a que esta nesse lugar da lista.
func _responder(qual: Variant) -> void:
	for i in tela._opcoes.size():
		if i == qual if qual is int else qual in tela._opcoes[i].texto:
			tela._escolher(i)
			tela._idade_da_fala = 1000.0
			await _apertar(KEY_E)
			return
	_conferir("achar a resposta %s" % qual, false, tela._opcoes)


func _civil() -> Node2D:
	var p: Node2D = gente.pessoas().filter(func(q: Node) -> bool: return not q.policial and not q.suspeito and q.fase == 0)[0]
	return p


func _rodar() -> void:
	obras = load("res://scripts/obras.gd")
	cena = load("res://cenas/cidade.tscn").instantiate()
	root.add_child(cena)
	cena.get_node("Metas").process_mode = Node.PROCESS_MODE_DISABLED
	root.get_node("Estado").no_esquema = true
	j = cena.get_node("Jogador")
	piz = cena.get_node("Pizzaria")
	piz._proximo_comprador = 9999.0
	gente = cena.get_node("Gente")
	tela = cena.get_node("Tela/TelaConversa")
	est = root.get_node("Estado")
	rel = root.get_node("Relogio")
	await _quadros(5)
	await _testar_horario()
	await _testar_cliente()
	await _testar_suspeito()
	await _testar_salao()
	await _testar_cozinha()
	await _testar_bunker()
	print("FALHAS: %d" % falhas)
	quit(falhas)


func _testar_horario() -> void:
	await _ir(19.5, 13.4)
	_conferir("de manha cedo, a caixa diz a que horas abre", _dica() == "A pizzaria abre às 10h", _dica())
	await _apertar(KEY_E)
	_conferir("fora do horario nao abre", not piz.aberta)
	rel.minutos = 10 * 60.0
	await _quadros(3)
	_conferir("as 10h oferece abrir", _dica() == "E: abrir a pizzaria", _dica())
	await _apertar(KEY_E)
	_conferir("e abre", piz.aberta)
	var dentro := _civil()
	await _no_balcao(dentro)
	var na_rua: Node2D = gente.pessoas().filter(func(q: Node) -> bool: return not q.policial and q.fase == 0)[0]
	na_rua.virar_cliente(1, 1)
	await _apertar(KEY_E)
	# Quem esta no balcao vem antes da caixa
	if tela.visible:
		tela.fechar()
		piz.alternar()
	_conferir("fechar o caixa: quem entrou fica, quem vinha desiste", not piz.aberta and dentro.cadeira == 0 and na_rua.cadeira == -1)
	piz.alternar()
	rel.minutos = 23 * 60.0 - 0.01
	await _quadros(4)
	_conferir("as 23h fecha sozinha", not piz.aberta and dentro.cadeira == 0)
	piz.alternar()
	_conferir("de noite nao reabre", not piz.aberta)
	dentro.sair()
	rel.minutos = 12 * 60.0


func _testar_cliente() -> void:
	var p := _civil()
	await _no_balcao(p)
	await _ir(p.position.x / T, 13.9)
	_conferir("da para atender", _dica() == "E: atender", _dica())
	await _apertar(KEY_E)
	_conferir("abre a conversa, com duas respostas", tela.visible and j.ocupado and tela._opcoes.size() == 2, tela._fala)
	_conferir("a mochila sai da frente da conversa", not cena.get_node("Tela/Hud").visible)
	var paciencia: float = p.paciencia
	await _quadros(60)
	_conferir("ele nao perde a paciencia conversando", p.paciencia == paciencia)
	tela._idade_da_fala = 0.0
	await _apertar(KEY_E)
	_conferir("o primeiro toque so termina a fala", tela._opcoes.size() == 2 and tela._falou_tudo())
	var boa: int = 0
	tela.chance_de_continuar = 0.0
	var c: Array = load("res://scripts/falas.gd").CLIENTES[0]
	tela._puxar_assunto(c)
	tela._idade_da_fala = 1000.0
	for i in 2:
		boa = i if tela._opcoes[i].texto == c[1][0] else boa
	tela._escolher(boa)
	await _apertar(KEY_E)
	_conferir("resposta simpatica agrada, e ele pede", p.humor == 1 and p.vontade in piz.CARDAPIO and piz.CARDAPIO[p.vontade].nome in tela._fala, tela._fala)
	await _apertar(KEY_ESCAPE)
	_conferir("Esc: ele espera no balcao", not tela.visible and cena.get_node("Tela/Hud").visible and p.fase == 2 and not p.conversando and piz.pedidos.is_empty())
	await _apertar(KEY_E)
	_conferir("voltando, vai direto ao pedido", tela._opcoes.size() == 1 and p.humor == 1)
	await _responder("pra já")
	_conferir("pedido anotado e ele vai sentar", not tela.visible and p.fase == 3 and piz.pedidos.size() == 1 and piz.pedidos[0] == p.pedido)
	# geladeira, forno e mesa
	await _ir(23.5, 12.7)
	_conferir("geladeira oferece os ingredientes", _dica().begins_with("E: pegar"), _dica())
	var queijo: int = est.quantos_tem("queijo", est.despensa)
	await _apertar(KEY_E)
	_conferir("pizza crua na mao", j.ingredientes == p.pedido and j.get_node("NaMao").visible and piz.pedidos.is_empty() and est.quantos_tem("queijo", est.despensa) == queijo - 1)
	await _ir(20.2, 12.7)
	await _apertar(KEY_E)
	var forno: Node2D = cena.get_node("Forno")
	_conferir("vai para o forno", forno.sabor == p.pedido and j.ingredientes == "" and not j.get_node("NaMao").visible)
	forno.tempo = 11.0
	await _quadros(3)
	await _apertar(KEY_E)
	_conferir("sai assada", j.carregando == p.pedido)
	p._caminho.clear()
	p._sentar()
	p._esperar(4, 90.0)
	var limpo: int = est.dinheiro_limpo
	p.interagir()
	var preco: int = piz.preco_de(p.pedido)
	_conferir("bem tratado e rapido, da 20% de gorjeta", est.dinheiro_limpo - limpo == roundi(preco * 1.2), est.dinheiro_limpo - limpo)
	p.sair()
	_conferir("esquece a conversa ao sair", p.humor == 0 and p.vontade == "" and not p.conversou)

	var guarda: Node2D = gente.policiais()[0]
	await _no_balcao(guarda)
	est.suspeita = 20.0
	guarda.interagir()
	tela._responder("Hum.", -1)
	_conferir("resposta torta ao policial levanta suspeita", est.suspeita > 23.5, est.suspeita)
	tela._anotar()
	guarda.sair()
	piz.pedidos.clear()
	est.suspeita = 0.0


func _suspeito() -> Node2D:
	var s: Node2D = piz.chamar_cliente(true)
	s.position = (Vector2(piz.BALCAO[s.balcao]) + Vector2(0.5, 0.5)) * T
	s._caminho.clear()
	await _quadros(3)
	return s


func _testar_suspeito() -> void:
	for g in gente.policiais():
		g.position = Vector2(70, 50) * T
		g._caminho.clear()
		g._pausa = 9999.0
	_conferir("sem pacote, nao vem suspeito", not piz.chamar_cliente(true).suspeito)
	for p in piz.clientes():
		p.sair()
	for i in 4:
		est.guardar("pacote")
	var s := await _suspeito()
	_conferir("com pacote, vem o suspeito", s.suspeito and s.fase == 2 and s.aparencia() == 11)
	var outro: Node2D = piz.chamar_cliente(true)
	_conferir("um suspeito por vez", not outro.suspeito)
	outro.sair()
	# Ele ja sabe do esquema: a porta aberta nao levanta suspeita. Um cliente comum, sim
	var olham := func() -> Array: return gente.pessoas().filter(func(p: Node2D) -> bool: return p != s and piz.no_salao(Vector2i(p.position / T)))
	for i in 1200:
		if olham.call().is_empty():
			break
		await physics_frame
	_conferir("o salao fica so com o comprador", olham.call().is_empty(), olham.call().size())
	var fundos: Node2D = cena.get_node("Portas/PortaDosFundos")
	fundos.interagir()
	est.suspeita = 20.0
	await _quadros(60)
	_conferir("comprador vendo os fundos abertos nao aumenta a suspeita", fundos.aberta and piz.no_salao(Vector2i(s.position / T)) and est.suspeita <= 20.0, est.suspeita)
	_conferir("nem a barra manda fechar a porta", not "fundos" in cena.get_node("Metas").perigo().get("texto", ""), cena.get_node("Metas").perigo())
	fundos.interagir()
	await _ir(s.position.x / T, 13.9)
	_conferir("da para falar com ele", _dica() == "E: falar com ele", _dica())
	await _apertar(KEY_E)
	await _responder(0)
	_conferir("ele faz uma oferta", "Quero" in tela._fala and tela._opcoes.size() == 3 and s.quantos >= 1 and s.quantos <= 3, tela._fala)
	var quantos: int = s.quantos
	await _responder("Fechado")
	_conferir("com o pacote na mochila, da para entregar ali", tela._opcoes.size() == 2, tela._fala)
	est.dinheiro_sujo = 0
	await _responder("por baixo")
	_conferir("entrega e recebe em dinheiro sujo", est.dinheiro_sujo == 60_00 * quantos and est.quantos_tem("pacote") == 4 - quantos and not tela.visible, est.dinheiro_sujo)
	_conferir("e ele some pela rua", s.fase == 6 and s.cadeira == -1 and s._pago != "")

	est._esvaziar(est.mochila, 6)
	for i in 3:
		est.guardar("pacote_braba", est.estante)
	s = await _suspeito()
	s.interagir()
	await _responder(0)
	quantos = s.quantos
	tela._combinar(tela._preco_maior(), "Cadê?")
	_conferir("sem o pacote na mochila, so da para mandar sentar", tela._opcoes.size() == 1)
	await _responder("Espera na mesa")
	_conferir("ele vai para a mesa", s.fase == 3 and s.pedido == "pacote_braba" and piz.pedidos.is_empty())
	s._caminho.clear()
	s._sentar()
	s._esperar(4, 90.0)
	_conferir("espera o pacote", not s.disponivel())
	for i in 3:
		est.guardar("pacote_braba")
	est.dinheiro_sujo = 0
	s.interagir()
	_conferir("na mesa, paga o preco combinado", est.dinheiro_sujo == roundi(115 * quantos * 1.3 / 10) * 10_00, est.dinheiro_sujo)
	s.sair()

	s = await _suspeito()
	gente.policiais()[0].position = Vector2(22, 17) * T
	s.interagir()
	_conferir("a tela sabe do policial no salao", piz.policial_no_salao())
	est.suspeita = 0.0
	await _responder(0)
	est._esvaziar(est.mochila, 6)
	for i in 3:
		est.guardar("pacote_braba")
	await _responder("Fechado")
	await _responder("por baixo")
	_conferir("na frente do policial, a suspeita dispara", est.suspeita > 20.0, est.suspeita)
	gente.policiais()[0].position = Vector2(70, 50) * T
	s = await _suspeito()
	var sujo: int = est.dinheiro_sujo
	s.interagir()
	await _responder(1)
	_conferir("da para mandar embora", s.fase == 6 and est.dinheiro_sujo == sujo and not tela.visible)
	est._esvaziar(est.mochila, 6)
	for i in 3:
		est.gastar("pacote_braba", est.estante)
	est.suspeita = 0.0
	for g in gente.policiais():
		g._pausa = 1.0


## Todas as cadeiras prontas tem caminho desde a calcada?
func _chega_em_todas() -> bool:
	return piz.cadeiras_prontas().all(func(i: int) -> bool:
		return gente.caminho(Vector2(19, 20.5) * T, piz.CADEIRAS[i][1]).size() > 0 and gente._mapa.is_point_solid(piz.CADEIRAS[i][0]))


func _testar_salao() -> void:
	var moveis: TileMapLayer = cena.get_node("ParedesEMoveis")
	est.dinheiro_limpo = 100000_00
	_conferir("casa do vizinho de pe", moveis.get_cell_source_id(Vector2i(4, 15)) >= 0 and piz.quantas_cadeiras() == 4)
	await _ir(6.5, 11.4)
	for nivel in range(1, 4):
		_conferir("obra do salao %d" % nivel, obras.melhorar("salao"))
		await _quadros(4)
		_conferir("mais quatro cadeiras, e da para chegar nelas (%d)" % nivel, piz.quantas_cadeiras() == 4 + nivel * 4 and _chega_em_todas(), piz.quantas_cadeiras())
	_conferir("para no maximo", not obras.melhorar("salao"))
	_conferir("ninguem fica preso na parede", not gente.bloqueada(j.position) and gente.pessoas().all(func(p: Node2D) -> bool: return not gente.bloqueada(p.position)), j.position / T)
	# Andando de verdade, do salao antigo ate a ponta do novo
	await _ir(14.5, 16.5)
	_segurar(KEY_A, true)
	await _quadros(150)
	_segurar(KEY_A, false)
	_conferir("a parede velha caiu", j.position.x < 3.5 * T and cena.lugar_em(j.position) == "Pizzaria", j.position / T)
	_segurar(KEY_W, true)
	await _quadros(150)
	_segurar(KEY_W, false)
	_conferir("e a parede nova segura", j.position.y > 9.9 * T, j.position / T)
	_conferir("policial no salao novo tambem conta", piz.no_salao(Vector2i(4, 14)) and not piz.no_salao(Vector2i(4, 25)))
	var p := _civil()
	p.descanso = 0.0
	p.virar_cliente(0, 21)
	p.position = (Vector2(piz.BALCAO[0]) + Vector2(0.5, 0.5)) * T
	p._caminho.clear()
	await _quadros(3)
	p.atender()
	for i in 60 * 20:
		if p.fase == 4:
			break
		await physics_frame
	_conferir("cliente senta no salao novo", p.fase == 4 and p.position.y < 12 * T, p.position / T)
	p.sair()
	piz.pedidos.clear()


func _segurar(tecla: int, apertada: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = tecla
	ev.keycode = tecla
	ev.pressed = apertada
	Input.parse_input_event(ev)


func _testar_cozinha() -> void:
	var forno2: Node2D = cena.get_node("Forno2")
	var gel2: Node2D = cena.get_node("Geladeiras/DaCozinhaNova")
	var celular: Control = cena.get_node("Tela/Celular")
	piz.pedidos.append("calabresa")
	_conferir("segundo forno ainda nao existe", not forno2.disponivel() and not gel2.disponivel() and not obras.melhorar("forno2"))
	piz.pedidos.clear()
	celular.mostrar()
	celular.abrir_em(8)
	celular._abrir_secao(2)
	var ids: Array = celular._ofertas().map(func(o: Dictionary) -> String: return o.id)
	_conferir("aba Espaco no celular", ids == ["varanda", "salao", "cozinha", "forno2", "geladeira2", "bunker_maior", "reforma"], ids)
	celular._escolher(3)
	celular._usar()
	_conferir("forno antes da cozinha: explica", "Cozinha maior" in celular.recado and obras.nivel("forno2") == 0, celular.recado)
	for i in [2, 3, 4]:
		celular._escolher(i)
		celular._usar()
	_conferir("cozinha, forno e geladeira", obras.nivel("cozinha") == 1 and obras.nivel("forno2") == 1 and obras.nivel("geladeira2") == 1, celular.recado)
	celular.fechar()
	await _ir(21.5, 13)
	_segurar(KEY_W, true)
	await _quadros(60)
	_segurar(KEY_W, false)
	_conferir("a cozinha nova tem passagem", j.position.y < 9 * T and cena.lugar_em(j.position) == "Pizzaria", j.position / T)
	piz.pedidos.append("calabresa")
	piz.pedidos.append("frango")
	await _ir(17.5, 8.6)
	await _apertar(KEY_E)
	_conferir("segunda geladeira tambem tem ingrediente", j.ingredientes == "calabresa", _dica())
	await _ir(19.7, 8.6)
	await _apertar(KEY_E)
	j.ingredientes = "frango"
	await _ir(20.2, 12.7)
	await _apertar(KEY_E)
	var forno: Node2D = cena.get_node("Forno")
	_conferir("duas pizzas ao mesmo tempo", forno2.sabor == "calabresa" and forno.sabor == "frango", [forno2.sabor, forno.sabor])
	await _quadros(5)
	_conferir("os dois assam", forno.tempo > 0.0 and forno2.tempo > 0.0)
	# crua na mao com os fornos ocupados
	var metas: Node = cena.get_node("Metas")
	for cliente in piz.clientes():
		cliente.pedido = ""
	piz.pedidos.clear()
	j.ingredientes = "mucarela"
	await _quadros(3)
	_conferir("forno ocupado: sugere a geladeira", "geladeira" in _dica() and metas.agora().get("texto", "") == "O forno está ocupado", [_dica(), metas.agora()])
	await _apertar(KEY_E)
	_conferir("assando, a crua continua na mao", j.ingredientes == "mucarela" and forno.sabor == "frango")
	await _ir(23.5, 12.7)
	_conferir("a geladeira recebe a crua", _dica() == "E: guardar a pizza crua", _dica())
	var farinha: int = est.quantos_tem("farinha", est.despensa)
	await _apertar(KEY_E)
	_conferir("guardou, maos livres e ninguem esperando", j.maos_livres() and not j.get_node("NaMao").visible and est.montadas == ["mucarela"] and piz.pedidos.is_empty())
	piz.pedidos.append("mucarela")
	await _quadros(3)
	await _apertar(KEY_E)
	_conferir("a mesma pizza sai sem gastar de novo", j.ingredientes == "mucarela" and est.montadas.is_empty() and est.quantos_tem("farinha", est.despensa) == farinha, [j.ingredientes, est.montadas])
	est.entrega = {"sabor": "mucarela", "quem": 0, "ponto": "", "ate": rel.minutos + 500.0, "borda": ""}
	await _apertar(KEY_E)
	_conferir("com alguem esperando, volta para a lista", j.maos_livres() and piz.pedidos == ["mucarela"], piz.pedidos)
	await _apertar(KEY_E)
	est.entrega = {}
	await _ir(20.2, 12.7)
	forno.tempo = forno.tempo_para_assar() + 1.0
	await _quadros(3)
	_conferir("pronta: oferece a troca", _dica() == "E: tirar a pronta e assar a sua" and metas.agora().get("texto", "") == "Troque as pizzas no forno", [_dica(), metas.agora()])
	await _apertar(KEY_E)
	_conferir("troca de uma vez", j.carregando == "frango" and j.ingredientes == "" and forno.sabor == "mucarela" and forno.tempo < 1.0, [j.carregando, forno.sabor, forno.tempo])
	j.carregando = ""
	j.ingredientes = "calabresa"
	forno.tempo = 999.0
	await _quadros(3)
	await _apertar(KEY_E)
	_conferir("a queimada sai e a crua entra", j.maos_livres() and forno.sabor == "calabresa" and not forno.queimada(), [forno.sabor, forno.tempo])
	piz.pedidos.clear()
	forno.sabor = ""
	forno2.sabor = ""
	piz.pedidos.clear()
	var p := _civil()
	p.pedido = "mucarela"
	var limpo: int = est.dinheiro_limpo
	piz.cobrar(p, 0.0)
	_conferir("a segunda geladeira vende bebida junto", est.dinheiro_limpo - limpo == piz.preco_de("mucarela") + piz.BEBIDA, est.dinheiro_limpo - limpo)
	p.pedido = ""


func _testar_bunker() -> void:
	var bunker: Node2D = cena.get_node("Bunker")
	est.dinheiro_sujo = 10000_00
	_conferir("bunker comeca com 8 lugares", bunker.canteiros().size() == 8)
	cena.trocar_de_andar(true)
	await _quadros(3)
	j.position = bunker.position + Vector2(10, 4) * T
	_segurar(KEY_D, true)
	await _quadros(60)
	_segurar(KEY_D, false)
	_conferir("a parede segura", (j.position.x - bunker.position.x) / T < 12.0)
	_conferir("cava com dinheiro sujo", obras.melhorar("bunker_maior") and bunker.canteiros().size() == 12)
	_segurar(KEY_D, true)
	await _quadros(90)
	_segurar(KEY_D, false)
	var x: float = (j.position.x - bunker.position.x) / T
	_conferir("da para entrar na parte nova", x > 16.0 and x < 18.0, x)
	obras.melhorar("bunker_maior")
	await _quadros(3)
	_conferir("16 lugares no maximo", bunker.canteiros().size() == 16 and obras.no_maximo("bunker_maior"))
	var c: Node2D = bunker.canteiros()[15]
	j.position = c.global_position + Vector2(0, 30)
	await _quadros(4)
	await _apertar(KEY_E)
	_conferir("monta canteiro no fundo", c.fase == 1, _dica())
	j.position = bunker.get_node("Tanque2").global_position + Vector2(0, 30)
	await _quadros(4)
	est.agua = 0
	await _apertar(KEY_E)
	_conferir("segundo tanque", est.agua > 0, _dica())
	cena.trocar_de_andar(false)
