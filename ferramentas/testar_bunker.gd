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


func _dica() -> String:
	return j.get_node("Dica").text if j.get_node("Dica").visible else ""


## Um cliente ja no balcao, pedindo a especial.
func _especial() -> Node2D:
	for p in gente.pessoas():
		p.descanso = 999.0 if p.policial else 0.0
	var c: Node2D = piz.chamar_cliente()
	c.position = Vector2(19, 18) * T
	c.ir_para(piz.BALCAO[c.balcao])
	await _ate(func() -> bool: return c.fase == 2, 20)
	return c


func _rodar() -> void:
	cena = load("res://cenas/cidade.tscn").instantiate()
	root.add_child(cena)
	j = cena.get_node("Jogador")
	piz = cena.get_node("Pizzaria")
	gente = cena.get_node("Gente")
	bunker = cena.get_node("Bunker")
	est = root.get_node("Estado")
	var painel: Control = cena.get_node("Tela/PainelAndar")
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
	_conferir("8 lugares, 2 ja plantados", cs.size() == 8 and cs.filter(func(c: Node) -> bool: return c.fase == 2).size() == 2)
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
	c.crescimento = c.TEMPO_PARA_CRESCER - 0.2
	_conferir("fica no ponto", await _ate(func() -> bool: return c.fase == 3, 2) and bunker.prontas() == 1)
	await _na_frente(c)
	for e: Dictionary in est.mochila:
		e.merge({"item": "bola", "quantos": 5}, true)
	await _apertar_e()
	_conferir("mochila cheia nao colhe", c.fase == 3)
	for e: Dictionary in est.mochila:
		e.clear()
	await _apertar_e()
	_conferir("colher", c.fase == 1 and est.quantos_tem("folha") == 3 and est.quantos_tem("semente") == 1, est.mochila)
	est.guardar("adubo")
	await _apertar_e()
	_conferir("plantar de novo, com adubo", c.fase == 2 and c.adubado and not est.tem("semente") and not est.tem("adubo"))
	c.fase = 3
	await _apertar_e()
	_conferir("adubo rende mais", est.quantos_tem("folha") == 8)
	var seca: Node2D = cs[1]
	seca.sede = seca.SECA_MATA - 0.1
	await _quadros(12)
	_conferir("sem agua, morre", seca.fase == 1)
	est.dinheiro_sujo = 150_00
	await _na_frente(cs[2])
	await _apertar_e()
	_conferir("montar canteiro custa sujo", cs[2].fase == 1 and est.dinheiro_sujo == 50_00)
	await _na_frente(cs[3])
	await _apertar_e()
	_conferir("sem dinheiro nao monta", cs[3].fase == 0 and est.dinheiro_sujo == 50_00)

	# --- pacotes ---
	await _na_frente(bunker.get_node("Mesa"))
	await _apertar_e()
	_conferir("embalar", est.pacotes == 4 and not est.tem("folha"), est.pacotes)
	await _na_frente(bunker.get_node("Estante"))
	await _apertar_e()
	await _apertar_e()
	_conferir("pegar pacotes", est.pacotes == 2 and est.quantos_tem("pacote") == 2)

	# --- os dois andares ao mesmo tempo ---
	piz.chance_especial = 1.0
	var f := await _especial()
	_conferir("do bunker se sabe do balcao", f.fase == 2 and "No balcão: 1" in str(painel._linhas), painel._linhas)
	await _na_frente(bunker.get_node("Escada"))
	_conferir("escada para subir", _dica() == "E: subir para a pizzaria", _dica())
	await _apertar_e()
	_conferir("subiu", not bunker.fica_em(j.position) and cena.lugar_em(j.position) == "Pizzaria" and cam.limit_bottom == limite, j.position / T)

	# --- fregues especial ---
	f.interagir()
	_conferir("pede a especial", f.pedido == "especial" and piz.pedidos.is_empty())
	await _ate(func() -> bool: return f.fase == 4, 20)
	await _ir(f.position.x / T, 16.7)
	_conferir("da para entregar o pacote", _dica() == "E: entregar o pacote", _dica())
	var limpo: int = est.dinheiro_limpo
	var suspeita: float = est.suspeita
	await _apertar_e()
	_conferir("entregou sem ninguem ver", est.quantos_tem("pacote") == 1 and est.suspeita <= suspeita)
	_conferir("paga em dinheiro sujo", await _ate(func() -> bool: return f.fase == 0, 12) and est.dinheiro_sujo == 50_00 + piz.PRECO_DO_ESPECIAL and est.dinheiro_limpo == limpo, est.dinheiro_sujo)
	f = await _especial()
	f.interagir()
	await _ate(func() -> bool: return f.fase == 4, 20)
	gente.policiais()[0].position = Vector2(22.5, 18.5) * T
	suspeita = est.suspeita
	f.interagir()
	_conferir("policial no salao ve a entrega", est.suspeita > suspeita + 20 and not est.tem("pacote"), est.suspeita)
	est.suspeita = 0.0
	est.pacotes = 0
	f = await _especial()
	f.interagir()
	_conferir("sem pacote ninguem pede", f.pedido != "especial", f.pedido)
	est.recomecar()
	_conferir("recomecar zera o bunker", est.pacotes == 0 and est.agua == 0)
	print("FALHAS: %d" % falhas)
	quit(falhas)
