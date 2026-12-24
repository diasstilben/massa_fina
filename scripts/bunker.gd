class_name Bunker
extends Node2D
## O andar de baixo da pizzaria, onde fica a plantação. No mapa ele está bem longe,
## para baixo; o alçapão e a escada levam de um para o outro.

## Mesmos dados de Avisos.avisar().
signal avisou(texto: String, tempo: float, icone: String, tom: String)
signal quer_plantar(canteiro: Canteiro)

## Quanto o bunker fica abaixo da pizzaria, no mapa. Descontando isso, cada ponto
## dele cai bem embaixo do ponto igual da pizzaria.
const DESCIDA := 70 * 32.0
const POSICAO := Vector2(12 * 32.0, 9 * 32.0 + DESCIDA)
## Onde o jogador aparece ao descer, a partir do canto do bunker.
const CHEGADA := Vector2(1.5, 3.4) * 32.0
const COR_DO_AMBIENTE := Color("#8f8aa0")

var jogador: Jogador


func _ready() -> void:
	Relogio.novo_dia.connect(_ajuda_do_ze.unbind(1))


static func fica_em(posicao: Vector2) -> bool:
	return posicao.y > DESCIDA


func canteiros() -> Array[Canteiro]:
	var lista: Array[Canteiro] = []
	lista.assign($Canteiros.get_children())
	return lista


func lavadora() -> Lavadora:
	return $Lavadora


func com_sede() -> int:
	return canteiros().filter(func(c: Canteiro) -> bool: return c.com_sede()).size()


func prontas() -> int:
	return canteiros().filter(func(c: Canteiro) -> bool: return c.fase == Canteiro.Fase.PRONTO).size()


## Quem perdeu tudo não fica travado: sem planta, sem nada para vender e sem dinheiro
## para semente, o Zé deixa duas das baratas.
func _ajuda_do_ze() -> void:
	if canteiros().any(func(c: Canteiro) -> bool: return c.fase in [Canteiro.Fase.CRESCENDO, Canteiro.Fase.PRONTO]):
		return
	if Estado.dinheiro_sujo >= Itens.LISTA.semente.preco or Estado.tem_da_plantacao():
		return
	for i in 2:
		Estado.guardar("semente", Estado.sementes)
	avisou.emit("O Zé deixou 2 sementes no bunker, por conta da casa.", 6.0, "semente", "sujo")
