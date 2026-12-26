extends SceneTree
# Testa a bicicleta, o banheiro, a caixa de provas, o caminhao do Feirao, o Paulinho na esquina,
# o que cada morador faz, a revista sem nada, o corre grande e a geladeira. Sem janela.

const T := 32
var falhas := 0
var j: Node2D
var cena: Node2D
var piz: Node2D
var gente: Node2D
var pol: Node
var pri: Node
var est: Node
var rel: Node
var tela: Control
var viagem: Control
var k_metas: GDScript
var k_itens: GDScript
var k_banheiro: GDScript
var k_caminhao: GDScript
var k_gente: GDScript
var k_jeitos: GDScript
var k_falas: GDScript
var k_usos: GDScript
var k_policia: GDScript
var k_evidencias: GDScript


func _initialize() -> void:
	seed(4)
	_rodar()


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


func _ate(condicao: Callable, segundos: float) -> bool:
	for i in int(segundos * 60):
		if condicao.call():
			return true
		await physics_frame
	return condicao.call()


func _apertar(tecla: Key) -> void:
	for descendo in [true, false]:
		var ev := InputEventKey.new()
		ev.physical_keycode = tecla
		ev.keycode = tecla
		ev.pressed = descendo
		root.push_input(ev)
	await _quadros(3)


func _responder(trecho: String) -> void:
	for i in tela._opcoes.size():
		if trecho in tela._opcoes[i].texto:
			tela._idade_da_fala = 1000.0
			tela._escolher(i)
			tela._usar()
			await _quadros(3)
			return
	_conferir("tem a resposta " + trecho, false, tela._opcoes.map(func(o: Dictionary) -> String: return o.texto))


func _tem_resposta(trecho: String) -> bool:
	return tela._opcoes.any(func(o: Dictionary) -> bool: return trecho in o.texto)


func _limpar(onde: Array) -> void:
	for e in onde:
		e.clear()


func _ir(x: float, y: float) -> void:
	j.position = Vector2(x, y) * T
	await _quadros(4)


func _dica() -> String:
	return j.get_node("Dica").text if j.get_node("Dica").visible else ""


func _passar(minutos: float) -> void:
	rel.minutos += minutos
	await _quadros(4)


func _hora(h: float, dia := 3) -> void:
	rel.minutos = ((dia - 1) * 24.0 + h) * 60.0
	await _quadros(3)


func _rodar() -> void:
	k_metas = load("res://scripts/metas.gd")
	k_itens = load("res://scripts/itens.gd")
	k_banheiro = load("res://scripts/banheiro.gd")
	k_caminhao = load("res://scripts/caminhao.gd")
	k_gente = load("res://scripts/gente.gd")
	k_jeitos = load("res://scripts/jeitos.gd")
	k_falas = load("res://scripts/falas.gd")
	k_usos = load("res://scripts/usos.gd")
	k_policia = load("res://scripts/policia.gd")
	k_evidencias = load("res://scripts/evidencias.gd")
	cena = load("res://cenas/cidade.tscn").instantiate()
	root.add_child(cena)
	current_scene = cena
	await _quadros(10)
	est = root.get_node("Estado")
	rel = root.get_node("Relogio")
	j = cena.get_node("Jogador")
	piz = cena.get_node("Pizzaria")
	gente = cena.get_node("Gente")
	pol = cena.get_node("Policia")
	pri = cena.get_node("Prisao")
	tela = cena.get_node("Tela/TelaConversa")
	viagem = cena.get_node("Tela/TelaPrisao")
	cena.get_node("Assaltantes").set_physics_process(false)
	pol._folga_da_revista = 99999.0
	pol._folga = 99999.0
	piz.set_process(false)
	_testar_a_geladeira()
	est.entrar_no_esquema()
	k_metas.pular_tutorial()
	await _testar_a_bicicleta()
	await _testar_o_banheiro()
	await _testar_o_caminhao()
	await _testar_o_paulinho()
	await _testar_os_jeitos()
	await _testar_a_revista()
	await _testar_as_provas()
	await _testar_a_carga()
	await _testar_os_pedintes()
	print("FIM falhas: ", falhas)
	quit(falhas)


