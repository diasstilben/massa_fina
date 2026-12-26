class_name TelaConversa
extends Menu
## Cara a cara com alguém: ele de frente, o personagem de costas. No balcão, cliente
## puxa assunto e pede a pizza, e o sujeito suspeito negocia o que sai do bunker. Na rua,
## é só um papo, que deixa a pizzaria mais conhecida, ou uma revista da polícia. As falas estão em falas.gd.

const TAMANHO := Vector2(620, 446)
const ESQUERDA := 96.0 # deixa livre o canto da direita, com o mapa e a suspeita
const CENA := 250.0 # altura da parte desenhada
const BALCAO := 196.0
const OPCAO := 27.0
const LETRAS_POR_SEGUNDO := 55.0
const SILABA := 0.075 # segundos entre um som e outro da fala
## Quanto ele pede a mais ao pechinchar, e a chance de o suspeito aceitar.
const A_MAIS := 1.3
const CHANCE_DE_PAGAR_MAIS := 0.55
## Quanto um papo na rua muda a popularidade.
const CHANCE_DE_BOATO := 0.6
const PAPO_NA_RUA := 0.8
## O que custa fazer as pazes com quem saiu bravo.
const CORTESIA := 6_00

@export var gente: Texture2D
@export var pizzas: Texture2D

var pizzaria: Pizzaria
var historia: Historia
var assaltantes: Assaltantes
## Falando pelo telefone, ninguém está na frente dele.
var no_telefone := false
## O que acontece se ele sair com Esc, sem escolher uma resposta. Vazio: a pessoa espera.
var ao_desistir := Callable()
var _respondeu := false
## A mochila e o dinheiro, que ficariam por cima da conversa.
var na_frente: Control
var _cliente: Pessoa
var _fala := ""
## Cada resposta: o texto e o que ela faz.
var _opcoes: Array[Dictionary] = []
var _idade_da_fala := 0.0
var _proxima_silaba := 0.0
var _na_rua := false
## Falando com a delegada, no balcão dela ou atrás da grade.
var _na_delegacia := false
## Se ele mudar de fase, a conversa acabou.
var _fase := Pessoa.Fase.PASSEANDO
## De o cliente perguntar mais uma coisa antes de pedir. Só uma vez por conversa.
var chance_de_continuar := 0.5
var _continuou := false
## De o morador falar da última vez, em vez de puxar um assunto qualquer.
var chance_de_lembrar := 0.7


func abrir(cliente: Pessoa) -> void:
	if visible and _cliente != cliente:
		# Quem está abordando ele não larga a vez, e os outros não ficam parados para sempre
		if _presa():
			return
		fechar()
	_respondeu = false
	no_telefone = false
	ao_desistir = Callable()
	_cliente = cliente
	_cliente.conversando = true
	_fase = _cliente.fase
	_na_rua = _fase in [Pessoa.Fase.PASSEANDO, Pessoa.Fase.ABORDANDO]
	_na_delegacia = _cliente.aparencia() == Gente.DELEGADA
	_continuou = false
	mostrar()
	na_frente.hide()
	if _cliente.conversa.is_valid():
		_na_rua = not _na_delegacia and not pizzaria.dentro(Vector2i(_cliente.position / 32.0))
		_cliente.conversa.call(self)
	elif _fase == Pessoa.Fase.VISITA:
		_proposta_do_ze()
	elif _fase == Pessoa.Fase.ABORDANDO and _cliente.policial:
		_revista()
	elif _fase == Pessoa.Fase.ABORDANDO:
		_assalto()
	elif _na_rua:
		_puxar_assunto(Falas.na_calcada(Falas.NOMES[_cliente.aparencia()], "chuva" if Calendario.chovendo() else Calendario.agora()))
	elif _cliente.suspeito:
		_dizer(Falas.de_comprador(Falas.NOMES[_cliente.aparencia()]), [[Falas.ACEITA.pick_random(), _propor], [Falas.RECUSA.pick_random(), _dispensar]])
	elif _cliente.conversou:
		_pedir(Falas.VOLTANDO.pick_random())
	elif not _cliente.policial and Fregues.nivel(_cliente.aparencia()) != Fregues.Nivel.COMUM and randf() < chance_de_lembrar:
		_quem_lembra()
	else:
		_puxar_assunto(Falas.conversa(Falas.NOMES[_cliente.aparencia()], _cliente.policial, Estado.popularidade))


