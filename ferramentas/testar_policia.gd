extends SceneTree
# Testa ingredientes, visita da policia, batida, suborno, cadeado e recomeco. Sem janela.

const T := 32
const INVESTIGANDO := 7
const BATIDA := 8
var falhas := 0
var j: Node2D
var cena: Node2D
var piz: Node2D
var gente: Node2D
var forno: Node2D
var policia: Node
var fundos: Node2D
var est: Node


func _initialize() -> void:
	seed(11)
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


## Espera ate a condicao, no maximo tantos segundos de jogo.
func _ate(condicao: Callable, segundos: float) -> bool:
	for i in int(segundos * 60):
		if condicao.call():
			return true
		await physics_frame
	return false


func _zerar(item: String) -> void:
	while est.gastar(item, est.despensa):
		pass


func _dica() -> String:
	return j.get_node("Dica").text if j.get_node("Dica").visible else ""


func _pegar_nos() -> void:
	j = cena.get_node("Jogador")
	piz = cena.get_node("Pizzaria")
	gente = cena.get_node("Gente")
	forno = cena.get_node("Forno")
	policia = cena.get_node("Policia")
	fundos = cena.get_node("Portas/PortaDosFundos")


## Os policiais na calcada em frente, para o teste nao esperar a caminhada inteira.
func _trazer_policiais() -> void:
	for p in gente.policiais():
		p.position = Vector2(24.5, 20.5) * T


func _batida() -> void:
	_trazer_policiais()
	est.suspeita = 100.0
	await _quadros(2)