func _testar_a_geladeira() -> void:
	var gel: Node2D = cena.get_node("Geladeiras/DaCasa")
	_conferir("geladeira de quem ta falido", gel.estoque.values().reduce(func(a: int, b: int) -> int: return a + b) <= 4 and gel.estoque.leite_estragado == 1, gel.estoque)
	est.barriga = 50.0
	est.vida = 80.0
	var fala: String = gel.comer("leite_estragado")
	_conferir("o leite faz mal", est.vida < 80.0 and "queijo" in fala, fala)
	for i in 20:
		gel.repor_um()
	_conferir("e o leite nao volta", gel.estoque.leite_estragado == 0, gel.estoque)
	_conferir("nada de comida no bau de casa", est.bau.all(func(e: Dictionary) -> bool: return e.is_empty() or k_itens.LISTA[e.item].tipo != "comida"))
	est.vida = 100.0


func _testar_a_bicicleta() -> void:
	var bike: Node2D = cena.get_node("Bicicleta")
	await _ir(21.5, 28.6)
	_conferir("bicicleta na frente de casa", "bicicleta" in _dica(), _dica())
	await _apertar(KEY_E)
	_conferir("subiu", j.bicicleta == bike and not bike.visible)
	Input.action_press("andar_direita")
	await _quadros(30)
	var correndo: float = j.velocity.length()
	Input.action_release("andar_direita")
	_conferir("mais rapida que a pe, sem exagero", correndo > 200.0 and correndo < 300.0, correndo)
	await _apertar(KEY_E)
	_conferir("desceu, e ela ficou la", j.bicicleta == null and bike.visible and bike.position.distance_to(j.position) < 80.0)


func _testar_o_banheiro() -> void:
	for n: String in ["DaPizzaria", "DeCasa", "DaCelaB"]:
		est.banheiro_ate = 0.0
		var vaso: Node2D = cena.get_node("Banheiros/" + n)
		j.position = vaso.position + Vector2(0, 26)
		await _quadros(6)
		_conferir("vaso: " + n, "banheiro" in _dica(), _dica())
		vaso.interagir()
		await _quadros(5)
		_conferir("fica parado", j.parado())
		await _quadros(200)
		_conferir("aliviado", k_banheiro.aliviado() and not k_banheiro.com_vontade() and not j.parado())


func _testar_o_caminhao() -> void:
	var cel: Control = cena.get_node("Tela/Celular")
	var cam: Node2D = cena.get_node("Caminhao")
	await _hora(12.0)
	_limpar(est.mochila)
	_limpar(est.bau)
	est.dinheiro_limpo = 2000_00
	cel._tela = cel.Tela.FEIRAO
	var queijo: int = est.quantos_tem("queijo", est.despensa)
	cel._comprar("queijo")
	cel._comprar("coxinha")
	cel._comprar("lanterna")
	_conferir("diz a hora do caminhao", "13:0" in cel.recado, cel.recado)
	_conferir("nada chega na hora", est.quantos_tem("queijo", est.despensa) == queijo and not est.tem("coxinha") and est.a_caminho("coxinha") == 1 and not cam.visible)
	var tinha: int = est.dinheiro_limpo
	cel._comprar("lanterna")
	_conferir("lanterna repetida nao", est.dinheiro_limpo == tinha and "tem um" in cel.recado, cel.recado)
	cel._comprar("coxinha")
	_conferir("comida repetida pode", est.a_caminho("coxinha") == 2)
	await _ir(20.5, 21.0)
	await _passar(70.0)
	_conferir("o caminhao vem e encosta", await _ate(func() -> bool: return cam.encostado(), 6) and "Feirão" in cena.get_node("Metas").agora().get("texto", ""), cena.get_node("Metas").agora())
	await _ir(25.0, 25.0)
	_conferir("dica das compras", "pegar as compras" in _dica(), _dica())
	await _apertar(KEY_E)
	_conferir("pegou tudo", est.quantos_tem("queijo", est.despensa) > queijo and est.quantos_tem("coxinha") == 2 and est.tem("lanterna") and est.compras.is_empty(), est.mochila)
	_conferir("nada foi para o bau de casa", est.bau.all(func(e: Dictionary) -> bool: return e.is_empty()))
	_conferir("e ele vai embora", await _ate(func() -> bool: return not cam.visible, 7))
	# Mochila cheia: o resto espera
	for e in est.mochila:
		e.item = "bola"
		e.quantos = est.limite(est.mochila)
	cel._comprar("banana")
	await _passar(70.0)
	await _ate(func() -> bool: return cam.encostado(), 6)
	cam.interagir()
	_conferir("sem espaco, fica no caminhao", est.a_caminho("banana") == 1 and cam.encostado())
	await _passar(200.0)
	_conferir("ninguem buscou: volta amanha", est.compras[0].quando > rel.minutos + 300.0 and not cam.encostado(), est.compras)
	_limpar(est.mochila)
	await _hora(23.5, 4)
	_conferir("de noite, so de manha", is_equal_approx(fposmod(k_caminhao.previsao(), 1440.0), 7 * 60.0), k_caminhao.previsao())
	est.compras.clear()
	await _ate(func() -> bool: return not cam.visible, 7)
	_conferir("mercadinho mais barato", cena.get_node("Mercadinho").preco("chinelo") < k_itens.LISTA.chinelo.preco)