## Já conhece a casa: o freguês pede o de sempre, o amigo conta o que ouviu, e quem foi
## maltratado cobra.
func _quem_lembra() -> void:
	var quem := _cliente.aparencia()
	var nivel := Fregues.nivel(quem)
	if nivel == Fregues.Nivel.BRAVO:
		var respostas := [["Foi mal, eu tava num dia ruim.", _fazer_as_pazes.bind(Falas.PAZES[0], 1, 0)], ["Reclamão. Vai querer ou não?", _fazer_as_pazes.bind(Falas.PAZES[2], -1, -1)]]
		if Estado.dinheiro_limpo >= CORTESIA:
			respostas.push_front(["Hoje a bebida é na faixa. (%s)" % _em_reais(CORTESIA), _dar_cortesia])
		_dizer(Falas.sortear("bravo", Falas.BRAVOS), respostas)
		return
	_cliente.humor = 1
	_cliente.conversou = true
	var de_sempre := Fregues.de_sempre(quem)
	if pizzaria.falta_para(de_sempre) == "":
		_cliente.vontade = de_sempre
	var boato := Boatos.um() if nivel == Fregues.Nivel.AMIGO else ""
	if boato:
		_dizer("Chega mais, que eu ouvi uma coisa.\n" + boato, [["Valeu pelo aviso!", _pedir.bind("Amigo é pra isso, pô.")]])
	else:
		_pedir(Falas.sortear("fregues", Falas.FREGUESES))


func _dar_cortesia() -> void:
	Estado.pagar(CORTESIA, false, "Cortesia da casa")
	_fazer_as_pazes(Falas.PAZES[1], 3, 1)


func _fazer_as_pazes(reacao: String, pontos: int, humor: int) -> void:
	Fregues.lembrar(_cliente.aparencia(), pontos)
	_cliente.humor = humor
	_cliente.conversou = true
	_pedir(reacao)


func _puxar_assunto(conversa: Array) -> void:
	var respostas := [[conversa[1][0], _responder.bind(conversa[1][1], 1)], [conversa[2][0], _responder.bind(conversa[2][1], -1)]]
	# A simpática não fica sempre no mesmo lugar
	respostas.shuffle()
	if _na_rua and Jeitos.pode(_cliente.aparencia()):
		respostas.append([Jeitos.texto(_cliente.aparencia()), _do_jeito_dele])
	_dizer(conversa[0], respostas)


## O que só essa pessoa faz: ver jeitos.gd.
func _do_jeito_dele() -> void:
	_cliente.sem_conversa = Pessoa.DESCANSO_DA_CONVERSA
	_cliente.estrela(1)
	Som.tocar("certo")
	_dizer(Jeitos.fazer(_cliente.aparencia(), randf()), [["Valeu! Até mais.", fechar]])


func fechar() -> void:
	if _presa():
		return
	if is_instance_valid(_cliente):
		_cliente.conversando = false
	_cliente = null
	na_frente.show()
	super()
	if ao_desistir.is_valid() and not _respondeu:
		var fazer := ao_desistir
		ao_desistir = Callable()
		fazer.call()


func _process(delta: float) -> void:
	super(delta)
	_idade_da_fala += delta
	_proxima_silaba -= delta
	if visible and is_instance_valid(_cliente) and not _falou_tudo() and _proxima_silaba <= 0.0:
		_proxima_silaba = SILABA
		# Cada um tem a sua voz, e o suspeito fala grosso
		var voz := 0.6 if _cliente.aparencia() in [Gente.SUSPEITO, Gente.ZE, Gente.LADRAO] else 0.85 + _cliente.aparencia() * 37 % 10 * 0.07
		Som.tocar("voz", 0.0, voz * randf_range(0.93, 1.07))
	# Cansou, foi embora ou começou uma batida
	if visible and (not is_instance_valid(_cliente) or _cliente.fase != _fase or pizzaria.policia.em_batida):
		fechar()


## Para quem tem a própria conversa, como o rival e a Dona Cida: a fala e as respostas, cada
## uma com o texto e o que fazer.
func dizer(fala: String, respostas: Array) -> void:
	_dizer(fala, respostas)


## Acaba a conversa e, depois, faz isso.
func encerrar(fazer := Callable()) -> void:
	_respondeu = true
	fechar()
	if fazer.is_valid():
		fazer.call()


func _dizer(fala: String, respostas: Array) -> void:
	_fala = fala
	_idade_da_fala = 0.0
	_opcoes.clear()
	for r: Array in respostas:
		_opcoes.append({"texto": r[0], "faz": r[1]})
	_escolher(0)


func _falou_tudo() -> bool:
	return _idade_da_fala * LETRAS_POR_SEGUNDO >= _fala.length()


# --- o Paulinho e a proposta ---

