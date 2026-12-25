class_name Metas
extends Node
## O que fazer agora e o que não deixar acontecer. Primeiro ensina a jogar, passo a
## passo; depois cria metas maiores sem parar. O desenho fica em barra_dicas.gd, e a seta
## que mostra o caminho, em guia.gd.

## Mesmos dados de Avisos.avisar().
signal avisou(texto: String, tempo: float, icone: String, tom: String)

## conta: o que Estado.contar() soma, diferente em cada passo. quanto: até onde. premio em
## centavos. crime: só depois de fechar com o Zé. guia: faz parte do tutorial, em que
## quem fala é o Zé; dá para pular.
const PASSOS := [
	{"texto": "Entre na sua pizzaria", "dica": "É só atravessar a rua, bem de frente para a sua casa.", "icone": "caixa", "conta": "entrar", "quanto": 1, "premio": 0},
	{"texto": "Fale com o Zé do Beco", "dica": "Ele está entrando na pizzaria e quer conversar.", "icone": "pacote", "conta": "ze", "quanto": 1, "premio": 0},
	{"texto": "Desça para o bunker", "dica": "A porta fica na cozinha, à esquerda. Lá dentro tem um alçapão no chão.", "icone": "chave_de_fenda", "conta": "descer", "quanto": 1, "premio": 0, "crime": true, "guia": true},
	{"texto": "Plante as 2 sementes", "dica": "Deixei duas no baú daí. Chega no canteiro vazio, aperta E e escolhe.", "icone": "semente", "conta": "plantar", "quanto": 2, "premio": 0, "crime": true, "guia": true},
	{"texto": "Encha o regador", "dica": "O tanque fica encostado na parede. Planta com sede não dá lucro.", "icone": "regador", "conta": "encher", "quanto": 1, "premio": 0, "crime": true, "guia": true},
	{"texto": "Regue as plantas", "dica": "Aperta E em cada uma. Água e luz acesa: sem isso, elas não crescem.", "icone": "regador", "conta": "regar", "quanto": 2, "premio": 10_00, "crime": true, "guia": true},
	{"texto": "Abra a pizzaria", "dica": "Agora a fachada. Às 10h, aperta E na caixa do balcão. Quem tem pizza não levanta suspeita.", "icone": "caixa", "conta": "abrir", "quanto": 1, "premio": 0, "guia": true},
	{"texto": "Atenda um cliente", "dica": "Fala com quem parar no balcão. Trata bem, que a gorjeta vem.", "icone": "pedido", "conta": "anotar", "quanto": 1, "premio": 0, "guia": true},
	{"texto": "Asse a pizza", "dica": "Pega a massa na geladeira, põe no forno e tira com a barra verde. Queimar chama atenção.", "icone": "forno", "conta": "tirar", "quanto": 1, "premio": 0, "guia": true},
	{"texto": "Entregue na mesa", "dica": "Leva até o cliente da seta verde e aperta E. Ele paga na hora.", "icone": "pizza", "conta": "entregar", "quanto": 1, "premio": 10_00, "guia": true},
	{"texto": "Colha uma planta", "dica": "Olha o quadro da direita: quando brilhar, está no ponto. Desce e colhe.", "icone": "folha", "conta": "colher", "quanto": 1, "premio": 0, "crime": true, "guia": true},
	{"texto": "Embale as folhas", "dica": "Na mesa do bunker. Duas folhas iguais viram um pacote.", "icone": "pacote", "conta": "embalar", "quanto": 1, "premio": 0, "crime": true, "guia": true},
	{"texto": "Venda um pacote", "dica": "Pega na estante e sobe. Eu mando um sujeito de capuz no balcão. Negocia com ele.", "icone": "pacote", "conta": "especial", "quanto": 1, "premio": 0, "crime": true, "guia": true},
	{"texto": "Entregue uma encomenda", "dica": "No celular (C), abre o meu app, em Corres, e fecha. Depois leva até o ponto, longe da polícia.", "icone": "pacote", "conta": "encomenda", "quanto": 1, "premio": 0, "crime": true, "guia": true},
	{"texto": "Lave o dinheiro sujo", "dica": "Na máquina de lavar do bunker. Cada pizza vendida deixa lavar mais. Daqui para a frente é contigo.", "icone": "lavadora", "conta": "lavar", "quanto": 1, "premio": 20_00, "crime": true, "guia": true},
	{"texto": "Venda 5 pizzas", "dica": "Anote, asse e entregue. O aluguel vence a cada dois dias.", "icone": "pizza", "conta": "pizza", "quanto": 5, "premio": 20_00},
	{"texto": "Faça a primeira obra", "dica": "No celular (C), abra Obras. O forno turbo é um bom começo.", "icone": "receita", "conta": "obra", "quanto": 1, "premio": 30_00},
	{"texto": "Compre um veículo", "dica": "Junte dinheiro limpo e veja a Garagem no celular (C).", "icone": "moto", "conta": "veiculo", "quanto": 1, "premio": 60_00},
]
## Depois dos passos: estas se repetem para sempre, sempre maiores.
const SEM_FIM := [
	{"texto": "Venda mais %d pizzas", "dica": "Receita e propaganda, em Obras, fazem render mais.", "icone": "pizza", "conta": "pizza", "comeca": 8, "soma": 4},
	{"texto": "Colha mais %d plantas", "dica": "As sementes caras demoram mais, mas rendem mais.", "icone": "folha", "conta": "colher", "comeca": 3, "soma": 2, "crime": true},
	{"texto": "Entregue mais %d encomendas", "dica": "Aparecem no app do Zé, em Corres. Dão dinheiro e respeito.", "icone": "pacote", "conta": "encomenda", "comeca": 2, "soma": 1, "crime": true},
	{"texto": "Faça mais %d obras", "dica": "Sempre tem um próximo nível, no celular, em Obras.", "icone": "receita", "conta": "obra", "comeca": 2, "soma": 1},
	{"texto": "Venda mais %d especiais", "dica": "Ande com pacotes na mochila, longe dos policiais.", "icone": "pacote", "conta": "especial", "comeca": 3, "soma": 2, "crime": true},
	{"texto": "Lave dinheiro mais %d vezes", "dica": "Contador e lavadora maior, em Obras, deixam lavar mais de cada vez.", "icone": "lavadora", "conta": "lavar", "comeca": 2, "soma": 1, "crime": true},
]
const PREMIO_SEM_FIM := 40_00
const PREMIO_SOBE := 10_00
const DICAS: Array[String] = [
	"Não deixe a pizza passar do ponto: queimada não se vende, e a fumaça chama atenção.",
	"Pizza entregue rápido ganha 10% de gorjeta.",
	"De noite vem mais cliente. Deixe a despensa cheia antes das 18h.",
	"Responda à Dona Cida com jeito no Zipzop: a suspeita baixa.",
	"A pizzaria funciona das 10h às 23h. Fora disso, cuide das compras.",
	"Cliente bem tratado na conversa espera mais e dá gorjeta maior.",
	"Pense bem no que responder ao policial no balcão: a suspeita muda.",
	"Policial bem atendido na pizzaria baixa a suspeita.",
	"Cliente bem servido enche as estrelas da popularidade, e aí vem mais gente.",
	"Cliente que desiste derruba a popularidade e ainda levanta suspeita.",
	"Pare para conversar na rua: ser simpático deixa a pizzaria mais conhecida.",
	"O aluguel vence a cada dois dias. O valor e o dia estão no app do Banco.",
]
const DICAS_DO_CRIME: Array[String] = [
	"Não deixe a porta dos fundos aberta: se alguém vir lá dentro, a suspeita sobe.",
	"Não ande com coisa ilegal perto de policial: ele pode mandar você parar.",
	"Se um policial vier revistar, corra para casa ou para a pizzaria.",
	"Uma caixa de pizza na mochila disfarça os pacotes. Tem no Feirão, em Cozinha.",
	"Não deixe a planta seca por muito tempo: ela morre, e a semente se perde.",
	"Não entregue pacote com policial no salão: ele vê, e a suspeita dispara.",
	"Guarde R$ 200 em dinheiro sujo. É o preço do suborno se vier uma batida.",
	"Use um cadeado na porta dos fundos fechada: ele salva a plantação numa batida.",
	"Dinheiro sujo não paga obra na pizzaria nem veículo. Lave na máquina do bunker.",
	"Não lave mais do que o caixa explica: a suspeita sobe. Venda pizza para abrir espaço.",
	"O sujeito de capuz compra o que sai do bunker. Pechinche: às vezes ele paga mais.",
	"Dá para subornar um policial na rua. Se ele recusar, a suspeita sobe.",
	"A planta só cresce com as lâmpadas do bunker acesas. A conta de luz vem todo dia.",
	"Caiu o disjuntor? Desça e religue na caixa de luz, ou as plantas param.",
	"Com mais respeito, o Zé libera sementes melhores e a rua paga mais.",
	"Encomenda entregue de noite paga 20% a mais.",
	"Dormir em casa, de noite, pula direto para a manhã. Regue as plantas antes.",
	"Um RG falso livra você de uma revista. Só serve uma vez.",
]
## Quanto tempo cada dica fica, e o intervalo entre uma e outra.
const DICA_NA_TELA := 10.0
const DICA_A_CADA := 45.0
const FESTA := 1.4
const PERTO := 200.0