func _testar_o_paulinho() -> void:
	await _hora(3.0, 5)
	var par: Node = cena.get_node("Parceiro")
	_conferir("de madrugada ele ta na esquina", await _ate(func() -> bool: return par._aqui(par._ele), 5))
	await _ate(func() -> bool: return par._ele.chegou(), 5)
	_conferir("so tem um Paulinho", gente.pessoas().filter(func(p: Node2D) -> bool: return p.aparencia() == k_gente.ZE).size() == 1)
	var cel: Control = cena.get_node("Tela/Celular")
	cel._tela = cel.Tela.BECO
	cel._comprar("semente")
	_conferir("a semente nao cai no bunker", not est.tem("semente", est.sementes) and "esquina" in cel.recado, cel.recado)
	await _passar(25.0)
	_conferir("avisa onde pegar", par.onde() != Vector2.INF)
	await _ir(par._ele.position.x / T, par._ele.position.y / T + 1.0)
	_conferir("dica do Paulinho", "Paulinho" in _dica(), _dica())
	await _apertar(KEY_E)
	await _responder("Vim buscar")
	_conferir("entregou na mao", est.tem("semente") and est.compras.is_empty(), tela._fala)
	await _responder("Fechou")
	var respeito: int = est.respeito
	await _responder("Toca aqui")
	_conferir("o toque vale respeito", est.respeito == respeito + 1)
	await _responder("É nóis")
	_conferir("um toque por dia", not _tem_resposta("Toca aqui"))
	est.suspeita = 60.0
	await _responder("Dá a visão")
	_conferir("a visao fala do que importa", "visado" in tela._fala, tela._fala)
	await _responder("Valeu")
	await _responder("Tira os cana")
	_conferir("a policia sai de perto", gente.policiais().all(func(p: Node2D) -> bool: return p.fase != 0))
	await _responder("Partiu")
	est.suspeita = 0.0
	_limpar(est.mochila)


func _testar_os_jeitos() -> void:
	await _hora(11.0, 6)
	for quem: int in k_jeitos.LISTA:
		est.dinheiro_limpo = 500_00
		_conferir("jeito: " + k_falas.NOMES[quem], k_gente.e_morador(quem) and k_jeitos.pode(quem))
		for sorte in [0.0, 0.99]:
			var fala: String = k_jeitos.fazer(quem, sorte)
			for linha in fala.split("\n"):
				_conferir("cabe no balao", ThemeDB.fallback_font.get_string_size(linha, 0, -1, 15).x < 568, linha) if ThemeDB.fallback_font.get_string_size(linha, 0, -1, 15).x >= 568 else null
			_conferir("duas linhas", fala.count("\n") <= 1, fala) if fala.count("\n") > 1 else null
		_conferir("uma vez por dia", not k_jeitos.pode(quem))
	est.jeitos.clear()
	est.dinheiro_limpo = 0
	_conferir("sem dinheiro, nem oferece", not k_jeitos.pode(6) and k_jeitos.pode(4))
	est.dinheiro_limpo = 100_00
	est.suspeita = 50.0
	var val: Node2D = gente._criar(Vector2i(30, 21), false, 6)
	piz.quer_conversar.emit(val)
	await _quadros(3)
	await _responder("cabelo")
	_conferir("a Val muda o visual", est.suspeita < 45.0 and est.dinheiro_limpo == 75_00, [est.suspeita, est.dinheiro_limpo])
	await _responder("Valeu")
	_conferir("acabou a conversa", not tela.visible)
	est.radio_ate = 0.0
	k_jeitos.fazer(2, 0.0)
	_conferir("o Tiao mostra a policia no mapa", k_usos.com_radio())


