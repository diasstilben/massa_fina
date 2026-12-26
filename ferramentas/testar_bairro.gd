extends SceneTree
# Testa o bairro: mercadinho, feira, chuva, dias especiais, vizinhos e boatos. Sem janela.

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
var cal: GDScript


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
	est = root.get_node("Estado")
	rel = root.get_node("Relogio")
	cal = load("res://scripts/calendario.gd")
	piz._proximo_comprador = 9999.0
	for n: String in ["Assaltantes", "DonaCida", "Missoes", "Propina", "Rival", "Metas", "Encomendas", "Historia"]:
		cena.get_node(n).process_mode = Node.PROCESS_MODE_DISABLED
	est.no_esquema = true
	await _quadros(5)
	await _testar_mercadinho()
	await _testar_chuva()
	await _testar_dias()
	await _testar_vizinhos()
	print("FALHAS: %d" % falhas)
	quit(falhas)


func _testar_mercadinho() -> void:
	var loja: Node2D = cena.get_node("Mercadinho")
	var prateleira: Control = cena.get_node("Tela/TelaMercado")
	rel.minutos = 6 * 60.0
	await _ir(68.5, 20.3)
	_conferir("de madrugada esta fechado", "abre das 7h" in _dica() and not gente.bloqueada(j.position), _dica())
	rel.minutos = 10 * 60.0
	await _quadros(3)
	_conferir("de dia, abre", _dica() == "E: entrar no mercadinho", _dica())
	loja.interagir()
	_conferir("abre a prateleira", prateleira.visible and j.ocupado and prateleira._itens().size() == 20)
	est.dinheiro_limpo = 100_00
	var farinha: int = est.quantos_tem("farinha", est.despensa)
	prateleira._usar()
	_conferir("ingrediente vai para a despensa, mais barato que no Feirao", est.quantos_tem("farinha", est.despensa) == farinha + 5 and est.dinheiro_limpo == 100_00 - loja.preco("farinha") and loja.preco("farinha") < load("res://scripts/itens.gd").LISTA.farinha.preco, est.dinheiro_limpo)
	while est.gastar("chinelo", est.bau) or est.gastar("chinelo"):
		pass
	prateleira._escolher(prateleira._itens().find("chinelo"))
	prateleira._usar()
	_conferir("coisa vai para a mochila", est.tem("chinelo"), prateleira.recado)
	est.dinheiro_limpo = 0
	est.dinheiro_sujo = 100_00
	est.gastar("chinelo")
	prateleira._usar()
	_conferir("so com dinheiro sujo, nao leva", est.quantos_tem("chinelo") == 0 and "Falta" in prateleira.recado, prateleira.recado)
	while est.gastar("queijo", est.despensa) or est.gastar("queijo"):
		pass
	est.divida = 0
	_conferir("sem dinheiro e sem queijo, vende fiado", loja.vende_fiado("queijo") and loja.comprar("queijo").certo and est.tem("queijo", est.despensa) and est.divida == loja.preco("queijo"), est.divida)
	_conferir("fiado, so o que acabou", not loja.vende_fiado("queijo") and not loja.vende_fiado("chinelo"))
	est.divida = 0
	for i in range(prateleira._itens().size()):
		prateleira._escolher(i)
	prateleira._mover(1, 0)
	_conferir("o cursor nao sai da prateleira", prateleira.escolhido == 19)
	prateleira.fechar()