var pizzaria: Pizzaria
var fornos: Array[Forno] = []
var bunker: Bunker
var fundos: Porta
var historia: Historia
var encomendas: Encomendas
## Para a seta: "caixa", "geladeira" e "alcapao".
var lugares: Dictionary[String, Node2D] = {}

var _festa := 0.0
var _tempo := 0.0


func _process(delta: float) -> void:
	_tempo += delta
	if _festa > 0.0:
		_festa -= delta
		if _festa <= 0.0:
			_avancar()
	elif feito() >= atual().quanto:
		_festa = FESTA
		Som.tocar("meta")


static func vale(meta: Dictionary) -> bool:
	return Estado.no_esquema or not meta.has("crime")


## A meta de agora. Nas sem fim, quanto e premio crescem a cada volta.
static func atual() -> Dictionary:
	for passo: Dictionary in PASSOS:
		if passo.conta not in Estado.passos and vale(passo):
			return passo
	var lista := SEM_FIM.filter(vale)
	var meta: Dictionary = lista[Estado.meta % lista.size()].duplicate()
	meta.quanto = meta.comeca + meta.soma * (Estado.meta / lista.size())
	meta.texto = meta.texto % meta.quanto
	meta.premio = PREMIO_SEM_FIM + PREMIO_SOBE * Estado.meta
	return meta