func _proposta_do_ze() -> void:
	if Estado.no_esquema:
		fechar()
		return
	var fechar_negocio := [["Fechado! Me ensina aí.", _fechar_com_o_ze.bind(true)], ["Fechado, já manjo do corre. (pular o tutorial)", _fechar_com_o_ze.bind(false)]]
	var ganho := ["Tá, e que que eu ganho com isso?", _dizer.bind(Falas.ZE.ganho, fechar_negocio)]
	_dizer(Falas.ZE.chegada, [
		["Que negócio é esse aí?", _dizer.bind(Falas.ZE.explica, [ganho, ["Isso não dá cadeia, não?", _dizer.bind(Falas.ZE.medo, [ganho])]])],
		["Já manjo do corre. Tô dentro. (pular o tutorial)", _fechar_com_o_ze.bind(false)]])


## Não dá para sair no meio da proposta do Paulinho, que começa a história, nem de uma revista ou
## de um assalto sem responder.
func _presa() -> bool:
	if visible and _fase == Pessoa.Fase.ABORDANDO and is_instance_valid(_cliente):
		return not _respondeu and not pizzaria.policia.em_batida
	return visible and _fase == Pessoa.Fase.VISITA and not Estado.no_esquema and is_instance_valid(_cliente) and _cliente.fase == _fase and not pizzaria.policia.em_batida


func _fechar_com_o_ze(com_tutorial: bool) -> void:
	historia.aceitar(com_tutorial)
	_dizer(Falas.ZE.fechou if com_tutorial else Falas.ZE.ja_sabe, [["Bora.", fechar]])


# --- a revista ---

func _revista() -> void:
	var policia := pizzaria.policia
	var fala: String = Falas.REVISTA_DO_SARGENTO if _cliente.aparencia() == Gente.CABO + 1 else Falas.REVISTA
	if not Estado.carrega_ilegal():
		_dizer(fala, [["Pode olhar, chefe. Tô limpo.", _na_revista.bind(policia.deixar_revistar)],
			["De novo? Vai procurar bandido, pô! (a suspeita sobe)", _na_revista.bind(policia.reclamar)]])
		return
	var respostas := [["Pode olhar, chefe. (%s)" % ("é muita coisa: vai preso" if Policia.da_cadeia() else "perde o que for ilegal"), _na_revista.bind(policia.deixar_revistar)],
		["É só orégano da pizzaria, pô! (chance %d%%, senão vai preso)" % roundi(Policia.chance_de_enganar() * 100), _na_revista.bind(func(p: Pessoa) -> void: policia.enganar(p, randf()))]]
	var valor: int = Policia.OFERTAS[Policia.CAFEZINHO].valor
	if Estado.tem("rg_falso"):
		respostas.append(["Tá aqui o documento. (usa o RG falso)", _na_revista.bind(policia.mostrar_rg)])
	elif Estado.dinheiro_sujo >= valor:
		respostas.append(["E se rolar %s pro cafezinho? (chance %d%%, senão vai preso)" % [_em_reais(valor), roundi(Policia.chance(Policia.CAFEZINHO, _cliente.aparencia()) * 100)],
			_na_revista.bind(func(p: Pessoa) -> void: policia.pagar_cafezinho(p, randf()))])
	_dizer(fala, respostas)


func _na_revista(fazer: Callable) -> void:
	var policial := _cliente
	_respondeu = true
	fechar()
	fazer.call(policial)


# --- o assalto ---

func _assalto() -> void:
	var respostas := [["Leva, moço, leva tudo! (perde os pacotes e parte do dinheiro sujo)", encerrar.bind(assaltantes.entregar_tudo)]]
	var arma := Assaltantes.melhor_arma()
	if arma:
		respostas.append(["Mostrar: %s. (chance %d%%)" % [Itens.LISTA[arma].nome, roundi(Itens.LISTA[arma].acerta * 100)],
			encerrar.bind(func() -> void: assaltantes.mostrar_arma(arma, randf()))])
	respostas.append(["Tá maluco? Eu fecho com o Paulinho 24 Horas! (chance %d%%)" % roundi(Assaltantes.chance_do_blefe() * 100),
		encerrar.bind(func() -> void: assaltantes.blefar(randf()))])
	_dizer(Falas.ASSALTO.pick_random(), respostas)


# --- cliente comum e policial ---

func _responder(reacao: String, humor: int) -> void:
	if _na_rua:
		_cliente.sem_conversa = Pessoa.DESCANSO_DA_CONVERSA
		_cliente.estrela(humor)
		Estado.contar("conversa")
		pizzaria.mudar_popularidade(PAPO_NA_RUA * humor)
		var boato := Boatos.um() if humor > 0 and randf() < CHANCE_DE_BOATO else ""
		if boato:
			reacao += "\n" + boato
		_dizer(reacao, [["Até mais!" if humor > 0 else "Tchau.", fechar]])
		return
	_cliente.humor = clampi(_cliente.humor + humor, -1, 1)
	_cliente.conversou = true
	if _cliente.policial:
		Estado.suspeitar(Falas.BOA_COM_POLICIAL if humor > 0 else Falas.RUIM_COM_POLICIAL)
	elif not _continuou and randf() < chance_de_continuar:
		_continuar(reacao)
		return
	_pedir(reacao)


