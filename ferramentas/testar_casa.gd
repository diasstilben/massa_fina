extends SceneTree
# Testa a casa (faxina e reforma) e o uso das coisas da mochila. Sem janela.

const T := 32
const VISITA := 9
const TRABALHANDO := 11
var falhas := 0
var j: Node2D
var cena: Node2D
var piz: Node2D
var gente: Node2D
var bunker: Node2D
var est: Node
var rel: Node
var tela: Control
var usos: Node


func _initialize() -> void:
	seed(3)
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


func _ir(x: float, y: float) -> void:
	j.position = Vector2(x, y) * T
	await _quadros(4)


func _dica() -> String:
	return j.get_node("Dica").text if j.get_node("Dica").visible else ""


func _responder(trecho: String) -> void:
	for i in tela._opcoes.size():
		if trecho in tela._opcoes[i].texto:
			tela._idade_da_fala = 1000.0
			tela._escolher(i)
			tela._usar()
			await _quadros(3)
			return
	_conferir("tem a resposta " + trecho, false, tela._opcoes.map(func(o: Dictionary) -> String: return o.texto))


func _falar_com(p: Node2D) -> void:
	j.position = p.position + Vector2(0, 26)
	await _quadros(4)
	p.interagir()
	await _quadros(2)


## Deixa a mochila so com isto.
func _levar(itens: Array) -> void:
	est._esvaziar(est.mochila, 6)
	for item: String in itens:
		est.guardar(item)


func _rodar() -> void:
	cena = load("res://cenas/cidade.tscn").instantiate()
	root.add_child(cena)
	j = cena.get_node("Jogador")
	piz = cena.get_node("Pizzaria")
	gente = cena.get_node("Gente")
	bunker = cena.get_node("Bunker")
	tela = cena.get_node("Tela/TelaConversa")
	usos = cena.get_node("Usos")
	est = root.get_node("Estado")
	rel = root.get_node("Relogio")
	for n: String in ["Assaltantes", "DonaCida", "Missoes", "Propina", "Rival", "Metas", "Encomendas", "Historia"]:
		cena.get_node(n).process_mode = Node.PROCESS_MODE_DISABLED
	est.no_esquema = true
	rel.minutos = 12 * 60.0
	await _quadros(5)
	await _testar_casa()
	await _testar_luz()
	await _testar_rua()
	print("FALHAS: %d" % falhas)
	quit(falhas)


func _testar_casa() -> void:
	var casa: GDScript = load("res://scripts/casa.gd")
	var obras: GDScript = load("res://scripts/obras.gd")
	var cantos: Array = cena.get_node("Casa/Baguncas").get_children()
	_conferir("comeca com sete cantos baguncados", cantos.size() == 7 and cantos.all(func(b: Node2D) -> bool: return b.visible) and est.bagunca.size() == 7)
	_conferir("todos em lugar livre", cantos.all(func(b: Node2D) -> bool: return not gente.bloqueada(b.position)), cantos.filter(func(b: Node2D) -> bool: return gente.bloqueada(b.position)).map(func(b: Node2D) -> String: return b.name))
	est.dinheiro_limpo = 9000_00
	_conferir("sem faxina, sem reforma", not obras.melhorar("reforma") and "faxina" in obras.falta_antes("reforma"))
	est.energia = 100.0
	casa.acordar()
	_conferir("dormir na bagunca cansa", est.energia == 79.0, est.energia)
	await _ir(17.6, 34.9)
	_conferir("da para catar", _dica() == "E: catar as latas", _dica())
	var antes: int = est.dinheiro_limpo
	j._alvo_mais_perto().interagir()
	await _quadros(3)
	_conferir("tinha dinheiro embaixo das latas", est.dinheiro_limpo == antes + 12_00 and est.bagunca.size() == 6)
	est.guardar("vassoura")
	await _ir(18.6, 36.0)
	_conferir("com vassoura, varre", _dica() == "E: varrer tudo", _dica())
	j._alvo_mais_perto().interagir()
	await _quadros(3)
	_conferir("a casa toda de uma vez", casa.limpa() and est.contadores.faxina == 7 and est.tem("raspadinha") and est.tem("fita") and est.tem("vassoura"))
	est.vida = 50.0
	est.energia = 100.0
	casa.acordar()
	_conferir("casa limpa descansa mais", est.energia == 100.0 and est.vida == 60.0, est.vida)
	_conferir("agora da para reformar", obras.melhorar("reforma") and obras.melhorar("reforma") and obras.melhorar("reforma") and obras.no_maximo("reforma"))
	_conferir("e a suspeita cai mais rapido", casa.esquecimento() > 2.0, casa.esquecimento())


