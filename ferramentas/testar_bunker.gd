extends SceneTree
# Testa o bunker: escada, plantar, regar, colher, embalar e vender no balcao. Sem janela.

const T := 32
var falhas := 0
var j: Node2D
var cena: Node2D
var piz: Node2D
var gente: Node2D
var bunker: Node2D
var est: Node


func _initialize() -> void:
	seed(5)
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


func _tecla(tecla: int, apertada: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = tecla
	ev.keycode = tecla
	ev.pressed = apertada
	Input.parse_input_event(ev)


func _apertar_e() -> void:
	for apertada in [true, false]:
		_tecla(KEY_E, apertada)
		await _quadros(3)


func _ir(x: float, y: float) -> void:
	j.position = Vector2(x, y) * T
	await _quadros(4)


## Na frente de alguma coisa do bunker.
func _na_frente(no: Node2D) -> void:
	j.position = no.global_position + Vector2(0, 30)
	await _quadros(4)


func _ate(condicao: Callable, segundos: float) -> bool:
	for i in int(segundos * 60):
		if condicao.call():
			return true
		await physics_frame
	return false


func _avisou(trecho: String) -> bool:
	return cena.get_node("Tela/Avisos")._cartoes.any(func(a: Dictionary) -> bool: return trecho in a.texto)


func _dica() -> String:
	return j.get_node("Dica").text if j.get_node("Dica").visible else ""


## Um cliente ja no balcao, pedindo a especial.
func _especial() -> Node2D:
	for p in gente.pessoas():
		p.descanso = 999.0 if p.policial else 0.0
	var c: Node2D = piz.chamar_cliente(true)
	c.position = Vector2(19, 18) * T
	c.ir_para(piz.BALCAO[c.balcao])
	await _ate(func() -> bool: return c.fase == 2, 20)
	c.quantos = 1
	return c


func _rodar() -> void:
	cena = load("res://cenas/cidade.tscn").instantiate()
	root.add_child(cena)
	cena.get_node("Metas").process_mode = Node.PROCESS_MODE_DISABLED
	root.get_node("Estado").no_esquema = true
	j = cena.get_node("Jogador")
	piz = cena.get_node("Pizzaria")
	piz._proximo_comprador = 9999.0
	gente = cena.get_node("Gente")
	bunker = cena.get_node("Bunker")
	est = root.get_node("Estado")
	var cam: Camera2D = j.get_node("Camera2D")
	var limite := cam.limit_bottom
	await _quadros(5)

	# --- escada ---
	await _ir(13.6, 13.4)
	_conferir("alcapao na sala dos fundos", _dica() == "E: descer para o bunker", _dica())
	await _apertar_e()
	_conferir("desceu", bunker.fica_em(j.position) and cena.lugar_em(j.position) == "Bunker", j.position / T)
	await _quadros(5)
	_conferir("a camera acompanha", cam.get_screen_center_position().distance_to(j.position) < 60, cam.get_screen_center_position() / T)
	for lado: Array in [[KEY_A, 60], [KEY_S, 120], [KEY_D, 180], [KEY_W, 120]]:
		_tecla(lado[0], true)
		await _quadros(lado[1])
		_tecla(lado[0], false)
	var local: Vector2 = (j.position - bunker.position) / T
	_conferir("as paredes seguram", local.x > 1 and local.x < 12 and local.y > 2 and local.y < 9, local)

	# --- plantas ---
	var cs: Array = bunker.canteiros()
	_conferir("8 lugares, 2 prontos para plantar, nada plantado", cs.size() == 8 and cs.filter(func(c: Node) -> bool: return c.fase == 1).size() == 2 and cs.all(func(c: Node) -> bool: return c.fase < 2))
	for i in 2:
		cs[i].fase = 2
		est.guardar("semente", est.sementes)
	var c: Node2D = cs[0]
	var antes: float = c.crescimento
	await _quadros(60)
	_conferir("seca nao cresce", c.crescimento == antes and c.com_sede())
	await _na_frente(c)
	_conferir("regador comeca vazio", _dica() == "Regador vazio: encha no tanque", _dica())
	await _na_frente(bunker.get_node("Tanque"))
	await _apertar_e()
	_conferir("tanque enche", est.agua == 4, _dica())
	est.guardar("regador")
	await _apertar_e()
	_conferir("regador bom leva o dobro", est.agua == 8)
	est.gastar("regador")
	await _na_frente(c)
	_conferir("da para regar", _dica().begins_with("E: regar"), _dica())
	await _apertar_e()
	await _quadros(60)
	_conferir("molhada cresce", est.agua == 7 and c.crescimento > antes + 0.9, c.crescimento - antes)
	c.crescimento = c.tempo_para_crescer() - 0.2
	_conferir("fica no ponto", await _ate(func() -> bool: return c.fase == 3, 2) and bunker.prontas() == 1 and _avisou("no ponto"))
	await _na_frente(c)
	c.chance_de_semente = 1.0
	for e: Dictionary in est.mochila:
		e.merge({"item": "bola", "quantos": 5}, true)
	await _apertar_e()
	_conferir("mochila cheia nao colhe", c.fase == 3)
	for e: Dictionary in est.mochila:
		e.clear()
	await _apertar_e()
	_conferir("colher", c.fase == 1 and est.quantos_tem("folha") == 3 and est.quantos_tem("semente", est.sementes) == 3, est.mochila)
	est.guardar("adubo")
	var plantar: Control = cena.get_node("Tela/TelaPlantar")
	await _apertar_e()
	_conferir("canteiro vazio pergunta a semente", plantar.visible and j.ocupado and c.fase == 1)
	await _apertar_e()
	_conferir("plantar de novo, com adubo", c.fase == 2 and c.adubado and est.quantos_tem("semente", est.sementes) == 2 and not est.tem("adubo") and not plantar.visible)
	c.fase = 3
	await _apertar_e()
	_conferir("adubo rende mais", est.quantos_tem("folha") == 8)
	var seca: Node2D = cs[1]
	seca.sede = seca.SECA_MATA - 0.1
	await _quadros(12)
	_conferir("sem agua, morre", seca.fase == 1 and _avisou("morreu"))

	# --- semente mais cara ---
	await _na_frente(seca)
	await _apertar_e()
	_tecla(KEY_S, true)
	await _quadros(3)
	_tecla(KEY_S, false)
	await _apertar_e()
	_conferir("sem a semente, nao planta", plantar.visible and seca.fase == 1, plantar.recado)
	var celular: Control = cena.get_node("Tela/Celular")
	celular.abrir_em(3)
	est.dinheiro_limpo = Itens.LISTA.semente_flor.preco
	est.respeito = 26
	celular._comprar("semente_flor")
	est.respeito = 0
	_conferir("o Paulinho separa na esquina", est.a_caminho("semente_flor") == 1 and not est.tem("semente_flor", est.sementes)
		and est.guardar("semente_flor", est.sementes) and est.dinheiro_limpo == 0, celular.recado)
	_tecla(KEY_S, true)
	await _quadros(3)
	_tecla(KEY_S, false)
	await _quadros(3)
	await _apertar_e()
	_conferir("planta a Flor", seca.semente == "semente_flor" and seca.fase == 2 and seca.tempo_para_crescer() > c.tempo_para_crescer())
	seca.fase = 3
	seca.chance_de_semente = 0.0
	await _apertar_e()
	_conferir("Flor da outra folha", est.quantos_tem("folha_flor") == 3)
	var lucro := []
	for s: String in Itens.a_venda("semente"):
		var pacote: Dictionary = Itens.LISTA[Itens.LISTA[Itens.LISTA[s].folha].pacote]
		lucro.append((pacote.venda * 1.5 - Itens.LISTA[s].preco) / Itens.LISTA[s].crescer)
	_conferir("a mais cara da mais lucro por minuto", lucro.size() == 5 and range(4).all(func(i: int) -> bool: return lucro[i] < lucro[i + 1]), lucro)
	est.dinheiro_limpo = 310_00
	await _na_frente(cs[2])
	await _apertar_e()
	_conferir("montar canteiro custa limpo", cs[2].fase == 1 and est.dinheiro_limpo == 50_00)
	await _na_frente(cs[3])
	await _apertar_e()
	_conferir("sem dinheiro nao monta", cs[3].fase == 0 and est.dinheiro_limpo == 50_00)

	# --- pacotes ---
	await _na_frente(bunker.get_node("Mesa"))
	await _apertar_e()
	_conferir("embalar cada tipo", est.quantos_tem("pacote", est.estante) == 4 and est.quantos_tem("pacote_flor", est.estante) == 1 and not est.tem("folha") and est.quantos_tem("folha_flor") == 1, est.estante)
	await _na_frente(bunker.get_node("Estante"))
	await _apertar_e()
	await _apertar_e()
	_conferir("pegar pacotes na estante", est.quantos_tem("pacote") == 4 and not est.tem("pacote", est.estante))
	_tecla(KEY_ESCAPE, true)
	await _quadros(3)
	_tecla(KEY_ESCAPE, false)
	est.gastar("pacote_flor", est.estante)
	await _na_frente(bunker.get_node("BauDeSementes"))
	_conferir("bau de sementes", _dica() == "E: abrir o baú de sementes" and not est.guardar("bola", est.sementes), _dica())

	# --- os dois andares ao mesmo tempo ---
	var f := await _especial()
	_conferir("do bunker se sabe do balcao", f.fase == 2 and _avisou("Ding!"))
	await _na_frente(bunker.get_node("Escada"))
	_conferir("escada para subir", _dica() == "E: subir para a pizzaria", _dica())
	await _apertar_e()
	_conferir("subiu", not bunker.fica_em(j.position) and cena.lugar_em(j.position) == "Pizzaria" and cam.limit_bottom == limite, j.position / T)

	# --- fregues especial ---
	f.atender()
	_conferir("pede a especial", f.pedido == "pacote" and piz.pedidos.is_empty())
	await _ate(func() -> bool: return f.fase == 4, 20)
	await _ir(f.position.x / T, 16.7)
	_conferir("da para entregar o pacote", _dica() == "E: entregar o pacote", _dica())
	var limpo: int = est.dinheiro_limpo
	var sujo: int = est.dinheiro_sujo
	var suspeita: float = est.suspeita
	await _apertar_e()
	_conferir("entregou sem ninguem ver", est.quantos_tem("pacote") == 3 and est.suspeita > suspeita and est.suspeita <= suspeita + 3.0, est.suspeita - suspeita)
	_conferir("paga em dinheiro sujo", await _ate(func() -> bool: return f.fase == 6, 18) and est.dinheiro_sujo == sujo + Itens.LISTA.pacote.venda and est.dinheiro_limpo == limpo, est.dinheiro_sujo)
	f = await _especial()
	f.atender()
	await _ate(func() -> bool: return f.fase == 4, 20)
	gente.policiais()[0].position = Vector2(22.5, 18.5) * T
	suspeita = est.suspeita
	f.interagir()
	_conferir("policial no salao ve a entrega", est.suspeita > suspeita + 20 and est.quantos_tem("pacote") == 2, est.suspeita)
	est.suspeita = 0.0
	est.gastar("pacote")
	est.gastar("pacote")
	f = await _especial()
	f.atender()
	_conferir("sem pacote ninguem pede", f.pedido in piz.CARDAPIO, f.pedido)
	est.recomecar()
	_conferir("recomecar zera o bunker", not est.tem("pacote") and est.agua == 0)
	for s in cs:
		s.fase = 1
	est.no_esquema = true
	for i in 2:
		est.guardar("semente", est.sementes)
	est.dinheiro_limpo = 0
	bunker._ajuda_do_ze()
	_conferir("Paulinho nao ajuda quem tem semente", est.quantos_tem("semente", est.sementes) == 2)
	est.gastar("semente", est.sementes)
	est.gastar("semente", est.sementes)
	bunker._ajuda_do_ze()
	_conferir("Paulinho ajuda quem perdeu tudo", est.quantos_tem("semente", est.sementes) == 2)
	est.gastar("semente", est.sementes)
	est.gastar("semente", est.sementes)
	est.guardar("folha")
	est.guardar("folha", est.bau)
	bunker._ajuda_do_ze()
	_conferir("com duas folhas da para embalar: nao ajuda", not est.tem("semente", est.sementes))
	est.gastar("folha")
	bunker._ajuda_do_ze()
	_conferir("uma folha so nao vira nada: ajuda", est.quantos_tem("semente", est.sementes) == 2)
	print("FALHAS: %d" % falhas)
	quit(falhas)