static func _nos_passos() -> bool:
	return not atual().has("comeca")


## Os passos aproveitam o que ele já fez; as metas sem fim contam a partir de quando vieram.
static func feito() -> int:
	var meta := atual()
	var desde := Estado.meta_comecou_em if meta.has("comeca") else 0
	return clampi(Estado.contadores.get(meta.conta, 0) - desde, 0, meta.quanto)


func festejando() -> bool:
	return _festa > 0.0


func _avancar() -> void:
	var meta := atual()
	if meta.premio:
		Estado.ganhar(meta.premio, false, "Meta cumprida")
		avisou.emit("Meta cumprida!\n+%s" % Estado.em_reais(meta.premio), 4.0, "limpo", "bom")
	if _nos_passos():
		Estado.passos.append(meta.conta)
	else:
		Estado.meta += 1
	Estado.meta_comecou_em = Estado.contadores.get(atual().conta, 0)


## O Zé está ensinando agora?
static func no_tutorial() -> bool:
	return Estado.no_esquema and atual().has("guia")


static func pular_tutorial() -> void:
	for passo: Dictionary in PASSOS:
		if (passo.has("guia") or passo.conta in ["entrar", "ze"]) and passo.conta not in Estado.passos:
			Estado.passos.append(passo.conta)
	Estado.meta_comecou_em = Estado.contadores.get(atual().conta, 0)


## Dá por feitos os passos antes deste. Com "", todos.
static func pular_ate(conta: String) -> void:
	Estado.passos.clear()
	for passo: Dictionary in PASSOS:
		if passo.conta == conta:
			break
		Estado.passos.append(passo.conta)


## A dica da vez, ou vazio.
func dica() -> String:
	if no_tutorial():
		return ""
	var todas := DICAS.duplicate()
	if Estado.no_esquema:
		todas.append_array(DICAS_DO_CRIME)
	var volta := fmod(_tempo, DICA_A_CADA)
	# O 7 embaralha a ordem, sem repetir antes de passar por todas
	return todas[int(_tempo / DICA_A_CADA) * 7 % todas.size()] if volta > DICA_A_CADA - DICA_NA_TELA else ""


# --- aonde ir ---

