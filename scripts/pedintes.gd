class_name Pedintes
extends Enredo
## Moradores de rua que entram na pizzaria pedindo uma pizza. Quem ajuda paga a pizza do
## próprio bolso; alguns voltam dias depois, agradecem e deixam um dinheiro. Quem é grosso
## fica falado no bairro. O que cada um viveu fica em Estado.pedintes.

const LUGAR := Vector2i(22, 16)
## Um por dia, no máximo, com a pizzaria aberta.
const DAS := 11.0
const ATE := 21.0
const CHANCE_POR_HORA := 0.12
const PRIMEIRO_DIA := 2
## Segundos que ele espera por uma resposta.
const PACIENCIA := 100.0
const SABOR := "mucarela"
## A chance de voltar com um agradecimento, depois de uma pizza e depois de um lanche.
const VOLTA_PELA_PIZZA := 0.6
const VOLTA_PELO_LANCHE := 0.3
const DIAS_PARA_VOLTAR := Vector2i(2, 4)
## Quanto ele traz, em pizzas.
const TRAZ_PELA_PIZZA := Vector2(1.5, 3.0)
const TRAZ_PELO_LANCHE := Vector2(0.5, 1.0)
const FAMA_DA_PIZZA := 1.5
const FAMA_DO_LANCHE := 0.7
const FAMA_DA_GROSSERIA := -2.5
const LANCHES: Array[String] = ["banana", "coxinha", "pao_de_queijo", "pastel", "marmita", "guarana", "cafezinho"]

const PEDIDOS := [
	"Boa tarde, patrão. Não como desde ontem.\nTem como arrumar uma pizza? Pode ser a que queimou.",
	"Com licença, meu filho. Esse cheiro tá me maltratando.\nVocê me dá uma pizza? Dinheiro eu não tenho.",
	"Ô, chefia! Uma pizzazinha pra quem dorme na praça?\nEu varro a calçada, se quiser.",
]
const OBRIGADOS := [
	"Lembra de mim? Aquela pizza me salvou.\nArrumei um bico de pedreiro. Toma, é teu: %s.",
	"Meu filho, você me deu de comer quando ninguém nem me olhava.\nMinha aposentadoria saiu. Fica com %s.",
	"Coé, chefia! Tô trabalhando com reciclagem, cheio das latinhas.\nTrouxe %s. Dívida de barriga a gente paga!",
]

var _ele: Pessoa
var _quem := 0
var _quer_vir := false
var _espera := 0.0


func _ready() -> void:
	Relogio.mudou_hora.connect(_ao_mudar_hora)


func _ao_mudar_hora(_hora: int) -> void:
	if Relogio.dia() >= PRIMEIRO_DIA and Estado.dia_do_pedinte != Relogio.dia() and randf() < CHANCE_POR_HORA:
		_quer_vir = true


func _physics_process(delta: float) -> void:
	if gente == null:
		return
	if _aqui(_ele):
		if not _ele.conversando:
			_espera -= delta
			if _espera <= 0.0 or policia.em_batida or not pizzaria.aberta:
				_dispensar()
		return
	if not pizzaria.aberta or policia.em_batida or not _entre(DAS, ATE) or not Relogio.sossegado():
		return
	var grato := quem_agradece()
	if grato >= 0:
		_chegar(grato, _agradecer, "%s voltou e quer falar com você." % Falas.NOMES[grato], "bom")
	elif _quer_vir:
		var livres := range(Gente.DA_RUA, Gente.DA_RUA + Gente.QUANTOS_DA_RUA).filter(func(a: int) -> bool: return _volta(a) == 0)
		_quer_vir = false
		if livres:
			Estado.dia_do_pedinte = Relogio.dia()
			var quem: int = livres.pick_random()
			_chegar(quem, _pedir, "%s, que mora na rua, entrou pedindo uma pizza." % Falas.NOMES[quem], "")


## Em que dia ele volta para agradecer, ou 0.
static func _volta(quem: int) -> int:
	return Estado.pedintes.get(quem, {}).get("volta", 0)


## Quem prometeu voltar e já está na hora, ou -1.
static func quem_agradece() -> int:
	for quem: int in Estado.pedintes:
		if _volta(quem) > 0 and _volta(quem) <= Relogio.dia():
			return quem
	return -1


