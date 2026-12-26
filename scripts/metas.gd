class_name Metas
extends Node
## O que fazer agora e o que não deixar acontecer. Primeiro ensina a jogar, passo a
## passo; depois cria metas maiores sem parar. O desenho fica em barra_dicas.gd, e a seta
## que mostra o caminho, em guia.gd.

## Mesmos dados de Avisos.avisar().
signal avisou(texto: String, tempo: float, icone: String, tom: String)

## conta: o que Estado.contar() soma, diferente em cada passo. quanto: até onde. premio em
## centavos. crime: só depois de fechar com o Paulinho. guia: faz parte do tutorial, em que
## quem fala é o Paulinho; dá para pular.
const PASSOS := [
	{"texto": "Entre na sua pizzaria", "dica": "É só atravessar a rua, bem de frente para a sua casa.", "icone": "caixa", "conta": "entrar", "quanto": 1, "premio": 0},
	{"texto": "Espere o primeiro cliente", "dica": "A loja está pronta. Fique perto do balcão: já já entra alguém.", "icone": "pedido", "conta": "ze", "quanto": 1, "premio": 0},
	{"texto": "Desça para o bunker", "dica": "A porta fica na cozinha, à esquerda. Lá dentro tem um alçapão no chão.", "icone": "chave_de_fenda", "conta": "descer", "quanto": 1, "premio": 0, "crime": true, "guia": true},
	{"texto": "Plante a muda", "dica": "Essa que eu te dei. Cola no canteiro vazio e aperta E.", "icone": "muda", "conta": "plantar", "quanto": 1, "premio": 0, "crime": true, "guia": true},
	{"texto": "Encha o regador", "dica": "O tanque tá encostado na parede. Planta com sede não dá grana, cria.", "icone": "regador", "conta": "encher", "quanto": 1, "premio": 0, "crime": true, "guia": true},
	{"texto": "Regue a planta", "dica": "Aperta E nela. Tem que ter água e luz acesa, senão não cresce, tá ligado?", "icone": "regador", "conta": "regar", "quanto": 1, "premio": 10_00, "crime": true, "guia": true},
	{"texto": "Abra a pizzaria", "dica": "Agora o disfarce. Deu 10h, aperta E na caixa do balcão. Quem vende pizza ninguém filma.", "icone": "caixa", "conta": "abrir", "quanto": 1, "premio": 0, "guia": true},
	{"texto": "Atenda um cliente", "dica": "Troca ideia com quem parar no balcão. Trata bem, que pinga gorjeta.", "icone": "pedido", "conta": "anotar", "quanto": 1, "premio": 0, "guia": true},
	{"texto": "Asse a pizza", "dica": "Pega a massa na geladeira, joga no forno e tira na barra verde. Não vai queimar, hein.", "icone": "forno", "conta": "tirar", "quanto": 1, "premio": 0, "guia": true},
	{"texto": "Entregue na mesa", "dica": "Leva no cliente da seta verde e aperta E. Pagou, é nosso.", "icone": "pizza", "conta": "entregar", "quanto": 1, "premio": 10_00, "guia": true},
	{"texto": "Colha uma planta", "dica": "Fica ligado no quadro da direita: brilhou, tá no ponto. Desce lá e colhe.", "icone": "folha", "conta": "colher", "quanto": 1, "premio": 0, "crime": true, "guia": true},
	{"texto": "Embale as folhas", "dica": "Na mesa do bunker. Duas folhas iguais viram um pacote. Facinho.", "icone": "pacote", "conta": "embalar", "quanto": 1, "premio": 0, "crime": true, "guia": true},
	{"texto": "Venda um pacote", "dica": "Pega na estante e sobe. Vou espalhar que tem um negócio aí. Quem chegar com $ no balão, desenrola.", "icone": "pacote", "conta": "especial", "quanto": 1, "premio": 0, "crime": true, "guia": true},
	{"texto": "Entregue uma encomenda", "dica": "No celular (C), abre o meu app. Fecha o corre na aba Corres e leva de bike.", "icone": "pacote", "conta": "encomenda", "quanto": 1, "premio": 0, "crime": true, "guia": true},
	{"texto": "Lave o dinheiro sujo", "dica": "Na máquina do bunker. Quanto mais pizza vender, mais dá pra lavar. Agora é contigo, cria. Fé!", "icone": "lavadora", "conta": "lavar", "quanto": 1, "premio": 20_00, "crime": true, "guia": true},
	{"texto": "Venda 5 pizzas", "dica": "Anote, asse e entregue. O aluguel vence toda segunda.", "icone": "pizza", "conta": "pizza", "quanto": 5, "premio": 20_00},
	{"texto": "Faça a primeira obra", "dica": "No celular (C), abra Obras. O forno turbo é um bom começo.", "icone": "receita", "conta": "obra", "quanto": 1, "premio": 30_00},
]
## Depois dos passos: estas se repetem para sempre, sempre maiores.
const SEM_FIM := [
	{"texto": "Venda mais %d pizzas", "dica": "Receita e propaganda, em Obras, fazem render mais.", "icone": "pizza", "conta": "pizza", "comeca": 8, "soma": 4},
	{"texto": "Colha mais %d plantas", "dica": "As sementes caras demoram mais, mas rendem mais.", "icone": "folha", "conta": "colher", "comeca": 3, "soma": 2, "crime": true},
	{"texto": "Entregue mais %d encomendas", "dica": "Aparecem no app do Paulinho, em Corres. Dão dinheiro e respeito.", "icone": "pacote", "conta": "encomenda", "comeca": 2, "soma": 1, "crime": true},
	{"texto": "Faça mais %d entregas", "dica": "Atenda o telefone do balcão. Pizza na mão é o melhor disfarce.", "icone": "entrega", "conta": "entrega", "comeca": 2, "soma": 1},
	{"texto": "Faça mais %d obras", "dica": "Sempre tem um próximo nível, no celular, em Obras.", "icone": "receita", "conta": "obra", "comeca": 2, "soma": 1},
	{"texto": "Venda mais %d especiais", "dica": "O comprador vem ao balcão com a pizzaria aberta. Tenha pacotes na estante.", "icone": "pacote", "conta": "especial", "comeca": 3, "soma": 2, "crime": true},
	{"texto": "Lave dinheiro mais %d vezes", "dica": "Contador e lavadora maior, em Obras, deixam lavar mais de cada vez.", "icone": "lavadora", "conta": "lavar", "comeca": 2, "soma": 1, "crime": true},
]
const PREMIO_SEM_FIM := 40_00
const PREMIO_SOBE := 10_00
const DICAS: Array[String] = [
	"Pizza queimada não se vende, e a fumaça chama atenção. Olho no forno.",
	"Entrega a pizza rápido, que ainda cai 10% de gorjeta.",
	"De noite vem mais cliente. Enche a despensa antes das 18h.",
	"Responde a Dona Cida com jeito no Zipzop. Vizinha contente não liga para a polícia.",
	"A fachada funciona das 10h às 23h. Fora disso, cuida do que importa.",
	"Trata bem o cliente na conversa: ele espera mais e deixa gorjeta maior.",
	"Pensa bem no que responder ao policial no balcão. A suspeita muda.",
	"Policial de barriga cheia desconfia menos. Atende bem.",
	"Cliente bem servido enche as estrelas. Casa cheia explica muito dinheiro.",
	"Cliente que desiste derruba a fama e ainda sai falando de você.",
	"Para e conversa com o povo na rua. Pizzaria querida ninguém investiga.",
	"O aluguel vence toda segunda-feira. O valor está no app do Banco.",
	"Freguês bem tratado vira amigo. E amigo não viu nada, não sabe de nada.",
	"O telefone do balcão tocou? É entrega: paga a pizza, a taxa e a gorjeta.",
]
## Do jogo em si, e não do negócio: estas não são do Paulinho.
const DICAS_DO_JOGO: Array[String] = [
	"Dá para dormir das 20h às 7h. De dia, só um cochilo, e só com sono.",
	"Quem vira a noite sem café apaga onde estiver.",
	"Casa bagunçada estraga o sono. Com uma vassoura, você varre tudo de uma vez.",
	"A bicicleta fica na frente de casa. Aperte E para subir e para descer.",
	"Aperte E no vaso para usar o banheiro: em casa, na pizzaria e até na cela.",
	"Cada vizinho faz uma coisa que só ele faz. Pare e converse na calçada.",
	"A geladeira de casa vive vazia. Comida se compra no mercadinho ou no Feirão.",
	"No mercadinho, tudo sai mais barato e na hora. O Feirão do celular manda de caminhão.",
	"O jogo se salva sozinho quando você dorme.",
	"Ficou sem nada? O seu Manoel do mercadinho vende ingrediente fiado.",
	"A mochila grande, do Feirão, abre no F e leva mais 12 coisas.",
	"Forno, bicicleta e máquina de lavar gastam com o uso. A chave de fenda faz a revisão.",
	"Acabou a luz da pizzaria? O disjuntor fica na parede da frente, do lado de fora.",
	"Baú, estante e despensa aumentam: abra e aperte Q.",
]
const DICAS_DO_CRIME: Array[String] = [
	"Cuidado com a polícia: fundos abertos, e quem vê lá dentro desconfia.",
	"Não anda com coisa ilegal perto de policial. Ele manda parar mesmo.",
	"Polícia mandou parar, já era: não dá para correr. Leva pouca coisa de cada vez.",
	"Leva uma caixa de pizza na mochila: disfarça os pacotes. Tem no Feirão, em Cozinha.",
	"Planta seca morre, e a semente vai junto. Não esquece de regar.",
	"Não entrega pacote com policial no salão. Ele vê, e a suspeita dispara.",
	"Guarda sempre R$ 200 do dinheiro sujo. É o preço da batida ir embora.",
	"Passa um cadeado na porta dos fundos. Já salvou muita plantação.",
	"Tá devendo multa? Enquanto não paga, a suspeita desce na metade da velocidade.",
	"Dinheiro sujo não compra nada, nem comigo. Lava na máquina do bunker primeiro.",
	"Não lava mais do que o caixa explica. Pizza vendida abre espaço.",
	"Quem chega com $ no balão não quer pizza. Pechincha: às vezes paga mais.",
	"Dá para molhar a mão de policial na rua. Mas tem os que se ofendem.",
	"A planta só cresce com as lâmpadas acesas. A conta de luz vem todo dia.",
	"Caiu o disjuntor? Desce e religa na caixa de luz, ou as plantas param.",
	"Com mais respeito, eu te libero semente melhor, e a rua paga mais.",
	"Toda venda chama um pouco de atenção. Vende com calma que a suspeita baixa.",
	"Encomenda de madrugada paga 60% a mais. Só não esquece de dormir.",
	"Antes de dormir, rega as plantas. Elas crescem enquanto você sonha.",
	"De noite tem assaltante. Leva um taco de beisebol: a polícia nem liga.",
	"Assaltante chegou perto? Aperta o número da arma na mochila.",
	"Assaltante corre de policial. Só que o policial também olha a sua mochila.",
	"O Marreco derruba o preço do pacote. Quanto mais você vende, menos praça ele tem.",
	"A Dona Cida sente cheiro de planta. Um pudim por semana e ela esquece tudo.",
	"Suspeita alta? Compra o kit some-provas comigo e visita a caixa da delegacia no café da delegada.",
	"Na delegacia, dá para limpar a ficha e deixar um lanche para o plantão. Só não entre com pacote.",
	"Mais de 3 coisas ilegais na mochila dão cadeia. Leve pouco de cada vez.",
	"Toda sexta tem o cafezinho do Cabo Nunes. Pagou, ninguém te revista por uma semana.",
	"Adubo na planta: cresce mais rápido e dá 2 folhas a mais. Tem no Feirão, em Coisas.",
	"Entregando pizza, a polícia quase não olha a mochila. Pensa nisso.",
	"O radinho pega a frequência da polícia. Eles aparecem no mapa.",
	"Bola na rua, e até o guarda larga o serviço para jogar.",
	"Chave de fenda na caixa de luz do bunker: gato feito, conta zero. Só não se empolga.",
	"Praga de planta se mata com chinelo. Aprendi com a minha mãe.",
]
## Quanto tempo cada dica fica, e o intervalo entre uma e outra.
const DICA_NA_TELA := 10.0
const DICA_A_CADA := 45.0
const FESTA := 1.4
const PERTO := 200.0
const PERTO_DA_MISSAO := 480.0

