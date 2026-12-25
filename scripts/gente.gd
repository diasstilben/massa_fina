class_name Gente
extends Node2D
## Põe as pessoas na rua e sabe por onde elas podem andar. Tem mais gente de dia
## do que de madrugada, e sempre alguns policiais.

const CIVIS := 9 # aparências diferentes em arte/gente.png; depois vêm os policiais
const POLICIAIS := 2
const SUSPEITO := CIVIS + POLICIAIS
const ZE := SUSPEITO + 1
const LADRAO := ZE + 1
const CIDA := LADRAO + 1
const MARRECO := CIDA + 1
const MADRINHA := MARRECO + 1
const COZINHEIRO := MADRINHA + 1
const GARCONETE := COZINHEIRO + 1
const JARDINEIRO := GARCONETE + 1
## Os que se mudaram depois vêm no fim da folha.
const NOVOS := JARDINEIRO + 1
const QUANTOS_NOVOS := 4
const DELEGADA := NOVOS + QUANTOS_NOVOS
const CABO := CIVIS
const LADO := 32.0
## Um quadro de arte/gente.png e das roupas do personagem. Aparece com um terço do tamanho.
const QUADRO := Vector2(96, 132)
## Retratos de frente, 8 por linha: as aparências, o personagem em cada roupa, a mãe e o Seu
## Oswaldo e, no fim, o personagem de costas.
const RETRATOS := preload("res://arte/retratos.webp")
const RETRATO := Vector2(320, 360)
const ROUPAS: Array[String] = ["pizzaria", "casa", "bunker"]
const PERSONAGEM := 25
const DE_COSTAS := 30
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
		_ler(celula, chao, moveis)
		if _mapa.get_point_weight_scale(celula) == 1.0 and not _mapa.is_point_solid(celula):
			_calcadas.append(celula)
	# A rua já começa com movimento
	for i in quantos_civis(Relogio.hora()):
		_criar(calcada_qualquer(), false)
	for i in POLICIAIS:
		_criar(calcada_qualquer(), true)


## O que tem neste quadro: quanto custa passar e se dá para passar.
func _ler(celula: Vector2i, chao: TileMapLayer, moveis: TileMapLayer) -> void:
	# O peso fica no TileSet: calçada é 1, e o resto custa mais para atravessar
	_mapa.set_point_weight_scale(celula, chao.get_cell_tile_data(celula).get_custom_data("peso"))
	var movel := moveis.get_cell_tile_data(celula)
	_mapa.set_point_solid(celula, movel != null and movel.get_collision_polygons_count(0) > 0)


## Uma obra mudou esta parte do mapa. Quem ficou dentro da parede vai para a calçada.
func atualizar(chao: TileMapLayer, moveis: TileMapLayer, recorte: Rect2i) -> void:
	for y in range(recorte.position.y, recorte.end.y):
		for x in range(recorte.position.x, recorte.end.x):
			_ler(Vector2i(x, y), chao, moveis)
	for p in pessoas():
		if p.fase != Pessoa.Fase.PASSEANDO:
			continue
		if bloqueada(p.position):
			p.position = (Vector2(calcada_qualquer()) + Vector2(0.5, 0.5)) * LADO
		p.ir_para(calcada_qualquer())


func bloqueada(posicao: Vector2) -> bool:
	return _mapa.is_point_solid(Vector2i((posicao / LADO).floor()))


static func quantos_civis(hora: float) -> int:
	if hora < 6.0 or hora >= 23.0:
		return 2
	return 6 if hora < 8.0 or hora >= 21.0 else 9


## A fama da pizzaria traz mais gente para a rua, menos de madrugada.
func _quantos_agora() -> int:
	var hora := Relogio.hora()
	return maxi(roundi(Calendario.na_rua() * (quantos_civis(hora) + _da_fama(hora))), 1)


