class_name Obras
## As melhorias do negócio. As que não mudam o mapa têm sempre um próximo nível, cada
## vez mais caro: o jogo não tem teto. O nível de cada uma fica em Estado.obras.

## preco do primeiro nível, em centavos, e quanto ele sobe a cada um. sujo: é no
## bunker, e se paga com dinheiro sujo. maximo: só quando existe um limite. espaco:
## aumenta o mapa. precisa: a obra que vem antes. equipe: é gente, com salário por dia.
const LISTA := {
	"forno": {"preco": 220_00, "sobe": 1.6, "nome": "Forno turbo", "texto": "Assa mais rápido e demora mais para queimar."},
	"receita": {"preco": 280_00, "sobe": 1.6, "nome": "Receita da casa", "texto": "Pizza melhor, preço melhor. O bairro paga."},
	"fama": {"preco": 200_00, "sobe": 1.6, "nome": "Propaganda", "texto": "Carro de som e panfleto: vem mais cliente."},
	"varanda": {"preco": 600_00, "sobe": 2.5, "maximo": 3, "espaco": true, "nome": "Mesa na varanda", "texto": "Mais uma mesa no gramado, com duas cadeiras."},
	"salao": {"preco": 1200_00, "sobe": 2.0, "maximo": 3, "espaco": true, "nome": "Salão maior", "texto": "Compra a casa do vizinho e derruba a parede."},
	"cozinha": {"preco": 900_00, "sobe": 1.0, "maximo": 1, "espaco": true, "nome": "Cozinha maior", "texto": "Uma sala nova atrás da cozinha, para mais aparelhos."},
	"forno2": {"preco": 800_00, "sobe": 1.0, "maximo": 1, "espaco": true, "precisa": "cozinha", "nome": "Segundo forno", "texto": "Duas pizzas assando ao mesmo tempo."},
	"geladeira2": {"preco": 600_00, "sobe": 1.0, "maximo": 1, "espaco": true, "precisa": "cozinha", "nome": "Segunda geladeira", "texto": "Cheia de guaraná: cada pizza sai com uma bebida."},
	"bunker_maior": {"preco": 900_00, "sobe": 2.0, "maximo": 2, "espaco": true, "sujo": true, "nome": "Bunker maior", "texto": "Cava mais para o lado: lugar para mais 4 canteiros."},
	"reforma": {"preco": 700_00, "sobe": 2.2, "maximo": 3, "espaco": true, "precisa_da_faxina": true, "nome": "Reforma da casa", "texto": "Conserta a goteira, pinta e mobilia. O bairro respeita."},
	"contador": {"preco": 350_00, "sobe": 1.6, "nome": "Contador amigo", "texto": "Cada pizza vendida explica mais dinheiro na lavagem."},
	"irrigacao": {"preco": 250_00, "sobe": 1.6, "sujo": true, "nome": "Irrigação", "texto": "A terra fica molhada por mais tempo."},
	"estufa": {"preco": 350_00, "sobe": 1.6, "sujo": true, "nome": "Luz de cultivo", "texto": "Lâmpadas mais fortes: as plantas crescem mais rápido."},
	"cozinheiro": {"preco": 250_00, "sobe": 1.0, "maximo": 1, "equipe": true, "salario": 70_00, "nome": "Cozinheiro", "texto": "Seu Biu monta, assa e deixa a pizza no balcão. Ele não sabe do bunker."},
	"garconete": {"preco": 200_00, "sobe": 1.0, "maximo": 1, "equipe": true, "salario": 50_00, "nome": "Garçonete", "texto": "Jéssica leva a pizza do balcão até a mesa. Ela não sabe do bunker."},
	"jardineiro": {"preco": 350_00, "sobe": 1.0, "maximo": 1, "equipe": true, "sujo": true, "salario": 80_00, "nome": "Jardineiro", "texto": "Tonho, primo do Zé, rega as plantas e mata praga. Boca fechada."},
	"lavadora": {"preco": 300_00, "sobe": 1.6, "sujo": true, "nome": "Lavadora maior", "texto": "Lava mais dinheiro de cada vez."},
}
## Na ordem de arte/obras.png: obras, veículos e os desenhos da barra de dicas.
const ICONES: Array[String] = ["forno", "receita", "fama", "varanda", "irrigacao", "estufa",
	"bicicleta", "moto", "besouro", "picape", "carrao", "caixa", "pedido", "meta", "perigo", "dica", "contador", "lavadora",
	"salao", "cozinha", "forno2", "geladeira2", "bunker_maior", "cozinheiro", "garconete", "jardineiro", "reforma"]
## Quantas obras para o negócio ganhar cada nome.
const TITULOS := [[0, "Portinha do bairro"], [3, "Pizzaria de esquina"], [8, "Point da rua"], [15, "Casa famosa"],
	[25, "Rainha do quarteirão"], [40, "Império da massa"]]


static func regiao(icone: String) -> Rect2:
	return Rect2(ICONES.find(icone) * 32, 0, 32, 32)


static func nivel(obra: String) -> int:
	return Estado.obras.get(obra, 0)