var pizzaria: Pizzaria
var fornos: Array[Forno] = []
var bunker: Bunker
var fundos: Porta
var historia: Historia
var encomendas: Encomendas
var entregas: Entregas
var assaltantes: Assaltantes
var missoes: Missoes
var dona_cida: DonaCida
var caminhao: Caminhao
var carga: Carga
## Para a seta: "caixa", "geladeira" e "alcapao".
var lugares: Dictionary[String, Node2D] = {}

var _festa := 0.0
## A que ele acabou de cumprir, enquanto dura a festa.
var _feita := {}
var _tempo := 0.0


func _process(delta: float) -> void:
	_tempo += delta
	if _festa > 0.0:
		_festa -= delta
		# Pulou o tutorial: a festa da que ele pulou acaba na hora
		if _festa <= 0.0 or _feita.get("conta", "") != atual().conta:
			_festa = 0.0
			_avancar()
	elif feito() >= atual().quanto:
		_festa = FESTA
		_feita = atual()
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


## Os passos aproveitam o que ele já fez; as metas sem fim contam a partir de quando vieram.
static func feito() -> int:
	var meta := atual()
	var desde := Estado.meta_comecou_em if meta.has("comeca") else 0
	return clampi(Estado.contadores.get(meta.conta, 0) - desde, 0, meta.quanto)