## Mais uma pergunta, com três respostas.
func _continuar(reacao: String) -> void:
	_continuou = true
	var segunda: Array = Falas.sortear("segunda", Falas.SEGUNDAS)
	var respostas: Array = segunda[1].map(func(s: Array) -> Array: return [s[0], _responder.bind(s[1], s[2])])
	respostas.shuffle()
	_dizer(reacao + "\n" + segunda[0], respostas)


func _pedir(antes: String) -> void:
	if _cliente.vontade == "":
		_cliente.vontade = pizzaria.sortear_vontade(_cliente)
	_dizer(antes + "\n" + Falas.PEDIDOS.pick_random() % Pizzaria.CARDAPIO[_cliente.vontade].nome, [["É pra já! Pode sentar.", _anotar]])


func _anotar() -> void:
	_cliente.atender()
	fechar()


# --- o suspeito ---

func _propor() -> void:
	if _cliente.vontade == "":
		_cliente.vontade = pizzaria.sortear_vontade(_cliente)
		_cliente.quantos = randi_range(1, clampi(pizzaria.quantos_pacotes(_cliente.vontade), 1, 3))
	if _cliente.vontade == "":
		_dizer("Como assim, acabou? Mó fase, hein...", [["Volta outro dia.", _dispensar]])
		return
	_dizer("Quero %s. Te dou %s na mão, agora." % [_o_que_ele_quer(), _em_reais(_preco())], [
		["Fechado, %s." % _em_reais(_preco()), _combinar.bind(_preco(), "Beleza. Cadê?")],
		["Por %s eu desenrolo." % _em_reais(_preco_maior()), _pechinchar],
		["Melhor não. Vaza daqui.", _dispensar]])


func _o_que_ele_quer() -> String:
	var tipo: String = Itens.LISTA[_cliente.vontade].nome.trim_prefix("Pacote de ")
	return "%d %s de %s" % [_cliente.quantos, "pacote" if _cliente.quantos == 1 else "pacotes", tipo]


func _preco() -> int:
	return Estado.preco_do_pacote(_cliente.vontade) * _cliente.quantos


func _preco_maior() -> int:
	return roundi(_preco() * A_MAIS / 10_00) * 10_00


func _pechinchar() -> void:
	if randf() < CHANCE_DE_PAGAR_MAIS:
		_combinar(_preco_maior(), Falas.PECHINCHOU.pick_random())
	else:
		_dizer(Falas.NAO_PAGOU.pick_random() % _em_reais(_preco()), [
			["Tá bom, %s." % _em_reais(_preco()), _combinar.bind(_preco(), "Aí sim. Cadê?")], ["Então já era.", _dispensar]])


## Fecharam o preço. Com o pacote na mochila, dá para entregar ali mesmo.
func _combinar(preco: int, fala: String) -> void:
	_cliente.preco_combinado = preco
	var esperar := ["Tá guardado. Espera na mesa que eu levo.", _anotar]
	if Estado.quantos_tem(_cliente.vontade) >= _cliente.quantos:
		_dizer(fala, [["Passar por baixo do balcão.", _entregar], esperar])
	else:
		_dizer(fala, [esperar])


func _entregar() -> void:
	_cliente.receber_no_balcao()
	fechar()


func _dispensar() -> void:
	_cliente.sair()
	fechar()


func _em_reais(centavos: int) -> String:
	return Estado.em_reais(centavos).trim_suffix(",00")


# --- teclado e mouse ---

func _mover(_x: int, y: int) -> void:
	_escolher(clampi(escolhido + y, 0, _opcoes.size() - 1))


## O primeiro toque termina a fala; o segundo responde.
func _usar() -> void:
	if not _falou_tudo():
		_idade_da_fala = 1000.0
	elif _opcoes:
		_opcoes[escolhido].faz.call()


## Com quatro respostas, fica um pouco mais alto.
func _painel() -> Rect2:
	var tamanho := TAMANHO + Vector2(0, maxi(_opcoes.size() - 3, 0) * OPCAO)
	return Rect2(Vector2(ESQUERDA, roundf((size.y - tamanho.y) / 2.0)), tamanho)


func _opcao(i: int) -> Rect2:
	return Rect2(_painel().position + Vector2(12, CENA + 82 + i * OPCAO), Vector2(TAMANHO.x - 24, OPCAO - 4))