func _testar_a_revista() -> void:
	_limpar(est.mochila)
	est.suspeita = 0.0
	var limpo: float = k_policia.chance_de_parar()
	est.guardar("pacote")
	_conferir("sem nada, a chance e menor", limpo > 0.05 and limpo < k_policia.chance_de_parar() / 2.0, [limpo, k_policia.chance_de_parar()])
	_limpar(est.mochila)
	var guarda: Node2D = gente.policiais()[0]
	guarda.sair()
	guarda.fase = 0
	guarda.conversando = false
	est.suspeita = 20.0
	await _ir(33.5, 21.0)
	guarda.position = Vector2(31.0, 21.0) * T
	pol.olhar(guarda, 0.0)
	_conferir("parou mesmo sem nada", pol.perseguindo())
	_conferir("e veio revistar", await _ate(func() -> bool: return tela.visible, 7) and tela._opcoes.size() == 2, tela._fala)
	await _responder("Tô limpo")
	_conferir("limpo: libera, e a suspeita desce", not pol.perseguindo() and est.suspeita < 18.0 and est.preso.is_empty(), est.suspeita)
	_conferir("cabo e sargento diferentes", k_policia.chance(1, k_gente.CABO) > k_policia.chance(1, k_gente.CABO + 1))


func _testar_as_provas() -> void:
	await _hora(14.0, 7)
	var cx: Node2D = cena.get_node("Evidencias")
	pri._cafe_ate = -1.0
	pri._cafe_em = rel.minutos + 500.0
	for p in gente.policiais():
		p.position = Vector2(5, 50) * T
	est.suspeita = 70.0
	j.position = cx.position + Vector2(0, 34)
	await _quadros(6)
	_conferir("sem o kit nao da", "kit" in _dica(), _dica())
	est.guardar("kit_provas")
	await _quadros(4)
	_conferir("avisa que ela ta olhando", "olhando" in _dica(), [_dica(), pri.alguem_vendo()])
	pri.sair_para_o_cafe()
	_conferir("a delegada vai para a sala dela", await _ate(func() -> bool: return not pri.alguem_vendo() and pri._delegada.chegou(), 20), pri._delegada.position / T)
	await _quadros(5)
	_conferir("e fecha a porta", not pri.sala.aberta)
	for p in gente.policiais():
		p.position = Vector2(5, 50) * T
	_conferir("agora da", "sumir" in _dica() and not "olhando" in _dica(), _dica())
	cx.interagir()
	await _quadros(30)
	_conferir("fica parado mexendo", cx.apagando() and j.parado() and not est.tem("kit_provas"))
	await _quadros(320)
	_conferir("a suspeita despenca", est.suspeita < 40.0 and not cx.apagando() and k_evidencias.vazia(), est.suspeita)
	await _passar(100.0)
	_conferir("ela volta para o balcao", await _ate(func() -> bool: return pri._delegada.chegou() and pri.alguem_vendo(), 20), pri._delegada.position / T)
	# De novo, com ela olhando
	est.provas_ate = 0.0
	est.suspeita = 60.0
	est.guardar("kit_provas")
	est.guardar("pacote")
	cx.interagir()
	await _quadros(5)
	_conferir("visto: preso em flagrante", est.preso.get("motivo", "") == "provas" and not est.tem("pacote") and est.preso.fianca >= 400_00, est.preso)
	viagem._usar()
	viagem._usar()
	await _quadros(5)
	viagem.fechar()
	tela.encerrar()
	pri.soltar("")
	est.multa = 0
	await _quadros(5)


func _testar_a_carga() -> void:
	var carga: Node2D = cena.get_node("Carga")
	est.respeito = 200
	for tipo: String in ["carro", "caminhao"]:
		est.carga = {"tipo": tipo, "ponto": carga.PONTOS.keys()[0], "pedem": 10, "levou": 0, "valor": 0, "de": rel.minutos, "ate": rel.minutos + 300.0}
		_conferir("encosta: " + tipo, await _ate(func() -> bool: return carga.encostado(), 8))
		_limpar(est.mochila)
		for i in 6:
			est.guardar("pacote")
		cena.get_node("Bicicleta").position = Vector2(60, 50) * T
		var sujo: int = est.dinheiro_sujo
		carga.interagir()
		_conferir("a pe nao carrega", est.carga.levou == 0 and "bicicleta" in carga.dica())
		cena.get_node("Bicicleta").position = carga.position + Vector2(80, 40)
		carga.interagir()
		_conferir("levou seis e pagou", est.carga.levou == 6 and est.dinheiro_sujo > sujo)
		for i in 4:
			est.guardar("pacote")
		carga.interagir()
		_conferir("cheio: vai embora", est.carga.is_empty() and await _ate(func() -> bool: return not carga.visible, 8))


