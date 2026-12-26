extends Node
## Como o personagem está: vida, fome, dinheiro e mochila. Fica disponível no jogo
## inteiro com o nome Estado.

## Um aviso de quem não tem nó na cidade: o texto, o ícone e o tom.
signal avisou(texto: String, icone: String, tom: String)
signal mudou
## Um item que não é de comer foi usado, como a lanterna.
signal usou(item: String)
## Uma obra de Obras.LISTA subiu de nível.
signal melhorou(obra: String)
## Passou de nível em NIVEIS, para cima.
signal ganhou_respeito(nivel: int)

const MAXIMO := 100.0
## Tempo, em segundos, para a barriga ir de cheia a vazia.
const TEMPO_ATE_A_FOME := 960.0
## Segundos acordado até apagar de sono: quem levanta às 9h aguenta até as 5h.
const TEMPO_ATE_O_SONO := 1000.0
const SONO := 25.0 # daqui para baixo, ele anda devagar
const NOITE_DE_SONO := 480.0 # minutos do jogo
const VIDA_PERDIDA_COM_FOME := 0.25 # por segundo, de barriga vazia
const VIDA_RECUPERADA := 0.5 # por segundo, bem alimentado
## O que acontece quando a vida acaba ainda não foi decidido, então ela para aqui.
const VIDA_MINIMA := 5.0
const BARRIGA_CHEIA := 95.0
const POPULARIDADE_INICIAL := 8.0
const ESPACOS := 6
const MAXIMO_POR_ESPACO := 5
const MAXIMO_NA_DESPENSA := 20
const ESPACOS_DA_DESPENSA := 12
const ESPACOS_DA_ESTANTE := 12
const ESPACOS_DO_BAU_DO_BUNKER := 12
## O que cada venda escondida soma na suspeita, mais um tanto por pacote.
const SUSPEITA_DA_VENDA := 2.0
const SUSPEITA_DO_PACOTE := 0.75
const ESPACOS_DAS_SEMENTES := 6
const LINHAS_DO_EXTRATO := 30
## Espaços do baú em cada tamanho, e quanto custa passar para o próximo.
## Todo lugar de guardar cresce de seis em seis: quanto custa chegar a cada tamanho.
const ESPACOS_DO_BAU := 6
const PRECOS_DO_BAU := {12: 150_00, 18: 400_00, 24: 900_00}
## A mochila grande, que abre no F.
const ESPACOS_DA_BOLSA := 12
## O que tem na despensa da pizzaria ao começar.
const DESPENSA_INICIAL: Dictionary[String, int] = {"farinha": 8, "molho": 8, "queijo": 8, "manjericao": 4, "calabresa": 4, "presunto": 2, "frango": 2}
## Respeito na rua: de quantos pontos precisa cada nível, e o nome dele. Cada um libera
## sementes, encomendas maiores e preço melhor.
const NIVEIS := [[0, "Zé Ninguém"], [8, "Avião"], [26, "Fornecedor"], [60, "Braço direito"], [120, "Dono da rua"]]
## Quanto cada nível aumenta o preço do pacote.
const PRECO_POR_NIVEL := 0.08
## Quanto o rival derruba o preço, com a praça toda, e quanto a sociedade com a Madrinha aumenta.
const PRECO_DO_RIVAL := 0.25
const PRECO_DE_SOCIO := 1.1
## O que o personagem diz ao usar uma coisa fora de hora. Quem dá função a ela muda a resposta.
const FORA_DE_HORA := {
	"adubo": "Use perto de uma planta crescendo.", "chinelo": "Guarda para a praga das plantas.", "vassoura": "Serve para a faxina de casa e para visita curiosa.",
	"pe_de_cabra": "Não tem nada trancado por aqui.", "fita": "Use perto da caixa de luz do bunker.",
	"chave_de_fenda": "Use perto da caixa de luz do bunker.", "bola": "Aqui dentro vai quebrar tudo. Use na rua.",
	"camisa": "Guarda para o dia do jogo do Brasil.",
	"radinho": "Só chiado aqui.", "bigode": "Coça demais aqui dentro.",
	"caixa_pizza": "Já disfarça os pacotes só de estar na mochila.", "regador": "Já vale na mochila: cabe o dobro de água.",
	"rg_falso": "Guarda para quando a polícia te parar.", "nota_falsa": "Tente passar perto do mercadinho.",
	"relogio_falso": "Ofereça na rua, perto de alguém.", "gatonet": "Ligue na TV da pizzaria.",
}
## Prêmio da raspadinha em centavos e a chance de cada um. No fim, a casa ganha.
const PREMIOS := [[200_00, 0.002], [50_00, 0.018], [10_00, 0.08], [5_00, 0.2]]

