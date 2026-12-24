extends Node2D
## O bairro inteiro: pizzaria, delegacia, casa do personagem, praça e ruas.
## Esconde o quarto dos fundos da pizzaria enquanto a porta está fechada
## e o jogador está do lado de fora.

## Área de cada lugar, em quadros do mapa, e a cor do marcador no minimapa.
const LUGARES := {
	"Pizzaria": [Rect2i(12, 9, 13, 11), Color("#ff5a48")],
	"Delegacia": [Rect2i(45, 7, 19, 13), Color("#4f9bff")],
	"Casa": [Rect2i(4, 31, 13, 12), Color("#6fdc7a")],
	"Praça": [Rect2i(41, 29, 15, 14), Color("#ffd35a")],
}

@onready var _jogador: Jogador = $Jogador
@onready var _porta_dos_fundos: Porta = $Portas/PortaDosFundos
@onready var _area_fundos: Area2D = $AreaDosFundos
@onready var _cobertura: ColorRect = $Cobertura
@onready var _minimapa: Minimapa = $Tela/Minimapa
@onready var _tela_geladeira: TelaGeladeira = $Tela/TelaGeladeira

var _jogador_nos_fundos := false


func _ready() -> void:
	_porta_dos_fundos.mudou.connect(func(_aberta: bool) -> void: _atualizar_cobertura())
	_area_fundos.body_entered.connect(_ao_mudar_de_sala.bind(true))
	_area_fundos.body_exited.connect(_ao_mudar_de_sala.bind(false))
	_minimapa.preparar($Chao, $ParedesEMoveis, _jogador, LUGARES)
	_tela_geladeira.preparar(_jogador)
	for geladeira: Geladeira in $Geladeiras.get_children():
		geladeira.abriu.connect(_tela_geladeira.abrir)
	_atualizar_cobertura()


## Nome do lugar em uma posição do mapa.
func lugar_em(posicao: Vector2) -> String:
	return Minimapa.nome_do_lugar(LUGARES, $Chao.local_to_map(posicao))


func _ao_mudar_de_sala(corpo: Node2D, entrou: bool) -> void:
	if corpo == _jogador:
		_jogador_nos_fundos = entrou
		_atualizar_cobertura()


func _atualizar_cobertura() -> void:
	_cobertura.visible = not _porta_dos_fundos.aberta and not _jogador_nos_fundos
