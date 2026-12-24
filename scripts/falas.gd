class_name Falas
## O que cada um diz no balcão. Para criar uma conversa nova, é só pôr mais uma linha.

## Na ordem das aparências de arte/gente.png: nove do bairro, dois policiais e o suspeito.
const NOMES: Array[String] = ["Juninho", "Bruna", "Tião", "Marquinhos", "Seu Jorge", "Cláudia", "Val", "Dudu", "Rafa",
	"Cabo Nunes", "Sargento Lima", "Sujeito de capuz"]

## Cada conversa: o que a pessoa diz, a resposta simpática com a reação, e a grosseira
## com a reação.
const CLIENTES := [
	["Fala, irmão, beleza? Pô, o dia tá corrido hoje...", ["Beleza! Relaxa que aqui sai rápido.", "Aí sim, você é dos meus!"], ["Corrido está o meu. Fala logo.", "Eita, acordou virado hoje..."]],
	["Boa! Esse cheiro me puxou lá da esquina.", ["É massa fina, feita na hora!", "Ganhou minha freguesia."], ["É só o forno queimando.", "Nossa, que animador..."]],
	["Opa, chefia! Meu time perdeu de novo. Preciso de uma pizza.", ["Aqui a massa cura até derrota.", "Só você para me fazer rir!"], ["Também, com aquele time...", "Pô, até você?"]],
	["E aí, meu querido? Hoje só almocei um pão de queijo.", ["Então vou caprichar no recheio!", "Por isso que eu volto sempre."], ["E o que eu tenho com isso?", "Calma, só estava puxando assunto."]],
	["Socorro. Minha sogra chegou de surpresa.", ["Pizza acalma qualquer sogra!", "Deus te ouça, viu?"], ["Problema seu.", "Você ia gostar dela, hein..."]],
	["Salve! Dizem que a sua pizza é a melhor do quarteirão.", ["É a única, mas é a melhor mesmo!", "Gostei da sinceridade!"], ["Dizem muita coisa por aí.", "Tá bom... não precisa agradecer."]],
	["Rapaz, que calor é esse? Tem ventilador aí?", ["Tem, e tem pizza quentinha também!", "Tá certo, já estou suando mesmo."], ["Quer vento? A rua é ali.", "Credo, que atendimento."]],
	["Saí agora de um ônibus lotado. Eu mereço, né?", ["Merece a maior fatia da casa!", "Falou bonito. Amei."], ["Todo mundo pega ônibus.", "Nossa, valeu pelo carinho."]],
	["Oi, sumido! Lembra de mim? Vim semana passada.", ["Claro! Cliente assim ninguém esquece.", "Ah, eu sabia!"], ["Não faço ideia.", "Poxa, até deixei gorjeta..."]],
	["Hoje é dia de pagar boleto. Só pizza me salva.", ["Boleto passa, pizza fica!", "Vou mandar fazer uma camiseta disso."], ["Então paga adiantado.", "Eita, que confiança..."]],
]
const PEDIDOS: Array[String] = ["Pô, quero uma pizza de %s.", "Então me vê uma de %s, por favor.", "Hoje eu vou de %s!", "Manda uma de %s, no capricho."]

## Com policial, a resposta mexe na suspeita.
const POLICIAIS := [
	["Opa, cidadão. Movimento bom, hein?", ["Graças a Deus e ao catupiry!", "Haha! Assim que é bom."], ["Por quê? Quem falou?", "Calma... eu só perguntei."]],
	["O que tem naquela porta dos fundos?", ["Farinha, vassoura e um rato chamado Beto.", "Manda um abraço para o Beto."], ["Que porta? Não tem porta nenhuma.", "Hum. Estou olhando para ela."]],
	["Esse cheiro de orégano está forte hoje...", ["É o segredo da receita, seu guarda!", "E que receita!"], ["Que cheiro? Não tem cheiro!", "Sei... interessante."]],
]
const BOA_COM_POLICIAL := -2.0
const RUIM_COM_POLICIAL := 4.0

const SUSPEITOS: Array[String] = [
	"E aí... tranquilo? Um amigo meu disse que aqui tem uma pizza diferente.",
	"Psiu. É aqui que vende a... especial da casa?",
	"Ô, do chapéu. O Zé me mandou aqui. Você sabe do que eu estou falando.",
	"Eu não vim pela pizza. Se é que você me entende.",
]
