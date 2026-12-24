extends Node
## O horário do jogo. Fica disponível no jogo inteiro com o nome Relogio.
## Um segundo de verdade é um minuto no jogo: o dia inteiro dura 24 minutos.

signal mudou_hora(hora: int)
signal novo_dia(dia: int)

const MINUTOS_POR_SEGUNDO := 1.0
const MINUTOS_DO_DIA := 1440
const SEMANA: Array[String] = ["Seg", "Ter", "Qua", "Qui", "Sex", "Sáb", "Dom"]

## O jogo começa às 8h de uma segunda.
const INICIO := 8 * 60.0

## Minutos desde a meia-noite do primeiro dia.
var minutos := INICIO


func _process(delta: float) -> void:
	avancar(delta * MINUTOS_POR_SEGUNDO)


## Passa o tempo e avisa cada hora e cada dia que virou no caminho.
func avancar(quantos: float) -> void:
	var antes := int(minutos / 60)
	minutos += quantos
	for h in range(antes + 1, int(minutos / 60) + 1):
		mudou_hora.emit(h % 24)
		if h % 24 == 0:
			novo_dia.emit(h / 24 + 1)


func dia() -> int:
	return int(minutos) / MINUTOS_DO_DIA + 1


func dia_da_semana() -> String:
	return SEMANA[(dia() - 1) % 7]


## Hora com fração: 18.5 é seis e meia da noite.
func hora() -> float:
	return fmod(minutos, MINUTOS_DO_DIA) / 60.0


func periodo() -> String:
	return ["Madrugada", "Manhã", "Tarde", "Noite"][int(hora() / 6)]


## "08:05"
func texto() -> String:
	return "%02d:%02d" % [int(hora()), int(minutos) % 60]
