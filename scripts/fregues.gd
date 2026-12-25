class_name Fregues
## A memória do bairro: cada morador lembra de como foi tratado. Bem servido, vira freguês
## e pede o de sempre; depois, amigo da casa, que não conta o que vê nos fundos. Maltratado,
## volta de cara feia. Os pontos ficam em Estado.fregueses.

enum Nivel { BRAVO = -1, COMUM, FREGUES, AMIGO }

const PONTOS := {Nivel.BRAVO: -2, Nivel.FREGUES: 4, Nivel.AMIGO: 12}
const MINIMO := -5
const MAXIMO := 16
const BEM_SERVIDO := 1
const MUITO_BEM_SERVIDO := 2
const MAL_TRATADO := -2
const NAO_FOI_SERVIDO := -3
const GORJETA := 0.1


static func pontos(aparencia: int) -> int:
	return Estado.fregueses.get(aparencia, 0)


static func nivel(aparencia: int) -> Nivel:
	var p := pontos(aparencia)
	return Nivel.AMIGO if p >= PONTOS[Nivel.AMIGO] else Nivel.FREGUES if p >= PONTOS[Nivel.FREGUES] else Nivel.BRAVO if p <= PONTOS[Nivel.BRAVO] else Nivel.COMUM


## Só morador do bairro lembra. Devolve o novo nível se ele subiu, ou COMUM.
static func lembrar(aparencia: int, quanto: int) -> Nivel:
	if not Gente.e_morador(aparencia):
		return Nivel.COMUM
	var antes := nivel(aparencia)
	Estado.fregueses[aparencia] = clampi(pontos(aparencia) + quanto, MINIMO, MAXIMO)
	var agora := nivel(aparencia)
	return agora if agora > antes and agora > Nivel.COMUM else Nivel.COMUM


static func quantos(minimo: Nivel) -> int:
	return Estado.fregueses.keys().filter(func(a: int) -> bool: return nivel(a) >= minimo).size()


## Cada um tem o seu sabor, entre os que a casa já faz.
static func de_sempre(aparencia: int) -> String:
	var sabores := Pizzaria.cardapio()
	return sabores[aparencia * 5 % sabores.size()]