func _indice_em(ponto: Vector2) -> int:
	for i in _opcoes.size():
		if _opcao(i).has_point(ponto):
			return i
	return -1


# --- desenho ---

func _draw() -> void:
	if jogador == null or not is_instance_valid(_cliente):
		return
	_escurecer()
	var painel := _painel()
	var canto := painel.position
	var da_lei := _cliente.policial or _cliente.aparencia() in [Gente.CABO, Gente.DELEGADA]
	var cor := Color("#3a4d7a") if da_lei else Color("#3f7a4a") if _cliente.aparencia() == Gente.CIDA else Color("#5a3a78") if _cliente.suspeito else Color("#3f7a4a") if _na_rua else Color("#a8442f")
	_redondo(Rect2(canto + Vector2(0, 7), painel.size).grow(6), Color(0, 0, 0, 0.35), 12)
	_redondo(painel.grow(5), COR_ESCURO, 8)
	_redondo(painel.grow(3), cor.lightened(0.3), 6)
	draw_rect(painel, Color("#1d1a22"))
	if _na_rua:
		_desenhar_rua(canto)
	elif _na_delegacia:
		_desenhar_delegacia(canto)
	else:
		_desenhar_parede(canto)
	_desenhar_gente(canto)

	# O nome em cima do balão
	var nome := Falas.NOMES[_cliente.aparencia()]
	var balao := Rect2(canto + Vector2(12, CENA + 12), Vector2(TAMANHO.x - 24, 62))
	_redondo(balao, Color("#f4f1e6"), 9)
	draw_colored_polygon(PackedVector2Array([Vector2(canto.x + 400, balao.position.y + 1), Vector2(canto.x + 424, balao.position.y + 1), Vector2(canto.x + 420, balao.position.y - 14)]), Color("#f4f1e6"))
	var placa := Rect2(balao.position + Vector2(8, -13), Vector2(_largura(nome, 12) + 20, 19))
	_redondo(placa.grow(2), COR_ESCURO, 8)
	_redondo(placa, cor, 7)
	_escrever(nome, placa.position + Vector2(0, 14), placa.size.x, 12, COR_TEXTO, HORIZONTAL_ALIGNMENT_CENTER, false)
	if Gente.e_morador(_cliente.aparencia()) and not _cliente.policial:
		_desenhar_amizade(Vector2(placa.end.x + 16, placa.get_center().y))
	Texto.varias_linhas(self, balao.position + Vector2(14, 26), _fala.left(int(_idade_da_fala * LETRAS_POR_SEGUNDO)), HORIZONTAL_ALIGNMENT_LEFT, balao.size.x - 28, 15, 2, COR_ESCURO)

	for i in _opcoes.size():
		var area := _opcao(i)
		var marcada := i == escolhido
		_redondo(area, cor if marcada else Color("#33303c"), 7)
		if marcada:
			_escrever(">", area.position + Vector2(10, 16), 12, 13, COR_ESCOLHIDO, HORIZONTAL_ALIGNMENT_LEFT, false)
		_escrever(_opcoes[i].texto, area.position + Vector2(26, 16), area.size.x - 34, 13, COR_TEXTO if _falou_tudo() else COR_FRACO, HORIZONTAL_ALIGNMENT_LEFT, false)
	_teclas([["W", ""], ["S", "escolher"], ["E", "responder"]] + ([] if _presa() else [["Esc", "desligar" if no_telefone else "já volto"]]), Vector2(painel.get_center().x, painel.end.y - 23))


## Três corações ao lado do nome, ou uma nuvenzinha para quem está bravo.
func _desenhar_amizade(onde: Vector2) -> void:
	var pontos := Fregues.pontos(_cliente.aparencia())
	if pontos == 0:
		return
	if pontos < 0:
		for c: Array in [[-5, 1, 5.0], [2, -1, 6.5], [9, 1, 5.0]]:
			draw_circle(onde + Vector2(c[0], c[1]), c[2] + 1.5, COR_ESCURO)
		for c: Array in [[-5, 1, 5.0], [2, -1, 6.5], [9, 1, 5.0]]:
			draw_circle(onde + Vector2(c[0], c[1]), c[2], Color("#7d8494"))
		return
	for i in 3:
		var cheio: bool = pontos >= [1, Fregues.PONTOS[Fregues.Nivel.FREGUES], Fregues.PONTOS[Fregues.Nivel.AMIGO]][i]
		for camada: Array in [[1.6, COR_ESCURO], [0.0, Color("#e8434a") if cheio else Color("#5a5662")]]:
			var c := onde + Vector2(i * 18, 0)
			var g: float = camada[0]
			draw_circle(c + Vector2(-3, -2), 3.6 + g, camada[1])
			draw_circle(c + Vector2(3, -2), 3.6 + g, camada[1])
			draw_colored_polygon(PackedVector2Array([c + Vector2(-6.4 - g, -0.6), c + Vector2(6.4 + g, -0.6), c + Vector2(0, 7 + g * 1.3)]), camada[1])


