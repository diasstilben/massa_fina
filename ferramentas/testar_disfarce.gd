extends SceneTree
# Testa o policial a paisana nas encomendas, as cinco plantas e o jogo salvo de antes delas.
# Sem janela.

const T := 32
var falhas := 0
var j: Node2D
var cena: Node2D
var piz: Node2D
var gente: Node2D
var bunker: Node2D
var est: Node
var rel: Node
var metas: Node
var tela: Control
var historia: Node
var encomendas: Node
var policia: Node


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


func _ate(condicao: Callable, segundos: float) -> bool:
	for i in int(segundos * 60):
		if condicao.call():
			return true
		await physics_frame
	return false


func _dica() -> String:
	return j.get_node("Dica").text if j.get_node("Dica").visible else ""


## A resposta que tem esse trecho.
func _responder(trecho: String) -> void:
	for i in tela._opcoes.size():
		if trecho in tela._opcoes[i].texto:
			tela._escolher(i)
			tela._idade_da_fala = 1000.0
			await _apertar(KEY_E)
			return
	_conferir("achar a resposta " + trecho, false, tela._opcoes)


func _rodar() -> void:
	cena = load("res://cenas/cidade.tscn").instantiate()
	root.add_child(cena)
	j = cena.get_node("Jogador")
	piz = cena.get_node("Pizzaria")
	gente = cena.get_node("Gente")
	bunker = cena.get_node("Bunker")
	metas = cena.get_node("Metas")
	tela = cena.get_node("Tela/TelaConversa")
	historia = cena.get_node("Historia")
	encomendas = cena.get_node("Encomendas")
	policia = cena.get_node("Policia")
	est = root.get_node("Estado")
	rel = root.get_node("Relogio")
	est.no_esquema = true
	for n: String in ["Assaltantes", "DonaCida", "Missoes", "Propina", "Rival", "Metas", "Historia"]:
		cena.get_node(n).process_mode = Node.PROCESS_MODE_DISABLED
	est.contar("oferta")
	policia._folga_da_revista = 9999.0
	for p in gente.policiais():
		p.position = Vector2(70, 12) * T
		p._caminho.clear()
		p._pausa = 9999.0
	await _quadros(5)
	_testar_chances()
	await _testar_fregues()
	await _testar_paisana()
	_testar_plantas()
	_testar_save_antigo()
	print("FALHAS: %d" % falhas)
	quit(falhas)


func _testar_chances() -> void:
	est.suspeita = 100.0
	est.contadores.encomenda = 0
	_conferir("as primeiras entregas sao tranquilas", encomendas.chance_de_disfarce() == 0.0)
	est.contadores.encomenda = encomendas.ENTREGAS_TRANQUILAS
	var alta: float = encomendas.chance_de_disfarce()
	est.suspeita = 0.0
	var baixa: float = encomendas.chance_de_disfarce()
	_conferir("depois ha risco, maior com a suspeita alta", baixa > 0.0 and alta > baixa and alta < 0.6, [baixa, alta])
	var quantos := 0
	for i in 400:
		est.encomenda = {"item": "pacote", "quantos": 1, "ponto": "na praça", "fechada": false, "ate": rel.minutos + 300, "paga": 9000}
		encomendas.aceitar()
		quantos += 1 if encomendas.disfarcado() else 0
		encomendas._encerrar()
	_conferir("mais ou menos uma em cada sete", quantos > 35 and quantos < 90, quantos)


## Fecha uma encomenda e chega perto do fregues, com a mercadoria.
func _esperando(cana: bool) -> Node2D:
	cena.get_node("Tela/Celular")._fila.clear()
	est._esvaziar(est.mochila, est.mochila.size())
	est.encomenda = {"item": "pacote", "quantos": 2, "ponto": "na praça", "fechada": false, "ate": rel.minutos + 300, "paga": 20000}
	encomendas.aceitar()
	est.encomenda.policia = cana
	est.guardar("pacote")
	est.guardar("pacote")
	var f: Node2D = encomendas._fregues
	j.position = f.position + Vector2(0, 30)
	cena.get_node("Bicicleta").position = f.position + Vector2(40, 30)
	await _quadros(6)
	return f


func _testar_fregues() -> void:
	est.suspeita = 0.0
	est.dinheiro_sujo = 0
	est.respeito = 10
	var f := await _esperando(false)
	_conferir("ele puxa assunto quando chega perto", encomendas._ja_falou)
	await _apertar(KEY_E)
	_conferir("abre a conversa, sem entregar", tela.visible and est.quantos_tem("pacote") == 2 and tela._opcoes.size() == 3, tela._opcoes.size())
	await _responder("quem te mandou")
	_conferir("responde ao teste, uma vez so", tela._fala in Falas.FREGUES_RESPONDE and tela._opcoes.size() == 2, tela._fala)
	await _responder("na mão")
	_conferir("era cliente: paga", not tela.visible and est.dinheiro_sujo > 0 and not est.tem("pacote") and not encomendas.tem() and est.respeito == 14, [est.dinheiro_sujo, est.respeito])
	f = await _esperando(false)
	await _apertar(KEY_E)
	await _responder("vai embora")
	_conferir("largar cliente custa respeito", not encomendas.tem() and est.quantos_tem("pacote") == 2 and est.respeito == 12, est.respeito)


