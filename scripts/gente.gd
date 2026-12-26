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
## Gente de fora, de todo estilo, que ouviu falar do que sai do bunker.
const DE_FORA := DELEGADA + 1
const QUANTOS_DE_FORA := 5
## Moradores de rua, que às vezes entram pedindo uma pizza. Ver pedintes.gd.
const DA_RUA := DE_FORA + QUANTOS_DE_FORA
const QUANTOS_DA_RUA := 3
## Dos moradores, estes não compram: são novos demais.
const MENORES: Array[int] = [0, 1]
## Quem vem comprar: a chance de ser alguém que já estava na rua e a do sujeito de capuz.
## Os outros vêm de fora.
const COMPRADOR_DA_RUA := 0.45
const COMPRADOR_DE_CAPUZ := 0.12
const CABO := CIVIS
const LADO := 32.0
## Quantos quadros em volta do personagem a ronda da polícia chama de perto.
const BAIRRO := 12.0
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


## Aonde o policial vai agora. Metade das vezes, para os lados de onde está o personagem.
func ronda() -> Vector2i:
	if randf() < 0.5:
		var servem := _calcadas.filter(func(c: Vector2i) -> bool: return Vector2(c).distance_to(jogador_em() / LADO) < BAIRRO)
		if servem:
			return servem.pick_random()
	return calcada_qualquer()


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


func empurrar_jogador(onde: Vector2) -> void:
	_pizzaria.jogador.position = onde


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


## Quem vem ao balcão pelo que sai do bunker: um vizinho que ia passando, alguém de fora ou,
## de vez em quando, o sujeito de capuz. Depois, some pela rua.
func criar_suspeito() -> Pessoa:
	if randf() < COMPRADOR_DA_RUA:
		var servem := pessoas().filter(func(p: Pessoa) -> bool: return p.livre() and p.aparencia() not in MENORES)
		if servem:
			var quem: Pessoa = servem.pick_random()
			quem.suspeito = true
			return quem
	return criar_visita(por_onde_some(), SUSPEITO if randf() < COMPRADOR_DE_CAPUZ else de_fora())


## A aparência de alguém de fora do bairro, de preferência que não esteja por aí agora.
func de_fora() -> int:
	var todos := range(DE_FORA, DE_FORA + QUANTOS_DE_FORA)
	var livres := todos.filter(func(a: int) -> bool: return not pessoas().any(func(p: Pessoa) -> bool: return p.aparencia() == a))
	return (livres if livres else todos).pick_random()


## Alguém da turma do Paulinho. Não entra na conta dos moradores e, ao sair, some pela rua.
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
