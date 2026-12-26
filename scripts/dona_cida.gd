class_name DonaCida
extends Enredo
## A vizinha que vê tudo. Fundos abertos e cheiro de planta deixam ela curiosa, e curiosa
## ela vem espiar. Um agrado, uma boa conversa ou uma vassoura atrás da porta resolvem. A
## curiosidade fica em Estado.curiosidade, de 0 a 100.

const PORTAO := Vector2i(8, 43)
const DAS := 9.0
const ATE := 20.0
const FUNDOS_ABERTOS := 1.0 # por segundo
const CHEIRO := 0.006 # por segundo e por planta crescida
const VEM_ESPIAR := 60.0
const FOLGA := 400.0 # segundos entre uma espiada e outra
const CAMINHO: Array[Vector2i] = [Vector2i(18, 16), Vector2i(22, 13), Vector2i(17, 12)]
const VIU := 22.0
const LIGOU := 25.0
const PERTO := 260.0
const FOFOCA_DO_MARRECO := -10.0
const PRESENTES: Array[String] = ["pudim", "pizza", "brigadeiro", "acai", "pao_de_queijo", "coxinha", "pastel", "cafezinho"]

var fundos: Porta
var bunker: Bunker
var rival: Rival

var _ela: Pessoa
var _espiando := false
var _folga := 0.0
var _papo_do_dia := 0
var _fofoca_do_dia := 0


func _ready() -> void:
	Estado.usou.connect(_vassoura)


func espiando() -> bool:
	return _espiando and _aqui(_ela)


func _physics_process(delta: float) -> void:
	if gente == null or not Estado.no_esquema:
		return
	_folga -= delta
	_farejar(delta)
	if espiando():
		return
	_espiando = false
	if Estado.curiosidade >= Estado.MAXIMO:
		_ligar_para_a_policia()
	elif Estado.curiosidade >= VEM_ESPIAR and _folga <= 0.0 and _entre(10.0, 22.0) and not Calendario.chovendo() and Relogio.sossegado() and not policia.em_batida and not _conversando():
		espiar()
	elif _entre(DAS, ATE) and not Calendario.chovendo():
		# Espera a de antes sumir na esquina: Dona Cida só tem uma
		if not _aqui(_ela) and not gente.pessoas().any(func(p: Pessoa) -> bool: return p.aparencia() == Gente.CIDA):
			var portao := gente.livre_perto(PORTAO)
			_ela = _receber(Gente.CIDA, portao, [portao] as Array[Vector2i], _no_portao, "E: falar com a Dona Cida")
	elif _aqui(_ela) and not _ela.conversando:
		_ela.sair()


func _conversando() -> bool:
	return _aqui(_ela) and _ela.conversando


func _farejar(delta: float) -> void:
	var plantas := bunker.canteiros().filter(func(c: Canteiro) -> bool: return c.fase == Canteiro.Fase.PRONTO or c.fase == Canteiro.Fase.CRESCENDO and c.quanto_cresceu() > 0.5).size()
	Estado.bisbilhotar((CHEIRO * plantas + (FUNDOS_ABERTOS if fundos.aberta else 0.0)) * delta)


func espiar() -> void:
	Relogio.aconteceu()
	_espiando = true
	_folga = FOLGA
	if not _aqui(_ela):
		_ela = gente.criar_visita(Gente.PONTAS[4], Gente.CIDA)
	_mandar(_ela, CAMINHO, _flagrada, "E: falar com a Dona Cida", _na_porta)
	avisou.emit("A Dona Cida vem espiar os fundos! Feche a porta.", 5.0, "gente:%d" % Gente.CIDA, "ruim")


func _na_porta(ela: Pessoa) -> void:
	if fundos.aberta:
		Estado.suspeitar(VIU)
		Estado.curiosidade = 40.0
		ela.falar("Eu SABIA! Isso não é manjericão!", 3.5)
		avisou.emit("A Dona Cida viu os fundos e saiu contando!", 5.0, "gente:%d" % Gente.CIDA, "ruim")
	else:
		Estado.bisbilhotar(-25.0)
		ela.falar("Hum. Trancado. Que sem graça.", 3.0)
	_voltar()


func _voltar() -> void:
	_espiando = false
	if is_instance_valid(_ela):
		_ela.sair()
	_ela = null