## Estas fazem barulho de beber.
const BEBIDAS: Array[String] = ["cerveja", "guarana", "caldo_de_cana", "cafezinho", "cachaca", "agua_de_coco", "leite_estragado"]

var vida: float
## 100 é barriga cheia, 0 é passando fome.
var barriga: float
## 100 é descansado, 0 é dormindo em pé.
var energia: float

# Dinheiro sempre em centavos, para nunca errar conta por arredondamento
var dinheiro_limpo: int
var dinheiro_sujo: int
## Quanto dinheiro as pizzas vendidas ainda conseguem explicar, para a lavagem.
var espaco_no_caixa: int
## O que entrou e saiu da conta, o mais novo primeiro: motivo, valor, dia e hora.
var extrato: Array[Dictionary] = []

## De 0 a 100. No alto, a polícia desconfia da pizzaria.
var suspeita: float

## De 0 a 100. Pouca gente conhece a pizzaria no começo.
var popularidade: float

## Um dicionário por espaço: vazio ou {"item": nome em Itens.LISTA, "quantos": 1}.
var mochila: Array[Dictionary] = []
var bau: Array[Dictionary] = []
## A mochila grande, nas costas. Vazia, sem nenhum espaço, até ele comprar. O que está nela
## está com ele: vale para entregar e plantar, e a polícia também olha.
var bolsa: Array[Dictionary] = []
## Os ingredientes, na cozinha da pizzaria.
var despensa: Array[Dictionary] = []
## Pizzas já montadas que ele devolveu à geladeira, por sabor.
var montadas: Array[String] = []
## No bunker: o baú das sementes e a estante dos pacotes.
var sementes: Array[Dictionary] = []
var estante: Array[Dictionary] = []
## O baú dele no bunker, para as armas e o que mais quiser.
var bau_do_bunker: Array[Dictionary] = []
## Até quando a caixa de provas da delegacia fica vazia, em minutos do Relogio.
var provas_ate: float
## Doses de água no regador.
var agua: int
## Nível de cada obra.
var obras: Dictionary[String, int] = {}
## Quantas vezes cada coisa foi feita desde o começo, para as metas.
var contadores: Dictionary[String, int] = {}
## Os passos de Metas.PASSOS já cumpridos, pelo que cada um conta.
var passos: Array[String] = []
## Em qual das metas sem fim ele está, e quanto o contador dela marcava quando começou.
var meta: int
var meta_comecou_em: int
## Fechou com o Paulinho 24 Horas? E em que minuto do Relogio foi.
var no_esquema: bool
var entrou_em: float
## Pontos de respeito na rua. O nível está em NIVEIS.
var respeito: int
## A encomenda de agora, ou vazio. Quem cuida é encomendas.gd.
var encomenda: Dictionary = {}
## A pizza que pediram por telefone, ou vazio. Quem cuida é entregas.gd.
var entrega: Dictionary = {}
## O carro ou caminhão que o Paulinho combinou, ou vazio. Quem cuida é carga.gd.
var carga: Dictionary = {}
## Até quando ele está aliviado, e quando volta a ter vontade. Ver banheiro.gd.
var aliviado_ate: float
var banheiro_ate: float
## O que cada morador acha da casa, em pontos. Ver fregues.gd.
var fregueses: Dictionary = {}
## Quantos usos cada coisa já teve, o que está quebrado agora e em que dia quebrou. Ver
## defeitos.gd.
var desgaste: Dictionary = {}
var quebrado: String
var quebrou_em: int
## Os moradores de rua que ele ajudou, pela aparência: quantas vezes, em que dia voltam para
## agradecer (0 se não voltam) e o que trazem. Ver pedintes.gd.
var pedintes: Dictionary = {}
var dia_do_pedinte: int
## Comprado pelo celular e ainda não entregue: item, quantos, de ("feirao" ou "ze") e quando
## fica pronto, em minutos do Relogio.
var compras: Array[Dictionary] = []
## O último dia em que cada morador fez o que só ele faz: ver jeitos.gd.
var jeitos: Dictionary = {}
## Os cantos da casa que ainda estão bagunçados. Ver casa.gd.
var bagunca: Array[String] = []
## Até que minuto do Relogio duram a pilha do radinho e o bigode falso, e se tem gato na
## luz do bunker. Ver usos.gd.
var radio_ate: float
var bigode_ate: float
var gato: bool
## Quantos aluguéis já venceram, e o que ficou devendo, em centavos.
var alugueis: int
var divida: int
## Até que minuto do Relogio a polícia não mexe com ele, porque pagou o cafezinho.
var protegido_ate: float
## De que minuto a que minuto do Relogio chove.
var chuva_de: float
var chuva_ate: float
## A prisão de agora, ou vazio: motivo, fianca, ate, ligou, tentou, ouviu, multa e pagou. Ver prisao.gd.
var preso: Dictionary = {}
## Quantas passagens pela polícia ainda estão na ficha, e quanto ele deve de multa, em
## centavos.
var ficha: int
var multa: int
## Dos funcionários: por quanto o salário foi multiplicado, e quem já fechou a boca.
var aumentos: Dictionary
var calados: Dictionary
## Quanto da praça é do rival, de 0 a 100, em que dia ele volta e até que dia vale a trégua.
var rival: float
var rival_volta: int
var tregua_ate: int
## O quanto a Dona Cida está desconfiada, de 0 a 100.
var curiosidade: float
## Em qual missão do Paulinho ele está, se já começou, e o que o contador dela marcava.
var missao: int
var missao_ativa: bool
var missao_desde: int
## Recado de quem atendeu o sinal usou, para aparecer na tela.
var resposta := ""