static func _da_fama(hora: float) -> int:
	return (mini(Obras.nivel("fama") + Obras.nivel("varanda") + Obras.nivel("salao"), 9) if hora >= 8.0 and hora < 23.0 else 0)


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


## Uma calçada que não aparece na tela de quem está aqui, mas não longe demais. Vector2i.MIN
## se não tem.
func calcada_fora_da_tela(onde: Vector2, fora: Vector2, longe: float) -> Vector2i:
	var servem := _calcadas.filter(func(c: Vector2i) -> bool:
		var falta := ((Vector2(c) + Vector2(0.5, 0.5)) * LADO - onde).abs()
		return (falta.x > fora.x or falta.y > fora.y) and falta.length() < longe)
	return servem.pick_random() if servem else Vector2i.MIN


func caminho(de: Vector2, ate: Vector2i) -> PackedVector2Array:
	return _mapa.get_point_path(Vector2i((de / LADO).floor()).clamp(_mapa.region.position, _mapa.region.end - Vector2i.ONE), ate)


## Onde está o personagem.
func jogador_em() -> Vector2:
	return _pizzaria.jogador.position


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
	var civis := pessoas().filter(func(p: Pessoa) -> bool: return not p.policial and not p.suspeito and p.fase != Pessoa.Fase.INDO_EMBORA)
	var certo := _quantos_agora()
	if civis.size() < certo:
		_criar(PONTAS.pick_random(), false)
	elif civis.size() > certo:
		for p: Pessoa in civis:
			if p.fase == Pessoa.Fase.PASSEANDO and not p.conversando:
				p.ir_embora(PONTAS.pick_random())
				break


## Ele chega pela ponta da rua, e some por lá depois.
func criar_suspeito() -> Pessoa:
	return criar_visita(por_onde_some(), SUSPEITO)


## Alguém da turma do Zé. Não entra na conta dos moradores e, ao sair, some pela rua.
func criar_visita(onde: Vector2i, aparencia: int) -> Pessoa:
	var p := _criar(onde, false, aparencia)
	p.suspeito = true
	return p


## O quadro livre mais perto deste, para ninguém esperar dentro de um banco.
func livre_perto(celula: Vector2i) -> Vector2i:
	for raio in 6:
		for y in range(-raio, raio + 1):
			for x in range(-raio, raio + 1):
				var c := celula + Vector2i(x, y)
				if _mapa.region.has_point(c) and not _mapa.is_point_solid(c):
					return c
	return celula


func por_onde_some() -> Vector2i:
	return [PONTAS[0], PONTAS[2]].pick_random()


static func e_morador(aparencia: int) -> bool:
	return aparencia < CIVIS or aparencia >= NOVOS and aparencia < NOVOS + QUANTOS_NOVOS


## A aparência de um morador qualquer.
static func morador() -> int:
	var qual := randi() % (CIVIS + QUANTOS_NOVOS)
	return qual if qual < CIVIS else NOVOS + qual - CIVIS


func _criar(onde: Vector2i, policial: bool, aparencia := -1) -> Pessoa:
	var p: Pessoa = cena_da_pessoa.instantiate()
	if aparencia < 0:
		aparencia = CIVIS + randi() % POLICIAIS if policial else morador()
	p.preparar(self, _pizzaria, aparencia, policial)
	p.position = (Vector2(onde) + Vector2(0.5, 0.5)) * LADO
	add_child(p)
	return p


## Onde fica o retrato em RETRATOS, da cintura para cima.
static func retrato(qual: int) -> Rect2:
	return Rect2(Vector2(qual % 8, qual / 8) * RETRATO, RETRATO)


## Só o rosto, num quadrado.
static func rosto(qual: int) -> Rect2:
	return Rect2(retrato(qual).position + Vector2(56, 28), Vector2(208, 208))


static func do_personagem(roupa: String, costas := false) -> Rect2:
	return retrato((DE_COSTAS if costas else PERSONAGEM) + ROUPAS.find(roupa))
