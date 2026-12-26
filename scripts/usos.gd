class_name Usos
extends Node
## O que cada coisa da mochila faz fora do óbvio. Quase tudo serve para o corre: o radinho
## escuta a polícia, a bola distrai o guarda, o bigode engana, e a chave de fenda faz a
## revisão do que gasta (defeitos.gd) e um gato na luz do bunker. As armas ficam em assaltantes.gd, e o resto em estado.gd.

## Mesmos dados de Avisos.avisar().
signal avisou(texto: String, tempo: float, icone: String, tom: String)

const PERTO := 90.0
## A fita segura o disjuntor por este tanto de lâmpada acesa, em segundos.
const FITA_SEGURA := 3000.0
## Minutos do jogo.
const PILHA := 720.0
const BIGODE_CAI := 360.0
## Até onde a bola chama policial, e por quantos segundos ele fica no jogo.
const CHAMA_PARA_O_JOGO := 380.0
const JOGANDO := 60.0
const FAMA_DA_PELADA := 2.0
const FAMA_DA_CAMISA := 3.0
## O gato de luz: por dia, a suspeita e a chance de a companhia achar.
const GATO_SUSPEITA := 3.0
const GATO_ACHADO := 0.12
const MULTA := 80_00
## A nota de três no mercadinho, uma por dia: a chance de colar, o troco e o que dá errado.
const NOTA_COLA := 0.6
const TROCO := 50_00
const NOTA_SUSPEITA := 8.0
## O relógio falso, para quem passa na calçada.
const RELOGIO_VENDE := 0.65
const PRECO_DO_RELOGIO := 90_00
const RELOGIO_SUSPEITA := 4.0
## Com todos os canais na TV, o cliente espera este tanto a mais na mesa.
const COM_TV := 1.2

var jogador: Jogador
var bunker: Bunker
var gente: Gente
var pizzaria: Pizzaria
var mercadinho: Mercado
var bicicleta: Bicicleta
## Devolve se ele está ao ar livre.
var na_rua := Callable()

var _dia_da_bola := 0
var _dia_da_camisa := 0
var _dia_da_nota := 0
var _radio_ligado := false


func _ready() -> void:
	Estado.usou.connect(_usar)
	Relogio.novo_dia.connect(_ao_virar_o_dia)
	_radio_ligado = com_radio()


func _process(_delta: float) -> void:
	if _radio_ligado and not com_radio():
		_radio_ligado = false
		avisou.emit("Acabou a pilha do radinho.", 4.0, "radinho", "")


static func com_radio() -> bool:
	return Relogio.minutos < Estado.radio_ate


static func de_bigode() -> bool:
	return Relogio.minutos < Estado.bigode_ate


## Com o radinho ligado, onde está cada policial, para o mapa.
func escuta() -> Array:
	if not com_radio() or gente == null:
		return []
	return gente.policiais().map(func(p: Pessoa) -> Array: return [p.position, Color("#4f7bff")])


func _responder(texto: String) -> void:
	Estado.resposta = texto


func _perto_da_luz() -> bool:
	return jogador.position.distance_to(bunker.quadro_de_luz().global_position) < PERTO


func _usar(item: String) -> void:
	if jogador == null:
		return
	match item:
		"fita": _fita()
		"chave_de_fenda": _chave_de_fenda()
		"radinho": _radinho()
		"bigode": _bigode()
		"bola": _bola()
		"camisa": _camisa()
		"nota_falsa": passar_a_nota(randf())
		"relogio_falso": oferecer_o_relogio(randf())
		"gatonet": _gatonet()


func _fita() -> void:
	if jogador.position.distance_to(pizzaria.disjuntor.position) < PERTO:
		Estado.gastar("fita")
		pizzaria.disjuntor.amarrar(FITA_SEGURA)
		Som.tocar("embalar")
		_responder("Disjuntor bem amarrado!")
		avisou.emit("A fita segura a luz da pizzaria por um bom tempo.", 4.0, "fita", "bom")
		return
	if not _perto_da_luz():
		return
	var quadro := bunker.quadro_de_luz()
	Estado.gastar("fita")
	quadro.cai_em = FITA_SEGURA
	if not quadro.ligado and not quadro.cortada:
		quadro.ligado = true
	Som.tocar("embalar")
	_responder("Disjuntor bem amarrado!")
	avisou.emit("A fita segura o disjuntor por um bom tempo.", 4.0, "fita", "bom")


func _chave_de_fenda() -> void:
	var coisas: Dictionary[String, Node2D] = {"forno": pizzaria.fornos[0], "bicicleta": bicicleta, "lavadora": bunker.lavadora()}
	for coisa in coisas:
		if coisas[coisa].is_visible_in_tree() and jogador.position.distance_to(coisas[coisa].global_position) < (PERTO if coisa != "lavadora" else PERTO * 0.6):
			_responder(Defeitos.revisar(coisa))
			return
	if not _perto_da_luz():
		return
	Estado.gato = not Estado.gato
	Som.tocar("cadeado", 0.0, 1.3)
	if Estado.gato:
		bunker.quadro_de_luz().cortada = false
		_responder("Gato feito!")
		avisou.emit("Gato na luz: a conta do bunker não vem mais.\nMas a companhia pode descobrir.", 6.0, "chave_de_fenda", "sujo")
	else:
		_responder("Gato desfeito.")


func _ao_virar_o_dia(_dia: int) -> void:
	if not Estado.gato:
		return
	Estado.suspeitar(GATO_SUSPEITA)
	if randf() < GATO_ACHADO:
		descobrir_o_gato()