func _init() -> void:
	recomecar()


## Volta tudo ao primeiro dia.
func recomecar() -> void:
	vida = MAXIMO
	barriga = 80.0
	energia = MAXIMO
	dinheiro_limpo = 100_00
	dinheiro_sujo = 0
	espaco_no_caixa = 0
	extrato.clear()
	obras.clear()
	contadores.clear()
	montadas.clear()
	passos.clear()
	meta = 0
	meta_comecou_em = 0
	no_esquema = false
	entrou_em = 0.0
	respeito = 0
	encomenda = {}
	entrega = {}
	carga = {}
	aliviado_ate = 0.0
	banheiro_ate = 0.0
	fregueses = {}
	compras.clear()
	jeitos = {}
	bagunca = Casa.BAGUNCAS.duplicate()
	radio_ate = 0.0
	bigode_ate = 0.0
	gato = false
	alugueis = 0
	divida = 0
	protegido_ate = 0.0
	chuva_de = 0.0
	chuva_ate = 0.0
	preso = {}
	ficha = 0
	multa = 0
	aumentos = {}
	calados = {}
	rival = 0.0
	rival_volta = 0
	tregua_ate = 0
	curiosidade = 0.0
	provas_ate = 0.0
	pedintes = {}
	dia_do_pedinte = 0
	desgaste = {}
	quebrado = ""
	quebrou_em = 0
	missao = 0
	missao_ativa = false
	missao_desde = 0
	suspeita = 0.0
	popularidade = POPULARIDADE_INICIAL
	agua = 0
	_esvaziar(mochila, ESPACOS)
	_esvaziar(bolsa, 0)
	_esvaziar(bau, ESPACOS_DO_BAU)
	_esvaziar(despensa, ESPACOS_DA_DESPENSA)
	_esvaziar(sementes, ESPACOS_DAS_SEMENTES)
	_esvaziar(estante, ESPACOS_DA_ESTANTE)
	_esvaziar(bau_do_bunker, ESPACOS_DO_BAU_DO_BUNKER)
	for item in DESPENSA_INICIAL:
		for i in DESPENSA_INICIAL[item]:
			guardar(item, despensa)
	for item: String in ["chinelo", "raspadinha", "raspadinha", "camisa"]:
		guardar(item, bau)


## O que está nestas variáveis, para Saves guardar. As novas entram sozinhas.
func para_salvar() -> Dictionary:
	var dados := {}
	for v in get_property_list():
		if v.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and v.name != "resposta":
			dados[v.name] = get(v.name)
	return dados


