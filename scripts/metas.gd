class_name Metas
extends Node
## O que fazer agora e o que não deixar acontecer. Primeiro ensina a jogar, passo a
## passo; depois cria metas maiores sem parar. O desenho fica em barra_dicas.gd.

## Mesmos dados de Avisos.avisar().
signal avisou(texto: String, tempo: float, icone: String, tom: String)

## conta: o que Estado.contar() soma. quanto: até onde. premio em centavos.
const PASSOS := [
	{"texto": "Regue as plantas", "dica": "Atravesse a rua. Nos fundos da pizzaria, desça pelo alçapão, encha o regador e regue.", "icone": "regador", "conta": "regar", "quanto": 2, "premio": 20_00},
	{"texto": "Abra a pizzaria", "dica": "Ela funciona das 10h às 23h. Aperte E na caixa registradora, no balcão.", "icone": "caixa", "conta": "abrir", "quanto": 1, "premio": 0},
	{"texto": "Anote um pedido", "dica": "Aperte E perto de quem parou no balcão e converse. Ser simpático dá mais gorjeta.", "icone": "pedido", "conta": "anotar", "quanto": 1, "premio": 0},
	{"texto": "Asse a pizza", "dica": "Pegue a massa e o recheio na geladeira e leve ao forno. Tire com a barra verde.", "icone": "forno", "conta": "tirar", "quanto": 1, "premio": 0},
	{"texto": "Entregue na mesa", "dica": "Leve até o cliente com a seta verde e aperte E. Ele paga na hora.", "icone": "pizza", "conta": "entregar", "quanto": 1, "premio": 10_00},
	{"texto": "Venda 3 pizzas", "dica": "Anote, asse e entregue. Os ingredientes saem da despensa ou da mochila.", "icone": "pizza", "conta": "pizza", "quanto": 3, "premio": 20_00},
	{"texto": "Colha uma planta", "dica": "Ela só cresce com terra molhada e luz. O quadro da direita brilha quando está no ponto.", "icone": "folha", "conta": "colher", "quanto": 1, "premio": 20_00},
	{"texto": "Embale as folhas", "dica": "Na mesa do bunker, 2 folhas iguais viram 1 pacote, que vai para a estante.", "icone": "pacote", "conta": "embalar", "quanto": 1, "premio": 20_00},
	{"texto": "Venda uma especial", "dica": "Leve um pacote na mochila e abra a pizzaria. Um sujeito de capuz vem comprar no balcão.", "icone": "pacote", "conta": "especial", "quanto": 1, "premio": 30_00},
	{"texto": "Lave o dinheiro sujo", "dica": "Use a máquina de lavar do bunker. Cada pizza vendida deixa lavar mais.", "icone": "lavadora", "conta": "lavar", "quanto": 1, "premio": 30_00},
	{"texto": "Plante outra semente", "dica": "O Zé do Beco vende pelo celular (C). Depois, aperte E em um canteiro vazio.", "icone": "semente", "conta": "plantar", "quanto": 1, "premio": 30_00},
	{"texto": "Faça a primeira obra", "dica": "No celular (C), abra Obras. O forno turbo é um bom começo.", "icone": "receita", "conta": "obra", "quanto": 1, "premio": 50_00},
	{"texto": "Compre um veículo", "dica": "Junte dinheiro limpo e veja a Garagem no celular (C).", "icone": "moto", "conta": "veiculo", "quanto": 1, "premio": 100_00},
]
## Depois dos passos: estas se repetem para sempre, sempre maiores.
const SEM_FIM := [
	{"texto": "Venda mais %d pizzas", "dica": "Receita e propaganda, em Obras, fazem render mais.", "icone": "pizza", "conta": "pizza", "comeca": 8, "soma": 4},
	{"texto": "Colha mais %d plantas", "dica": "As sementes caras demoram mais, mas rendem mais.", "icone": "folha", "conta": "colher", "comeca": 3, "soma": 2},
	{"texto": "Faça mais %d obras", "dica": "Sempre tem um próximo nível, no celular, em Obras.", "icone": "receita", "conta": "obra", "comeca": 2, "soma": 1},
	{"texto": "Venda mais %d especiais", "dica": "Ande com pacotes na mochila, longe dos policiais.", "icone": "pacote", "conta": "especial", "comeca": 3, "soma": 2},
	{"texto": "Lave dinheiro mais %d vezes", "dica": "Contador e lavadora maior, em Obras, deixam lavar mais de cada vez.", "icone": "lavadora", "conta": "lavar", "comeca": 2, "soma": 1},
]
const PREMIO_SEM_FIM := 80_00
const PREMIO_SOBE := 20_00
const DICAS: Array[String] = [
	"Não deixe a porta dos fundos aberta: se alguém vir lá dentro, a suspeita sobe.",
	"Não deixe a pizza passar do ponto: queimada não se vende, e a fumaça chama atenção.",
	"Não ande com coisa ilegal perto de policial. A bolinha vermelha na mochila avisa.",
	"Não deixe a planta seca por muito tempo: ela morre, e a semente se perde.",
	"Não entregue pacote com policial no salão: ele vê, e a suspeita dispara.",
	"Guarde R$ 200 em dinheiro sujo. É o preço do suborno se vier uma batida.",
	"Use um cadeado na porta dos fundos fechada: ele salva a plantação numa batida.",
	"Pizza entregue rápido ganha 10% de gorjeta.",
	"De noite vem mais cliente. Deixe a despensa cheia antes das 18h.",
	"Responda à Dona Cida com jeito no Zipzop: a suspeita baixa.",
	"Dinheiro sujo não paga obra na pizzaria nem veículo. Lave na máquina do bunker.",
	"Não lave mais do que o caixa explica: a suspeita sobe. Venda pizza para abrir espaço.",
	"O sujeito de capuz compra o que sai do bunker. Pechinche: às vezes ele paga mais.",
	"A pizzaria funciona das 10h às 23h. Fora disso, cuide do bunker e das compras.",
	"Cliente bem tratado na conversa espera mais e dá gorjeta maior.",
	"Pense bem no que responder ao policial no balcão: a suspeita muda.",
	"Dá para subornar um policial na rua. Se ele recusar, a suspeita sobe.",
	"Policial bem atendido na pizzaria baixa a suspeita.",
	"Cliente bem servido enche as estrelas da popularidade, e aí vem mais gente.",
	"Cliente que desiste derruba a popularidade e ainda levanta suspeita.",
	"Pare para conversar na rua: ser simpático deixa a pizzaria mais conhecida.",
	"A planta só cresce com as lâmpadas do bunker acesas. A conta de luz vem todo dia.",
	"Caiu o disjuntor? Desça e religue na caixa de luz, ou as plantas param.",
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


## A meta de agora. Nas sem fim, quanto e premio crescem a cada volta.
func atual() -> Dictionary:
	if Estado.meta < PASSOS.size():
		return PASSOS[Estado.meta]
	var n := Estado.meta - PASSOS.size()
	var meta: Dictionary = SEM_FIM[n % SEM_FIM.size()].duplicate()
	meta.quanto = meta.comeca + meta.soma * (n / SEM_FIM.size())
	meta.texto = meta.texto % meta.quanto
	meta.premio = PREMIO_SEM_FIM + PREMIO_SOBE * n
	return meta


func feito() -> int:
	return mini(Estado.contadores.get(atual().conta, 0) - Estado.meta_comecou_em, atual().quanto)


func festejando() -> bool:
	return _festa > 0.0


func _avancar() -> void:
	var premio: int = atual().premio
	if premio:
		Estado.ganhar(premio, false, "Meta cumprida")
		avisou.emit("Meta cumprida!\n+%s" % Estado.em_reais(premio), 4.0, "limpo", "bom")
	Estado.meta += 1
	# Os passos aproveitam o que ele já fez; as metas sem fim contam a partir de agora
	Estado.meta_comecou_em = 0 if Estado.meta < PASSOS.size() else Estado.contadores.get(atual().conta, 0)


## A dica da vez, ou vazio.
func dica() -> String:
	var volta := fmod(_tempo, DICA_A_CADA)
	return DICAS[int(_tempo / DICA_A_CADA) % DICAS.size()] if volta > DICA_A_CADA - DICA_NA_TELA else ""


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