func descobrir_o_gato() -> void:
	Estado.gato = false
	bunker.quadro_de_luz().gasto += MULTA
	bunker.quadro_de_luz().cortada = true
	bunker.quadro_de_luz().ligado = false
	avisou.emit("A companhia achou o gato e cortou a luz!\nPague a multa na caixa de luz do bunker.", 7.0, "chave_de_fenda", "ruim")


func _radinho() -> void:
	if com_radio():
		_responder("Já está ligado.")
		return
	Estado.gastar("radinho")
	Estado.radio_ate = Relogio.minutos + PILHA
	_radio_ligado = true
	Som.tocar("aviso")
	_responder("Chiado... e a voz do sargento!")
	avisou.emit("O radinho pega a frequência da polícia:\nos policiais aparecem no mapa.", 6.0, "radinho", "bom")


func _bigode() -> void:
	if de_bigode():
		_responder("Três bigodes já é demais.")
		return
	Estado.gastar("bigode")
	Estado.bigode_ate = Relogio.minutos + BIGODE_CAI
	Som.tocar("roupa")
	_responder("Prazer, Seu Astolfo.")
	avisou.emit("Com dois bigodes, a polícia demora a te reconhecer.", 5.0, "bigode", "bom")


## A pelada na rua: a vizinhança gosta, e o guarda não resiste.
func _bola() -> void:
	if not na_rua.call():
		return
	if _dia_da_bola == Relogio.dia():
		_responder("Já teve jogo hoje. Amanhã tem mais.")
		return
	_dia_da_bola = Relogio.dia()
	Som.tocar("pancada", -6.0, 1.4)
	Estado.agradar(FAMA_DA_PELADA)
	var jogando := 0
	for p in gente.pessoas():
		if p.position.distance_to(jogador.position) > CHAMA_PARA_O_JOGO:
			continue
		if p.policial and p.fase == Pessoa.Fase.PASSEANDO:
			p.sem_conversa = JOGANDO
			p.falar(["Só um chute!", "Eu era camisa 10 na escola.", "Passa, passa!"].pick_random(), 4.0)
			jogando += 1
		elif p.da_para_conversar():
			p.falar(["Toca aqui!", "Golaço!", "É minha! É minha!", "Vai no gol, vai!"].pick_random(), 3.0)
	_responder("Rolou a pelada!")
	avisou.emit("Pelada na rua! O bairro gostou%s." % (", e a polícia foi jogar.\nVocê tem um minuto" if jogando else ""), 5.0, "bola", "bom")


## Sorte vai de 0 a 1, aqui e no relógio.
func passar_a_nota(sorte: float) -> void:
	if mercadinho == null or jogador.position.distance_to(mercadinho.position) > PERTO * 1.5:
		return
	if not mercadinho.aberto():
		_responder("O mercadinho está fechado.")
	elif _dia_da_nota == Relogio.dia():
		_responder("Duas no mesmo dia ele percebe. Amanhã.")
	else:
		_dia_da_nota = Relogio.dia()
		Estado.gastar("nota_falsa")
		if sorte < NOTA_COLA:
			Estado.ganhar(TROCO, false, "Troco do mercadinho")
			_responder("Colou!")
			avisou.emit("Seu Manoel deu %s de troco para uma nota de três." % Estado.em_reais(TROCO), 5.0, "nota_falsa", "bom")
		else:
			Estado.suspeitar(NOTA_SUSPEITA)
			_responder("Não colou.")
			avisou.emit("\"Nota de três? Está de brincadeira?\"\nEle rasgou a nota. A suspeita subiu.", 5.0, "nota_falsa", "ruim")


func oferecer_o_relogio(sorte: float) -> void:
	if not na_rua.call():
		return
	for p in gente.pessoas():
		if not p.da_para_conversar() or p.position.distance_to(jogador.position) > PERTO:
			continue
		p.sem_conversa = Pessoa.DESCANSO_DA_CONVERSA
		if sorte < RELOGIO_VENDE:
			Estado.gastar("relogio_falso")
			Estado.ganhar(PRECO_DO_RELOGIO, true)
			p.falar("Que bonito! E ainda brilha!", 3.0)
			_responder("Vendido!")
			avisou.emit("Relógio vendido: +%s em dinheiro sujo" % Estado.em_reais(PRECO_DO_RELOGIO), 4.0, "relogio_falso", "sujo")
		else:
			Estado.suspeitar(RELOGIO_SUSPEITA)
			p.falar("Aqui está escrito 'Relójio'...", 3.0)
			_responder("Não quis. Ofereça para outro.")
		return


func _gatonet() -> void:
	if pizzaria == null or not pizzaria.dentro(Vector2i(jogador.position / 32.0)):
		return
	if Estado.contadores.has("gatonet"):
		_responder("A TV já pega tudo. Até o que não devia.")
		return
	Estado.gastar("gatonet")
	Estado.contar("gatonet")
	Som.tocar("aviso")
	_responder("Todos os canais!")
	avisou.emit("Gatonet na TV: agora o cliente espera mais pela pizza.", 5.0, "gatonet", "bom")


func _camisa() -> void:
	if Calendario.do_dia(Relogio.dia()) != "jogo":
		return
	if _dia_da_camisa == Relogio.dia():
		_responder("Já está no clima!")
		return
	_dia_da_camisa = Relogio.dia()
	Estado.agradar(FAMA_DA_CAMISA)
	Som.tocar("roupa")
	_responder("Agora vai!")
	avisou.emit("De camisa amarela, todo mundo é seu amigo hoje.", 4.0, "camisa", "bom")
