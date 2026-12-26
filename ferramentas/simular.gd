extends SceneTree
# Um robo joga dias inteiros, sem janela, para acertar precos e ritmo. Ele nao anda: cada
# tarefa custa o tempo que uma pessoa levaria. Mostra o caixa e a suspeita dia a dia.
# Uso: godot --headless --fixed-fps 10 --path . -s ferramentas/simular.gd -- <honesto|crime> <dias> <semente>

const T := 32
const PASSO := 0.1
const BALCAO := Vector2(18.5, 13.5)
const NO_BUNKER := Vector2(14.5, 85.0)
var estilo := "crime"
var dias := 7
var cena: Node2D
var est: Node
var rel: Node
var j: Node2D
var piz: Node
var bunker: Node
var enc: Node
var tela: Control
var obras: GDScript
var encomendas: GDScript
var itens: GDScript
var policia: GDScript
var forno: Node
var ocupado := 0.0
var fazer := Callable()
var agora := 0.0
var falando := 0.0
var conta := {}
var avisos := {}
var quando_sujo := -1.0
var parado := 0.0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	estilo = args[0]
	dias = int(args[1])
	seed(int(args[2]))
	Engine.physics_ticks_per_second = 10
	_rodar()


func _somar(o_que: String, quanto := 1.0) -> void:
	conta[o_que] = conta.get(o_que, 0.0) + quanto


func _rodar() -> void:
	est = root.get_node("Estado")
	rel = root.get_node("Relogio")
	obras = load("res://scripts/obras.gd")
	encomendas = load("res://scripts/encomendas.gd")
	itens = load("res://scripts/itens.gd")
	policia = load("res://scripts/policia.gd")
	cena = load("res://cenas/cidade.tscn").instantiate()
	root.add_child(cena)
	j = cena.get_node("Jogador")
	piz = cena.get_node("Pizzaria")
	bunker = cena.get_node("Bunker")
	enc = cena.get_node("Encomendas")
	tela = cena.get_node("Tela/TelaConversa")
	forno = cena.get_node("Forno")
	for quem: String in ["Pizzaria", "Policia", "Bunker", "Historia", "Assaltantes", "DonaCida", "Propina", "Rival", "Missoes", "Entregas", "Encomendas"]:
		if cena.get_node(quem).has_signal("avisou"):
			cena.get_node(quem).avisou.connect(func(t: String, _a = 0, _b = 0, _c = 0, _d = 0) -> void:
				var curto := t.get_slice("\n", 0).left(44)
				avisos[curto] = avisos.get(curto, 0) + 1)
	# Escondida, a cena nao gasta tempo desenhando
	cena.hide()
	for c: Node in cena.get_node("Tela").get_children():
		if c.name not in ["TelaConversa"]:
			c.process_mode = Node.PROCESS_MODE_DISABLED
	for n: String in ["Guia", "Som", "Ambiente"]:
		if cena.has_node(n):
			cena.get_node(n).process_mode = Node.PROCESS_MODE_DISABLED
	cena.get_node("Tela").hide()
	for i in 3:
		await physics_frame
	j.position = BALCAO * T
	var dia: int = rel.dia()
	print("%s: dia | limpo | sujo | pizzas | pacotes | suspeita | fama | respeito | obras | parado" % estilo)
	while rel.dia() <= dias and Time.get_ticks_msec() < 58000:
		await physics_frame
		agora += PASSO
		_viver()
		if rel.dia() != dia:
			dia = rel.dia()
			print("%d | %d | %d | %d | %d | %d | %d | %d | %d | %d s" % [dia - 1, est.dinheiro_limpo / 100, est.dinheiro_sujo / 100, est.contadores.get("pizza", 0), est.contadores.get("especial", 0), est.suspeita, est.popularidade, est.respeito, obras.total(), parado])
			parado = 0.0
	print("conta: ", conta)
	var linhas := avisos.keys().filter(func(k: String) -> bool: return not k.begins_with("+") and not k.begins_with("Uma de"))
	linhas.sort_custom(func(a: String, b: String) -> bool: return avisos[a] > avisos[b])
	print("avisos: ", ", ".join(linhas.slice(0, 34).map(func(k: String) -> String: return "%dx %s" % [avisos[k], k])))
	print("%.0f s de jogo em %.0f s" % [agora, Time.get_ticks_msec() / 1000.0])
	quit()


func _gastar_tempo(segundos: float, onde: Vector2, depois: Callable) -> void:
	ocupado = segundos
	fazer = depois
	j.position = onde * T