static func total() -> int:
	var soma := 0
	for obra in Estado.obras:
		if not LISTA[obra].has("equipe"):
			soma += Estado.obras[obra]
	return soma


static func no_maximo(obra: String) -> bool:
	return LISTA[obra].has("maximo") and nivel(obra) >= LISTA[obra].maximo


## A aba do celular em que ela fica: pizzaria, bunker, espaço ou equipe.
static func secao(obra: String) -> int:
	return 3 if LISTA[obra].has("equipe") else 2 if LISTA[obra].has("espaco") else 1 if LISTA[obra].has("sujo") else 0


## O nome da obra que precisa vir antes, ou vazio se já dá para fazer.
static func falta_antes(obra: String) -> String:
	if LISTA[obra].has("precisa_da_faxina") and not Casa.limpa():
		return "a faxina de casa"
	var antes: String = LISTA[obra].get("precisa", "")
	return LISTA[antes].nome if antes and nivel(antes) == 0 else ""


## Preço do próximo nível, arredondado em 10 reais.
static func preco(obra: String) -> int:
	return roundi(LISTA[obra].preco * pow(LISTA[obra].sobe, nivel(obra)) / 10_00) * 10_00


static func melhorar(obra: String) -> bool:
	if no_maximo(obra) or falta_antes(obra) or not Estado.pagar(preco(obra), LISTA[obra].has("sujo"), LISTA[obra].nome):
		return false
	Estado.obras[obra] = nivel(obra) + 1
	if not LISTA[obra].has("equipe"):
		Estado.contar("obra")
	Estado.melhorou.emit(obra)
	return true


## Por quanto multiplicar o que cada obra muda, em um nível.
static func fator(obra: String, n := -1) -> float:
	var quanto: float = {"forno": 0.9, "receita": 1.08, "fama": 0.92, "irrigacao": 1.25, "estufa": 0.93, "contador": 1.25, "lavadora": 1.3}.get(obra, 1.0)
	return pow(quanto, nivel(obra) if n < 0 else n)


## O que muda do nível de agora para o próximo.
static func efeito(obra: String) -> String:
	var n := nivel(obra)
	if LISTA[obra].has("equipe"):
		return "Salário: %s por dia, à meia-noite" % Estado.em_reais(Equipe.salario(obra)).trim_suffix(",00")
	var agora := fator(obra, n)
	var depois := fator(obra, n + 1)
	match obra:
		"forno": return "Assa em %s s (hoje %s)" % [curto(Forno.TEMPO_PARA_ASSAR * depois), curto(Forno.TEMPO_PARA_ASSAR * agora)]
		"receita": return "Pizza a +%d%% (hoje +%d%%)" % [roundi((depois - 1.0) * 100), roundi((agora - 1.0) * 100)]
		"fama": return "+%d%% de clientes (hoje +%d%%)" % [roundi((1.0 / depois - 1.0) * 100), roundi((1.0 / agora - 1.0) * 100)]
		"irrigacao": return "Água dura %d s (hoje %d)" % [roundi(Canteiro.AGUA_DURA * depois), roundi(Canteiro.AGUA_DURA * agora)]
		"estufa": return "+%d%% de pressa (hoje +%d%%)" % [roundi((1.0 / depois - 1.0) * 100), roundi((1.0 / agora - 1.0) * 100)]
		"contador": return "+%d%% de espaço (hoje +%d%%)" % [roundi((depois - 1.0) * 100), roundi((agora - 1.0) * 100)]
		"lavadora": return "Lava %s (hoje %s)" % [Estado.em_reais(roundi(Lavadora.CAPACIDADE * depois / 10_00) * 10_00).trim_suffix(",00"), Estado.em_reais(Lavadora.capacidade()).trim_suffix(",00")]
		"reforma": return "Suspeita cai +%d%% (hoje +%d%%)" % [roundi(Casa.ESQUECE * mini(n + 1, 3) * 100), roundi(Casa.ESQUECE * n * 100)] if Casa.limpa() else "Antes: " + falta_antes(obra)
		"varanda": return "%d de %d mesas" % [n, LISTA[obra].maximo]
		"salao": return "%d mesas no salão (hoje %d)" % [4 + n * 2 if n < 3 else 8, 2 + n * 2]
		"geladeira2": return "+%s por pizza" % Estado.em_reais(Pizzaria.BEBIDA) if falta_antes(obra) == "" else "Antes: " + falta_antes(obra)
		"bunker_maior": return "%d canteiros (hoje %d)" % [mini(12 + n * 4, 16), 8 + n * 4]
	return "Antes: " + falta_antes(obra) if falta_antes(obra) else "Obra única"


static func titulo() -> String:
	var nome := ""
	for t: Array in TITULOS:
		if total() >= t[0]:
			nome = t[1]
	return nome


## De quantas obras precisa o próximo nome, ou -1 se já é o último.
static func proximo_titulo() -> int:
	for t: Array in TITULOS:
		if t[0] > total():
			return t[0]
	return -1


## 4.0 vira "4" e 3.72 vira "3,7".
static func curto(numero: float) -> String:
	var texto := String.num(numero, 1)
	return texto.trim_suffix(".0").replace(".", ",")
