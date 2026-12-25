extends SceneTree
# Testa metas, dicas, obras, varanda e veiculos. Sem janela.

const T := 32
var falhas := 0
var j: Node2D
var cena: Node2D
var piz: Node2D
var est: Node
var metas: Node
var obras: GDScript


func _initialize() -> void:
	seed(9)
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


func _apertar(tecla: int) -> void:
	for apertada in [true, false]:
		_tecla(tecla, apertada)
		await _quadros(3)


func _ir(x: float, y: float) -> void:
	j.position = Vector2(x, y) * T
	await _quadros(4)


func _dica() -> String:
	return j.get_node("Dica").text if j.get_node("Dica").visible else ""


func _rodar() -> void:
	obras = load("res://scripts/obras.gd")
	cena = load("res://cenas/cidade.tscn").instantiate()
	root.add_child(cena)
	j = cena.get_node("Jogador")
	piz = cena.get_node("Pizzaria")
	piz._proximo_comprador = 9999.0
	metas = cena.get_node("Metas")
	est = root.get_node("Estado")
	# A chegada do Ze e o tutorial ficam em testar_historia.gd
	est.no_esquema = true
	await _quadros(5)
	# Ao meio-dia a pizzaria pode abrir
	root.get_node("Relogio").minutos = 12 * 60.0
	await _testar_casa_e_roupas()
	await _testar_metas()
	_testar_perigos()
	await _testar_obras()
	await _testar_varanda()
	await _testar_lavagem()
	await _testar_veiculos()
	print("FALHAS: %d" % falhas)
	quit(falhas)


func _testar_casa_e_roupas() -> void:
	var sprite: Sprite2D = j.get_node("Sprite2D")
	_conferir("comeca em casa, de roupa normal", cena.lugar_em(j.position) == "Casa" and j.roupa == "casa" and sprite.texture == j.roupas.casa, j.position / T)
	var casa: Node2D = cena.get_node("Portas/PortaDaCasa")
	var pizzaria: Node2D = cena.get_node("Portas/PortaDaPizzaria")
	_conferir("a casa fica de frente para a pizzaria", absf(casa.position.x - pizzaria.position.x) <= T and casa.position.y > pizzaria.position.y)
	# Da porta de casa ate o balcao, andando de verdade
	await _ir(19.5, 31)
	_tecla(KEY_W, true)
	await _quadros(120)
	_tecla(KEY_W, false)
	_conferir("e so atravessar a rua", j.position.y < 21 * T and j.roupa == "casa", j.position / T)
	await _apertar(KEY_E)
	_tecla(KEY_W, true)
	await _quadros(40)
	_tecla(KEY_W, false)
	_conferir("na pizzaria vira pizzaiolo", cena.lugar_em(j.position) == "Pizzaria" and j.roupa == "pizzaria" and sprite.texture == j.roupas.pizzaria, j.position / T)
	cena.trocar_de_andar(true)
	await _quadros(3)
	_conferir("no bunker, macacao amarelo", j.roupa == "bunker" and sprite.texture == j.roupas.bunker)
	cena.trocar_de_andar(false)
	await _quadros(3)
	await _ir(30, 21)
	_conferir("na rua fica com a ultima roupa", j.roupa == "pizzaria")
	await _ir(19.5, 35)
	_conferir("em casa volta a roupa normal", j.roupa == "casa")


