class_name Banheiro
extends Node2D
## Um vaso que dá para usar: na sala dos fundos da pizzaria, em casa e nas celas da delegacia.
## Quem estava apertado sai aliviado e anda mais depressa por um tempo.

## Mesmos dados de Avisos.avisar().
signal avisou(texto: String, tempo: float, icone: String, tom: String)

## Segundos parado, minutos do jogo até ter vontade de novo, e quantos ele anda aliviado.
const DEMORA := 2.6
const VONTADE := 180.0
const ALIVIADO := 60.0
## Quanto ele anda a mais.
const LEVEZA := 1.12
const FRASES := {
	"Pizzaria": ["Ufa! Agora dá para encarar o forno.", "Lavou a mão? Então pode voltar para a massa."],
	"Casa": ["Ufa! Nada como o banheiro de casa.", "Ufa! E ainda leu o rótulo do xampu inteiro."],
	"Delegacia": ["Ufa! Sem porta, sem papel e com plateia.", "\"Dá descarga, hein!\", gritou a delegada."],
}

@export var lugar := "Casa"

var jogador: Jogador


static func com_vontade() -> bool:
	return Relogio.minutos >= Estado.banheiro_ate


static func aliviado() -> bool:
	return Relogio.minutos < Estado.aliviado_ate


func disponivel() -> bool:
	return jogador != null and jogador.maos_livres()


func dica() -> String:
	return "E: usar o banheiro" if com_vontade() else "E: dar descarga"


func interagir() -> void:
	if not com_vontade():
		Som.tocar_perto("descarga", global_position)
		return
	Estado.banheiro_ate = Relogio.minutos + VONTADE
	Estado.contar("banheiro")
	jogador.position = position + Vector2(0, 26)
	jogador.parar(DEMORA)
	jogador.olhar_para_cima()
	await get_tree().create_timer(DEMORA, false).timeout
	Estado.aliviado_ate = Relogio.minutos + ALIVIADO
	Som.tocar_perto("descarga", global_position)
	avisou.emit(FRASES[lugar].pick_random(), 3.5, "banheiro", "bom")