func devolver(dados: Dictionary) -> void:
	Saves.por_em(self, dados)
	mudou.emit()


func entrar_no_esquema() -> void:
	no_esquema = true
	entrou_em = Relogio.minutos


func nivel_de_respeito() -> int:
	var nivel := 0
	for i in NIVEIS.size():
		if respeito >= NIVEIS[i][0]:
			nivel = i
	return nivel


func respeitar(quanto: int) -> void:
	var antes := nivel_de_respeito()
	respeito = maxi(respeito + quanto, 0)
	if nivel_de_respeito() > antes:
		ganhou_respeito.emit(nivel_de_respeito())


## O Paulinho já vende isto para ele?
func liberado(item: String) -> bool:
	return Itens.LISTA[item].get("respeito", 0) <= nivel_de_respeito()


## Quanto a rua paga por um pacote. O respeito aumenta.
func preco_do_pacote(item: String) -> int:
	var fator := (1.0 + PRECO_POR_NIVEL * nivel_de_respeito()) * (1.0 - PRECO_DO_RIVAL * rival / MAXIMO) * (PRECO_DE_SOCIO if contadores.has("socio") else 1.0) * Calendario.preco_do_pacote()
	return roundi(Itens.LISTA[item].venda * fator / 5_00) * 5_00


func contar(o_que: String, quantos := 1) -> void:
	contadores[o_que] = contadores.get(o_que, 0) + quantos


func _esvaziar(onde: Array[Dictionary], espacos: int) -> void:
	onde.clear()
	for i in espacos:
		onde.append({})


func _process(delta: float) -> void:
	passar_tempo(delta)


func passar_tempo(segundos: float) -> void:
	energia = maxf(0.0, energia - MAXIMO / TEMPO_ATE_O_SONO * segundos)
	barriga = maxf(0.0, barriga - MAXIMO / TEMPO_ATE_A_FOME * segundos)
	if barriga == 0.0:
		vida = maxf(minf(vida, VIDA_MINIMA), vida - VIDA_PERDIDA_COM_FOME * segundos)
	elif barriga > 50.0:
		vida = minf(MAXIMO, vida + VIDA_RECUPERADA * segundos)


## Dormiu esses minutos do jogo: acorda melhor, mas com fome.
func descansar(minutos := NOITE_DE_SONO) -> void:
	var parte := minf(minutos / NOITE_DE_SONO, 1.0)
	energia = minf(MAXIMO, energia + MAXIMO * parte)
	vida = minf(MAXIMO, vida + 40.0 * parte)
	barriga = maxf(barriga - 30.0 * parte, minf(barriga, 15.0))
	suspeitar(-10.0 * parte)


func com_sono() -> bool:
	return energia < SONO


func machucar(quanto: float) -> void:
	vida = maxf(minf(vida, VIDA_MINIMA), vida - quanto)


func com_fome() -> bool:
	return barriga < 25.0


func comer(quanto: float, cura := 0.0) -> void:
	barriga = minf(MAXIMO, barriga + quanto)
	vida = minf(MAXIMO, vida + cura)


func cheio() -> bool:
	return barriga >= BARRIGA_CHEIA


## De barriga cheia ainda cabe um cafezinho, se for para espantar o sono.
func recusa(item: String) -> bool:
	return cheio() and (Itens.LISTA[item].get("energia", 0) <= 0 or energia > 90.0)


## Come algo de Itens.LISTA e devolve o recado que aparece na tela.
func comer_item(item: String) -> String:
	if recusa(item):
		return "Não cabe mais nada!"
	comer(Itens.LISTA[item].barriga, Itens.LISTA[item].get("vida", 0))
	energia = clampf(energia + Itens.LISTA[item].get("energia", 0), 1.0, MAXIMO)
	Som.tocar("beber" if item in BEBIDAS else "comer")
	if item == "leite_estragado":
		return "Eca! Isso já virou queijo."
	return "Desceu redondo!" if item == "cerveja" else "Que delícia!"


## Tudo o que ele leva junto: os espaços das teclas e a mochila grande.
func carregados() -> Array[Dictionary]:
	return mochila + bolsa


## Quem procura na mochila procura também na grande.
func _com_a_bolsa(onde: Array[Dictionary]) -> Array[Dictionary]:
	return carregados() if is_same(onde, mochila) else onde


