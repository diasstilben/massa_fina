class_name Calendario
## Os dias diferentes do bairro. A conta se repete a cada 14 dias: feira todo domingo, um
## jogo do Brasil e uma festa junina. Cada um muda o movimento, a polícia e as vendas.

const VOLTA := 14
const DIAS := {7: "feira", 10: "jogo", 13: "festa", 0: "feira"}
## Das quantas até as quantas, o que se avisa na véspera, e quem avisa.
const EVENTOS := {
	"feira": {"das": 7.0, "ate": 14.0, "nome": "Feira na praça", "icone": "pastel",
		"vespera": "Amanhã tem feira na praça, das 7h às 14h. Tudo pela metade do preço, e pastel!"},
	"jogo": {"das": 16.0, "ate": 18.5, "nome": "Jogo do Brasil", "icone": "camisa",
		"vespera": "Amanhã tem jogo do Brasil às 16h! Todo mundo com a camisa amarela!"},
	"festa": {"das": 17.0, "ate": 23.0, "nome": "Festa junina", "icone": "espetinho",
		"vespera": "Amanhã tem festa junina na praça, das 17h às 23h. Quem leva o bolo de milho?"},
}
## Na festa, o pacote sai mais caro. No jogo, a rua fica vazia e ninguém larga a TV.
const PRECO_NA_FESTA := 1.2
const RUA_NO_JOGO := 0.3
const CLIENTE_NO_JOGO := 1.6
const CLIENTE_ANTES_DO_JOGO := 0.6
const CLIENTE_NA_FESTA := 0.8
const RUA_NA_CHUVA := 0.45
const CLIENTE_NA_CHUVA := 1.3
const ANTES_DO_JOGO := 12.0


## O que tem nesse dia, a qualquer hora, ou vazio.
static func do_dia(dia: int) -> String:
	return DIAS.get(posmod(dia, VOLTA), "")


## O que está acontecendo neste momento, ou vazio.
static func agora() -> String:
	var evento := do_dia(Relogio.dia())
	return evento if evento and Relogio.hora() >= EVENTOS[evento].das and Relogio.hora() < EVENTOS[evento].ate else ""


static func chovendo() -> bool:
	return Relogio.minutos >= Estado.chuva_de and Relogio.minutos < Estado.chuva_ate


## Por quanto multiplicar as pessoas na rua.
static func na_rua() -> float:
	return (RUA_NA_CHUVA if chovendo() else 1.0) * (RUA_NO_JOGO if agora() == "jogo" else 1.0)


## Por quanto multiplicar a espera pelo próximo cliente.
static func espera_do_cliente() -> float:
	var vezes := CLIENTE_NA_CHUVA if chovendo() else 1.0
	match agora():
		"jogo": return vezes * CLIENTE_NO_JOGO
		"festa": return vezes * CLIENTE_NA_FESTA
	if do_dia(Relogio.dia()) == "jogo" and Relogio.hora() >= ANTES_DO_JOGO and Relogio.hora() < EVENTOS.jogo.das:
		return vezes * CLIENTE_ANTES_DO_JOGO
	return vezes


static func preco_do_pacote() -> float:
	return PRECO_NA_FESTA if agora() == "festa" else 1.0


## Quanto a polícia enxerga na rua: na chuva, metade; no jogo, nada.
static func olho_da_policia() -> float:
	return 0.0 if agora() == "jogo" else 0.5 if chovendo() else 1.0