func _testar_lavagem() -> void:
	var maquina: Node2D = cena.get_node("Bunker/Lavadora")
	var tela: Control = cena.get_node("Tela/TelaLavar")
	cena.trocar_de_andar(true)
	est.dinheiro_limpo = 0
	est.dinheiro_sujo = 0
	est.espaco_no_caixa = 0
	est.suspeita = 0.0
	j.position = maquina.global_position + Vector2(0, 30)
	await _quadros(4)
	_conferir("dica da lavadora", _dica() == "E: lavar dinheiro", _dica())
	await _apertar(KEY_E)
	_conferir("sem dinheiro sujo nao abre", not tela.visible)
	est.dinheiro_sujo = 340_00
	est.espaco_no_caixa = 75_00
	await _apertar(KEY_E)
	_conferir("abre ja no que o caixa explica", tela.visible and tela._quanto == 70_00, tela._quanto)
	for i in 20:
		await _apertar(KEY_D)
	_conferir("nao passa do que cabe na maquina", tela._quanto == 100_00, tela._quanto)
	await _apertar(KEY_Q)
	_conferir("Q volta para o que cabe no caixa", tela._quanto == 70_00)
	await _apertar(KEY_E)
	_conferir("lavando, sem suspeita", not tela.visible and maquina.lavando() and est.dinheiro_sujo == 270_00 and est.suspeita == 0.0 and est.espaco_no_caixa == 5_00)
	maquina.interagir()
	_conferir("no meio da lavagem nao sai nada", est.dinheiro_limpo == 0 and maquina.lavando())
	maquina.resta = 0.05
	await _quadros(8)
	await _apertar(KEY_E)
	_conferir("sai limpo, menos a taxa", est.dinheiro_limpo == 56_00 and est.extrato[0].motivo == "Vendas no balcão" and maquina.valor == 0, est.dinheiro_limpo)
	_conferir("passar do caixa levanta suspeita", maquina.lavar(100_00) and absf(est.suspeita - 19.0) < 0.5 and est.espaco_no_caixa == 0, est.suspeita)
	_conferir("uma lavagem por vez", not maquina.lavar(10_00) and est.dinheiro_sujo == 170_00)
	maquina.valor = 0
	est.obras.lavadora = 2
	_conferir("obra lava mais de cada vez", maquina.capacidade() == 170_00, maquina.capacidade())
	est.obras.erase("lavadora")
	est.suspeita = 0.0

	# --- a barra explica a venda ---
	piz.esvaziar()
	est.contadores.clear()
	est.guardar("pacote", est.estante)
	_conferir("pacote parado: manda abrir a pizzaria", "pizzaria" in metas.agora().get("texto", ""), metas.agora())
	var p: Node2D = piz._gente.pessoas().filter(func(q: Node) -> bool: return not q.policial)[0]
	p.virar_cliente(0, 0)
	p.pedido = "pacote"
	p._caminho.clear()
	p._sentar()
	p._esperar(4, 90.0)
	_conferir("pediram a especial: manda buscar", "bunker" in metas.agora().texto, metas.agora())
	est.gastar("pacote", est.estante)
	est.guardar("pacote")
	_conferir("com ela na mochila: manda entregar", "Entregue" in metas.agora().texto and p.disponivel())
	var sujo: int = est.dinheiro_sujo
	p.interagir()
	_conferir("especial paga na hora, em dinheiro sujo", est.dinheiro_sujo == sujo + Itens.LISTA.pacote.venda and p._pago == "+R$ 60,00", p._pago)
	p.sair()
	j.carregando = "mucarela"
	p.virar_cliente(0, 0)
	p.pedido = "mucarela"
	p._caminho.clear()
	p._sentar()
	p._esperar(4, 90.0)
	_conferir("pizza na mao: manda levar", "Leve a pizza" in metas.agora().texto)
	var limpo: int = est.dinheiro_limpo
	p.interagir()
	piz.esvaziar()
	_conferir("pagou mesmo se a pizzaria esvaziar", est.dinheiro_limpo > limpo, est.dinheiro_limpo - limpo)
	cena.trocar_de_andar(false)
	await _quadros(4)


func _testar_metas() -> void:
	var barra: Control = cena.get_node("Tela/BarraDicas")
	metas.pular_ate("regar")
	_conferir("comeca ensinando a regar", metas.atual().conta == "regar" and metas.feito() == 0 and barra.visible)
	est.contar("regar", 2)
	await _quadros(100)
	await _ir(19.5, 13.4)
	await _apertar(KEY_E)
	_conferir("abrir cumpre a segunda meta", piz.aberta and metas.feito() == 1)
	await _quadros(100)
	_conferir("passa para a proxima", "abrir" in est.passos and metas.atual().conta == "anotar", metas.atual().texto)
	piz.alternar()
	piz.esvaziar()
	# Quem ja tinha feito um passo antes da hora nao precisa repetir
	est.contar("entregar")
	est.contar("anotar")
	est.contar("tirar")
	var limpo: int = est.dinheiro_limpo
	await _quadros(320)
	_conferir("aproveita o que ja foi feito, e paga o premio", metas.atual().conta == "colher" and est.dinheiro_limpo == limpo + 10_00, metas.atual().texto)
	await _apertar(KEY_H)
	_conferir("H esconde as dicas", barra.escondida)
	await _apertar(KEY_H)
	_conferir("H mostra de novo", not barra.escondida)
	var conhecidos := ["entrar", "ze", "descer", "encher", "encomenda", "abrir", "anotar", "tirar", "entregar", "pizza", "regar", "colher", "embalar", "especial", "lavar", "plantar", "obra", "veiculo"]
	_conferir("todo passo conta algo que existe", metas.PASSOS.all(func(p: Dictionary) -> bool: return p.conta in conhecidos))

	metas.pular_ate("")
	est.meta = 0
	est.contadores.pizza = 50
	est.meta_comecou_em = 50
	var primeira: Dictionary = metas.atual()
	_conferir("depois dos passos, a meta conta do zero", metas.feito() == 0 and primeira.quanto == 8, primeira.texto)
	est.meta += 400
	var longe: Dictionary = metas.atual()
	_conferir("a meta 400 ainda existe, e e maior", longe.quanto > primeira.quanto and longe.premio > primeira.premio, longe.texto)
	est.meta = 0
	metas.set_process(false)