## Põe uma unidade na mochila (ou no baú), juntando com as iguais. O que não cabe nos espaços
## das teclas vai para a mochila grande. Devolve se coube.
func guardar(item: String, onde: Array[Dictionary] = mochila) -> bool:
	if item == "mochila_grande" and is_same(onde, mochila):
		if bolsa.is_empty():
			_esvaziar(bolsa, ESPACOS_DA_BOLSA)
			avisou.emit("Mochila grande nas costas!\nAperte F para abrir.", item, "bom")
		return true
	return _por_em(item, onde) or is_same(onde, mochila) and _por_em(item, bolsa)


func _por_em(item: String, onde: Array[Dictionary]) -> bool:
	if not aceita(item, onde):
		return false
	for espaco in onde:
		if espaco.get("item") == item and espaco.quantos < limite(onde):
			espaco.quantos += 1
			return true
	for espaco in onde:
		if espaco.is_empty():
			espaco.item = item
			espaco.quantos = 1
			return true
	return false


## Passa o que couber de um espaço para outra lista. Devolve se passou algo.
func mover(de: Array[Dictionary], i: int, para: Array[Dictionary]) -> bool:
	var passou := false
	# Da grande para a de fora, sem dar a volta e cair na grande de novo
	while not de[i].is_empty() and (_por_em(de[i].item, para) if is_same(de, bolsa) else guardar(de[i].item, para)):
		_gastar(de[i])
		passou = true
	return passou


func _gastar(espaco: Dictionary) -> void:
	espaco.quantos -= 1
	if espaco.quantos == 0:
		espaco.clear()


## O tamanho máximo de cada lugar de guardar. A mochila grande já vem inteira.
func maior_tamanho(qual: Array[Dictionary]) -> int:
	return 0 if is_same(qual, bolsa) else 12 if is_same(qual, sementes) else 18 if is_same(qual, despensa) else 24


## Quanto custa o próximo tamanho deste lugar, ou -1 se já é o maior.
func preco_do_bau(qual: Array[Dictionary] = bau) -> int:
	return PRECOS_DO_BAU[qual.size() + 6] if qual.size() < maior_tamanho(qual) else -1


func aumentar_bau(qual: Array[Dictionary] = bau) -> bool:
	var preco := preco_do_bau(qual)
	if preco < 0 or not pagar(preco, false, "Mais lugar para guardar"):
		return false
	for i in 6:
		qual.append({})
	return true


## Usa o item de um espaço da mochila. Devolve o recado, ou vazio se não havia nada.
func usar(i: int) -> String:
	var espaco := mochila[i]
	if espaco.is_empty():
		return ""
	var item: String = espaco.item
	if Itens.LISTA[item].tipo == "comida":
		if not recusa(item):
			_gastar(espaco)
		return comer_item(item)
	match item:
		"raspadinha":
			_gastar(espaco)
			Som.tocar("raspar")
			return _raspar(randf())
		"lanterna":
			usou.emit(item)
			return "Clique!"
		"cadeado":
			resposta = "Use perto da porta dos fundos, com ela fechada."
			usou.emit(item)
			return resposta
	if Itens.LISTA[item].tipo == "arma":
		resposta = "Guarda isso! Ninguém está te ameaçando."
		usou.emit(item)
		return resposta
	if FORA_DE_HORA.has(item):
		resposta = FORA_DE_HORA[item]
		usou.emit(item)
		return resposta
	var dados: Dictionary = Itens.LISTA[item]
	if dados.has("porcoes"):
		return "Isso vai na pizza: a geladeira pega daqui."
	if dados.tipo == "semente":
		return "Plante em um canteiro vazio do bunker."
	if dados.has("pacote"):
		return "Embale na mesa do bunker."
	return "Venda no balcão ou em uma encomenda do Paulinho." if dados.has("venda") else "Isso é só para guardar."


func _raspar(sorte: float) -> String:
	for premio: Array in PREMIOS:
		if sorte < premio[1]:
			ganhar(premio[0], false, "Raspadinha")
			return "Ganhou %s!" % em_reais(premio[0])
		sorte -= premio[1]
	return "Não foi dessa vez."


