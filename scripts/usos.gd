class_name Usos
extends Node
## O que cada coisa da mochila faz fora do óbvio. Quase tudo serve para o corre: o radinho
## escuta a polícia, a bola distrai o guarda, o bigode engana, e a chave de fenda faz um
## gato na luz do bunker. As armas ficam em assaltantes.gd, e o resto em estado.gd.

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

var jogador: Jogador
var bunker: Bunker
var gente: Gente
## Devolve se ele está ao ar livre.
var na_rua := Callable()

var _dia_da_bola := 0
var _dia_da_camisa := 0
var _radio_ligado := false


func _ready() -> void:
	Estado.usou.connect(_usar)
	Relogio.novo_dia.connect(_ao_virar_o_dia)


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


func _fita() -> void:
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
