extends CanvasModulate
## Muda a cor do bairro conforme a hora e acende os postes à noite.

## Hora e cor do ambiente. Entre uma e outra, a cor muda aos poucos.
const CORES := [
	[0.0, Color("#4d5282")], [5.0, Color("#4d5282")], [6.5, Color("#b89c9e")], [8.0, Color("#d6d0cc")],
	[12.0, Color("#e4dfd8")], [16.0, Color("#dccfbe")], [18.0, Color("#c48d78")], [19.5, Color("#625d8a")],
	[21.0, Color("#4d5282")], [24.0, Color("#4d5282")],
]
## De noite as luzes de dentro parecem mais fortes, porque em volta está escuro.
const REFORCO_DENTRO := 1.2
const REFORCO_POSTE := 2.4
const DA_PIZZARIA: Array[StringName] = [&"Forno", &"Salao", &"Deposito", &"Salao1", &"Salao2", &"Salao3", &"CozinhaNova"]
const NUBLADO := Color(0.8, 0.86, 0.96)

@export var luzes: Node2D

## No bunker não chega a luz do sol.
var no_bunker := false
var bunker_no_escuro := false
## Caiu o disjuntor de lá.
var pizzaria_no_escuro := false

var _ceu := Gradient.new()
var _energia := {}


func _ready() -> void:
	var horas := PackedFloat32Array()
	var cores := PackedColorArray()
	for c: Array in CORES:
		horas.append(c[0] / 24.0)
		cores.append(c[1])
	_ceu.offsets = horas
	_ceu.colors = cores
	for luz: PointLight2D in luzes.get_children():
		_energia[luz] = luz.energy
	_process(0.0)


func _process(_delta: float) -> void:
	var hora: float = Relogio.hora()
	color = Bunker.COR_NO_ESCURO if no_bunker and bunker_no_escuro else Bunker.COR_DO_AMBIENTE if no_bunker else _ceu.sample(hora / 24.0)
	if Calendario.chovendo() and not no_bunker:
		color *= NUBLADO
	var noite := quanto_e_noite(hora)
	for luz: PointLight2D in _energia:
		if luz.name.begins_with("Poste"):
			# Apagado não gasta nada da placa de vídeo
			luz.visible = noite > 0.0
			luz.energy = _energia[luz] * noite * REFORCO_POSTE
		else:
			luz.energy = _energia[luz] * (1.0 + noite * REFORCO_DENTRO)
			luz.enabled = not pizzaria_no_escuro or luz.name not in DA_PIZZARIA


## 0 de dia, 1 de noite, e no meio enquanto amanhece ou anoitece.
static func quanto_e_noite(hora: float) -> float:
	if hora < 12.0:
		return 1.0 - smoothstep(5.5, 7.0, hora)
	return smoothstep(17.5, 19.5, hora)