func _testar_chuva() -> void:
	var bairro: Node = cena.get_node("Bairro")
	rel.minutos = 2 * 1440.0 + 12 * 60
	var antes: int = gente._quantos_agora()
	bairro.chover(30.0, 200.0)
	await _quadros(3)
	_conferir("avisa antes de chover", bairro._avisou_da_chuva and not cal.chovendo())
	rel.minutos += 40.0
	await _quadros(20)
	_conferir("chove", cal.chovendo() and cena.get_node("Tela/Chuva").visible and est.contadores.chuva == 1)
	_conferir("menos gente na rua", gente._quantos_agora() < antes, [antes, gente._quantos_agora()])
	_conferir("a policia enxerga metade", cal.olho_da_policia() == 0.5)
	await _ir(18.5, 35.0)
	await _quadros(60)
	var chuva: Control = cena.get_node("Tela/Chuva")
	var tetos: Array[Rect2] = chuva.na_tela()
	var na_tela := func(quadro: Vector2) -> Vector2: return chuva.get_viewport().get_canvas_transform() * (quadro * T)
	_conferir("de dentro de casa se ve a chuva la fora, e so la", chuva.visible and chuva.no_seco(na_tela.call(Vector2(18.5, 35.0)), tetos) and not chuva.no_seco(na_tela.call(Vector2(18.5, 28.0)), tetos), tetos)
	var onde := j.position
	cena.trocar_de_andar(true)
	await _quadros(3)
	_conferir("do bunker, nao", not chuva.visible)
	cena.trocar_de_andar(false)
	j.position = onde
	rel.minutos += 200.0
	await _quadros(3)
	_conferir("e para", not cal.chovendo())


func _testar_dias() -> void:
	_conferir("feira no domingo, jogo e festa", cal.do_dia(7) == "feira" and cal.do_dia(14) == "feira" and cal.do_dia(10) == "jogo" and cal.do_dia(13) == "festa" and cal.do_dia(24) == "jogo" and cal.do_dia(8) == "")
	var feira: Node2D = cena.get_node("Feira")
	rel.minutos = 6 * 1440.0 + 9 * 60
	await _ir(47.8, 33.2)
	_conferir("domingo de manha tem barraca", rel.dia_da_semana() == "Domingo" and _dica() == "E: comprar na feira" and cena.lugar_em(j.position) == "Praça", _dica())
	_conferir("pela metade do preco", feira.preco("queijo") == load("res://scripts/itens.gd").LISTA.queijo.preco / 2, feira.preco("queijo"))
	rel.minutos = 6 * 1440.0 + 15 * 60
	await _quadros(3)
	_conferir("de tarde ela vai embora", _dica() == "" and not cena.get_node("Bairro").visible, _dica())
	var preco: int = est.preco_do_pacote("pacote_gringa")
	rel.minutos = 12 * 1440.0 + 18 * 60
	await _quadros(3)
	_conferir("na festa o pacote vale mais", est.preco_do_pacote("pacote_gringa") > preco and cena.get_node("LuzDaFogueira").visible, est.preco_do_pacote("pacote_gringa"))
	rel.minutos = 9 * 1440.0 + 17 * 60
	await _quadros(3)
	_conferir("no jogo, a policia nao olha", cal.olho_da_policia() == 0.0 and gente._quantos_agora() <= 4 and not cena.get_node("LuzDaFogueira").visible, gente._quantos_agora())
	rel.minutos = 9 * 1440.0 + 13 * 60
	_conferir("antes do jogo, corre para a pizzaria", cal.espera_do_cliente() < 1.0)


func _testar_vizinhos() -> void:
	var vistos := {}
	for i in 400:
		vistos[gente.morador()] = true
	_conferir("treze moradores", vistos.size() == 13 and vistos.keys().max() == 23 and not vistos.has(9), vistos.keys())
	var boatos: GDScript = load("res://scripts/boatos.gd")
	est.curiosidade = 0.0
	est.rival = 0.0
	est.suspeita = 0.0
	est.chuva_de = 0.0
	rel.minutos = 1440.0 + 600
	_conferir("sem novidade, sem boato", boatos.um() == "", boatos.um())
	est.rival = 40.0
	_conferir("boato do Marreco", "40%" in boatos.um(), boatos.um())
	var fonte: Font = ThemeDB.fallback_font
	est.curiosidade = 50.0
	est.suspeita = 50.0
	rel.minutos = 12 * 1440.0 - 700
	var longos := []
	for i in 60:
		if fonte.get_string_size(boatos.um(), HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x > 566.0:
			longos.append(boatos.um())
	_conferir("boatos cabem numa linha", longos.is_empty(), longos)
