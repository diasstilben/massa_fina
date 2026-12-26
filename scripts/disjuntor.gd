class_name Disjuntor
extends Node2D
## O quadro de luz da pizzaria, na parede de fora. Não tem nada a ver com o do bunker. Às
## vezes ele cai, e mais ainda com chuva: a cozinha para, o salão fica no escuro e quem
## espera perde a paciência. É só ir lá fora e religar.

## Mesmos dados de Avisos.avisar().
signal avisou(texto: String, tempo: float, icone: String, tom: String)

## Segundos de pizzaria aberta até cair, sorteados entre estes dois.
const CAI_DEPOIS_DE := Vector2(900.0, 1700.0)
const NA_CHUVA := 2.5
## Antes disso ele ainda está aprendendo a trabalhar.
const PIZZAS := 5
const PRESSA_NO_ESCURO := 1.6

@export var escuridao: Node2D

var pizzaria: Pizzaria
## Os cômodos da pizzaria, em pontos do mapa.
var comodos: Array[Rect2] = []:
	set(valor):
		comodos = valor
		if escuridao:
			escuridao.queue_redraw()
var ligado := true:
	set(valor):
		ligado = valor
		queue_redraw()
		if escuridao:
			escuridao.visible = not ligado
var cai_em := randf_range(CAI_DEPOIS_DE.x, CAI_DEPOIS_DE.y)


func _ready() -> void:
	escuridao.draw.connect(_escurecer)
	escuridao.visible = not ligado


func _process(delta: float) -> void:
	if not ligado:
		queue_redraw()
		return
	if pizzaria == null or not pizzaria.aberta or Estado.contadores.get("pizza", 0) < PIZZAS:
		return
	cai_em -= delta * (NA_CHUVA if Calendario.chovendo() else 1.0)
	if cai_em <= 0.0 and Estado.quebrado == "" and Relogio.sossegado() and not pizzaria.policia.em_batida:
		cair()


func cair() -> void:
	Relogio.aconteceu()
	cai_em = randf_range(CAI_DEPOIS_DE.x, CAI_DEPOIS_DE.y)
	ligado = false
	Som.tocar("cadeado", 2.0, 0.6)
	avisou.emit("Acabou a luz da pizzaria!\nReligue o disjuntor, na parede lá de fora.", 6.0, "lanterna", "ruim")


## A fita isolante segura por um bom tempo.
func amarrar(segundos: float) -> void:
	cai_em = segundos
	ligado = true


func dica() -> String:
	return "Disjuntor da pizzaria: ligado" if ligado else "E: religar o disjuntor"


func interagir() -> void:
	if ligado:
		return
	ligado = true
	Som.tocar("cadeado", -2.0, 1.2)
	avisou.emit("A luz voltou!", 3.0, "lanterna", "bom")


func _escurecer() -> void:
	for r in comodos:
		escuridao.draw_rect(r, Color(0.03, 0.03, 0.09, 0.58))


func _draw() -> void:
	QuadroDeLuz.desenhar(self, ligado)
	if not ligado:
		Defeitos.desenhar(self, Vector2(0, -42))
