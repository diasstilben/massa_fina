class_name Bunker
extends Node2D
## O andar de baixo da pizzaria, onde fica a plantação. No mapa ele está bem longe,
## para baixo; o alçapão e a escada levam de um para o outro.

signal avisou(texto: String, tempo: float)

## Quanto o bunker fica abaixo da pizzaria, no mapa. Descontando isso, cada ponto
## dele cai bem embaixo do ponto igual da pizzaria.
const DESCIDA := 70 * 32.0
const POSICAO := Vector2(12 * 32.0, 9 * 32.0 + DESCIDA)
## Onde o jogador aparece ao descer, a partir do canto do bunker.
const CHEGADA := Vector2(1.5, 3.4) * 32.0
const COR_DO_AMBIENTE := Color("#8f8aa0")

var jogador: Jogador


static func fica_em(posicao: Vector2) -> bool:
	return posicao.y > DESCIDA


func canteiros() -> Array[Canteiro]:
	var lista: Array[Canteiro] = []
	lista.assign($Canteiros.get_children())
	return lista


func com_sede() -> int:
	return canteiros().filter(func(c: Canteiro) -> bool: return c.com_sede()).size()


func prontas() -> int:
	return canteiros().filter(func(c: Canteiro) -> bool: return c.fase == Canteiro.Fase.PRONTO).size()