func festejando() -> bool:
	return _festa > 0.0


## A meta que a barra mostra.
func da_vez() -> Dictionary:
	return _feita if festejando() and _feita else atual()


func _avancar() -> void:
	var meta := _feita if _feita else atual()
	_feita = {}
	if meta.premio:
		Estado.ganhar(meta.premio, false, "Meta cumprida")
		avisou.emit("Meta cumprida!\n+%s" % Estado.em_reais(meta.premio), 4.0, "limpo", "bom")
	if meta.conta != atual().conta:
		# Pulou o tutorial no meio da festa: a próxima já está valendo
		return
	if meta.has("comeca"):
		Estado.meta += 1
	else:
		Estado.passos.append(meta.conta)
	Estado.meta_comecou_em = Estado.contadores.get(atual().conta, 0)


## O Paulinho está ensinando agora?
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
	var todas := DICAS + DICAS_DO_JOGO
	if Estado.no_esquema:
		todas.append_array(DICAS_DO_CRIME)
	var volta := fmod(_tempo, DICA_A_CADA)
	# O 7 embaralha a ordem, sem repetir antes de passar por todas
	return todas[int(_tempo / DICA_A_CADA) * 7 % todas.size()] if volta > DICA_A_CADA - DICA_NA_TELA else ""


# --- aonde ir ---

