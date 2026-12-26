extends Node
## O horário do jogo. Fica disponível no jogo inteiro com o nome Relogio.
## O dia inteiro dura 20 minutos de verdade.
## Também cuida do sossego: uma novidade de cada vez.

signal mudou_hora(hora: int)
signal novo_dia(dia: int)

const MINUTOS_POR_SEGUNDO := 1.2
const MINUTOS_DO_DIA := 1440
const SEMANA: Array[String] = ["Segunda", "Terça", "Quarta", "Quinta", "Sexta", "Sábado", "Domingo"]

## O jogo começa às 9h de uma segunda, e é a hora em que ele acorda.
const INICIO := 9 * 60.0

## Minutos desde a meia-noite do primeiro dia.
var minutos := INICIO

## Segundos de verdade sem novidade depois de cada uma: cliente, mensagem, visita da
## polícia ou disjuntor. Quem quer acontecer espera a vez.
const SOSSEGO := 20.0
var calma := 0.0


func _process(delta: float) -> void:
	calma -= delta
	avancar(delta * MINUTOS_POR_SEGUNDO)


## Na cela, nada de novo acontece: ele não poderia fazer nada.
func sossegado() -> bool:
	return calma <= 0.0 and not Prisao.preso()


## Aconteceu uma novidade: as outras esperam.
func aconteceu() -> void:
	calma = SOSSEGO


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


## Quantos minutos faltam para essa hora.
func ate_as(quando: float) -> float:
	return fposmod(quando - fmod(minutos, MINUTOS_DO_DIA), MINUTOS_DO_DIA)


## Hora com fração: 18.5 é seis e meia da noite.
func hora() -> float:
	return fmod(minutos, MINUTOS_DO_DIA) / 60.0


func periodo() -> String:
	return ["Madrugada", "Manhã", "Tarde", "Noite"][int(hora() / 6)]


## "08:05"
func texto() -> String:
	return "%02d:%02d" % [int(hora()), int(minutos) % 60]