func _viver() -> void:
	# Quem veio falar com ele vem primeiro
	if tela.visible:
		falando += PASSO
		if falando > 3.0:
			falando = 0.0
			tela._idade_da_fala = 1000.0
			_responder()
		return
	falando = 0.0
	# Preso, espera na cela
	if not est.preso.is_empty():
		var viagem: Control = cena.get_node("Tela/TelaPrisao")
		if viagem.visible:
			_somar("PRESO no dia %d: %s, multa %d" % [rel.dia(), est.preso.motivo, est.multa / 100])
			viagem.fechar()
			ocupado = 0.0
			fazer = Callable()
		return
	if ocupado > 0.0:
		ocupado -= PASSO
		if ocupado <= 0.0 and fazer.is_valid():
			var f := fazer
			fazer = Callable()
			f.call()
		return
	if est.barriga < 35.0:
		est.pagar(18_00, false, "Marmita")
		est.comer(70.0)
	if piz.policia.em_batida:
		_somar("batidas")
		if est.dinheiro_sujo >= policia.SUBORNO:
			piz.policia.subornar()
		ocupado = 5.0
		return
	var h: float = rel.hora()
	if (h >= 23.5 or h < 7.0) and piz.clientes().is_empty():
		_somar("noites")
		cena._dormir()
		_comprar_obras()
		ocupado = 3.0
		return
	if not piz.aberta and piz.no_horario() and not piz.interditada():
		_gastar_tempo(3.0, BALCAO, func() -> void:
			if not piz.aberta:
				piz.alternar())
		return
	if _consertar() or _atender() or _cozinha() or est.no_esquema and _plantacao() or est.no_esquema and _corres():
		return
	parado += PASSO


## Religa o disjuntor e conserta o que quebrou.
func _consertar() -> bool:
	var disjuntor: Node = cena.get_node("Disjuntor")
	if not disjuntor.ligado:
		_somar("quedas de luz")
		_gastar_tempo(10.0, BALCAO, disjuntor.interagir)
		return true
	if est.quebrado == "forno" or est.quebrado == "lavadora":
		_somar("quebrou: " + est.quebrado)
		_gastar_tempo(8.0, BALCAO, func() -> void: load("res://scripts/defeitos.gd").consertar(est.quebrado))
		return true
	return false


## Escolhe como uma pessoa razoavel escolheria.
func _responder() -> void:
	var textos: Array = tela._opcoes.map(func(o: Dictionary) -> String: return o.texto)
	var boa := -1
	for trecho: String in ["pular o tutorial", "Fechado, R$", "Fechado.", "Passar por baixo", "Pago a fiança", "cumprir a pena", "RG falso", "orégano da pizzaria", "cafezinho? (", "Leva, moço", "É pra já", "Tá guardado"]:
		for i in textos.size():
			if trecho in textos[i] and boa < 0:
				boa = i
	if boa < 0:
		boa = randi() % textos.size()
	tela._escolher(boa)
	tela._usar()


func _atender() -> bool:
	for p in piz.clientes():
		if p.fase == 2:
			_gastar_tempo(6.0, BALCAO, func() -> void:
				if is_instance_valid(p) and p.fase == 2:
					if p.suspeito:
						_vender(p)
					else:
						p.humor = 1 if randf() < 0.7 else 0
						p.atender())
			return true
	return false


func _vender(p: Node) -> void:
	p.vontade = piz.sortear_vontade(p)
	if p.vontade == "" or estilo == "honesto":
		p.sair()
		return
	p.quantos = randi_range(1, clampi(piz.quantos_pacotes(p.vontade), 1, 3))
	for i in p.quantos:
		if est.quantos_tem(p.vontade) < p.quantos and est.gastar(p.vontade, est.estante):
			est.guardar(p.vontade)
	if est.quantos_tem(p.vontade) >= p.quantos:
		if quando_sujo < 0.0:
			quando_sujo = agora
			_somar("minutos ate a primeira venda suja", agora / 60.0)
		p.receber_no_balcao()
	else:
		p.sair()


func _cozinha() -> bool:
	if j.carregando:
		for p in piz.clientes():
			if p.fase == 4 and p.pedido == j.carregando:
				_gastar_tempo(4.0, BALCAO, func() -> void:
					if is_instance_valid(p) and p.fase == 4 and j.carregando == p.pedido:
						j.carregando = ""
						p.receber())
				return true
		if not piz.alguem_espera(j.carregando):
			j.carregando = ""
	if forno.pronta() and j.carregando == "":
		_gastar_tempo(2.0, BALCAO, func() -> void:
			if forno.queimada():
				forno.jogar_fora()
				_somar("queimadas")
			elif forno.sabor:
				j.carregando = forno.tirar())
		return true
	if piz.pedidos and forno.sabor == "" and j.carregando == "":
		if piz.qual_da_para_fazer() < 0:
			var falta: String = piz.falta_para(piz.pedidos[0])
			var loja: Node = cena.get_node("Mercadinho")
			var preco: int = loja.preco(falta)
			if est.dinheiro_limpo >= preco or loja.vende_fiado(falta):
				if not est.pagar(preco, false, "Ingrediente"):
					est.divida += preco
					_somar("fiado")
				_somar("ingredientes", preco / 100.0)
				for i in itens.LISTA[falta].porcoes:
					est.guardar(falta, est.despensa)
				ocupado = 5.0
				return true
			_somar("sem dinheiro para ingrediente")
			return false
		_gastar_tempo(5.0, BALCAO, func() -> void:
			if piz.pedidos and piz.qual_da_para_fazer() >= 0 and forno.sabor == "":
				forno.por(piz.separar_ingredientes()))
		return true
	return false


