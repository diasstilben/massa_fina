extends Node
## Como o personagem está: vida, fome, dinheiro e mochila. Fica disponível no jogo
## inteiro com o nome Estado.

signal mudou
## Um item que não é de comer foi usado, como a lanterna.
signal usou(item: String)

const MAXIMO := 100.0
## Tempo, em segundos, para a barriga ir de cheia a vazia.
const TEMPO_ATE_A_FOME := 480.0
const VIDA_PERDIDA_COM_FOME := 0.35 # por segundo, de barriga vazia
const VIDA_RECUPERADA := 0.5 # por segundo, bem alimentado
## O que acontece quando a vida acaba ainda não foi decidido, então ela para aqui.
const VIDA_MINIMA := 5.0
const BARRIGA_CHEIA := 95.0
const ESPACOS := 6
const MAXIMO_POR_ESPACO := 5
## Espaços do baú em cada tamanho, e quanto custa passar para o próximo.
const TAMANHOS_DO_BAU: Array[int] = [6, 12, 18, 24]
const PRECOS_DO_BAU: Array[int] = [80_00, 250_00, 600_00]
## O que tem na cozinha da pizzaria ao começar, em porções.
const DESPENSA_INICIAL: Dictionary[String, int] = {"farinha": 10, "molho": 10, "queijo": 10, "manjericao": 5, "calabresa": 5, "presunto": 5, "frango": 5}
## Prêmio da raspadinha em centavos e a chance de cada um. No fim, a casa ganha.
const PREMIOS := [[200_00, 0.002], [50_00, 0.018], [10_00, 0.08], [5_00, 0.2]]

var vida: float
## 100 é barriga cheia, 0 é passando fome.
var barriga: float

# Dinheiro sempre em centavos, para nunca errar conta por arredondamento
var dinheiro_limpo: int
var dinheiro_sujo: int

## De 0 a 100. No alto, a polícia desconfia da pizzaria.
var suspeita: float

## Um dicionário por espaço: vazio ou {"item": nome em Itens.LISTA, "quantos": 1}.
var mochila: Array[Dictionary] = []
var bau: Array[Dictionary] = []
## Porções de cada ingrediente na cozinha da pizzaria.
var despensa: Dictionary[String, int] = {}
## Doses de água no regador e pacotes prontos na estante do bunker.
var agua: int
var pacotes: int
## Recado de quem atendeu o sinal usou, para aparecer na tela.
var resposta := ""


func _init() -> void:
	recomecar()


## Volta tudo ao primeiro dia.
func recomecar() -> void:
	vida = MAXIMO
	barriga = 80.0
	dinheiro_limpo = 150_00
	dinheiro_sujo = 0
	suspeita = 0.0
	despensa = DESPENSA_INICIAL.duplicate()
	agua = 0
	pacotes = 0
	mochila.clear()
	bau.clear()
	for i in ESPACOS:
		mochila.append({})
	for i in TAMANHOS_DO_BAU[0]:
		bau.append({})
	for item: String in ["chinelo", "raspadinha", "raspadinha", "camisa"]:
		guardar(item, bau)


func _process(delta: float) -> void:
	passar_tempo(delta)


func passar_tempo(segundos: float) -> void:
	barriga = maxf(0.0, barriga - MAXIMO / TEMPO_ATE_A_FOME * segundos)
	if barriga == 0.0:
		vida = maxf(minf(vida, VIDA_MINIMA), vida - VIDA_PERDIDA_COM_FOME * segundos)
	elif barriga > 50.0:
		vida = minf(MAXIMO, vida + VIDA_RECUPERADA * segundos)


func com_fome() -> bool:
	return barriga < 25.0


func comer(quanto: float, cura := 0.0) -> void:
	barriga = minf(MAXIMO, barriga + quanto)
	vida = minf(MAXIMO, vida + cura)


func cheio() -> bool:
	return barriga >= BARRIGA_CHEIA


## Come algo de Itens.LISTA e devolve o recado que aparece na tela.
func comer_item(item: String) -> String:
	if cheio():
		return "Não cabe mais nada!"
	comer(Itens.LISTA[item].barriga, Itens.LISTA[item].get("vida", 0))
	return "Desceu redondo!" if item == "cerveja" else "Que delícia!"


## Põe uma unidade na mochila (ou no baú), juntando com as iguais. Devolve se coube.
func guardar(item: String, onde: Array[Dictionary] = mochila) -> bool:
	for espaco in onde:
		if espaco.get("item") == item and espaco.quantos < MAXIMO_POR_ESPACO:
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
	while not de[i].is_empty() and guardar(de[i].item, para):
		_gastar(de[i])
		passou = true
	return passou


