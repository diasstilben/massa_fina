extends SceneTree
# Roda sem janela: joga a cena, confere as portas e se da para chegar em todo lugar.

const SAIDA := "user://"
const T := 32
var falhas := 0
var j: Node2D


func _initialize() -> void:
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


func _tecla(codigo: int, apertada: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = codigo
	ev.physical_keycode = codigo
	ev.pressed = apertada
	Input.parse_input_event(ev)


func _quadros(n: int) -> void:
	for i in n:
		await physics_frame


func _segurar(tecla: int, n: int) -> void:
	_tecla(tecla, true)
	await _quadros(n)
	_tecla(tecla, false)
	await _quadros(3)


func _ir(x: float, y: float) -> void:
	j.position = Vector2(x, y) * T
	await _quadros(4)


## Fica de um lado, confere que a porta fechada bloqueia, abre e atravessa.
func _atravessar(porta: Node2D, de: Vector2, tecla: int) -> void:
	var eixo := "x" if tecla in [KEY_A, KEY_D] else "y"
	var sinal := 1 if tecla in [KEY_D, KEY_S] else -1
	await _ir(de.x, de.y)
	await _segurar(tecla, 25)
	var antes: float = (porta.position[eixo] - j.position[eixo]) * sinal
	await _segurar(KEY_E, 2)
	var abriu: bool = porta.aberta
	await _segurar(tecla, 28)
	var depois: float = (j.position[eixo] - porta.position[eixo]) * sinal
	_conferir("%s: bloqueia, abre e da passagem" % porta.name, antes > 0 and abriu and depois > 16, [antes, abriu, depois])


func _rodar() -> void:
	var cena: Node2D = load("res://cenas/cidade.tscn").instantiate()
	root.add_child(cena)
	cena.get_node("Metas").process_mode = Node.PROCESS_MODE_DISABLED
	root.get_node("Estado").no_esquema = true
	# Ninguem para ele na rua no meio do teste
	cena.get_node("Policia")._folga_da_revista = 99999.0
	root.get_node("Relogio").calma = 99999.0
	j = cena.get_node("Jogador")
	var portas: Node = cena.get_node("Portas")
	var cobertura: CanvasItem = cena.get_node("Cobertura")
	var fundos: Node2D = portas.get_node("PortaDosFundos")
	await _quadros(10)
	_conferir("fundos escondidos no inicio", cobertura.visible)
	_gravar(cena)

	await _atravessar(fundos, Vector2(18.5, 12.8), KEY_A)
	_conferir("fundos aparecem com a porta aberta", not cobertura.visible)
	await _ir(15.4, 12.8)
	await _segurar(KEY_E, 2)
	_conferir("porta dos fundos fecha por dentro", not fundos.aberta and not cobertura.visible)
	await _atravessar(portas.get_node("PortaDaPizzaria"), Vector2(19, 18.8), KEY_S)
	_conferir("fundos escondidos de novo", cobertura.visible)
	_conferir("saiu para a calcada", j.position.y > 20 * T, j.position / T)
	await _atravessar(portas.get_node("PortaDaDelegacia"), Vector2(54, 21), KEY_W)
	await _atravessar(portas.get_node("PortaDoDelegado"), Vector2(58, 12.8), KEY_D)
	await _atravessar(portas.get_node("CelaA"), Vector2(47.5, 14), KEY_W)
	await _atravessar(portas.get_node("CelaB"), Vector2(51.5, 14), KEY_W)
	await _atravessar(portas.get_node("PortaDaCasa"), Vector2(19.5, 30.5), KEY_S)
	await _atravessar(portas.get_node("PortaDoQuarto"), Vector2(17.5, 36.5), KEY_S)
	await _atravessar(portas.get_node("PortaDoBanheiro"), Vector2(20.5, 40.8), KEY_D)

	await _ir(74, 21.5)
	await _segurar(KEY_D, 40)
	_conferir("beira do mapa segura o jogador", j.position.x < 76 * T, j.position / T)
	await _ir(35, 24)
	_tecla(KEY_D, true)
	_tecla(KEY_W, true)
	await _quadros(4)
	_conferir("diagonal nao e mais rapida", absf(j.velocity.length() - 180) < 1, j.velocity.length())
	_tecla(KEY_D, false)
	_tecla(KEY_W, false)
	_conferir("nome do lugar", cena.lugar_em(Vector2(54, 15) * T) == "Delegacia" and cena.lugar_em(Vector2(35, 24) * T) == "Rua")
	var est: Node = root.get_node("Estado")
	_conferir("reais", est.em_reais(0) == "R$ 0,00" and est.em_reais(150_00) == "R$ 150,00" and est.em_reais(1234567_89) == "R$ 1.234.567,89" and est.em_reais(-1005) == "-R$ 10,05", est.em_reais(1234567_89))
	_conferir("so paga se tiver", not est.pagar(100_01) and est.pagar(50_00) and est.dinheiro_limpo == 50_00)
	est.ganhar(30_00, true)
	_conferir("dinheiro sujo separado", est.dinheiro_sujo == 30_00 and est.dinheiro_limpo == 50_00)
	est.barriga = 50.0
	est.vida = 60.0
	est.passar_tempo(96)
	_conferir("fome aumenta com o tempo", absf(est.barriga - 40) < 0.01 and est.vida == 60.0, est.barriga)
	est.passar_tempo(2000)
	est.passar_tempo(10)
	est.energia = 100.0
	_conferir("barriga vazia tira vida", est.barriga == 0.0 and est.vida < 60 and est.com_fome(), est.vida)
	est.passar_tempo(100000)
	est.energia = 100.0
	_conferir("vida nao passa do minimo", est.vida == 5.0, est.vida)
	var aberta: Control = cena.get_node("Tela/TelaGeladeira")
	for g: Array in [["DaPizzaria", Vector2(23.5, 12.7)], ["DaCasa", Vector2(22.5, 34.5)]]:
		var gel: Node2D = cena.get_node("Geladeiras/" + g[0])
		var itens: Array = gel.estoque.keys()
		for item: String in itens:
			gel.estoque[item] = 3
		est.barriga = 20.0
		await _ir(g[1].x, g[1].y)
		await _segurar(KEY_W, 10)
		var dica: String = j.get_node("Dica").text
		await _segurar(KEY_E, 2)
		_conferir("abre sem comer: " + g[0], dica == "E: abrir geladeira" and aberta.visible and est.barriga < 20.1 and itens.size() >= 5, [dica, itens.size()])
		var parado := j.position
		await _segurar(KEY_D, 2)
		var tinha: int = gel.estoque[itens[1]]
		await _segurar(KEY_E, 2)
		var ganhou: float = Itens.LISTA[itens[1]].barriga
		_conferir("come o item escolhido: " + itens[1], gel.estoque[itens[1]] == tinha - 1 and absf(est.barriga - 20 - ganhou) < 0.5, est.barriga)
		_conferir("personagem parado com ela aberta", j.position == parado)
		await _segurar(KEY_S, 2)
		await _segurar(KEY_A, 2)
		var embaixo: String = itens[4]
		tinha = gel.estoque[embaixo]
		est.barriga = 99.0
		await _segurar(KEY_E, 2)
		_conferir("de barriga cheia nao come", gel.estoque[embaixo] == tinha)
		for i in 10:
			if gel.estoque[embaixo] == 0:
				break
			est.barriga = 10.0
			await _segurar(KEY_E, 2)
		est.barriga = 10.0
		await _segurar(KEY_E, 2)
		_conferir("o que acabou nao alimenta: " + embaixo, gel.estoque[embaixo] == 0 and est.barriga < 10.1)
		gel._cheia[embaixo] = 5
		gel.repor_um()
		_conferir("geladeira se repoe", gel.estoque[embaixo] == 1)
		for i in 7:
			await _segurar(KEY_Q, 2)
		await _segurar(KEY_W, 2)
		tinha = gel.estoque[itens[0]]
		await _segurar(KEY_Q, 2)
		await _segurar(KEY_Q, 2)
		_conferir("Q leva para a mochila: " + itens[0], gel.estoque[itens[0]] == maxi(tinha - 2, 0) and _na_mochila(itens[0]) == mini(tinha, 2) and _na_mochila(embaixo) >= 1 and gel.estoque[embaixo] == 0)
		await _segurar(KEY_ESCAPE, 2)
		await _segurar(KEY_S, 10)
		_conferir("esc fecha e ele volta a andar", not aberta.visible and j.position.y > parado.y + 5)
	print("mochila: ", est.mochila)
	var primeiro: String = est.mochila[0].item
	var tinha_na_mochila: int = est.mochila[0].quantos
	est.barriga = 99.0
	await _segurar(KEY_1, 2)
	_conferir("tecla 1 de barriga cheia nao gasta", _na_mochila(primeiro) == tinha_na_mochila)
	est.barriga = 10.0
	await _segurar(KEY_1, 2)
	_conferir("tecla 1 usa o item " + primeiro, _na_mochila(primeiro) == tinha_na_mochila - 1 and absf(est.barriga - 10 - Itens.LISTA[primeiro].barriga) < 0.5, est.barriga)
	var segundo: String = est.mochila[1].item
	est.barriga = 10.0
	await _segurar(KEY_2, 2)
	_conferir("tecla 2 usa o item " + segundo, absf(est.barriga - 10 - Itens.LISTA[segundo].barriga) < 0.5, est.barriga)
	for i in 6:
		est.mochila[i].clear()
	est.barriga = 10.0
	await _segurar(KEY_3, 2)
	_conferir("espaco vazio nao faz nada", est.barriga < 10.1)
	var couberam := 0
	for i in 40:
		couberam += 1 if est.guardar("cerveja") else 0
	_conferir("mochila tem limite", couberam == 30, couberam)
	for c: String in Itens.LISTA:
		if Itens.regiao(c).end.x > aberta.icones.get_width():
			_conferir("desenho de " + c, false)
	var rel: Node = root.get_node("Relogio")
	var luzes: Node = cena.get_node("Luzes")
	var poste: PointLight2D = luzes.find_child("Poste*", false, false)
	var forno: PointLight2D = luzes.get_node("Forno")
	var antes_dele: float = rel.minutos
	await _quadros(120)
	_conferir("o dia dura vinte minutos", absf(rel.minutos - antes_dele - 2.4) < 0.15, rel.minutos - antes_dele)
	rel.minutos = 12 * 60.0
	await _quadros(2)
	var claro: float = cena.get_node("Ambiente").color.get_luminance()
	var forno_de_dia := forno.energy
	_conferir("meio-dia: claro e postes apagados", rel.texto() == "12:00" and rel.periodo() == "Tarde" and not poste.visible, rel.texto())
	var horas := []
	var dias := []
	rel.mudou_hora.connect(func(h: int) -> void: horas.append(h))
	rel.novo_dia.connect(func(d: int) -> void: dias.append(d))
	rel.minutos = 22 * 60.0 + 30
	await _quadros(2)
	_conferir("noite: escuro e postes acesos", cena.get_node("Ambiente").color.get_luminance() < claro * 0.5 and poste.visible and poste.energy > 0.5 and forno.energy > forno_de_dia, [claro, poste.energy])
	rel.avancar(150)
	_conferir("avisa as horas e o dia novo", horas == [23, 0, 1] and dias == [2] and rel.dia() == 2 and rel.dia_da_semana() == "Terça", [horas, dias, rel.texto()])
	rel.avancar(1440 * 6)
	_conferir("a semana da a volta", rel.dia() == 8 and rel.dia_da_semana() == "Segunda")
	await _testar_bau(cena, est)
	await _testar_celular(cena, est)
	_conferir("hud na tela", cena.get_node("Tela/Hud").icones != null)
	_alcance(cena.get_node("ParedesEMoveis"))
	print("FALHAS: %d" % falhas)
	quit(falhas)


func _clicar(tela: Control, onde: Vector2, botao := MOUSE_BUTTON_LEFT) -> void:
	for apertado in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = botao
		ev.pressed = apertado
		ev.position = onde
		ev.global_position = onde
		tela.get_viewport().push_input(ev, true)
	await _quadros(2)


func _testar_bau(cena: Node, est: Node) -> void:
	var tela: Control = cena.get_node("Tela/TelaBau")
	for i in 6:
		est.mochila[i].clear()
	est.dinheiro_limpo = 170_00
	await _ir(20.5, 40.9)
	await _segurar(KEY_W, 8)
	await _segurar(KEY_E, 2)
	_conferir("bau abre", tela.visible and j.ocupado and est.bau.size() == 6)
	var item: String = est.bau[0].item
	await _segurar(KEY_E, 2)
	_conferir("bau: E leva para a mochila " + item, _na_mochila(item) == 1 and est.bau[0].is_empty())
	await _segurar(KEY_S, 2)
	await _segurar(KEY_E, 2)
	_conferir("bau: E devolve", _na_mochila(item) == 0 and est.bau[0].item == item)
	await _clicar(tela, tela._celula(1).get_center())
	_conferir("bau: clique leva a pilha", _na_mochila("raspadinha") == 2 and est.bau[1].is_empty(), est.mochila)
	await _segurar(KEY_Q, 2)
	_conferir("bau: um Q nao gasta", est.bau.size() == 6 and est.dinheiro_limpo == 170_00)
	await _segurar(KEY_Q, 2)
	_conferir("bau: dois Q aumentam", est.bau.size() == 12 and est.dinheiro_limpo == 20_00)
	await _segurar(KEY_Q, 2)
	await _segurar(KEY_Q, 2)
	_conferir("bau: sem dinheiro nao aumenta", est.bau.size() == 12 and est.dinheiro_limpo == 20_00)
	await _clicar(tela, Vector2(5, 5))
	_conferir("bau: clique fora fecha", not tela.visible and not j.ocupado)
	est.dinheiro_limpo = 5000_00
	est.aumentar_bau()
	est.aumentar_bau()
	_conferir("bau: para no maximo", est.bau.size() == 24 and est.preco_do_bau() == -1 and not est.aumentar_bau())
	await _segurar(KEY_1, 2)
	_conferir("raspadinha gasta uma", _na_mochila("raspadinha") == 1)
	_conferir("raspadinha: premios", est._raspar(0.001) == "Ganhou R$ 200,00!" and est._raspar(0.25) == "Ganhou R$ 5,00!" and est._raspar(0.9) == "Não foi dessa vez.")


func _testar_celular(cena: Node, est: Node) -> void:
	var tela: Control = cena.get_node("Tela/Celular")
	est.dinheiro_limpo = 10_00
	est.dinheiro_sujo = 0
	est.divida = 0
	est.encomenda = {}
	est.contadores["oferta"] = 1
	# Oito dias se passaram de uma vez: tudo na fila, e uma de cada vez
	await _quadros(3)
	_conferir("celular: mensagens esperam na fila", tela._recebidas == tela.MENSAGENS.size() and tela._fila.size() > 5, tela._fila.size())
	tela._intervalo = 0.0
	var antes: int = tela.nao_lidas()
	root.get_node("Relogio").aconteceu()
	await _quadros(30)
	_conferir("celular: espera um momento de sossego", tela.nao_lidas() == antes)
	root.get_node("Relogio").calma = 0.0
	await _quadros(60)
	_conferir("celular: chega uma por vez", tela.nao_lidas() == antes + 1 and tela._intervalo > 25.0, [antes, tela.nao_lidas()])
	while tela._fila:
		tela._intervalo = 0.0
		root.get_node("Relogio").calma = 0.0
		await _quadros(1)
	tela._intervalo = 9999.0
	for de: String in tela.CONTATOS:
		if not tela._conversas.has(de):
			tela._receber(de, "Oi", 8, 10.0, [["Oi", "Tchau", 0]])
	tela._receber("Seu Oswaldo", "Ouvi dizer...", 8, 11.0, tela.MENSAGENS[-1][4])
	await _segurar(KEY_C, 2)
	_conferir("celular abre com C", tela.visible and j.ocupado)
	await _segurar(KEY_E, 2)
	antes = tela.nao_lidas()
	_conferir("zipzop: lista de conversas", tela._tela == 1 and tela._ordem.size() == tela.CONTATOS.size() and tela._ordem[0] == "Seu Oswaldo", tela._ordem)
	await _segurar(KEY_E, 2)
	var conversa: Dictionary = tela._conversas["Seu Oswaldo"]
	_conferir("zipzop: abrir a conversa marca como lida", tela._tela == 6 and conversa.novas == 0 and tela.nao_lidas() < antes)
	var linhas: int = conversa.linhas.size()
	await _segurar(KEY_S, 2)
	await _segurar(KEY_E, 2)
	_conferir("zipzop: responder", conversa.linhas.size() == linhas + 1 and conversa.linhas[-1].minha and conversa.linhas[-1].texto == "Vamos conversar." and conversa.opcoes.is_empty(), conversa.linhas[-1])
	await _quadros(170)
	_conferir("zipzop: a pessoa responde de volta", conversa.linhas.size() == linhas + 2 and not conversa.linhas[-1].minha and conversa.novas == 0)
	for i in conversa.linhas.size() + 2:
		await _segurar(KEY_W, 1)
	_conferir("zipzop: rola a conversa ate a primeira", tela._rolagem == conversa.linhas.size() - 1, tela._rolagem)
	est.suspeita = 20.0
	tela._conversas["Dona Cida"].opcoes = tela.MENSAGENS[2][4]
	tela._abrir_conversa("Dona Cida")
	tela._responder(0)
	_conferir("zipzop: acalmar a vizinha baixa a suspeita", est.suspeita < 18.0, est.suspeita)
	est.suspeita = 0.0
	await _segurar(KEY_ESCAPE, 2)
	_conferir("zipzop: Esc volta para a lista", tela._tela == 1)
	antes = tela.nao_lidas()
	await _quadros(170)
	_conferir("zipzop: resposta com a conversa fechada avisa", tela.nao_lidas() == antes + 1)
	await _clicar(tela, tela._conteudo().position + Vector2(20, 15))
	_conferir("celular: clicar na seta volta", tela._tela == 0 and tela.visible)
	await _segurar(KEY_D, 2)
	await _segurar(KEY_E, 2)
	var no_bau := _contar(est.bau, "cerveja")
	await _segurar(KEY_E, 2)
	_conferir("celular: a compra vem de caminhao, e nao no bau", _contar(est.bau, "cerveja") == no_bau and est.a_caminho("cerveja") == 1 and est.dinheiro_limpo == 4_00, tela.recado)
	_conferir("banco: compra aparece no extrato", est.extrato[0].motivo == "Cerveja Redonda" and est.extrato[0].valor == -6_00, est.extrato[0])
	var extrato: int = est.extrato.size()
	await _segurar(KEY_E, 2)
	_conferir("celular: sem dinheiro nao compra", est.a_caminho("cerveja") == 1 and est.dinheiro_limpo == 4_00, tela.recado)
	_conferir("celular: a loja conta o que esta a caminho", tela._oferta_de_item("cerveja").tem == "1 a caminho", tela._oferta_de_item("cerveja").tem)
	est.compras.clear()
	await _segurar(KEY_S, 1)
	await _segurar(KEY_S, 1)
	_conferir("celular: anda pela lista", tela.escolhido == 2, tela.escolhido)
	var total: int = tela._ofertas().size()
	for i in total:
		await _segurar(KEY_S, 1)
	_conferir("celular: rola ate o fim", tela.escolhido == total - 1 and tela._linha(tela.escolhido).end.y <= tela._conteudo().end.y - tela.DETALHE, [tela.escolhido, total])
	await _segurar(KEY_Q, 1)
	_conferir("celular: Q troca de aba", tela._secao == 1 and tela.escolhido == 0 and tela._rolagem == 0)
	await _segurar(KEY_A, 1)
	_conferir("celular: para o lado troca de aba", tela._secao == 0)
	await _clicar(tela, tela._aba(2).get_center())
	_conferir("celular: clicar na aba", tela._secao == 2)
	var cabem := true
	for loja: int in tela.SECOES:
		tela.abrir_em(loja)
		for s in tela.SECOES[loja].size():
			tela._abrir_secao(s)
			for o: Dictionary in tela._ofertas():
				# Tudo inteiro: até duas linhas de nome, duas de nota e duas de explicação
				var nome: String = tela._nome_na_lista(o)
				var nota: String = o.trava if o.trava else o.nota
				var linhas_do_nome: int = Texto.quantas_linhas(nome, tela.LARGURA_DO_NOME, 13)
				var linhas_da_nota: int = Texto.quantas_linhas(nota, tela.LARGURA_DO_NOME, 11)
				if Texto.quantas_linhas(o.texto, 276, 12) > 2 or linhas_do_nome + linhas_da_nota > 3 or tela._largura(o.tem, 11) > 82 \
						or Array(nome.split(" ")).any(func(p: String) -> bool: return tela._largura(p, 13) > tela.LARGURA_DO_NOME):
					cabem = false
					print("nao cabe: ", o.nome, " | ", nota, " | ", o.texto)
	_conferir("celular: textos dos produtos cabem", cabem)
	tela.abrir_em(0)

	est.no_esquema = false
	await _clicar(tela, tela._app(2).get_center())
	_conferir("celular: Paulinho trancado antes do acordo", tela._tela == 0 and tela.recado != "", tela.recado)
	est.no_esquema = true
	await _clicar(tela, tela._app(2).get_center())
	_conferir("celular: clique abre o Paulinho nos corres", tela._tela == 3 and tela._nos_corres() and tela._ofertas().is_empty())
	await _segurar(KEY_E, 2)
	_conferir("celular: sem corre, E nao faz nada", tela._tela == 3 and est.encomenda.is_empty())
	await _segurar(KEY_D, 1)
	est.dinheiro_limpo = 40_00
	est.dinheiro_sujo = 5_00
	await _segurar(KEY_E, 2)
	_conferir("celular: ate o ilegal se compra com dinheiro limpo", est.a_caminho("semente") == 1 and est.dinheiro_sujo == 5_00 and est.dinheiro_limpo == 5_00, tela.recado)
	est.dinheiro_limpo = 500_00
	await _segurar(KEY_S, 1)
	await _segurar(KEY_E, 2)
	_conferir("celular: semente boa so com respeito", est.a_caminho("semente_flor") == 0 and "respeito" in tela.recado, tela.recado)
	est.dinheiro_limpo = 4_00
	_conferir("banco: a compra aparece no extrato", est.extrato.size() == extrato + 1)
	# Os dois botoes do corre ficam lado a lado, e a aba so troca depois do ultimo
	est.encomenda = {"item": "pacote", "quantos": 1, "ponto": "na praça", "fechada": false, "ate": root.get_node("Relogio").minutos + 90.0, "paga": 50_00}
	tela._abrir_secao(0)
	await _segurar(KEY_D, 1)
	_conferir("celular: D vai para Deixar passar", tela._secao == 0 and tela.escolhido == 1, [tela._secao, tela.escolhido])
	await _segurar(KEY_D, 1)
	_conferir("celular: e depois troca de aba", tela._secao == 1 and tela.escolhido == 0, [tela._secao, tela.escolhido])
	est.encomenda = {}
	var carga: GDScript = load("res://scripts/carga.gd")
	cabem = Texto.quantas_linhas(carga.resumo(), 272, 11) <= 3
	for ponto: String in carga.PONTOS:
		est.carga = {"tipo": "caminhao", "ponto": ponto, "pedem": 20, "levou": 10, "valor": 0, "de": root.get_node("Relogio").minutos + 1440.0, "ate": root.get_node("Relogio").minutos + 1740.0}
		cabem = cabem and Texto.quantas_linhas(carga.resumo(), 272, 11) <= 3
	_conferir("celular: o corre grande cabe na ficha", cabem, carga.resumo())
	est.carga = {}
	await _segurar(KEY_ESCAPE, 2)
	await _clicar(tela, tela._app(4).get_center())
	_conferir("celular: lanterna acende", j.lanterna_acesa())
	await _segurar(KEY_E, 2)
	_conferir("celular: lanterna apaga", not j.lanterna_acesa())
	for t in 9:
		tela.abrir_em(t)
		if t == 6:
			tela._abrir_conversa("Mãe")
		await _quadros(2)
	await _segurar(KEY_C, 2)
	_conferir("celular fecha com C", not tela.visible and not j.ocupado)


func _contar(lista: Array, item: String) -> int:
	var total := 0
	for e: Dictionary in lista:
		total += e.quantos if e.get("item") == item else 0
	return total


func _na_mochila(item: String) -> int:
	var total := 0
	for e: Dictionary in root.get_node("Estado").mochila:
		total += e.quantos if e.get("item") == item else 0
	return total


## Espalha a partir do inicio pelos quadros livres (portas contam como livres).
func _alcance(moveis: TileMapLayer) -> void:
	var area := Rect2i(0, 0, 76, 55)
	var vistos := {Vector2i(19, 12): true}
	var fila := [Vector2i(19, 12)]
	while fila:
		var c: Vector2i = fila.pop_back()
		for v in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var n: Vector2i = c + v
			if not area.has_point(n) or vistos.has(n):
				continue
			var d := moveis.get_cell_tile_data(n)
			if d and d.get_collision_polygons_count(0) > 0:
				continue
			vistos[n] = true
			fila.append(n)
	var alvos := {
		"fundos": Vector2i(14, 13), "cela A": Vector2i(47, 10), "cela B": Vector2i(51, 10), "sala do delegado": Vector2i(61, 13),
		"arquivos da delegacia": Vector2i(56, 10), "quarto": Vector2i(17, 40), "banheiro": Vector2i(23, 40), "cozinha da casa": Vector2i(22, 34),
		"sala da casa": Vector2i(19, 35), "praca": Vector2i(46, 37), "rua de baixo": Vector2i(20, 47), "atras da pizzaria": Vector2i(18, 7),
		"patio da delegacia": Vector2i(40, 18),
	}
	for a: String in alvos:
		_conferir("da para chegar: " + a, vistos.has(alvos[a]))


## Desenha o mapa inteiro na CPU. As luzes entram depois, em Python.
func _gravar(cena: Node2D) -> void:
	var tela := Image.create(76 * T, 55 * T, false, Image.FORMAT_RGBA8)
	var tiles: Image = load("res://arte/tiles.png").get_image()
	tiles.convert(Image.FORMAT_RGBA8)
	var sprites := func(no: Node) -> void:
		var s: Sprite2D = no.get_node("Sprite2D")
		if s.texture == null:
			return
		var im := s.texture.get_image()
		im.convert(Image.FORMAT_RGBA8)
		var tam := Vector2i(im.get_width() / s.hframes, im.get_height() / s.vframes)
		tela.blend_rect(im, Rect2i(s.frame_coords * tam, tam), Vector2i(s.global_position) - tam / 2)
	for no in cena.get_children():
		if no is TileMapLayer:
			for cel: Vector2i in no.get_used_cells():
				tela.blend_rect(tiles, Rect2i(no.get_cell_atlas_coords(cel) * T, Vector2i(T, T)), cel * T)
		elif no.name == "Portas":
			for p in no.get_children():
				sprites.call(p)
		elif no.has_node("Sprite2D"):
			sprites.call(no)
	tela.save_png(SAIDA + "cidade.png")
	load("res://scripts/minimapa.gd").gerar_imagem(cena.get_node("Chao"), cena.get_node("ParedesEMoveis")).save_png(SAIDA + "minimapa.png")
	var luzes := []
	for l: PointLight2D in cena.find_children("*", "PointLight2D", true, false):
		luzes.append([l.position.x, l.position.y, 64.0 * l.texture_scale, l.color.r * l.energy, l.color.g * l.energy, l.color.b * l.energy])
	var amb: Color = cena.get_node("Ambiente").color
	FileAccess.open(SAIDA + "cidade.json", FileAccess.WRITE).store_string(JSON.stringify({"luzes": luzes, "ambiente": [amb.r, amb.g, amb.b]}))