## Para onde a seta aponta, ou INF. Só no tutorial e nas encomendas.
func alvo() -> Vector2:
	if Prisao.preso():
		return Vector2.INF
	var passo := atual()
	if passo.conta == "encomenda" or not passo.has("guia") and Encomendas.na_mochila():
		if Encomendas.fechada() and not Encomendas.na_mochila():
			return _caminho(bunker.get_node("Estante").global_position)
		return _caminho(encomendas.onde())
	if Entregas.levando() and entregas:
		return _caminho(entregas.onde())
	if passo.conta == "entrar":
		return pizzaria.porta_da_frente.position
	if passo.conta == "ze":
		return historia.ze().position if historia.chegou() else Vector2.INF
	if not no_tutorial():
		# De perto, a seta mostra o ponto da missão; de longe, o mapa já mostra
		var dela := missoes.onde() if missoes else Vector2.INF
		return dela if dela.distance_to(pizzaria.jogador.position) < PERTO_DA_MISSAO else Vector2.INF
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
	if not Estado.no_esquema and historia and historia.chegou():
		return _aviso("Chegou alguém!", "Vá até o balcão e fale com ele.", "pedido")
	var na_mao := pizzaria.jogador.carregando
	if Entregas.levando():
		if pizzaria.alguem_na_mesa(na_mao):
			return _aviso("Dois esperam essa pizza", "Leva até a mesa da seta verde, ou %s, %s." % [Estado.entrega.ponto, Entregas.prazo()], "pizza")
		return _aviso("Leve a pizza de bicicleta", "Esperam %s, %s. É o ponto azul no mapa." % [Estado.entrega.ponto, Entregas.prazo()], "pizza")
	if na_mao and pizzaria.alguem_espera(na_mao):
		return _aviso("Leve a pizza até a mesa", "Segue a seta verde e aperta E. O cliente paga na hora.", "pizza")
	if pizzaria.jogador.ingredientes and pizzaria.forno_livre() == null:
		if fornos.any(func(f: Forno) -> bool: return f.pronta()):
			return _aviso("Troque as pizzas no forno", "Aperta E no forno: sai a que está lá e entra a sua.", "forno")
		return _aviso("O forno está ocupado", "Espera a outra assar, ou guarda a crua na geladeira.", "forno")
	if pizzaria.jogador.ingredientes:
		return _aviso("Ponha a pizza no forno", "Aperta E no forno e fica de olho para não queimar.", "forno")
	if pizzaria.jogador.maos_livres():
		for sabor in pizzaria.prontas:
			if pizzaria.alguem_na_mesa(sabor) and not Equipe.tem("garconete") or Estado.entrega.get("sabor", "") == sabor and not pizzaria.alguem_na_mesa(sabor):
				return _aviso("Pegue a pizza no balcão", "A de %s está pronta. Aperta E no canto do balcão e leve." % Pizzaria.CARDAPIO[sabor].nome, "pizza")
	for p in pizzaria.clientes():
		if p.fase in [Pessoa.Fase.INDO_SENTAR, Pessoa.Fase.ESPERANDO] and Pizzaria.e_especial(p.pedido):
			if pizzaria.quantos_pacotes(p.pedido) < p.quantos:
				return _aviso("Faltam pacotes para ele", "Ele quer %d × %s. Embala mais no bunker, ou ele vai embora." % [p.quantos, Itens.LISTA[p.pedido].nome], p.pedido)
			if Estado.quantos_tem(p.pedido) >= p.quantos:
				return _aviso("Entregue a especial", "Segue a seta verde e aperta E. Só não entrega com policial no salão.", p.pedido)
			return _aviso("Busque a especial no bunker", "Pega %s: %d × %s. Depois, leva até a mesa." % ["na estante" if Estado.tem(p.pedido, Estado.estante) else "no baú do bunker" if Estado.tem(p.pedido, Estado.bau_do_bunker) else "no baú de casa", p.quantos, Itens.LISTA[p.pedido].nome], p.pedido)
		if p.suspeito and p.fase == Pessoa.Fase.QUER_PEDIR:
			return _aviso("Tem comprador no balcão", "%s não veio pela pizza. Atende antes que vá embora." % Falas.NOMES[p.aparencia()], "pacote")
	if Entregas.tem():
		if Estado.entrega.borda and not Estado.tem(Estado.entrega.borda):
			return _aviso("Prepare a entrega caprichada", "Assa a de %s e bota 1 %s na mochila." % [Pizzaria.CARDAPIO[Estado.entrega.sabor].nome, Itens.LISTA[Estado.entrega.borda].nome], Estado.entrega.borda)
		if fornos.any(func(f: Forno) -> bool: return f.sabor == Estado.entrega.sabor and not f.queimada()):
			return _aviso("A pizza da entrega está no forno", "Depois, leva %s, %s. É o ponto azul no mapa." % [Estado.entrega.ponto, Entregas.prazo()], "forno")
		return _aviso("Prepare a entrega", "Uma de %s, %s, %s." % [Pizzaria.CARDAPIO[Estado.entrega.sabor].nome, Estado.entrega.ponto, Entregas.prazo()], "pizza")
	if caminhao and caminhao.encostado():
		return _aviso("Chegou o caminhão do Feirão", "Tá parado na frente da pizzaria. Aperta E nele e pega as compras.", "caixa_pizza")
	if Estado.compras_prontas("ze"):
		return _aviso("Pegue a sua compra comigo", "Tô na esquina da pizzaria, como sempre. Cola aqui e aperta E.", Estado.compras_prontas("ze")[0].item)
	if carga and carga.encostado():
		return _aviso("Encha o %s do Paulinho" % Carga.nome(), "Faltam %d pacotes, até as %s. Vai de bicicleta, %s." % [Carga.faltam(), Carga.vai_embora(), Estado.carga.ponto], "pacote")
	if Encomendas.fechada():
		if Encomendas.na_mochila():
			return _aviso("Leve a encomenda de bicicleta", "O freguês espera %s, %s. É o ponto roxo no mapa." % [Estado.encomenda.ponto, Encomendas.prazo()], Estado.encomenda.item)
		return _aviso("Separe a encomenda", "São %s, para entregar %s, %s." % [Encomendas.o_que(), Estado.encomenda.ponto, Encomendas.prazo()], Estado.encomenda.item)
	if Encomendas.tem():
		return _aviso("O Paulinho tem uma encomenda", "No celular (C), abre o app do Paulinho 24 Horas e vê em Corres.", "pacote")
	# Só enquanto ele está aprendendo
	if Estado.contadores.get("pizza", 0) < 5 and pizzaria.jogador.maos_livres() and pizzaria.qual_da_para_fazer() >= 0:
		return _aviso("Monte a pizza", "Na geladeira da cozinha, aperta E para pegar a massa e o recheio.", "queijo")
	if Estado.missao_ativa:
		return _aviso("Missão: " + Missoes.atual().nome, Missoes.dica(), Missoes.atual().icone)
	if pizzaria.atrasada() and Pizzaria.no_horario():
		return _aviso("Abra a pizzaria!", "O horário é das 10h às 23h. Fechada, a fama cai e a suspeita sobe a cada hora.", "pizza")
	if not pizzaria.aberta and pizzaria.tem_pacote() and Estado.contadores.get("especial", 0) < 3:
		if pizzaria.interditada():
			return _aviso("A pizzaria está lacrada", "O comprador só volta quando a polícia liberar. Até lá, cuida das plantas.", "pacote")
		if Pizzaria.no_horario():
			return _aviso("Venda os pacotes na pizzaria", "Abre a pizzaria: logo aparece alguém atrás deles no balcão.", "pacote")
		return _aviso("O comprador só vem com a casa aberta", "A pizzaria abre das 10h às 23h. Até lá, cuida das plantas ou dorme.", "pacote")
	return {}