## Para onde a seta aponta, ou INF. Só no tutorial e nas encomendas.
func alvo() -> Vector2:
	var passo := atual()
	if passo.conta == "encomenda" or not passo.has("guia") and Encomendas.na_mochila():
		if Encomendas.fechada() and not Encomendas.na_mochila():
			return _caminho(bunker.get_node("Estante").global_position)
		return _caminho(encomendas.onde())
	if passo.conta == "entrar":
		return pizzaria.porta_da_frente.position
	if passo.conta == "ze":
		return historia.ze().position if historia.ze() else Vector2.INF
	if not no_tutorial():
		return Vector2.INF
	match passo.conta:
		"descer": return _caminho(bunker.get_node("Escada").global_position) if not Bunker.fica_em(pizzaria.jogador.position) else Vector2.INF
		"plantar": return _canteiro(func(c: Canteiro) -> bool: return c.fase == Canteiro.Fase.VAZIO)
		"encher": return _caminho(bunker.get_node("Tanque").global_position)
		"regar": return _canteiro(func(c: Canteiro) -> bool: return c.com_sede())
		"abrir": return _caminho(lugares.caixa.position) if Pizzaria.no_horario() else Vector2.INF
		"anotar": return _cliente(Pessoa.Fase.QUER_PEDIR)
		"tirar":
			var no_forno := pizzaria.jogador.ingredientes != "" or fornos[0].sabor != ""
			return _caminho(fornos[0].position if no_forno else lugares.geladeira.position)
		"entregar": return _cliente(Pessoa.Fase.ESPERANDO)
		"colher": return _canteiro(func(c: Canteiro) -> bool: return c.fase == Canteiro.Fase.PRONTO or c.com_sede())
		"embalar": return _caminho(bunker.get_node("Mesa").global_position)
		"especial": return _cliente(Pessoa.Fase.QUER_PEDIR) if Estado.tem("pacote") else _caminho(bunker.get_node("Estante").global_position)
		"lavar": return _caminho(bunker.lavadora().global_position)
	return Vector2.INF


func _canteiro(serve: Callable) -> Vector2:
	var servem := bunker.canteiros().filter(serve)
	return _caminho(servem[0].global_position) if servem else Vector2.INF


func _cliente(fase: Pessoa.Fase) -> Vector2:
	for p in pizzaria.clientes():
		if p.fase == fase:
			return _caminho(p.position)
	return Vector2.INF


## O próximo ponto até lá: para trocar de andar, passa pela porta dos fundos e o alçapão.
func _caminho(ate: Vector2) -> Vector2:
	var dele := pizzaria.jogador.position
	if ate == Vector2.INF or Bunker.fica_em(ate) == Bunker.fica_em(dele):
		return ate
	if Bunker.fica_em(dele):
		return bunker.get_node("Escada").global_position
	if dele.distance_to(lugares.alcapao.position) < 90.0 and dele.x < fundos.position.x:
		return lugares.alcapao.position
	return fundos.position if pizzaria.dentro(Vector2i(dele / 32.0)) else pizzaria.porta_da_frente.position


# --- os cartões de baixo ---

## O próximo passo de uma entrega que já começou, ou vazio.
func agora() -> Dictionary:
	var na_mao := pizzaria.jogador.carregando
	if na_mao and pizzaria.alguem_espera(na_mao):
		return _aviso("Leve a pizza até a mesa", "Siga a seta verde e aperte E. O cliente paga na hora.", "pizza")
	if pizzaria.jogador.ingredientes:
		return _aviso("Ponha a pizza no forno", "Aperte E no forno e fique de olho para não queimar.", "forno")
	for p in pizzaria.clientes():
		if p.fase in [Pessoa.Fase.INDO_SENTAR, Pessoa.Fase.ESPERANDO] and Pizzaria.e_especial(p.pedido):
			if Estado.quantos_tem(p.pedido) >= p.quantos:
				return _aviso("Entregue a especial", "Siga a seta verde e aperte E. Só não entregue com policial no salão.", p.pedido)
			return _aviso("Busque a especial no bunker", "Pegue na estante: %d × %s. Depois, leve até a mesa." % [p.quantos, Itens.LISTA[p.pedido].nome], p.pedido)
		if p.suspeito and p.fase == Pessoa.Fase.QUER_PEDIR:
			return _aviso("Tem um sujeito de capuz no balcão", "Ele não veio pela pizza. Fale com ele antes que vá embora.", "pacote")
	if Encomendas.fechada():
		if Encomendas.na_mochila():
			return _aviso("Leve a encomenda", "O freguês espera %s, %s. É o ponto roxo no mapa." % [Estado.encomenda.ponto, Encomendas.prazo()], Estado.encomenda.item)
		return _aviso("Separe a encomenda", "São %s, para entregar %s, %s." % [Encomendas.o_que(), Estado.encomenda.ponto, Encomendas.prazo()], Estado.encomenda.item)
	if Encomendas.tem():
		return _aviso("O Zé tem uma encomenda", "No celular (C), abra o app do Zé do Beco e veja em Corres.", "pacote")
	# Só enquanto ele está aprendendo
	if Estado.contadores.get("pizza", 0) < 5 and pizzaria.jogador.maos_livres() and pizzaria.qual_da_para_fazer() >= 0:
		return _aviso("Monte a pizza", "Na geladeira da cozinha, aperte E para pegar a massa e o recheio.", "queijo")
	if not pizzaria.aberta and Pizzaria.no_horario() and pizzaria.tem_pacote() and Estado.contadores.get("especial", 0) < 3:
		return _aviso("Venda os pacotes na pizzaria", "Abra a pizzaria: um sujeito de capuz vai aparecer no balcão.", "pacote")
	return {}


