class_name Assaltantes
extends Node
## De noite, quem anda na rua com pacote ou com muito dinheiro sujo pode ser assaltado. É
## para isso que servem as armas: usadas da mochila, antes de ele chegar, ou mostradas na
## conversa. Também dá para correr até uma porta ou até perto de um policial.

signal quer_assaltar(ladrao: Pessoa)
## Mesmos dados de Avisos.avisar().
signal avisou(texto: String, tempo: float, icone: String, tom: String)

const DAS := 20.0
const ATE := 5.0
## Segundos andando na rua com o que roubar até aparecer alguém, e de folga depois.
const ESPERA := Vector2(20.0, 45.0)
const FOLGA := 240.0
const NA_CHUVA := 0.35 # ladrão não gosta de se molhar
const DINHEIRO_QUE_CHAMA := 200_00
## Ele surge fora da tela, e só anuncia o assalto quando chega perto.
const FORA_DA_TELA := Vector2(490, 300)
const LONGE_DEMAIS := 850.0
const ANUNCIA := 250.0
const ENCOSTOU := 32.0
const FOLEGO := 30.0
const MEDO_DE_POLICIA := 160.0
const VISTA_DO_POLICIAL := 170.0

const DANO := 25.0
## Do dinheiro sujo, ele leva esta parte, com um mínimo.
const PARTE := 0.2
const MINIMO := 50_00
const RESPEITO := 1
## Falar o nome do Paulinho: a chance sem respeito nenhum, e quanto cada nível soma.
const BLEFE := 0.1
const BLEFE_POR_NIVEL := 0.2
const RECARGA := 1.2
const BARULHO := 25.0
const ARMA_VISTA := 10.0

var gente: Gente
var policia: Policia
var jogador: Jogador
var na_rua := func() -> bool: return false

var _ladrao: Pessoa
var _exposto := 0.0
var _espera := randf_range(ESPERA.x, ESPERA.y)
var _folga := 0.0
var _correndo := 0.0
var _recarga := 0.0
var _anunciou := false


func _ready() -> void:
	Estado.usou.connect(_usar)


static func de_noite() -> bool:
	return Relogio.hora() >= DAS or Relogio.hora() < ATE


## Vale a pena assaltar?
static func chama_atencao() -> bool:
	return Estado.dinheiro_sujo >= DINHEIRO_QUE_CHAMA or Estado.carregados().any(func(e: Dictionary) -> bool: return not e.is_empty() and Itens.LISTA[e.item].has("venda"))


## Tem alguém vindo, e ele já sabe disso?
func assaltando() -> bool:
	return _vindo() and _anunciou


func _vindo() -> bool:
	return is_instance_valid(_ladrao) and _ladrao.fase == Pessoa.Fase.ABORDANDO


func _physics_process(delta: float) -> void:
	if gente == null or not Estado.no_esquema:
		return
	_recarga -= delta
	_folga -= delta
	if _vindo():
		_seguir(delta)
		return
	if _folga > 0.0 or not de_noite() or not Estado.contadores.has("especial") or not chama_atencao() or not na_rua.call() \
			or jogador.ocupado or policia.em_batida or policia.perseguindo():
		return
	_exposto += delta * (NA_CHUVA if Calendario.chovendo() else 1.0)
	if _exposto >= _espera and Relogio.sossegado():
		mandar()


func _seguir(delta: float) -> void:
	if _ladrao.conversando:
		return
	_correndo += delta
	var longe := _ladrao.position.distance_to(jogador.position)
	if not na_rua.call() or _correndo > FOLEGO or longe > LONGE_DEMAIS * 1.3:
		if _anunciou:
			avisou.emit("Você escapou do assalto!", 4.0, "cliente", "bom")
		encerrar()
	elif gente.policiais().any(func(p: Pessoa) -> bool: return p.position.distance_to(_ladrao.position) < MEDO_DE_POLICIA):
		if _anunciou:
			avisou.emit("Ele viu a polícia e correu!", 4.0, "policia", "bom")
		encerrar()
	elif not _anunciou and longe < ANUNCIA:
		_anunciou = true
		_ladrao.falar("Perdeu, perdeu! Passa tudo!", 2.5)
		Som.tocar("alerta")
	elif longe < ENCOSTOU:
		quer_assaltar.emit(_ladrao)