func _testar_perigos() -> void:
	var fundos: Node = cena.get_node("Portas/PortaDosFundos")
	var forno: Node = cena.get_node("Forno")
	est.suspeita = 0.0
	est.barriga = 80.0
	_conferir("tudo bem, nenhum perigo", metas.perigo().is_empty(), metas.perigo())
	est.barriga = 10.0
	_conferir("avisa a fome", "fome" in metas.perigo().texto)
	est.suspeita = 80.0
	_conferir("suspeita vem antes da fome", "suspeita" in metas.perigo().texto)
	est.suspeita = 0.0
	cena.get_node("Bunker").canteiros()[0].sede = 200.0
	_conferir("avisa a planta com sede", "plantas" in metas.perigo().texto)
	forno.sabor = "mucarela"
	forno.tempo = forno.tempo_para_assar() + forno.tempo_para_queimar() * 0.6
	_conferir("pizza quase queimando vem antes", "forno" in metas.perigo().texto)
	forno.sabor = ""
	forno.tempo = 0.0
	cena.get_node("Bunker").canteiros()[0].sede = 0.0
	est.barriga = 80.0
	var p: Node2D = piz.chamar_cliente()
	p.fase = 2
	if not fundos.aberta:
		fundos.interagir()
	_conferir("fundos abertos com cliente", "fundos" in metas.perigo().texto, metas.perigo())
	fundos.interagir()
	p.sair()
	var i := 0
	for d: String in metas.DICAS + metas.DICAS_DO_CRIME:
		i += 1 if d.length() < 100 else 0
	_conferir("dicas cabem na barra", i == metas.DICAS.size() + metas.DICAS_DO_CRIME.size())


func _testar_obras() -> void:
	var tela: Control = cena.get_node("Tela/Celular")
	var forno: Node = cena.get_node("Forno")
	est.dinheiro_limpo = 100_00
	est.dinheiro_sujo = 0
	await _apertar(KEY_C)
	tela.abrir_em(8)
	await _apertar(KEY_E)
	_conferir("sem dinheiro nao tem obra", obras.nivel("forno") == 0 and est.dinheiro_limpo == 100_00, tela.recado)
	est.dinheiro_limpo = 220_00
	await _apertar(KEY_E)
	_conferir("obra no forno pelo celular", obras.nivel("forno") == 1 and est.dinheiro_limpo == 0, tela.recado)
	_conferir("forno assa mais rapido", is_equal_approx(forno.tempo_para_assar(), 9.0) and forno.tempo_para_queimar() > 12.0)
	_conferir("a proxima custa mais", obras.preco("forno") == 350_00, obras.preco("forno"))
	est.dinheiro_limpo = 1000_00
	_conferir("receita aumenta o preco", obras.melhorar("receita") and piz.preco_de("mucarela") == 26_00, piz.preco_de("mucarela"))
	await _apertar(KEY_Q)
	_conferir("aba do bunker", tela._ofertas()[0].id == "irrigacao")
	await _apertar(KEY_E)
	_conferir("obra do bunker so com dinheiro sujo", obras.nivel("irrigacao") == 0 and est.dinheiro_limpo == 720_00, tela.recado)
	est.dinheiro_sujo = 1000_00
	await _apertar(KEY_E)
	_conferir("irrigacao", obras.nivel("irrigacao") == 1 and est.dinheiro_limpo == 720_00)
	var c: Node = cena.get_node("Bunker").canteiros()[0]
	_conferir("agua dura mais", is_equal_approx(c.agua_dura(), 150.0))
	var antes: float = c.tempo_para_crescer()
	obras.melhorar("estufa")
	_conferir("planta cresce mais rapido", c.tempo_para_crescer() < antes)
	est.obras.fama = 60
	est.obras.forno = 60
	_conferir("nivel 60 nao quebra nada", forno.tempo_para_assar() >= 1.5 and piz.espera_do_cliente() > 1.0 and obras.preco("forno") > obras.preco("receita"), [forno.tempo_para_assar(), piz.espera_do_cliente()])
	_conferir("o negocio ganha nome", obras.titulo() == "Império da massa" and obras.proximo_titulo() == -1)
	est.obras.erase("fama")
	est.obras.forno = 1
	tela.abrir_em(7)
	await _quadros(3)
	await _apertar(KEY_C)