## O que está dando errado agora, do mais grave ao menos grave, e o que acontece se
## ele não cuidar. Vazio quando está tudo bem.
func perigo() -> Dictionary:
	var jogador := pizzaria.jogador
	if Prisao.preso():
		return _do_jogo("Preso: faltam %s" % Prisao.falta(), "A porta abre sozinha. Para sair antes, fale com a delegada na grade (E): a fiança é %s." % Estado.em_reais(Estado.preso.fianca).trim_suffix(",00"), "cadeado")
	if pizzaria.policia.em_batida:
		return _aviso("Batida! O cadeado está segurando." if fundos.trancada else "Batida na pizzaria!", pizzaria.policia.conselho(), "cadeado" if fundos.trancada else "perigo")
	if pizzaria.policia.perseguindo():
		return _aviso("Parado! Vão revistar você!", "Não dá mais para correr. Pensa no que vai dizer: ele já chega.", "perigo")
	if assaltantes and assaltantes.assaltando():
		return _aviso("É um assalto! Corra ou se defenda!", "Aperta o número da arma na mochila, ou entre em alguma porta." if Assaltantes.melhor_arma() else "Entra em casa ou na pizzaria, ou chega perto de um policial.", "perigo")
	for forno in fornos:
		if forno.pronta() and not forno.queimada() and forno.falta_para_queimar() < 0.6:
			return _aviso("Tire a pizza do forno!", "Se queimar, a fumaça levanta suspeita.", "forno")
	if dona_cida and dona_cida.espiando():
		return _aviso("A Dona Cida vem espiar!", "Fecha os fundos, usa uma vassoura ou leva um doce para ela.", "vassoura")
	if fundos.aberta and pizzaria.clientes().any(Pizzaria.estranha_os_fundos):
		return _aviso("Feche a porta dos fundos!", "Tem cliente. Quem vê lá dentro levanta suspeita.", "perigo")
	if fundos.aberta and pizzaria.equipe and pizzaria.equipe.quem_pode_ver():
		return _aviso("Feche a porta dos fundos!", "%s trabalha aí e não sabe do bunker." % pizzaria.equipe.quem_pode_ver(), "perigo")
	if Estado.carrega_ilegal() and _policial_perto(jogador.position):
		return _aviso("Policial por perto!", "Tu tá com coisa ilegal. Sai já de perto: quanto mais leva, mais ele repara (%d%%)." % roundi(Policia.chance_de_parar() * 100), "perigo")
	for p in pizzaria.clientes():
		if p.fase in [Pessoa.Fase.QUER_PEDIR, Pessoa.Fase.ESPERANDO] and p.paciencia < p.paciencia_total * 0.3:
			if p.suspeito:
				return _aviso("O comprador vai embora!", "Se ele desistir, tu perde a venda e a suspeita sobe.", "pacote")
			return _aviso("Um cliente vai embora!", "Se ele desistir, a popularidade cai e a suspeita sobe.", "pedido")
	if pizzaria.sem_luz():
		return _aviso("Acabou a luz da pizzaria!", "Vai lá fora e aperta E no disjuntor, na parede da frente. No escuro, o forno para.", "lanterna")
	if fornos[0].quebrado() and pizzaria.aberta:
		return _aviso("O forno pifou!", "Aperta E nele para consertar. Com uma chave de fenda na mochila, sai bem mais barato.", "forno")
	if bunker.no_escuro():
		return _aviso("As plantas estão no escuro!", "Sem luz, elas não crescem. Acende na caixa de luz do bunker.", "estufa")
	if bunker.com_praga():
		return _aviso("Praga nas plantas!", "Desce no bunker e mata com o chinelo. Sem ele, dá para catar na mão.", "chinelo")
	if bunker.canteiros().any(func(c: Canteiro) -> bool: return c.sede > Canteiro.SECA_MATA * 0.5):
		return _aviso("Regue as plantas!", "Tem planta quase morrendo de sede.", "regador")
	if Estado.suspeita >= 75.0:
		return _aviso("A suspeita está muito alta!", "Com a barra cheia, vem a batida. Deixa pronto um cadeado ou R$ 200 do dinheiro sujo.", "perigo")
	if Estado.com_sono():
		return _do_jogo("Você está caindo de sono!", "Tome um cafezinho ou vá para a cama. Se apagar na rua, levam os pacotes.", "cafezinho")
	if Estado.com_fome():
		return _do_jogo("Você está com fome!", "De barriga vazia, a vida cai. Compre comida no mercadinho ou no Feirão.", "marmita")
	if pizzaria.aberta and Pizzaria.cardapio().all(func(s: String) -> bool: return pizzaria.falta_para(s) != ""):
		return _aviso("Acabaram os ingredientes!", "No mercadinho é na hora e mais barato. Pelo celular, o Feirão manda o caminhão.", "farinha")
	return {}


## Do jogo em si, sem o Paulinho no meio.
func _do_jogo(texto: String, senao: String, icone: String) -> Dictionary:
	return _aviso(texto, senao, icone).merged({"do_jogo": true})


func _aviso(texto: String, senao: String, icone: String) -> Dictionary:
	return {"texto": texto, "dica": senao, "icone": icone}


func _policial_perto(onde: Vector2) -> bool:
	return pizzaria.policiais().any(func(p: Pessoa) -> bool: return p.position.distance_to(onde) < PERTO)