func _gastar(espaco: Dictionary) -> void:
	espaco.quantos -= 1
	if espaco.quantos == 0:
		espaco.clear()


## Quanto custa o próximo tamanho do baú, ou -1 se já é o maior.
func preco_do_bau() -> int:
	var nivel := TAMANHOS_DO_BAU.find(bau.size())
	return PRECOS_DO_BAU[nivel] if nivel < PRECOS_DO_BAU.size() else -1


func aumentar_bau() -> bool:
	var preco := preco_do_bau()
	if preco < 0 or not pagar(preco):
		return false
	var novo: int = TAMANHOS_DO_BAU[TAMANHOS_DO_BAU.find(bau.size()) + 1]
	while bau.size() < novo:
		bau.append({})
	return true


## Usa o item de um espaço da mochila. Devolve o recado, ou vazio se não havia nada.
func usar(i: int) -> String:
	var espaco := mochila[i]
	if espaco.is_empty():
		return ""
	var item: String = espaco.item
	if Itens.LISTA[item].tipo == "comida":
		if not cheio():
			_gastar(espaco)
		return comer_item(item)
	match item:
		"raspadinha":
			_gastar(espaco)
			return _raspar(randf())
		"lanterna":
			usou.emit(item)
			return "Clique!"
		"cadeado":
			resposta = "Use perto da porta dos fundos, com ela fechada."
			usou.emit(item)
			return resposta
	return "Ainda não dá para usar isso."


func _raspar(sorte: float) -> String:
	for premio: Array in PREMIOS:
		if sorte < premio[1]:
			ganhar(premio[0])
			return "Ganhou %s!" % em_reais(premio[0])
		sorte -= premio[1]
	return "Não foi dessa vez."


## Só para testar, com o jogo aberto pela Godot: F9 dá dinheiro. No jogo exportado não existe.
func _unhandled_key_input(event: InputEvent) -> void:
	if OS.is_debug_build() and event.is_pressed() and not event.is_echo() and event.physical_keycode == KEY_F9:
		ganhar(500_00)
		ganhar(500_00, true)


func quantos_tem(item: String) -> int:
	var total := 0
	for espaco in mochila:
		if espaco.get("item") == item:
			total += espaco.quantos
	return total


func tem(item: String) -> bool:
	return quantos_tem(item) > 0


func quantos_cabem(item: String) -> int:
	var total := 0
	for espaco in mochila:
		if espaco.is_empty():
			total += MAXIMO_POR_ESPACO
		elif espaco.item == item:
			total += MAXIMO_POR_ESPACO - espaco.quantos
	return total


## Com o regador do Feirão na mochila cabe o dobro.
func agua_maxima() -> int:
	return 8 if tem("regador") else 4


## Gasta uma unidade da mochila. Devolve se tinha.
func gastar(item: String) -> bool:
	for espaco in mochila:
		if espaco.get("item") == item:
			_gastar(espaco)
			return true
	return false


## A polícia leva da mochila o que não podia estar lá.
func perder_ilegais() -> void:
	for espaco in mochila:
		if not espaco.is_empty() and Itens.LISTA[espaco.item].has("ilegal"):
			espaco.clear()


func suspeitar(quanto: float) -> void:
	suspeita = clampf(suspeita + quanto, 0.0, MAXIMO)


## Tem algo na mochila que a polícia não pode ver?
func carrega_ilegal() -> bool:
	return mochila.any(func(e: Dictionary) -> bool: return not e.is_empty() and Itens.LISTA[e.item].has("ilegal"))


func ganhar(centavos: int, sujo := false) -> void:
	if sujo:
		dinheiro_sujo += centavos
	else:
		dinheiro_limpo += centavos
	mudou.emit()


## Paga só se tiver o valor inteiro. Devolve se conseguiu pagar.
func pagar(centavos: int, sujo := false) -> bool:
	if centavos > (dinheiro_sujo if sujo else dinheiro_limpo):
		return false
	ganhar(-centavos, sujo)
	return true


## 123456 vira "R$ 1.234,56".
static func em_reais(centavos: int) -> String:
	var inteiro := str(absi(centavos) / 100)
	var com_pontos := ""
	while inteiro.length() > 3:
		com_pontos = "." + inteiro.right(3) + com_pontos
		inteiro = inteiro.left(-3)
	return "%sR$ %s%s,%02d" % ["-" if centavos < 0 else "", inteiro, com_pontos, absi(centavos) % 100]