func _testar_paisana() -> void:
	var f := await _esperando(true)
	await _apertar(KEY_E)
	_conferir("a paisana puxa conversa de policia", tela._fala in Falas.PAISANA, tela._fala)
	await _responder("quem te mandou")
	_conferir("e se entrega no teste", tela._fala in Falas.PAISANA_RESPONDE, tela._fala)
	await _responder("vai embora")
	_conferir("desconfiar salva e da respeito", not encomendas.tem() and est.quantos_tem("pacote") == 2 and est.respeito == 13 and est.preso.is_empty(), est.respeito)

	f = await _esperando(true)
	_conferir("azar na corrida: preso", not encomendas.correr(f, 0.99) and not est.preso.is_empty() and not encomendas.tem() and not est.tem("pacote"))
	await _soltar()
	f = await _esperando(true)
	est.suspeita = 0.0
	_conferir("sorte na corrida: escapa sem a mercadoria", encomendas.correr(f, 0.0) and est.preso.is_empty() and not est.tem("pacote") and is_equal_approx(est.suspeita, encomendas.SUSPEITA_DE_CORRER), est.suspeita)
	f = await _esperando(true)
	await _apertar(KEY_E)
	await _responder("na mão")
	_conferir("mostrou: voz de prisao, com duas saidas", tela.visible and tela._fala in Falas.PAISANA_PRENDE and tela._opcoes.size() == 2, tela._fala)
	await _responder("Perdi")
	_conferir("se entregar: vai para a cela", await _ate(func() -> bool: return not est.preso.is_empty(), 3) and not encomendas.tem() and not est.tem("pacote"))
	await _soltar()


## Pula a cena do camburao e sai da cela.
func _soltar() -> void:
	var cela: Control = cena.get_node("Tela/TelaPrisao")
	await _ate(func() -> bool: return cela.visible, 3)
	_conferir("a cena da prisao conhece o motivo", cela.FRASES.has(est.preso.motivo) and cela.NA_PLACA.has(est.preso.motivo), est.preso.motivo)
	for i in 4:
		await _apertar(KEY_E)
	cela.hide()
	if tela.visible:
		tela.fechar()
	cena.get_node("Prisao").soltar("")
	j.ocupado = false
	await _quadros(5)
	est.contadores.erase("prisao")
	est.suspeita = 0.0


func _testar_plantas() -> void:
	var nomes := Itens.a_venda("semente").map(func(s: String) -> String: return Itens.LISTA[s].nome.trim_prefix("Semente de "))
	_conferir("as cinco, da mais fraca para a melhor", nomes == ["Prensado", "Soltinho", "Flor", "Gringa", "Gorila Roxo"], nomes)
	var antes := 0
	for s: String in Itens.a_venda("semente"):
		var folha: Dictionary = Itens.LISTA[Itens.LISTA[s].folha]
		var venda: int = Itens.LISTA[folha.pacote].venda
		_conferir("%s vende por mais" % Itens.LISTA[s].nome, venda > antes and Itens.regiao(s) != Itens.regiao(Itens.LISTA[s].folha), venda)
		antes = venda
	var plantas: Texture2D = load("res://arte/plantas.png")
	_conferir("todas tem desenho no canteiro", plantas.get_size() == Vector2(23 * 32, 48), plantas.get_size())
	est.respeito = 0
	_conferir("sem respeito, so o Prensado", encomendas.tipos() == ["pacote"])
	est.respeito = 120
	_conferir("o dono da rua planta todas", encomendas.tipos().size() == 5, encomendas.tipos())


func _testar_save_antigo() -> void:
	var saves: GDScript = load("res://scripts/saves.gd")
	var antigo := {"estado": {"mochila": [{"item": "folha_braba", "quantos": 2}, {}], "encomenda": {"item": "pacote_dourada"}}, "cena": {"canteiros": [["semente_braba", 3], ["semente", 1]]}}
	var novo: Dictionary = saves._atualizar(antigo)
	_conferir("jogo antigo troca Braba por Flor e Dourada por Gringa", novo.estado.mochila[0].item == "folha_flor" and novo.estado.encomenda.item == "pacote_gringa" and novo.cena.canteiros == [["semente_flor", 3], ["semente", 1]], novo)