func _testar_luz() -> void:
	var quadro: Node2D = bunker.quadro_de_luz()
	est.usou.emit("fita")
	_conferir("longe da caixa, a fita fica na mochila", est.tem("fita"))
	cena.trocar_de_andar(true)
	j.position = quadro.global_position + Vector2(0, 30)
	await _quadros(3)
	quadro._cair()
	_conferir("caiu o disjuntor", not quadro.ligado)
	est.usou.emit("fita")
	_conferir("a fita religa e segura", quadro.ligado and quadro.cai_em >= 2999.0 and not est.tem("fita"), quadro.cai_em)
	quadro.gasto = 0.0
	est.usou.emit("chave_de_fenda")
	quadro.gastar(500.0)
	_conferir("com gato, a luz nao gasta", est.gato and quadro.gasto == 0.0)
	usos.descobrir_o_gato()
	_conferir("a companhia corta e multa", not est.gato and quadro.cortada and not quadro.ligado and quadro.conta() == 80_00, quadro.conta())
	quadro.interagir()
	_conferir("pagou, voltou", quadro.ligado and not quadro.cortada)
	cena.trocar_de_andar(false)


func _testar_rua() -> void:
	est.usou.emit("bola")
	_conferir("bola dentro da pizzaria, nao", usos._dia_da_bola == 0 and usos.na_rua.call() == false)
	await _ir(20.0, 21.0)
	var policial: Node2D = gente.policiais()[0]
	policial.position = j.position + Vector2(200, 0)
	policial._caminho.clear()
	policial._pausa = 9.0
	var fama: float = est.popularidade
	est.usou.emit("bola")
	_conferir("o guarda vai jogar", policial.sem_conversa > 55.0 and est.popularidade > fama, policial.sem_conversa)
	fama = est.popularidade
	est.usou.emit("bola")
	_conferir("uma pelada por dia", est.popularidade <= fama)
	est.guardar("radinho")
	est.usou.emit("radinho")
	await _quadros(3)
	_conferir("o radinho mostra a policia no mapa", not est.tem("radinho") and usos.escuta().size() == gente.policiais().size() and cena.get_node("Tela/Minimapa").marcas.size() >= 3 + usos.escuta().size())
	rel.minutos += 730.0
	await _quadros(3)
	_conferir("a pilha acaba", usos.escuta().is_empty())
	var pol: GDScript = load("res://scripts/policia.gd")
	est.suspeita = 0.0
	var antes: float = pol.chance_de_enganar()
	est.guardar("bigode")
	est.usou.emit("bigode")
	_conferir("o bigode engana melhor", pol.chance_de_enganar() > antes and not est.tem("bigode"), [antes, pol.chance_de_enganar()])
	rel.minutos = 9 * 1440.0 + 600.0
	fama = est.popularidade
	est.usou.emit("camisa")
	_conferir("a camisa, no dia do jogo", est.popularidade > fama)
	est.usou.emit("camisa")
	_conferir("so uma vez", est.popularidade < fama + 4.0)
	for item: String in ["fita", "chave_de_fenda", "bola", "camisa", "vassoura", "chinelo", "pe_de_cabra", "adubo"]:
		_conferir("tem recado para " + item, est.FORA_DE_HORA.has(item)) if not est.FORA_DE_HORA.has(item) else null