## Ele chega andando de fora da tela. Devolve se achou por onde.
func mandar() -> bool:
	var de := gente.calcada_fora_da_tela(jogador.position, FORA_DA_TELA, LONGE_DEMAIS)
	if de == Vector2i.MIN:
		return false
	Relogio.aconteceu()
	_exposto = 0.0
	_correndo = 0.0
	_anunciou = false
	_espera = randf_range(ESPERA.x, ESPERA.y)
	_ladrao = gente.criar_visita(de, Gente.LADRAO)
	_ladrao.abordar()
	return true


## Vai embora correndo, e ninguém volta por um tempo.
func encerrar() -> void:
	_folga = FOLGA
	_exposto = 0.0
	if is_instance_valid(_ladrao):
		_ladrao.fugir()
	_ladrao = null


# --- armas ---

## A melhor arma da mochila para mostrar cara a cara, ou vazio.
static func melhor_arma() -> String:
	var melhor := ""
	for e in Estado.mochila:
		if not e.is_empty() and Itens.LISTA[e.item].has("acerta") and (melhor == "" or Itens.LISTA[e.item].acerta > Itens.LISTA[melhor].acerta):
			melhor = e.item
	return melhor


func _usar(item: String) -> void:
	if Itens.LISTA[item].tipo != "arma" or not assaltando():
		return
	if _recarga > 0.0:
		Estado.resposta = "Calma! Ainda está se ajeitando."
	elif _ladrao.position.distance_to(jogador.position) > Itens.LISTA[item].alcance:
		Estado.resposta = "Longe demais. Espere ele chegar mais perto."
	else:
		Estado.resposta = "Funcionou!" if atacar(item, randf()) else "Errou!"


## Sorte vai de 0 a 1. Devolve se ele fugiu.
func atacar(item: String, sorte: float) -> bool:
	var dados: Dictionary = Itens.LISTA[item]
	_recarga = RECARGA
	if dados.has("gasta"):
		Estado.gastar(item)
	if dados.has("barulho"):
		Som.tocar("tiro")
		Estado.suspeitar(BARULHO)
		avisou.emit("O tiro foi para o alto, mas a rua toda ouviu.", 4.0, "policia", "ruim")
	else:
		Som.tocar("pancada")
		if dados.has("ilegal") and gente.policiais().any(func(p: Pessoa) -> bool: return p.position.distance_to(jogador.position) < VISTA_DO_POLICIAL):
			Estado.suspeitar(ARMA_VISTA)
	if sorte >= dados.acerta:
		return false
	_venceu()
	return true


func _venceu() -> void:
	var caiu := randi_range(2, 6) * 10_00
	Estado.contar("defesa")
	Estado.respeitar(RESPEITO)
	Estado.ganhar(caiu, true)
	_ladrao.falar(["Ai! Tô indo, tô indo!", "Calma aí, tio!", "Era brincadeira!"].pick_random(), 2.0)
	avisou.emit("O assaltante fugiu e deixou cair %s!\nA rua ficou sabendo." % Estado.em_reais(caiu), 5.0, "sujo", "sujo")
	encerrar()


# --- cara a cara ---

func entregar_tudo() -> void:
	var levou := Estado.perder_pacotes()
	var parte := mini(Estado.dinheiro_sujo, maxi(MINIMO, int(Estado.dinheiro_sujo * PARTE)) / 1_00 * 1_00)
	if parte > 0:
		Estado.pagar(parte, true)
	var o_que := []
	if levou:
		o_que.append("%d da mercadoria" % levou)
	if parte:
		o_que.append("%s do dinheiro sujo" % Estado.em_reais(parte))
	avisou.emit("Levaram %s." % " e ".join(o_que) if o_que else "Não tinha nada para levar. Ele saiu bravo.", 5.0, "sujo", "ruim")
	encerrar()


## Não deu certo: apanha e perde do mesmo jeito.
func _apanhar() -> void:
	Estado.machucar(DANO)
	Som.tocar("pancada")
	entregar_tudo()


func mostrar_arma(item: String, sorte: float) -> void:
	if not atacar(item, sorte):
		_apanhar()


static func chance_do_blefe() -> float:
	return minf(BLEFE + BLEFE_POR_NIVEL * Estado.nivel_de_respeito(), 0.9)


## "Eu sou do Paulinho 24 Horas!" Só cola para quem a rua respeita.
func blefar(sorte: float) -> void:
	if sorte >= chance_do_blefe():
		_apanhar()
		return
	avisou.emit("\"Foi mal, chefe! Não sabia que era você.\"", 4.0, "pacote", "sujo")
	encerrar()
