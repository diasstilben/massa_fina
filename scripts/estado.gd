extends Node
## Como o personagem está: vida, fome, dinheiro e mochila. Fica disponível no jogo
## inteiro com o nome Estado.

signal mudou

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

var vida := MAXIMO
## 100 é barriga cheia, 0 é passando fome.
var barriga := 80.0

# Dinheiro sempre em centavos, para nunca errar conta por arredondamento
var dinheiro_limpo := 150_00
var dinheiro_sujo := 0

## Um dicionário por espaço: vazio ou {"item": nome em Comidas.LISTA, "quantos": 1}.
var mochila: Array[Dictionary] = []


func _init() -> void:
	for i in ESPACOS:
		mochila.append({})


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


## Come algo de Comidas.LISTA e devolve o recado que aparece na tela.
func comer_item(item: String) -> String:
	if cheio():
		return "Não cabe mais nada!"
	comer(Comidas.LISTA[item].barriga, Comidas.LISTA[item].vida)
	return "Desceu redondo!" if item == "cerveja" else "Que delícia!"


## Põe uma unidade na mochila, juntando com as iguais. Devolve se coube.
func guardar(item: String) -> bool:
	for espaco in mochila:
		if espaco.get("item") == item and espaco.quantos < MAXIMO_POR_ESPACO:
			espaco.quantos += 1
			return true
	for espaco in mochila:
		if espaco.is_empty():
			espaco.item = item
			espaco.quantos = 1
			return true
	return false


## Usa uma unidade do espaço. Devolve o recado, ou vazio se não havia nada ali.
func usar(i: int) -> String:
	var espaco := mochila[i]
	if espaco.is_empty():
		return ""
	var antes := cheio()
	var recado := comer_item(espaco.item)
	if not antes:
		espaco.quantos -= 1
		if espaco.quantos == 0:
			espaco.clear()
	return recado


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