## Só para testar, com o jogo aberto pela Godot: F9 dá dinheiro. No jogo exportado não existe.
func _unhandled_key_input(event: InputEvent) -> void:
	if OS.is_debug_build() and event.is_pressed() and not event.is_echo() and event.physical_keycode == KEY_F9:
		ganhar(500_00, false, "Teste")
		ganhar(500_00, true)


func quantos_tem(item: String, onde: Array[Dictionary] = mochila) -> int:
	var total := 0
	for espaco in _com_a_bolsa(onde):
		if espaco.get("item") == item:
			total += espaco.quantos
	return total


func tem(item: String, onde: Array[Dictionary] = mochila) -> bool:
	return quantos_tem(item, onde) > 0


func quantos_cabem(item: String, onde: Array[Dictionary] = mochila) -> int:
	var total := 0
	for espaco in _com_a_bolsa(onde):
		if espaco.is_empty():
			total += limite(onde)
		elif espaco.item == item:
			total += limite(onde) - espaco.quantos
	return total if aceita(item, onde) else 0


## Quantas unidades iguais cabem em cada espaço.
func limite(onde: Array[Dictionary]) -> int:
	return MAXIMO_NA_DESPENSA if is_same(onde, despensa) else MAXIMO_POR_ESPACO


## Na despensa só entra ingrediente, e no baú de sementes, semente.
func aceita(item: String, onde: Array[Dictionary]) -> bool:
	if is_same(onde, despensa):
		return Itens.LISTA[item].has("porcoes")
	return Itens.LISTA[item].tipo == "semente" if is_same(onde, sementes) else true


## Onde o entregador deixa o que foi comprado no celular. Com o baú cheio, ver celular.gd.
func destino(item: String) -> Array[Dictionary]:
	for onde: Array[Dictionary] in [despensa, sementes]:
		if aceita(item, onde):
			return onde
	return bau


## Ferramenta, arma e esquema: basta um de cada, guardado onde for. Só dá para comprar outro
## depois de gastar o que tem.
func ja_tem(item: String) -> bool:
	if item == "mochila_grande" and bolsa:
		return true
	return Itens.um_so(item) and (a_caminho(item) > 0 or [mochila, bau, bau_do_bunker, estante].any(func(onde: Array[Dictionary]) -> bool: return tem(item, onde)))


# --- compras pelo celular ---

func encomendar(item: String, quantos: int, de: String, quando: float) -> void:
	for compra in compras:
		if compra.item == item and compra.de == de and compra.quando > Relogio.minutos:
			compra.quantos += quantos
			return
	compras.append({"item": item, "quantos": quantos, "de": de, "quando": quando})


func a_caminho(item: String) -> int:
	return compras.reduce(func(soma: int, c: Dictionary) -> int: return soma + (c.quantos if c.item == item else 0), 0)


func compras_prontas(de: String) -> Array[Dictionary]:
	return compras.filter(func(c: Dictionary) -> bool: return c.de == de and c.quando <= Relogio.minutos)


## Guarda o que já chegou: ingrediente na despensa, o resto na mochila. Devolve quanto pegou
## de cada coisa; o que não coube continua esperando.
func receber_compras(de: String) -> Dictionary:
	var pegou := {}
	for compra in compras_prontas(de):
		var onde := despensa if Itens.LISTA[compra.item].has("porcoes") else mochila
		while compra.quantos > 0 and guardar(compra.item, onde):
			compra.quantos -= 1
			pegou[compra.item] = pegou.get(compra.item, 0) + 1
	compras = compras.filter(func(c: Dictionary) -> bool: return c.quantos > 0)
	return pegou


## "5 Mussarela e mais 2 coisas".
func lista_de_compras(pegou: Dictionary) -> String:
	var primeiro: String = pegou.keys()[0]
	var texto := "%d × %s" % [pegou[primeiro], Itens.LISTA[primeiro].nome]
	var outras := pegou.size() - 1
	return texto + (" e mais %d %s" % [outras, "coisa" if outras == 1 else "coisas"] if outras else "")


## Sobrou semente, pacote ou folha que dê para embalar em algum lugar?
func tem_da_plantacao() -> bool:
	var folhas := {}
	for onde: Array[Dictionary] in [mochila, bolsa, bau, sementes, estante, bau_do_bunker]:
		for espaco in onde:
			if not espaco.is_empty():
				var dados: Dictionary = Itens.LISTA[espaco.item]
				if dados.has("pacote"):
					folhas[espaco.item] = folhas.get(espaco.item, 0) + espaco.quantos
				elif dados.tipo == "semente" or dados.has("venda"):
					return true
	# Uma folha sozinha não vira nada
	return folhas.values().any(func(n: int) -> bool: return n >= 2)


