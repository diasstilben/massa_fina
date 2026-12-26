class_name Evidencias
extends Node2D
## A caixa de provas da delegacia, entre os arquivos. Com o kit que o Paulinho vende e ninguém
## olhando, dá para sumir com as provas, e a suspeita despenca. Quem for visto mexendo nela vai
## preso em flagrante. A hora boa é quando a delegada vai tomar café na sala dela: ver
## prisao.gd.

## Mesmos dados de Avisos.avisar().
signal avisou(texto: String, tempo: float, icone: String, tom: String)

const KIT := "kit_provas"
## Segundos mexendo na caixa, sem poder andar.
const DEMORA := 5.0
const ALIVIO := -35.0
## Com menos suspeita do que isto, não tem nada dele lá dentro.
const POUCA := 8.0
## Minutos do jogo até juntarem provas de novo.
const FOLGA := 3 * 1440.0

var jogador: Jogador
var prisao: Prisao
var policia: Policia
var _resta := 0.0


func apagando() -> bool:
	return _resta > 0.0


static func vazia() -> bool:
	return Relogio.minutos < Estado.provas_ate


func disponivel() -> bool:
	return jogador != null and Estado.no_esquema and jogador.maos_livres()


func dica() -> String:
	if vazia():
		return "Caixa de provas: vazia por enquanto"
	if Estado.suspeita < POUCA:
		return "Caixa de provas: nada com o seu nome"
	if not Estado.tem(KIT):
		return "Caixa de provas: falta um kit some-provas"
	return "E: sumir com as provas" + (" (estão olhando!)" if prisao.alguem_vendo() else "")


func interagir() -> void:
	if apagando():
		return
	if vazia() or Estado.suspeita < POUCA or not Estado.tem(KIT):
		Som.tocar("errado")
		return
	Estado.gastar(KIT)
	_resta = DEMORA
	jogador.olhar_para_cima()
	Som.tocar("embalar")


func _physics_process(delta: float) -> void:
	if not apagando():
		return
	if Prisao.preso():
		_resta = 0.0
	elif prisao.alguem_vendo():
		_resta = 0.0
		policia.prender_com_as_provas()
	else:
		jogador.parar(0.1)
		_resta = maxf(_resta - delta, 0.0)
		if _resta == 0.0:
			Estado.provas_ate = Relogio.minutos + FOLGA
			Estado.suspeitar(ALIVIO)
			Estado.contar("provas")
			avisou.emit("As provas sumiram!\nA suspeita despencou. Agora some você.", 5.0, KIT, "bom")
	queue_redraw()


## Quanto falta, em cima da caixa.
func _draw() -> void:
	if not apagando():
		return
	var barra := Rect2(-20, -40, 40, 6)
	draw_rect(barra.grow(1.5), Color("#14151b"))
	draw_rect(Rect2(barra.position, Vector2(barra.size.x * (1.0 - _resta / DEMORA), 6)), Color("#ffd35a"))