func _plantacao() -> bool:
	if estilo == "honesto" or piz.para_atender() > 0 or forno.sabor:
		return false
	var trabalho := []
	for c in bunker.canteiros():
		if c.com_praga() or c.fase == 3 or c.fase == 2 and c.agua < 8.0 or c.fase == 1 and _semente():
			trabalho.append(c)
	var folhas: bool = ["folha", "folha_soltinho", "folha_flor", "folha_gringa", "folha_gorila"].any(func(f: String) -> bool: return est.quantos_tem(f) >= 2)
	var maquina: Node = bunker.lavadora()
	var lavar: int = mini(mini(est.dinheiro_sujo - 200_00, est.espaco_no_caixa), maquina.capacidade()) / 10_00 * 10_00
	if not bunker.quadro_de_luz().ligado:
		trabalho.append(null)
	if trabalho.is_empty() and not folhas and not maquina.pronta() and not (maquina.valor == 0 and lavar >= 40_00):
		return _comprar_canteiro()
	_somar("descidas")
	_gastar_tempo(9.0 + 2.0 * trabalho.size(), NO_BUNKER, func() -> void:
		if not bunker.quadro_de_luz().ligado:
			bunker.quadro_de_luz().interagir()
		for c in trabalho:
			if c == null:
				continue
			for k in 3:
				if c.com_praga():
					c._tirar_praga()
			if c.fase == 3:
				c._colher()
			if c.fase == 1 and _semente():
				var s := _semente()
				if s == "muda":
					_somar("mudas")
				elif not est.tem(s, est.sementes):
					est.pagar(itens.LISTA[s].preco)
				else:
					est.gastar(s, est.sementes)
				if s != "muda":
					est.guardar(s, est.sementes)
				c.plantar(s)
			if c.fase == 2:
				c.agua = c.agua_dura()
		bunker.get_node("Mesa").interagir()
		if maquina.pronta():
			maquina.interagir()
		if maquina.valor == 0 and lavar >= 40_00:
			maquina.lavar(lavar)
		j.position = BALCAO * T)
	return true


## A melhor semente que ele tem ou consegue comprar.
func _semente() -> String:
	if est.tem("muda"):
		return "muda"
	for s: String in ["semente_gorila", "semente_gringa", "semente_flor", "semente_soltinho", "semente"]:
		if est.tem(s, est.sementes) or est.liberado(s) and est.dinheiro_limpo >= itens.LISTA[s].preco + (200_00 if s != "semente" else 0):
			return s
	return ""


func _comprar_canteiro() -> bool:
	for c in bunker.canteiros():
		if c.fase == 0 and est.dinheiro_limpo > 600_00:
			c.interagir()
			_somar("canteiros")
			ocupado = 3.0
			return true
	return false


func _corres() -> bool:
	if estilo == "honesto" or not encomendas.tem() or piz.para_atender() > 0:
		return false
	var e: Dictionary = est.encomenda
	if not e.fechada:
		if piz.quantos_pacotes(e.item) >= e.quantos:
			enc.aceitar()
			ocupado = 3.0
			return true
		return false
	while est.quantos_tem(e.item) < e.quantos and est.gastar(e.item, est.estante):
		est.guardar(e.item)
	if not encomendas.na_mochila() or enc._fregues == null:
		return false
	var onde: Vector2 = enc._fregues.position / T + Vector2(0, 0.8)
	_gastar_tempo(22.0, onde - Vector2(4, 0), func() -> void:
		if encomendas.tem() and is_instance_valid(enc._fregues):
			enc.entregar(enc._fregues)
			_somar("encomendas")
		_gastar_tempo(18.0, BALCAO, Callable()))
	return true


func _comprar_obras() -> void:
	for o: String in ["fama", "receita", "forno", "contador", "lavadora", "estufa", "irrigacao", "bunker_maior", "varanda", "salao"]:
		var do_bunker: bool = o in ["lavadora", "estufa", "irrigacao", "bunker_maior"]
		if do_bunker and estilo == "honesto" or obras.no_maximo(o):
			continue
		var tem: int = est.dinheiro_limpo
		# Guarda o do aluguel
		var guarda := 550_00
		if tem - guarda >= obras.preco(o) and obras.nivel(o) < 4:
			var preco: int = obras.preco(o)
			if obras.melhorar(o):
				_somar("obra " + o)
				_somar("gasto em obras", preco / 100.0)