func _ligar_para_a_policia() -> void:
	Estado.curiosidade = 45.0
	Estado.suspeitar(LIGOU)
	Relogio.aconteceu()
	avisou.emit("A Dona Cida ligou para a polícia!\nLeva um agrado para ela, antes que piore.", 6.0, "gente:%d" % Gente.CIDA, "ruim")


## O que ele tem na mochila que ela aceita, ou vazio.
static func presente() -> String:
	for item in PRESENTES:
		if Estado.tem(item):
			return item
	return ""


func _no_portao(tela: TelaConversa) -> void:
	var humor := "Ô, vizinho! Trabalhando muito, é?" if Estado.curiosidade < 30.0 else "Ô, vizinho... que tanto cheiro é esse, hein?" if Estado.curiosidade < VEM_ESPIAR else "Eu sei que tem coisa naqueles fundos. Eu SEI."
	tela.dizer(humor + "\nNão sou de fofoca, não, mas daqui eu vejo tudo.", _respostas(tela))


func _flagrada(tela: TelaConversa) -> void:
	tela.dizer("Ai, que susto, menino! Eu? Tava só procurando o banheiro.\nEsse corredor dá onde, hein?", _respostas(tela))


func _respostas(tela: TelaConversa) -> Array:
	var lista := []
	var item := presente()
	if item:
		lista.append(["Trouxe um agrado pra senhora: %s." % Itens.LISTA[item].nome.to_lower(), _agradar.bind(tela, item)])
	if _papo_do_dia != Relogio.dia():
		lista.append(["E a novela, Dona Cida? Me conta tudo!", _prosear.bind(tela)])
	if Estado.rival > 0.0 and _fofoca_do_dia != Relogio.dia():
		lista.append(["A senhora viu o que o Marreco faz lá na praça?", _espalhar.bind(tela)])
	lista.append(["Cuida da sua vida, minha senhora.", _ofender.bind(tela)])
	lista.append(["Tô indo nessa. Tchau!", tela.encerrar])
	return lista


func _agradar(tela: TelaConversa, item: String) -> void:
	Estado.gastar(item)
	Estado.bisbilhotar(-40.0)
	Estado.contar("agrado")
	Som.tocar("certo")
	tela.ao_desistir = _ir_se_espiava
	tela.dizer("Pra mim? Ai, que menino de ouro!\nDeve ser orégano mesmo, aquele cheiro. Eu que sou cismada.", [["Bom apetite!", tela.encerrar.bind(_ir_se_espiava)]])


func _prosear(tela: TelaConversa) -> void:
	_papo_do_dia = Relogio.dia()
	Estado.bisbilhotar(-12.0)
	tela.ao_desistir = _ir_se_espiava
	tela.dizer("Menino, a Soraia fugiu com o padeiro! E o padeiro é casado!\nAh, é bom ter com quem conversar.", [["Que babado! Até mais.", tela.encerrar.bind(_ir_se_espiava)]])


## Fofoca na boca dela corre mais que viatura: a praça fica cheia de olho em cima do rival.
func _espalhar(tela: TelaConversa) -> void:
	_fofoca_do_dia = Relogio.dia()
	Estado.bisbilhotar(-8.0)
	rival.mexer(FOFOCA_DO_MARRECO)
	tela.ao_desistir = _ir_se_espiava
	tela.dizer("O QUÊ?! Naquela praça, com criança?! Deixa comigo.\nEm dez minutos o bairro todo tá sabendo. (o Marreco perde praça)", [["Eu não falei nada, hein!", tela.encerrar.bind(_ir_se_espiava)]])


func _ofender(tela: TelaConversa) -> void:
	Estado.bisbilhotar(15.0)
	tela.dizer("Como é que é, moleque?! Agora mesmo é que eu vou cuidar da tua!", [["...", tela.encerrar]])


func _ir_se_espiava() -> void:
	if _espiando:
		_voltar()


## Vassoura atrás da porta espanta visita.
func _vassoura(item: String) -> void:
	if item != "vassoura" or not espiando() or pizzaria.jogador.position.distance_to(_ela.position) > PERTO:
		return
	Estado.resposta = "Vassoura atrás da porta: funcionou!"
	Estado.bisbilhotar(-25.0)
	_ela.falar("Ih, lembrei que deixei o feijão no fogo!", 3.0)
	_voltar()