func _testar_varanda() -> void:
	var moveis: TileMapLayer = cena.get_node("ParedesEMoveis")
	var gente: Node = cena.get_node("Gente")
	est.dinheiro_limpo = 10000_00
	_conferir("comeca com 4 cadeiras e gramado livre", piz.quantas_cadeiras() == 4 and moveis.get_cell_source_id(Vector2i(28, 17)) == -1)
	await _ir(28.5, 17.5)
	for i in 3:
		obras.melhorar("varanda")
	await _quadros(4)
	_conferir("tres mesas na varanda", piz.quantas_cadeiras() == 10 and moveis.get_cell_source_id(Vector2i(28, 17)) >= 0 and moveis.get_cell_source_id(Vector2i(28, 13)) >= 0)
	_conferir("varanda para no maximo", obras.no_maximo("varanda") and not obras.melhorar("varanda"))
	_conferir("quem estava em cima sai da frente", j.position.y > 19 * T, j.position / T)
	var chega := true
	for i in range(4, 10):
		var caminho: PackedVector2Array = gente.caminho(Vector2(19, 20.5) * T, piz.CADEIRAS[i][1])
		chega = chega and caminho.size() > 0
	_conferir("da para chegar em toda cadeira nova", chega)
	# Um cliente completo do lado de fora
	var p: Node2D = gente.pessoas().filter(func(q: Node) -> bool: return not q.policial and q.fase == 0)[0]
	p.descanso = 0.0
	p.virar_cliente(0, 9)
	p.position = (Vector2(piz.BALCAO[0]) + Vector2(0.5, 0.5)) * T
	p._proximo = 9999
	await _quadros(3)
	p.atender()
	for i in 60 * 25:
		if p.fase == 4:
			break
		await physics_frame
	_conferir("cliente senta na varanda", p.fase == 4 and Rect2(26 * T, 13 * T, 5 * T, 6 * T).has_point(p.position), p.position / T)
	p.sair()
	piz.pedidos.clear()


func _testar_veiculos() -> void:
	var tela: Control = cena.get_node("Tela/Celular")
	var moto: Node2D = cena.get_node("Veiculos/moto")
	var carro: Node2D = cena.get_node("Veiculos/besouro")
	_conferir("moto escondida ate comprar", not moto.visible and cena.get_node("Veiculos/bicicleta").visible)
	est.dinheiro_limpo = 7500_00
	tela.mostrar()
	tela.abrir_em(9)
	tela._usar()
	_conferir("a bicicleta ja e dele", est.dinheiro_limpo == 7500_00, tela.recado)
	tela._escolher(1)
	tela._usar()
	tela._escolher(2)
	tela._usar()
	_conferir("compra moto e carro", est.dinheiro_limpo == 0 and moto.visible and carro.visible and est.veiculos.size() == 3, est.veiculos)
	tela._usar()
	_conferir("nao compra duas vezes", est.veiculos.size() == 3 and est.dinheiro_limpo == 0)
	tela.fechar()
	await _ir(moto.position.x / T, moto.position.y / T)
	_conferir("dica da moto", _dica() == "E: subir na moto", _dica())
	await _apertar(KEY_E)
	_tecla(KEY_D, true)
	await _quadros(8)
	_conferir("moto corre mais que a bicicleta", j.veiculo == moto and is_equal_approx(j.velocity.length(), 400.0), j.velocity.length())
	_tecla(KEY_D, false)
	await _apertar(KEY_E)
	_conferir("desce da moto", j.veiculo == null and moto.visible)
	await _ir(carro.position.x / T, carro.position.y / T)
	_conferir("dica do carro", _dica() == "E: entrar no Besouro", _dica())
	await _apertar(KEY_E)
	_conferir("dentro do carro", j.veiculo == carro and not j.get_node("Sprite2D").visible and j.get_node("NoVeiculo").texture == carro.folha)
	var x := j.position.x
	_tecla(KEY_D, true)
	await _quadros(30)
	_tecla(KEY_D, false)
	_conferir("carro anda na rua", j.position.x > x + 150, (j.position.x - x) / T)
	await _apertar(KEY_E)
	_conferir("carro fica virado para onde ia", carro.get_node("Sprite2D").frame_coords == Vector2i(0, 3) and j.get_node("CollisionShape2D").shape.size == Vector2(18, 10))
	est.recomecar()
	_conferir("recomecar zera tudo", est.obras.is_empty() and est.veiculos == ["bicicleta"] and est.meta == 0 and est.contadores.is_empty())