func _chegar(quem: int, conversa: Callable, aviso: String, tom: String) -> void:
	Relogio.aconteceu()
	_quem = quem
	_espera = PACIENCIA
	_ele = _receber(quem, Gente.PONTAS.pick_random(), [gente.livre_perto(LUGAR)] as Array[Vector2i], conversa, "E: falar com %s" % Falas.NOMES[quem])
	avisou.emit(aviso, 5.0, "gente:%d" % quem, tom)


func _dispensar() -> void:
	if is_instance_valid(_ele):
		_ele.sair()
	_ele = null


## A pizza é dele, mas quem paga é a casa.
static func preco() -> int:
	return Pizzaria.preco_de(SABOR)


## A comida da mochila que dá para oferecer, ou vazio.
static func lanche() -> String:
	for item in LANCHES:
		if Estado.tem(item):
			return item
	return ""


func _pedir(tela: TelaConversa) -> void:
	var respostas := []
	if Estado.dinheiro_limpo >= preco():
		respostas.append(["Senta aí, essa é por minha conta. (você paga %s)" % _reais(preco()), _dar_pizza.bind(tela)])
	var item := lanche()
	if item:
		respostas.append(["Pizza não dá, mas leva isto: %s." % Itens.LISTA[item].nome.to_lower(), _dar_lanche.bind(tela, item)])
	respostas.append(["Hoje não dá, amigo. Desculpa mesmo.", _negar.bind(tela)])
	respostas.append(["Aqui não é caridade. Vaza!", _expulsar.bind(tela)])
	tela.dizer(PEDIDOS[_quem - Gente.DA_RUA], respostas)


func _dar_pizza(tela: TelaConversa) -> void:
	if not Estado.pagar(preco(), false, "Pizza para %s" % Falas.NOMES[_quem]):
		return
	_ele.carregando = SABOR
	_ajudou(VOLTA_PELA_PIZZA, TRAZ_PELA_PIZZA, FAMA_DA_PIZZA)
	_despedir(tela, "Deus te abençoe! Quentinha, ainda por cima...\nEu não esqueço quem me ajuda.", "Bom apetite!")


func _dar_lanche(tela: TelaConversa, item: String) -> void:
	Estado.gastar(item)
	_ajudou(VOLTA_PELO_LANCHE, TRAZ_PELO_LANCHE, FAMA_DO_LANCHE)
	_despedir(tela, "Opa! Já engana o estômago.\nValeu, viu? De coração.", "Vai com Deus.")


func _ajudou(chance: float, traz: Vector2, fama: float) -> void:
	var ficha: Dictionary = Estado.pedintes.get(_quem, {"ajudas": 0, "volta": 0, "traz": 0})
	ficha.ajudas += 1
	if randf() < chance:
		ficha.volta = Relogio.dia() + randi_range(DIAS_PARA_VOLTAR.x, DIAS_PARA_VOLTAR.y)
		ficha.traz = roundi(preco() * randf_range(traz.x, traz.y) / 5_00) * 5_00
	Estado.pedintes[_quem] = ficha
	Estado.contar("caridade")
	Som.tocar("certo")
	pizzaria.mudar_popularidade(fama)


func _negar(tela: TelaConversa) -> void:
	_despedir(tela, "Tudo bem. Pelo menos você olhou na minha cara.", "Boa sorte aí.")


func _expulsar(tela: TelaConversa) -> void:
	pizzaria.mudar_popularidade(FAMA_DA_GROSSERIA)
	_despedir(tela, "Tá bom, tá bom... A freguesia toda ouviu, viu?\nO mundo gira, chefia.", "...")


func _agradecer(tela: TelaConversa) -> void:
	var ficha: Dictionary = Estado.pedintes[_quem]
	var valor: int = ficha.traz
	ficha.volta = 0
	ficha.traz = 0
	Estado.ganhar(valor, false, "Agradecimento: %s" % Falas.NOMES[_quem])
	Som.tocar("dinheiro")
	avisou.emit("+%s: %s agradeceu" % [Estado.em_reais(valor), Falas.NOMES[_quem]], 4.0, "limpo", "bom")
	_despedir(tela, OBRIGADOS[_quem - Gente.DA_RUA] % _reais(valor), "Que bom te ver bem!")


func _despedir(tela: TelaConversa, fala: String, resposta: String) -> void:
	tela.ao_desistir = _dispensar
	tela.dizer(fala, [[resposta, tela.encerrar.bind(_dispensar)]])
