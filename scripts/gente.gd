class_name Gente
extends Node2D
## Põe as pessoas na rua e sabe por onde elas podem andar. Tem mais gente de dia
## do que de madrugada, e sempre alguns policiais.

const CIVIS := 9 # aparências diferentes em arte/gente.png; depois vêm os policiais
const POLICIAIS := 2
const LADO := 32.0
## Calçadas na beira do mapa, por onde elas chegam e vão embora.
const PONTAS: Array[Vector2i] = [
	Vector2i(0, 20), Vector2i(75, 21), Vector2i(0, 27), Vector2i(75, 28), Vector2i(0, 44),
	Vector2i(75, 43), Vector2i(0, 50), Vector2i(75, 51), Vector2i(31, 0), Vector2i(39, 0),
]

@export var cena_da_pessoa: PackedScene

var _pizzaria: Pizzaria
var _mapa := AStarGrid2D.new()
var _calcadas: Array[Vector2i] = []
var _espera := 0.0


func preparar(chao: TileMapLayer, moveis: TileMapLayer, pizzaria: Pizzaria) -> void:
	_pizzaria = pizzaria
	_mapa.region = chao.get_used_rect()
	_mapa.cell_size = Vector2(LADO, LADO)
	_mapa.offset = _mapa.cell_size / 2.0
	_mapa.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	_mapa.update()
	for celula in chao.get_used_cells():
		# O peso fica no TileSet: calçada é 1, e o resto custa mais para atravessar
		var peso: float = chao.get_cell_tile_data(celula).get_custom_data("peso")
		_mapa.set_point_weight_scale(celula, peso)
		var movel := moveis.get_cell_tile_data(celula)
		if movel and movel.get_collision_polygons_count(0) > 0:
			_mapa.set_point_solid(celula)
		elif peso == 1.0:
			_calcadas.append(celula)
	# A rua já começa com movimento
	for i in quantos_civis(Relogio.hora()):
		_criar(calcada_qualquer(), false)
	for i in POLICIAIS:
		_criar(calcada_qualquer(), true)


static func quantos_civis(hora: float) -> int:
	if hora < 6.0 or hora >= 23.0:
		return 2
	return 6 if hora < 8.0 or hora >= 21.0 else 9


## A fama da pizzaria traz mais gente para a rua, menos de madrugada.
func _quantos_agora() -> int:
	var hora := Relogio.hora()
	return quantos_civis(hora) + (mini(Obras.nivel("fama") + Obras.nivel("varanda"), 9) if hora >= 8.0 and hora < 23.0 else 0)


## Puseram um móvel aqui: ninguém passa mais.
func ocupar(celula: Vector2i) -> void:
	_mapa.set_point_solid(celula)


func pessoas() -> Array[Pessoa]:
	var lista: Array[Pessoa] = []
	for p in get_children():
		if p is Pessoa and not p.is_queued_for_deletion():
			lista.append(p)
	return lista


func policiais() -> Array[Pessoa]:
	return pessoas().filter(func(p: Pessoa) -> bool: return p.policial)


func calcada_qualquer() -> Vector2i:
	return _calcadas.pick_random()


func caminho(de: Vector2, ate: Vector2i) -> PackedVector2Array:
	return _mapa.get_point_path(Vector2i((de / LADO).floor()).clamp(_mapa.region.position, _mapa.region.end - Vector2i.ONE), ate)


## Quem está mais perto e com vontade de comer, ou null.
func quem_quer_pizza() -> Pessoa:
	var porta := _pizzaria.porta_da_frente.position
	var livres := pessoas().filter(func(p: Pessoa) -> bool: return p.livre())
	livres.sort_custom(func(a: Pessoa, b: Pessoa) -> bool:
		return a.position.distance_squared_to(porta) < b.position.distance_squared_to(porta))
	# Sorteia entre os mais próximos, para não vir sempre o mesmo
	return livres.slice(0, 4).pick_random() if livres else null


func _physics_process(delta: float) -> void:
	_espera -= delta
	if _pizzaria == null or _espera > 0.0:
		return
	_espera = 2.0
	var civis := pessoas().filter(func(p: Pessoa) -> bool: return not p.policial and p.fase != Pessoa.Fase.INDO_EMBORA)
	var certo := _quantos_agora()
	if civis.size() < certo:
		_criar(PONTAS.pick_random(), false)
	elif civis.size() > certo:
		for p: Pessoa in civis:
			if p.fase == Pessoa.Fase.PASSEANDO:
				p.ir_embora(PONTAS.pick_random())
				break


func _criar(onde: Vector2i, policial: bool) -> Pessoa:
	var p: Pessoa = cena_da_pessoa.instantiate()
	p.preparar(self, _pizzaria, CIVIS + randi() % 2 if policial else randi() % CIVIS, policial)
	p.position = (Vector2(onde) + Vector2(0.5, 0.5)) * LADO
	add_child(p)
	return p
