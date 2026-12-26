extends SceneTree
# Testa o que quebra e tem conserto, o disjuntor da pizzaria, a mochila grande e os lugares
# de guardar que crescem. Sem janela.

const T := 32
var falhas := 0
var j: Node2D
var cena: Node2D
var piz: Node2D
var est: Node
var rel: Node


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


func _apertar(tecla: Key) -> void:
	for descendo in [true, false]:
		var ev := InputEventKey.new()
		ev.physical_keycode = tecla
		ev.keycode = tecla
		ev.pressed = descendo
		root.push_input(ev)
	await _quadros(3)


func _ir(x: float, y: float) -> void:
	j.position = Vector2(x, y) * T
	await _quadros(4)


func _dica() -> String:
	return j.get_node("Dica").text if j.get_node("Dica").visible else ""


func _rodar() -> void:
	cena = load("res://cenas/cidade.tscn").instantiate()
	root.add_child(cena)
	current_scene = cena
	await _quadros(10)
	est = root.get_node("Estado")
	rel = root.get_node("Relogio")
	j = cena.get_node("Jogador")
	piz = cena.get_node("Pizzaria")
	cena.get_node("Assaltantes").set_physics_process(false)
	var pol: Node = cena.get_node("Policia")
	pol._folga_da_revista = 99999.0
	pol._folga = 99999.0
	piz.set_process(false)
	est.entrar_no_esquema()
	load("res://scripts/metas.gd").pular_tutorial()
	rel.minutos = (2 * 24 + 13) * 60.0
	await _testar_o_disjuntor()
	await _testar_o_forno()
	await _testar_a_bicicleta()
	await _testar_a_lavadora()
	await _testar_a_mochila()
	_testar_os_lugares()
	_testar_salvar()
	print("FIM falhas: ", falhas)
	quit(falhas)


func _testar_o_disjuntor() -> void:
	var dis: Node2D = cena.get_node("Disjuntor")
	var forno: Node2D = piz.fornos[0]
	var metas: Node = cena.get_node("Metas")
	_conferir("comeca ligado", dis.ligado and not dis.escuridao.visible and not piz.sem_luz())
	est.contadores.pizza = 0
	piz.aberta = true
	dis.cai_em = 0.1
	rel.calma = 0.0
	await _quadros(20)
	_conferir("nas primeiras pizzas nao cai", dis.ligado)
	est.contadores.pizza = 9
	est.quebrado = "forno"
	await _quadros(20)
	_conferir("nem com outra coisa quebrada", dis.ligado)
	est.quebrado = ""
	rel.calma = 0.0
	await _quadros(20)
	_conferir("cai a luz da pizzaria", not dis.ligado and piz.sem_luz() and dis.escuridao.visible)
	_conferir("escurece so a pizzaria", dis.comodos.size() > 0 and dis.comodos.all(func(r: Rect2) -> bool: return r.end.y <= 20.5 * T), dis.comodos)
	_conferir("o quadro do bunker nem percebe", not cena.get_node("Bunker").no_escuro())
	forno.sabor = "mucarela"
	forno.tempo = 1.0
	await _quadros(30)
	_conferir("no escuro o forno para", forno.tempo == 1.0, forno.tempo)
	_conferir("a barra explica", "luz" in metas.perigo().get("texto", ""), metas.perigo())
	await _ir(24.2, 20.6)
	_conferir("da para religar da calcada", "religar" in _dica(), _dica())
	await _apertar(KEY_E)
	await _quadros(20)
	_conferir("religou, de graca", dis.ligado and not dis.escuridao.visible and forno.tempo > 1.0 and dis.cai_em > 800.0)
	forno.sabor = ""
	est.guardar("fita")
	est.usou.emit("fita")
	_conferir("a fita segura", not est.tem("fita") and dis.cai_em > 1000.0, dis.cai_em)
	piz.aberta = false


func _testar_o_forno() -> void:
	var k: GDScript = load("res://scripts/defeitos.gd")
	var forno: Node2D = piz.fornos[0]
	var aguenta: int = k.COISAS.forno.aguenta
	est.desgaste = {}
	est.quebrou_em = 0
	for i in aguenta - 1:
		k.usar("forno", 0.0)
	_conferir("novo nao quebra", est.quebrado == "")
	k.usar("forno", 0.9)
	_conferir("gasto, pode ou nao quebrar", est.quebrado == "")
	est.quebrado = "lavadora"
	k.usar("forno", 0.0)
	_conferir("duas coisas ao mesmo tempo, nunca", est.quebrado == "lavadora")
	est.quebrado = ""
	_conferir("uma hora quebra", k.usar("forno", 0.0) and forno.quebrado())
	_conferir("forno quebrado nao conta como livre", piz.forno_livre() != forno)
	est.dinheiro_limpo = 200_00
	await _ir(forno.position.x / T, forno.position.y / T + 1.2)
	_conferir("mostra o preco", "consertar (R$ 150)" in forno.dica(), forno.dica())
	est.guardar("chave_de_fenda")
	_conferir("com chave de fenda sai mais barato", "R$ 40" in forno.dica(), forno.dica())
	forno.interagir()
	_conferir("consertou", not forno.quebrado() and est.dinheiro_limpo == 160_00 and est.desgaste.forno == 0)
	for i in aguenta + 5:
		k.usar("bicicleta", 0.0)
	_conferir("no mesmo dia, mais nada quebra", est.quebrado == "")
	est.desgaste.forno = aguenta - 2
	est.usou.emit("chave_de_fenda")
	_conferir("a chave de fenda faz a revisao", est.desgaste.forno == 0 and est.dinheiro_limpo == 140_00, [est.desgaste, est.dinheiro_limpo, est.resposta])