## Com o regador do Feirão na mochila cabe o dobro.
func agua_maxima() -> int:
	return 8 if tem("regador") else 4


## Gasta uma unidade. Devolve se tinha.
func gastar(item: String, onde: Array[Dictionary] = mochila) -> bool:
	for espaco in _com_a_bolsa(onde):
		if espaco.get("item") == item:
			_gastar(espaco)
			return true
	return false


func quantos_ilegais() -> int:
	return carregados().reduce(func(soma: int, e: Dictionary) -> int: return soma + (e.quantos if e and Itens.LISTA[e.item].has("ilegal") else 0), 0)


## A polícia leva da mochila, ou de outro lugar, o que não podia estar lá. Devolve quantas
## unidades.
func perder_ilegais(onde: Array[Dictionary] = mochila) -> int:
	var total := 0
	for espaco in _com_a_bolsa(onde):
		if not espaco.is_empty() and Itens.LISTA[espaco.item].has("ilegal"):
			total += espaco.quantos
			espaco.clear()
	return total


## Levaram da mochila tudo o que veio da plantação. Devolve quantas unidades.
func perder_pacotes() -> int:
	var total := 0
	for espaco in carregados():
		if not espaco.is_empty() and (Itens.LISTA[espaco.item].has("venda") or Itens.LISTA[espaco.item].has("pacote")):
			total += espaco.quantos
			espaco.clear()
	return total


## Pagou o cafezinho da semana?
func protegido() -> bool:
	return Relogio.minutos < protegido_ate


func bisbilhotar(quanto: float) -> void:
	curiosidade = clampf(curiosidade + quanto, 0.0, MAXIMO)


func suspeitar(quanto: float) -> void:
	suspeita = clampf(suspeita + quanto, 0.0, MAXIMO)


## Cada venda do que sai do bunker chama um pouco de atenção. Com calma entre uma e outra, a
## suspeita desce de novo; vendendo sem parar, ela acumula.
func vendeu_escondido(pacotes: int) -> void:
	suspeitar(SUSPEITA_DA_VENDA + SUSPEITA_DO_PACOTE * pacotes)


## Muda a popularidade. Quanto mais famosa a pizzaria, mais difícil impressionar.
func agradar(quanto: float) -> void:
	if quanto > 0.0:
		quanto *= 1.2 - popularidade / MAXIMO
	popularidade = clampf(popularidade + quanto, 0.0, MAXIMO)


## Tem algo na mochila que a polícia não pode ver?
func carrega_ilegal() -> bool:
	return carregados().any(func(e: Dictionary) -> bool: return not e.is_empty() and Itens.LISTA[e.item].has("ilegal"))


## O motivo aparece no extrato; dinheiro sujo não deixa rastro.
func ganhar(centavos: int, sujo := false, motivo := "Outros") -> void:
	if sujo:
		dinheiro_sujo += centavos
	else:
		dinheiro_limpo += centavos
		extrato.push_front({"motivo": motivo, "valor": centavos, "dia": Relogio.dia(), "hora": Relogio.hora()})
		if extrato.size() > LINHAS_DO_EXTRATO:
			extrato.pop_back()
	if centavos > 0:
		Som.tocar("dinheiro")
	elif centavos < 0:
		Som.tocar("pagar")
	mudou.emit()


## Paga só se tiver o valor inteiro. Devolve se conseguiu pagar.
func pagar(centavos: int, sujo := false, motivo := "Outros") -> bool:
	if centavos > (dinheiro_sujo if sujo else dinheiro_limpo):
		return false
	ganhar(-centavos, sujo, motivo)
	return true


## 123456 vira "R$ 1.234,56".
static func em_reais(centavos: int) -> String:
	var inteiro := str(absi(centavos) / 100)
	var com_pontos := ""
	while inteiro.length() > 3:
		com_pontos = "." + inteiro.right(3) + com_pontos
		inteiro = inteiro.left(-3)
	return "%sR$ %s%s,%02d" % ["-" if centavos < 0 else "", inteiro, com_pontos, absi(centavos) % 100]