## O que está dando errado agora, do mais grave ao menos grave, e o que acontece se
## ele não cuidar. Vazio quando está tudo bem.
func perigo() -> Dictionary:
	var jogador := pizzaria.jogador
	if pizzaria.policia.em_batida:
		if fundos.trancada:
			return _aviso("Batida! O cadeado está segurando.", "Vão lacrar a pizzaria e levar o que for ilegal na mochila.", "cadeado")
		return _aviso("Batida! Tranque os fundos!", "Ou pague o suborno. Se acharem a plantação, você perde tudo.", "perigo")
	if pizzaria.policia.perseguindo():
		return _aviso("Corra! Querem revistar você!", "Entre em casa ou na pizzaria. De bicicleta eles não alcançam.", "perigo")
	for forno in fornos:
		if forno.pronta() and not forno.queimada() and forno.falta_para_queimar() < 0.6:
			return _aviso("Tire a pizza do forno!", "Se queimar, a fumaça levanta suspeita.", "forno")
	if fundos.aberta and pizzaria.clientes():
		return _aviso("Feche a porta dos fundos!", "Tem cliente. Quem vê lá dentro levanta suspeita.", "perigo")
	if Estado.carrega_ilegal() and _policial_perto(jogador.position):
		return _aviso("Policial por perto!", "Você está com coisa ilegal. Saia de perto dele.", "perigo")
	for p in pizzaria.clientes():
		if p.fase in [Pessoa.Fase.QUER_PEDIR, Pessoa.Fase.ESPERANDO] and p.paciencia < p.paciencia_total * 0.3:
			return _aviso("Um cliente vai embora!", "Se ele desistir, a popularidade cai e a suspeita sobe.", "pedido")
	if bunker.no_escuro():
		return _aviso("As plantas estão no escuro!", "Sem luz, elas não crescem. Acenda na caixa de luz do bunker.", "estufa")
	if bunker.canteiros().any(func(c: Canteiro) -> bool: return c.sede > Canteiro.SECA_MATA * 0.5):
		return _aviso("Regue as plantas!", "Tem planta quase morrendo de sede.", "regador")
	if Estado.suspeita >= 75.0:
		return _aviso("A suspeita está muito alta!", "Com a barra cheia, vem a batida. Feche os fundos e atenda bem.", "perigo")
	if Estado.com_fome():
		return _aviso("Você está com fome!", "De barriga vazia, a vida cai. Tem comida na geladeira.", "marmita")
	if pizzaria.aberta and Pizzaria.CARDAPIO.keys().all(func(s: String) -> bool: return pizzaria.falta_para(s) != ""):
		return _aviso("Acabaram os ingredientes!", "Compre no celular (C), no Feirão, em Cozinha.", "farinha")
	return {}


func _aviso(texto: String, senao: String, icone: String) -> Dictionary:
	return {"texto": texto, "dica": senao, "icone": icone}


func _policial_perto(onde: Vector2) -> bool:
	return pizzaria.policiais().any(func(p: Pessoa) -> bool: return p.position.distance_to(onde) < PERTO)