func _testar_a_bicicleta() -> void:
	var bike: Node2D = cena.get_node("Bicicleta")
	est._esvaziar(est.mochila, 6)
	est.quebrado = "bicicleta"
	est.dinheiro_limpo = 0
	await _ir(21.5, 28.6)
	_conferir("sem dinheiro, gambiarra", "gambiarra" in _dica(), _dica())
	await _apertar(KEY_E)
	_conferir("a gambiarra segura um pouco", est.quebrado == "" and est.desgaste.bicicleta > 10 and j.bicicleta == null, est.desgaste)
	await _apertar(KEY_E)
	_conferir("e ja da para pedalar", j.bicicleta == bike)
	var usos: int = est.desgaste.bicicleta
	await _apertar(KEY_E)
	_conferir("cada passeio gasta", j.bicicleta == null and est.desgaste.bicicleta == usos + 1)


func _testar_a_lavadora() -> void:
	var maquina: Node2D = cena.get_node("Bunker").lavadora()
	est.quebrado = "lavadora"
	est.dinheiro_limpo = 220_00
	maquina.interagir()
	_conferir("conserta a maquina de lavar", est.quebrado == "" and est.dinheiro_limpo == 0)


func _testar_a_mochila() -> void:
	var tela: Control = cena.get_node("Tela/TelaBau")
	est._esvaziar(est.mochila, 6)
	await _apertar(KEY_F)
	_conferir("sem mochila grande, F so avisa", not tela.visible and est.bolsa.is_empty())
	_conferir("vende uma so", not est.ja_tem("mochila_grande") and "mochila_grande" in Array(load("res://scripts/itens.gd").a_venda("coisa")))
	est.guardar("mochila_grande")
	_conferir("comprou: 12 lugares nas costas", est.bolsa.size() == 12 and est.ja_tem("mochila_grande") and not est.tem("mochila_grande"))
	await _apertar(KEY_F)
	_conferir("F abre", tela.visible and tela._bau.size() == 12)
	await _apertar(KEY_F)
	_conferir("F fecha", not tela.visible and not j.ocupado)
	for i in 6:
		est.mochila[i].item = "raspadinha"
		est.mochila[i].quantos = 5
	est.mochila[0].quantos = est.limite(est.mochila)
	for e: Dictionary in est.mochila:
		e.quantos = est.limite(est.mochila)
	_conferir("cheia, passa para a grande", est.guardar("pacote") and est.bolsa[0].item == "pacote")
	_conferir("e vale como carregado", est.tem("pacote") and est.carrega_ilegal() and est.quantos_ilegais() == 1)
	_conferir("nao da a volta", not est.mover(est.bolsa, 0, est.mochila) and est.quantos_tem("pacote") == 1)
	est.mochila[2].clear()
	_conferir("abriu lugar, vai para a mao", est.mover(est.bolsa, 0, est.mochila) and est.mochila[2].item == "pacote" and est.bolsa[0].is_empty())
	est.mover(est.mochila, 2, est.bolsa)
	est.mochila[2].clear()
	est.bolsa[0].item = "pacote"
	est.bolsa[0].quantos = 1
	_conferir("a policia tambem olha nela", est.perder_ilegais() == 1 and not est.carrega_ilegal())
	est.guardar("pacote")
	est.mover(est.mochila, 2, est.bolsa)


## O que e novo volta do jogo salvo, e um jogo antigo, sem nada disso, tambem abre.
func _testar_salvar() -> void:
	est.quebrado = "bicicleta"
	est.desgaste = {"forno": 7}
	est.bolsa[3].item = "taco"
	est.bolsa[3].quantos = 1
	var dados: Dictionary = bytes_to_var(var_to_bytes(est.para_salvar()))
	est.recomecar()
	_conferir("jogo novo comeca sem mochila grande e inteiro", est.bolsa.is_empty() and est.quebrado == "" and est.desgaste.is_empty())
	est.devolver(dados)
	_conferir("volta a mochila e o defeito", est.bolsa.size() == 12 and est.tem("taco") and est.quebrado == "bicicleta" and est.desgaste.forno == 7)
	for novo: String in ["bolsa", "quebrado", "desgaste", "quebrou_em", "pedintes"]:
		dados.erase(novo)
	est.recomecar()
	est.devolver(dados)
	_conferir("jogo antigo abre", est.bolsa.is_empty() and est.quebrado == "" and est.guardar("chinelo"))


func _testar_os_lugares() -> void:
	est.dinheiro_limpo = 10000_00
	for nome: String in ["bau", "estante", "bau_do_bunker", "despensa", "sementes"]:
		var lista: Array = est.get(nome)
		var antes := lista.size()
		var vezes := 0
		while est.aumentar_bau(lista) and vezes < 9:
			vezes += 1
		_conferir(nome + " cresce ate o maximo", lista.size() > antes and lista.size() == est.maior_tamanho(lista) and est.preco_do_bau(lista) == -1, [antes, lista.size()])
	_conferir("a mochila grande nao cresce", not est.aumentar_bau(est.bolsa) and est.bolsa.size() == 12)