## O céu da hora, as casas do outro lado e a calçada.
func _desenhar_rua(canto: Vector2) -> void:
	var de_noite := Relogio.hora() >= 18.5 or Relogio.hora() < 6.0
	draw_rect(Rect2(canto, Vector2(TAMANHO.x, CENA)), Color("#2b2c56") if de_noite else Color("#93d2ea"))
	for i in 7:
		var onde := canto + Vector2(30 + i * 88 % 590, 14 + i * 37 % 46)
		if de_noite:
			draw_rect(Rect2(onde, Vector2(3, 3)), Color("#f4f1e6"))
		elif i % 2 == 0:
			draw_rect(Rect2(onde, Vector2(64, 10)), Color(1, 1, 1, 0.75))
			draw_rect(Rect2(onde + Vector2(14, -8), Vector2(32, 10)), Color(1, 1, 1, 0.75))
	var casas := [["#d98a5a", 128, 104], ["#7fae8a", 100, 78], ["#e0bd6a", 140, 118], ["#b87a9a", 116, 92], ["#7d96c4", 136, 108]]
	var x := 0.0
	for casa: Array in casas:
		var cor := Color(casa[0]).darkened(0.5 if de_noite else 0.0)
		var parede := Rect2(canto + Vector2(x, 184 - casa[2]), Vector2(casa[1], casa[2]))
		draw_rect(parede, cor)
		draw_rect(Rect2(parede.position, Vector2(casa[1], 9)), cor.darkened(0.35))
		draw_rect(Rect2(parede.position, Vector2(3, casa[2])), cor.darkened(0.2))
		for j in 2:
			var janela := Rect2(parede.position + Vector2(18 + j * (casa[1] - 64), 26), Vector2(28, 26))
			draw_rect(janela.grow(3), cor.darkened(0.4))
			draw_rect(janela, Color("#ffd98a") if de_noite and (int(x) + j) % 3 != 0 else Color("#5a7f94").darkened(0.4 if de_noite else 0.0))
		x += casa[1]
	var calcada := Color("#6d6a7c") if de_noite else Color("#b9b6ac")
	draw_rect(Rect2(canto + Vector2(0, 184), Vector2(TAMANHO.x, CENA - 184)), calcada)
	draw_rect(Rect2(canto + Vector2(0, 184), Vector2(TAMANHO.x, 4)), calcada.darkened(0.3))
	draw_rect(Rect2(canto + Vector2(0, 218), Vector2(TAMANHO.x, 2)), calcada.darkened(0.15))
	for i in 11:
		draw_rect(Rect2(canto + Vector2(i * 62, 188), Vector2(2, CENA - 188)), calcada.darkened(0.15))
	# A sombra de quem está falando
	draw_set_transform(canto + Vector2(430, 200), 0.0, Vector2(1.0, 0.18))
	draw_circle(Vector2.ZERO, 58.0, Color(0, 0, 0, 0.28))
	draw_set_transform(Vector2.ZERO)