func _testar_os_pedintes() -> void:
	var ped: Node = cena.get_node("Pedintes")
	var folha: Sprite2D = gente.pessoas()[0].get_node("Sprite2D")
	_conferir("a folha tem quadro para todo mundo", folha.hframes * 32 == folha.texture.get_width() and folha.hframes == (k_gente.DA_RUA + k_gente.QUANTOS_DA_RUA) * 4 and k_falas.NOMES.size() * 4 == folha.hframes, folha.hframes)
	await _hora(15.0, 4)
	_limpar(est.mochila)
	piz.aberta = true
	est.pedintes = {}
	est.dinheiro_limpo = 100_00
	rel.calma = 0.0
	ped._quer_vir = true
	_conferir("um morador de rua entra", await _entrou_alguem(ped), [piz.aberta, pol.em_batida, rel.hora(), rel.calma, est.preso, ped._quer_vir, est.dia_do_pedinte, ped._ele])
	if not ped._aqui(ped._ele):
		return
	ped._ele.position = Vector2(22.5, 17.5) * T
	await _quadros(60)
	await _ir(ped._ele.position.x / T - 0.9, ped._ele.position.y / T)
	_conferir("da para falar com ele", k_falas.NOMES[ped._quem] in _dica(), _dica())
	var quem: int = ped._quem
	await _apertar(KEY_E)
	_conferir("ajudar, negar ou expulsar", tela.visible and tela._opcoes.size() == 3)
	var fama: float = est.popularidade
	await _responder("por minha conta")
	_conferir("a pizza sai do bolso dele", est.dinheiro_limpo == 100_00 - ped.preco() and est.popularidade > fama and ped._ele.carregando != "" and est.pedintes[quem].ajudas == 1, est.dinheiro_limpo)
	await _responder("Bom apetite")
	_conferir("e ele vai embora com ela", not tela.visible and not ped._aqui(ped._ele) and est.dia_do_pedinte == rel.dia())
	# Volta para agradecer
	est.pedintes[quem].volta = rel.dia() + 2
	est.pedintes[quem].traz = 60_00
	rel.calma = 0.0
	await _quadros(5)
	_conferir("antes do dia, nada", not ped._aqui(ped._ele) and ped.quem_agradece() < 0)
	await _hora(15.0, 6)
	piz.aberta = true
	est.dinheiro_limpo = 0
	rel.calma = 0.0
	_conferir("dias depois, ele volta", await _entrou_alguem(ped) and ped._quem == quem)
	tela.abrir(ped._ele)
	_conferir("agradece com dinheiro, uma vez so", "R$ 60" in tela._fala and est.dinheiro_limpo == 60_00 and ped.quem_agradece() < 0, tela._fala)
	await _responder("Que bom")
	# Sem dinheiro, nao tem como pagar; e ser grosso custa fama
	est.dinheiro_limpo = 0
	rel.calma = 0.0
	ped._quer_vir = true
	await _entrou_alguem(ped)
	tela.abrir(ped._ele)
	fama = est.popularidade
	_conferir("sem dinheiro, sem pizza de graca", not _tem_resposta("por minha conta"))
	await _responder("Vaza")
	_conferir("grosseria pega mal", est.popularidade < fama)
	tela.encerrar()
	var ajudou := 0
	for i in 200:
		est.pedintes = {}
		ped._ajudou(ped.VOLTA_PELA_PIZZA, ped.TRAZ_PELA_PIZZA, 0.0)
		ajudou += 1 if est.pedintes[ped._quem].volta > 0 else 0
	_conferir("nem todos voltam", ajudou > 90 and ajudou < 150, ajudou)
	est.pedintes = {}


## Outras coisas do bairro tambem gastam o sossego: aqui, so ele conta.
func _entrou_alguem(ped: Node) -> bool:
	return await _ate(func() -> bool:
		rel.calma = 0.0
		return ped._aqui(ped._ele), 2)