func _rodar() -> void:
	cena = load("res://cenas/cidade.tscn").instantiate()
	root.add_child(cena)
	cena.get_node("Metas").process_mode = Node.PROCESS_MODE_DISABLED
	current_scene = cena
	est = root.get_node("Estado")
	_pegar_nos()
	await _quadros(5)

	# --- ingredientes ---
	piz.pedidos.append("calabresa")
	await _ir(19.5, 12.7)
	await _apertar(KEY_E)
	_conferir("assar gasta ingredientes", forno.sabor == "calabresa" and est.quantos_tem("farinha", est.despensa) == 9 and est.quantos_tem("calabresa", est.despensa) == 4 and est.quantos_tem("frango", est.despensa) == 5, est.despensa)
	forno.sabor = ""
	_zerar("queijo")
	piz.pedidos.append("frango")
	await _quadros(3)
	_conferir("sem queijo, avisa", _dica() == "Falta queijo muçarela", _dica())
	await _apertar(KEY_E)
	_conferir("sem queijo, nao assa", forno.sabor == "" and piz.pedidos.size() == 1)
	var celular: Control = cena.get_node("Tela/Celular")
	var bau: int = est.bau.hash()
	celular.abrir_em(2)
	celular._comprar("queijo")
	_conferir("ingrediente comprado vai para a cozinha", est.quantos_tem("queijo", est.despensa) == 5 and est.bau.hash() == bau and est.dinheiro_limpo == 125_00, celular.recado)
	_zerar("frango")
	piz.pedidos.append("calabresa")
	await _quadros(3)
	_conferir("o que da para fazer passa na frente", _dica() == "E: assar calabresa", _dica())
	piz.pedidos.clear()
	await _ir(22.5, 12.6)
	_conferir("bancada e a despensa", _dica() == "E: abrir a despensa", _dica())
	var tela_bau: Control = cena.get_node("Tela/TelaBau")
	var farinha: int = est.quantos_tem("farinha", est.despensa)
	await _apertar(KEY_E)
	_conferir("despensa abre com os ingredientes", tela_bau.visible and tela_bau._nome == "Despensa" and est.despensa[0].item == "farinha", est.despensa)
	await _apertar(KEY_E)
	_conferir("ingrediente vai para a mochila", est.quantos_tem("farinha") == farinha and not est.tem("farinha", est.despensa))
	await _apertar(KEY_Q)
	_conferir("despensa nao aumenta", est.despensa.size() == 12 and est.bau.size() == 6)
	await _apertar(KEY_ESCAPE)
	for i in farinha:
		est.gastar("farinha")
	_conferir("despensa so aceita ingrediente", not est.guardar("coxinha", est.despensa) and est.guardar("molho", est.despensa))

	# --- visita ---
	_trazer_policiais()
	est.suspeita = 60.0
	await _quadros(3)
	var v: Node2D = policia._visitante
	_conferir("suspeita alta chama um policial", v != null and v.fase == INVESTIGANDO)
	_conferir("ele chega na cozinha", await _ate(func() -> bool: return v.position.y < 14 * T, 25), v.position / T)
	_conferir("nao achou nada e foi embora", await _ate(func() -> bool: return v.fase == 0, 25) and est.suspeita < 46.0 and not fundos.aberta, est.suspeita)
	policia._folga = 0.0
	_trazer_policiais()
	est.suspeita = 60.0
	fundos.interagir()
	_conferir("fundos abertos na visita viram batida", await _ate(func() -> bool: return policia.em_batida, 30))
	fundos.interagir()

	# --- suborno ---
	_conferir("batida leva todos os policiais", gente.policiais().all(func(p: Node) -> bool: return p.fase == BATIDA) and not piz.aberta)
	piz.alternar()
	_conferir("nao abre no meio da batida", not piz.aberta)
	var p1: Node2D = gente.policiais()[0]
	p1.position = Vector2(20.5, 15.5) * T
	p1._proximo = 9999
	p1._pausa = 9999.0
	est.dinheiro_sujo = 0
	await _ir(21.5, 15.5)
	_conferir("suborno mostra o preco", _dica() == "Suborno: R$ 200,00 em dinheiro sujo", _dica())
	await _apertar(KEY_E)
	_conferir("sem dinheiro sujo nao suborna", policia.em_batida)
	est.dinheiro_sujo = 250_00
	await _apertar(KEY_E)
	_conferir("suborno corta a suspeita pela metade", not policia.em_batida and est.dinheiro_sujo == 50_00 and absf(est.suspeita - 50.0) < 1.0, est.suspeita)
	_conferir("e eles vao embora", gente.policiais().all(func(p: Node) -> bool: return p.fase == 0))

	# --- cadeado ---
	est.mochila[0] = {"item": "cadeado", "quantos": 1}
	est.mochila[1] = {"item": "folha", "quantos": 3}
	est.mochila[2] = {"item": "coxinha", "quantos": 1}
	await _ir(22.5, 16.0)
	await _apertar(KEY_1)
	_conferir("cadeado longe da porta nao faz nada", not fundos.trancada and not est.mochila[0].is_empty())
	await _ir(17.2, 12.7)
	await _apertar(KEY_1)
	_conferir("cadeado tranca os fundos", fundos.trancada and est.mochila[0].is_empty(), cena.get_node("Tela/Hud")._recado)
	await _apertar(KEY_E)
	_conferir("tirar o cadeado devolve", not fundos.trancada and not fundos.aberta and est.mochila[0].get("item") == "cadeado")
	await _apertar(KEY_1)
	await _ir(22.5, 16.0)
	await _batida()
	_conferir("trancado: so levam o ilegal e lacram", await _ate(func() -> bool: return not policia.em_batida, 25) and est.mochila[1].is_empty() and est.mochila[2].get("item") == "coxinha" and not fundos.aberta and not fundos.trancada, est.suspeita)
	piz.alternar()
	_conferir("lacrada nao abre", not piz.aberta)
	root.get_node("Relogio").avancar(181)
	await _quadros(3)
	piz.alternar()
	_conferir("depois de 3 horas abre", piz.aberta)

	# --- flagrante ---
	await _batida()
	var tela: Control = cena.get_node("Tela/TelaFlagrante")
	_conferir("sem cadeado: flagrante", await _ate(func() -> bool: return tela.visible, 25) and fundos.aberta and j.ocupado)
	await _apertar(KEY_ESCAPE)
	_conferir("Esc nao escapa", tela.visible)
	await _apertar(KEY_E)
	await _quadros(10)
	cena = current_scene
	_pegar_nos()
	_conferir("recomeca do zero", est.suspeita < 1.0 and est.dinheiro_limpo == 150_00 and est.dinheiro_sujo == 0 and est.mochila[2].is_empty() and est.quantos_tem("farinha", est.despensa) == 10 and est.bau.size() == 6)
	_conferir("e o dia volta ao comeco", root.get_node("Relogio").dia() == 1 and root.get_node("Relogio").hora() < 8.1)
	_conferir("bairro novo funcionando", gente.pessoas().size() == 11 and not policia.em_batida and not j.ocupado and not cena.get_node("Tela/TelaFlagrante").visible)
	est.guardar("lanterna")
	await _apertar(KEY_1)
	_conferir("itens funcionam depois de recomecar", j.lanterna_acesa())
	print("FALHAS: %d" % falhas)
	quit(falhas)