## A parede da pizzaria, com o cardápio.
func _desenhar_parede(canto: Vector2) -> void:
	draw_rect(Rect2(canto, Vector2(TAMANHO.x, CENA)), Color("#e6cf9f"))
	draw_rect(Rect2(canto, Vector2(TAMANHO.x, 10)), Color("#8a4a34"))
	for i in 31:
		for k in 2:
			draw_rect(Rect2(canto + Vector2(i * 20, 146 + k * 20), Vector2(20, 20)), Color("#c94b3c") if (i + k) % 2 else Color("#f4ead2"))
	draw_rect(Rect2(canto + Vector2(0, 140), Vector2(TAMANHO.x, 6)), Color("#8a4a34"))
	var sabores := Pizzaria.cardapio()
	# Com mais de quatro sabores, abre a segunda coluna
	var duas := sabores.size() > 4
	var largura := 160.0 if duas else 206.0
	var quadro := Rect2(canto + Vector2(18, 18), Vector2(largura * (2 if duas else 1) + 8, 92))
	draw_rect(quadro.grow(4), Color("#5a3a22"))
	draw_rect(quadro, Color("#2b3a33"))
	_escrever("CARDÁPIO", quadro.position + Vector2(0, 14), quadro.size.x, 11, Color("#f4f1e6"), HORIZONTAL_ALIGNMENT_CENTER, false)
	for i in sabores.size():
		var sabor: String = sabores[i]
		var ponto := quadro.position + Vector2(8 + i / 4 * largura, 17 + i % 4 * 18)
		draw_texture_rect_region(pizzas, Rect2(ponto + Vector2(0, -1), Vector2(21, 21)), Rect2(Pizzaria.CARDAPIO[sabor].quadro * 32, 0, 32, 32))
		_escrever(Pizzaria.CARDAPIO[sabor].nome, ponto + Vector2(24, 14), 112, 11, Color("#dfe8dc"), HORIZONTAL_ALIGNMENT_LEFT, false)
		_escrever(_em_reais(Pizzaria.preco_de(sabor)).trim_prefix("R$ " if duas else ""), ponto + Vector2(0, 14), largura - 8, 11, Color("#ffd35a"), HORIZONTAL_ALIGNMENT_RIGHT, false)
	# O clima muda com quem chegou
	if _cliente.suspeito:
		draw_rect(Rect2(canto, Vector2(TAMANHO.x, CENA)), Color(0.12, 0.05, 0.22, 0.6))
	elif _cliente.policial:
		var pisca := absf(sin(_idade * 2.0)) * 0.12
		draw_rect(Rect2(canto, Vector2(TAMANHO.x, CENA)), Color(0.1, 0.2, 0.6, 0.12 + pisca))


## A parede azul, com o quadro de procurados, o arquivo e o relógio.
func _desenhar_delegacia(canto: Vector2) -> void:
	draw_rect(Rect2(canto, Vector2(TAMANHO.x, CENA)), Color("#a9b8c4"))
	draw_rect(Rect2(canto + Vector2(0, 128), Vector2(TAMANHO.x, CENA - 128)), Color("#5d7488"))
	draw_rect(Rect2(canto + Vector2(0, 124), Vector2(TAMANHO.x, 6)), Color("#3c4d5e"))
	draw_rect(Rect2(canto, Vector2(TAMANHO.x, 8)), Color("#3c4d5e"))
	var quadro := Rect2(canto + Vector2(24, 20), Vector2(196, 92))
	draw_rect(quadro.grow(4), Color("#5a3a22"))
	draw_rect(quadro, Color("#b98a55"))
	_escrever("PROCURADOS", quadro.position + Vector2(0, 14), quadro.size.x, 11, COR_ESCURO, HORIZONTAL_ALIGNMENT_CENTER, false)
	var rostos := [Gente.LADRAO, Gente.MARRECO, Gente.SUSPEITO]
	for i in rostos.size():
		var papel := Rect2(quadro.position + Vector2(12 + i * 60, 22 + i % 2 * 3), Vector2(50, 60))
		draw_rect(papel, Color("#f4f1e6"))
		draw_texture_rect_region(gente, Rect2(papel.position + Vector2(5, 3), Vector2(40, 40)), Rect2(rostos[i] * 128 + 2, 2, 28, 28))
		_escrever(["R$ 50", "R$ 20", "R$ 5"][i], papel.position + Vector2(0, 56), 50, 10, Color("#a8442f"), HORIZONTAL_ALIGNMENT_CENTER, false)
	var relogio := canto + Vector2(292, 56)
	draw_circle(relogio, 25, COR_ESCURO)
	draw_circle(relogio, 21, Color("#f4f1e6"))
	var hora := Relogio.hora()
	draw_line(relogio, relogio + Vector2.UP.rotated(hora / 12.0 * TAU) * 11.0, COR_ESCURO, 4.0)
	draw_line(relogio, relogio + Vector2.UP.rotated(fmod(hora, 1.0) * TAU) * 17.0, COR_ESCURO, 2.0)
	var arquivo := Rect2(canto + Vector2(530, 62), Vector2(68, 190))
	draw_rect(arquivo.grow(3), COR_ESCURO)
	draw_rect(arquivo, Color("#8d99a6"))
	for i in 3:
		draw_rect(Rect2(arquivo.position + Vector2(6, 8 + i * 60), Vector2(56, 52)), Color("#a9b4bf"))
		draw_rect(Rect2(arquivo.position + Vector2(24, 28 + i * 60), Vector2(20, 6)), COR_ESCURO)


## Ele está do lado de cá da grade.
func _desenhar_grade(canto: Vector2) -> void:
	for x in range(18, int(TAMANHO.x), 58):
		draw_rect(Rect2(canto + Vector2(x - 2, 0), Vector2(16, CENA)), COR_ESCURO)
		draw_rect(Rect2(canto + Vector2(x, 0), Vector2(12, CENA)), Color("#6e7884"))
		draw_rect(Rect2(canto + Vector2(x + 2, 0), Vector2(3, CENA)), Color("#aab4bf"))
	for y: float in [10.0, CENA - 26.0]:
		draw_rect(Rect2(canto + Vector2(0, y - 2), Vector2(TAMANHO.x, 16)), COR_ESCURO)
		draw_rect(Rect2(canto + Vector2(0, y), Vector2(TAMANHO.x, 12)), Color("#808a96"))


## A tela partida ao meio: ele na pizzaria, com o fone, e quem ligou na rua.
func _desenhar_ligacao(canto: Vector2) -> void:
	var lado := PackedVector2Array([canto, canto + Vector2(290, 0), canto + Vector2(236, CENA), canto + Vector2(0, CENA)])
	draw_colored_polygon(lado, Color("#e6cf9f"))
	draw_colored_polygon(PackedVector2Array([canto + Vector2(0, 150), canto + Vector2(257, 150), canto + Vector2(236, CENA), canto + Vector2(0, CENA)]), Color("#c94b3c"))
	draw_rect(Rect2(canto + Vector2(0, 146), Vector2(258, 6)), Color("#8a4a34"))
	draw_line(canto + Vector2(290, 0), canto + Vector2(236, CENA), COR_ESCURO, 7.0)
	draw_line(canto + Vector2(290, 0), canto + Vector2(236, CENA), Color("#f4f1e6"), 3.0)
	draw_texture_rect_region(jogador.roupas[jogador.roupa], Rect2(canto + Vector2(36, 70), Vector2(160, 180)), Rect2(0, 0, 32, 36))
	# O fone no ouvido, com o fio
	var fone := canto + Vector2(158, 116)
	draw_arc(fone + Vector2(6, 74), 34.0, -PI * 0.6, PI * 0.5, 16, COR_ESCURO, 4.0)
	draw_rect(Rect2(fone + Vector2(-3, -3), Vector2(18, 56)), COR_ESCURO)
	draw_rect(Rect2(fone, Vector2(12, 50)), Color("#c9372c"))
	for y: int in [0, 36]:
		draw_rect(Rect2(fone + Vector2(-9, y - 2), Vector2(12, 18)), COR_ESCURO)
		draw_rect(Rect2(fone + Vector2(-6, y + 1), Vector2(12, 12)), Color("#ec6a5a"))


func _desenhar_gente(canto: Vector2) -> void:
	# Quem está falando balança um pouco
	var balanca := 0.0 if _falou_tudo() else roundf(sin(_idade * 16.0)) * 2.0
	draw_texture_rect_region(gente, Rect2(canto + Vector2(350, 22 + balanca), Vector2(160, 180)), Rect2(_cliente.aparencia() * 128, 0, 32, 36))
	if not _na_rua and not Prisao.preso():
		draw_rect(Rect2(canto + Vector2(0, BALCAO), Vector2(TAMANHO.x, CENA - BALCAO)), Color("#7a4a2a"))
		draw_rect(Rect2(canto + Vector2(0, BALCAO), Vector2(TAMANHO.x, 14)), Color("#b9793f"))
		draw_rect(Rect2(canto + Vector2(0, BALCAO), Vector2(TAMANHO.x, 3)), Color("#d99a5a"))
		for x in range(0, int(TAMANHO.x), 62):
			draw_rect(Rect2(canto + Vector2(x, BALCAO + 14), Vector2(2, CENA - BALCAO - 14)), Color("#5e371e"))
	if _cliente.suspeito and _cliente.vontade:
		_item(_cliente.vontade, Rect2(canto + Vector2(530, BALCAO - 38), Vector2(48, 48)), Color(1, 1, 1, 0.95))
	elif _cliente.vontade:
		draw_texture_rect_region(pizzas, Rect2(canto + Vector2(526, BALCAO - 44), Vector2(64, 64)), Rect2(Pizzaria.CARDAPIO[_cliente.vontade].quadro * 32, 0, 32, 32))
	if no_telefone:
		_desenhar_ligacao(canto)
	else:
		draw_texture_rect_region(jogador.roupas[jogador.roupa], Rect2(canto + Vector2(50, CENA - 138), Vector2(192, 138)), Rect2(0, 44, 32, 23))
	if _na_delegacia and Prisao.preso():
		_desenhar_grade(canto)
	if _fase == Pessoa.Fase.QUER_PEDIR and _cliente.suspeito and pizzaria.policial_no_salao():
		var aviso := Rect2(canto + Vector2(270, 12), Vector2(320, 22))
		_redondo(aviso, Color("#b8372b"), 7)
		_escrever("Tem policial no salão! Ele vai ver a entrega.", aviso.position + Vector2(0, 15), aviso.size.x, 12, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, false)
