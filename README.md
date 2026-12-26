# Massa Fina

Jogo 2D em pixel art feito na Godot. Em cima, uma pizzaria de bairro. Embaixo, num bunker, uma plantação que ninguém pode descobrir. Toque os dois negócios e despiste a polícia.

![Tela inicial, com a pizzaria em cima, o bunker embaixo e um baseado aceso no lugar do I de Fina](prints/inicio.webp)

O jogo está no começo: já dá para conversar com os clientes, assar pizza, cuidar da plantação, entregar encomendas, fugir da revista, comprar pelo celular, aumentar a loja e ir preso. As ideias e os próximos passos estão no [roteiro](ROTEIRO.md).

## Salvar e continuar

![Tela inicial com os três espaços: dois jogos salvos, com dia, hora e dinheiro, e um vazio](prints/continuar.webp)

São três espaços, um para cada jogo. Cada um mostra o dia, a hora, o tamanho do negócio e o dinheiro. Em Novo jogo, você escolhe o espaço. Em Continuar, o cursor já fica no jogo salvo por último.

O jogo salva sozinho no espaço em uso quando você dorme e quando sai. Para salvar na hora, aperte Esc e escolha Salvar. Dá para guardar uma cópia em outro espaço, e o jogo pergunta antes de apagar o que já estava lá.

Para excluir um jogo salvo, escolha ele na lista e aperte Q duas vezes, ou clique duas vezes com o botão direito. Não tem volta. O jogo em que você está jogando só dá para excluir pela tela inicial.

![Lista de jogos salvos com a lixeira na linha escolhida e o aviso para apertar Q de novo](prints/excluir.webp)

| O menu do Esc | Onde salvar |
| --- | --- |
| ![Menu do Esc, com Salvar e ir pra tela inicial e Salvar e fechar o jogo](prints/pausa.webp) | ![Lista de espaços para salvar](prints/salvar.webp) |

Não dá para salvar no meio da batida, da perseguição ou do assalto. Os clientes que estão na pizzaria não ficam guardados, nem a pizza na mão ou no forno.

## A casa e as roupas

![A casa do personagem, com a porta de frente para a rua da pizzaria](prints/casa.webp)

O jogo começa em casa, de frente para a pizzaria: é só atravessar a rua. O personagem troca de roupa sozinho: roupa normal em casa, uniforme de pizzaiolo na pizzaria e macacão amarelo com máscara no bunker.

## Como tudo começa

Todo jogo novo abre com quatro cenas curtas: o sonho da pizzaria própria, o salão às moscas, as contas na mesa e alguém reparando na loja vazia. E passa as cenas, e Esc pula.

| | |
| --- | --- |
| ![A inauguração da Massa Fina, com bandeirinhas e balões](prints/abertura_1.webp) | ![O salão vazio, com uma mosca voando e o dono atrás do balcão](prints/abertura_2.webp) |
| ![O aluguel, a conta de luz e o extrato em cima da mesa](prints/abertura_3.webp) | ![De noite, alguém parado na esquina olhando para a pizzaria fechada](prints/abertura_4.webp) |

## A proposta do Paulinho

![Paulinho 24 Horas no balcão, de camisa rubro-negra, corrente de ouro e óculos escuros, com duas respostas para escolher](prints/proposta.webp)

O personagem começa quebrado e honesto, só com a pizzaria e sem planta nenhuma. Na primeira vez que você entra nela, o Paulinho 24 Horas aparece e oferece um negócio: usar o bunker para plantar.

Ele entrega uma muda na mão, já um pouco crescida, e começa um tutorial. Antes do acordo, o alçapão do bunker fica trancado. Daí em diante, semente se compra com ele. O Paulinho explica cada passo, e uma seta amarela mostra aonde ir. Para pular, aperte P duas vezes ou escolha essa resposta na conversa.

![O bunker no tutorial, com a seta amarela em cima do canteiro vazio](prints/tutorial.webp)

## O que fazer agora

A barra no alto da tela mostra a meta do momento e como cumprir. Depois do tutorial vêm outras metas, cada vez maiores, sem fim.

O que é da pizzaria e do esquema quem explica é o Paulinho. O que é do jogo, como a hora de dormir, aparece como dica normal.

Quando algo está dando errado, aparece um aviso vermelho com o que acontece se você não cuidar. O aviso verde mostra o próximo passo de uma entrega.

![Barra de dicas com a meta do momento e o aviso vermelho da batida](prints/batida.webp)

## A pizzaria funcionando

![A pizzaria, com a porta dos fundos aberta](prints/pizzaria.webp)

![Pizzaria com clientes sentados, um policial na mesa e a barra de suspeita](prints/atendimento.webp)

A pizzaria funciona das 10h às 23h. Dentro desse horário, você abre e fecha quando quiser, mas loja parada custa caro: fechada, ela perde fama e levanta suspeita.

1. Abra a pizzaria no caixa.
2. Converse com quem chega ao balcão e anote o pedido.
3. Pegue a massa e o recheio na geladeira. Cada pizza gasta ingredientes, que você compra no mercadinho ou no celular.
4. Asse no forno e tire antes de queimar. Com outra crua na mão, você troca as duas de uma vez. Se o forno estiver ocupado, a crua também pode voltar para a geladeira, sem perder nada.
5. Leve até o cliente com a seta verde. Ele paga na hora, e quem é atendido rápido dá gorjeta.

![Pizza crua na mão e a outra pronta no forno, com a opção de trocar as duas](prints/troca.webp)

### A equipe

| | |
| --- | --- |
| ![Seu Biu na frente do forno e Jéssica levando uma pizza até a mesa](prints/equipe.webp) | ![Aba Equipe do aplicativo Obras, com cozinheiro, garçonete e jardineiro](prints/contratar.webp) |

No aplicativo Obras, a aba Equipe contrata três pessoas, com salário descontado à meia-noite. Quem não recebe vai embora.

| Quem | Faz o quê | Salário |
| --- | --- | --- |
| Seu Biu, cozinheiro | Monta, assa e deixa a pizza no canto do balcão | R$ 90 |
| Jéssica, garçonete | Leva a pizza do balcão até a mesa | R$ 70 |
| Tonho, jardineiro | Rega as plantas do bunker e mata praga | R$ 110 em dinheiro sujo |

O Tonho é primo do Paulinho e fica de boca fechada. Os outros dois não sabem do bunker: se virem os fundos abertos por muito tempo, param de trabalhar e cobram pelo silêncio, em dinheiro sujo ou em aumento.

### Entregas

| | |
| --- | --- |
| ![Ligação da Neide pedindo uma pizza com a borda caprichada](prints/telefone.webp) | ![De bicicleta, levando uma pizza até a casa da Kelly](prints/tele_entrega.webp) |

O telefone do balcão toca, alguém pede uma pizza e você leva até a porta, de bicicleta. Paga a pizza, uma taxa e uma gorjeta que diminui com a demora. Com chuva ou jogo do Brasil, toca mais.

Para o corre, é o melhor disfarce: com a pizza na mão, a polícia repara menos na mochila. E tem gente que pede a "borda caprichada", que é um pacote dentro da caixa, pago em dinheiro sujo. A delegacia também pede pizza. Essa, melhor levar sem nada na mochila.

### A bicicleta

Ela fica na frente de casa. Aperte E para subir e para descer. Toda entrega é com ela: as pizzas do telefone e os corres do Paulinho.

### Moradores de rua

![Seu Bené no balcão pedindo uma pizza, com quatro respostas](prints/morador_de_rua.webp)

Às vezes entra alguém sem dinheiro pedindo uma pizza. Dá para pagar do próprio bolso, dar um lanche da mochila, dizer que não ou expulsar. Quem você ajudou pode voltar dias depois para agradecer, com dinheiro. Expulsar pega mal no bairro.

### Quando acaba a luz

| A pizzaria no escuro | O forno quebrado |
| --- | --- |
| ![A pizzaria escura e o personagem na frente do disjuntor, na parede de fora](prints/sem_luz.webp) | ![Forno com um sinal de exclamação e o aviso para consertar](prints/quebrado.webp) |

O disjuntor da pizzaria cai de vez em quando, e mais ainda com chuva. O forno para, não entra freguês novo e quem espera perde a paciência. Ele fica do lado de fora, na parede da frente: aperte E para religar. Com uma fita isolante, ele demora mais a cair. O bunker tem o próprio quadro de luz, separado.

### Manutenção

Três coisas gastam com o uso e podem quebrar, nunca duas ao mesmo tempo. Antes disso, um aviso aparece.

| O que quebra | Conserto | Com chave de fenda | Revisão |
| --- | --- | --- | --- |
| Forno | R$ 150 | R$ 40 | R$ 20 |
| Bicicleta | R$ 70 | R$ 20 | R$ 10 |
| Máquina de lavar | R$ 220 | R$ 60 | R$ 30 |

Para fazer a revisão, use a chave de fenda perto da coisa. Sem dinheiro para o conserto, dá para fazer uma gambiarra de graça, que dura pouco.

### Sabores e fregueses

![Cláudia, amiga da casa, pedindo o de sempre](prints/fregues.webp)

A casa começa com muçarela e calabresa, e aprende um sabor novo conforme vende: portuguesa, frango, quatro queijos, Romeu e Julieta e, por último, a verde da casa, com um cheiro que disfarça o da plantação.

Cada morador lembra de como foi tratado. Quem é bem servido vira freguês, pede o de sempre e deixa mais gorjeta. Depois vira amigo da casa: conta o que ouviu e finge que não viu os fundos abertos. Quem ficou esperando à toa volta bravo, e dá para fazer as pazes com uma bebida.

### Cara a cara no balcão

![Conversa cara a cara no balcão, com duas respostas para escolher](prints/balcao.webp)

Cada cliente puxa um assunto antes de pedir, e às vezes faz mais uma pergunta. Cada pessoa do bairro tem as próprias histórias. Quem é bem tratado espera mais e dá gorjeta maior. Quem é maltratado não deixa nada. Com policial, a sua resposta muda a suspeita.

![Seta verde em cima do cliente que pediu a pizza](prints/entrega.webp)

### Popularidade

As cinco estrelas no canto da tela mostram a popularidade da pizzaria. No começo, quase ninguém a conhece, e vem um cliente de cada vez. Com mais estrelas, vêm mais clientes, e mais de um ao mesmo tempo.

| O que acontece | Popularidade |
| --- | --- |
| O cliente recebe a pizza | Sobe. Sobe mais se você foi simpático e rápido |
| Você trata mal um cliente | Desce |
| O cliente cansa de esperar e vai embora | Desce bastante, e a suspeita sobe |
| A polícia lacra a pizzaria | Desce bastante |
| Vira o dia | Esfria um pouco |

Também dá para conversar com quem passa na rua. Ser simpático deixa a pizzaria um pouco mais conhecida.

![Conversa na calçada, com as casas do bairro atrás](prints/papo.webp)

### Ingredientes

Eles ficam na despensa da cozinha. Os que você levar na mochila também servem para a pizza. Se acabar e você estiver sem dinheiro, o seu Manoel do mercadinho vende fiado, e a dívida sai das próximas pizzas.

![Despensa aberta com farinha, molho, queijo e recheios](prints/despensa.webp)

Policiais também são clientes. Se virem os fundos ou você com algo ilegal, a suspeita sobe. Cliente comum que vê os fundos abertos também desconfia. Só quem é do esquema, como o comprador e o Paulinho, não estranha.

### Aluguel

O seu Oswaldo cobra o aluguel toda segunda-feira, a partir do dia 8. Começa em R$ 500 e sobe R$ 120 por vez. Se faltar dinheiro limpo, o resto vira dívida com 20% de juros, e metade de cada pizza vai para ele até você quitar.

## O bunker

![O bunker, com escada, tanque, mesa de embalar, estante e canteiros](prints/bunker.webp)

O alçapão da sala dos fundos leva ao bunker. Enquanto você está lá, a pizzaria continua: o canto da tela mostra quem espera no balcão e se a pizza está pronta.

1. Encha o regador no tanque.
2. Escolha uma semente e regue. A planta só cresce com a terra molhada e a lâmpada acesa, e morre se ficar seca por muito tempo.
3. Colha e embale: 2 folhas iguais fazem 1 pacote, que vai para a estante.
4. Pegue o pacote na estante, ponha na mochila e abra a pizzaria.
5. Espere o comprador aparecer no balcão e fale com ele. Com a pizzaria aberta e pacote guardado, ele sempre vem: os primeiros chegam em menos de um minuto.

![Um freguês de boné oferece dinheiro por dois pacotes](prints/suspeito.webp)

O comprador pode ser qualquer um: gente de fora, de vários estilos, ou um morador que já come na pizzaria.

Ele diz quantos pacotes quer e quanto paga. Dá para fechar, pedir mais caro ou mandar embora. Com o pacote na mochila, a entrega é ali mesmo. Sem ele, a pessoa espera na mesa enquanto você busca. O pagamento é em dinheiro sujo, e cada venda aumenta um pouco a suspeita.

O Paulinho 24 Horas vende cinco sementes pelo celular. A mais cara demora mais para crescer, mas dá mais lucro. Cada nível de respeito libera a próxima.

| Semente | Preço | Tempo | Pacote |
| --- | --- | --- | --- |
| Prensado | R$ 35 | 4 min | R$ 50 |
| Soltinho | R$ 65 | 4,5 min | R$ 75 |
| Flor | R$ 115 | 5 min | R$ 115 |
| Gringa | R$ 225 | 6 min | R$ 200 |
| Gorila Roxo | R$ 415 | 7 min | R$ 340 |

Cada planta rende em média um pacote e meio, então a colheita sempre paga a semente. O que você compra do Paulinho, ele entrega em mãos, na esquina da pizzaria:

![Conversa com o Paulinho na esquina, com a opção de pegar a encomenda](prints/esquina.webp)

| Escolher a semente | Loja do Paulinho |
| --- | --- |
| ![Tela com as cinco sementes, o tempo e o preço do pacote](prints/plantar.webp) | ![Celular aberto na loja do Paulinho 24 Horas](prints/sementes.webp) |

Se um policial estiver no salão na hora da entrega, a suspeita sobe bastante.

### A luz das plantas

![O bunker no escuro, com o aviso de que as plantas pararam de crescer](prints/escuro.webp)

Não entra sol no bunker, então cada canteiro tem uma lâmpada. Elas acendem e apagam na caixa de luz, ao lado do tanque.

- **Conta de luz:** chega à meia-noite e sai do dinheiro limpo. Sem dinheiro, cortam a luz até você pagar.
- **Quadro de luz:** cai de vez em quando. As plantas param de crescer até você descer e religar.

### Praga e adubo

![Bunker com lagartas amarelas em duas plantas](prints/praga.webp)

Depois das primeiras colheitas, pode aparecer praga. A planta doente para de crescer, passa a praga para outra e morre se ninguém cuidar. Com um chinelo na mochila, uma chinelada resolve; na mão, é preciso catar três vezes. O adubo faz a planta crescer mais rápido e dar duas folhas a mais: ele é usado sozinho ao plantar, ou pelo número dele perto de uma planta que já cresce.

## Encomendas e respeito

| O corre no celular | A entrega |
| --- | --- |
| ![Aplicativo do Paulinho com o nível de respeito e uma encomenda de dois pacotes](prints/corre.webp) | ![Entrega na praça à noite, com a seta amarela em cima do freguês](prints/entrega_na_rua.webp) |

O Paulinho manda encomendas pelo celular, com lugar e hora marcados. Elas pagam mais que o balcão, e de noite pagam ainda mais. O ponto roxo no mapa mostra onde o freguês espera. Cada oferta diz até quando dá para responder. Na mesma tela aparece o próximo corre grande, ou o que falta para o Paulinho chamar você.

Vender e entregar na hora dá respeito. Cada nível libera encomendas maiores, e a rua paga 8% a mais por pacote. Os primeiros níveis também liberam as sementes melhores. Atrasar uma encomenda ou perder a mercadoria tira respeito.

### O corre grande

![Caminhão do Paulinho parado na rua, esperando os pacotes](prints/carga.webp)

Quem já tem nome na rua recebe pedidos maiores: um carro leva de 8 a 10 pacotes, e um caminhão, de 14 a 20. Ele avisa um dia antes e encosta às 18h. Você enche de bicicleta, em quantas viagens precisar, e ganha um prêmio se completar a carga.

### Polícia à paisana

Depois das três primeiras entregas, quem espera pode ser um policial disfarçado. A chance é de 15%, e chega a 45% com a suspeita no máximo. Antes de mostrar a mercadoria, repare no jeito de falar dele:

- **Perguntar quem mandou:** a resposta entrega quem é policial e quem é cliente.
- **Dizer que só vende pizza:** você vai embora com tudo. Se era polícia, ganha 1 de respeito. Se era cliente, perde 2.
- **Mostrar a mercadoria:** se era polícia, é voz de prisão. Dá para se entregar ou tentar correr, com 35% de chance. Quem escapa larga os pacotes e a suspeita sobe.

## A revista

![Policial parando o personagem na rua, com três respostas e a chance de cada uma](prints/revista.webp)

Quem anda na rua com coisa ilegal perto de um policial pode ser parado, e quanto mais coisa, maior a chance. Às vezes param até quem não leva nada. Quando ele manda parar, não dá mais para fugir. Você escolhe:

- **Deixar olhar:** perde tudo o que for ilegal. Com mais de três itens, ou com o três-oitão, vai preso.
- **Dizer que é orégano:** pode colar ou não. Uma caixa de pizza na mochila ajuda. Se não colar, vai preso.
- **Pagar um cafezinho:** R$ 100 de dinheiro sujo, com chance de ele recusar. Se recusar, vai preso.
- **Mostrar o RG falso:** funciona sempre, mas ele fica com o documento.

## Preso

![Camburão da polícia à noite, com o personagem atrás da grade e o aviso "Você foi preso!"](prints/preso.webp)

Quem é preso vai de camburão para a delegacia, tira a foto da ficha e fica 3 minutos de verdade na cela. A pizzaria fecha, e a popularidade cai. Uma contagem no alto da tela mostra quanto falta.

| A foto da ficha | A delegada Sônia, do outro lado da grade |
| --- | --- |
| ![Foto do personagem com a placa da delegacia na mão](prints/ficha.webp) | ![Conversa pela grade, com a fiança, a ligação e a pena](prints/fianca.webp) |

Dá para esperar a porta abrir ou sair antes:

- **Pagar a fiança:** em dinheiro limpo. Começa em R$ 120 e sobe R$ 15 por item apreendido e R$ 60 por passagem na ficha.
- **Fazer uma ligação:** uma por prisão. O advogado do Paulinho cobra 30% a mais, mas aceita dinheiro sujo. A sua mãe paga uma vez só, e conta para o bairro inteiro.
- **Forçar a grade:** com uma chave de fenda na mochila, uma vez por prisão. De noite, a chance é maior. Se der errado, a fiança aumenta e você fica mais 1 minuto.

![O personagem na cela, com a contagem no alto da tela e a delegada em frente à grade](prints/cela.webp)

### A multa

Quando a polícia acha a plantação, ainda tem multa: R$ 300, mais R$ 100 por passagem na ficha. Na hora, levam no máximo metade do seu dinheiro limpo. O resto vira dívida.

| A delegada cobra | A dívida no app do Banco |
| --- | --- |
| ![Delegada explicando a multa: quanto pegou e quanto falta](prints/multa.webp) | ![Banco com a linha vermelha da multa da delegacia](prints/divida.webp) |

Metade de cada pizza vai para a dívida até quitar, depois do aluguel atrasado. Também dá para pagar direto no balcão da delegacia. Enquanto você deve, a suspeita desce na metade da velocidade.

## No balcão da delegacia

![Conversa com a delegada no balcão, com cinco respostas](prints/delegada.webp)

Solto, dá para falar com a delegada Sônia:

- **Ver a ficha:** quantas passagens você tem, o preço da próxima fiança e o quanto a polícia desconfia de você.
- **Pagar a multa:** tudo ou o que você tiver de dinheiro limpo.
- **Limpar a ficha:** tira uma passagem, a partir de R$ 250 de dinheiro limpo.
- **Deixar um lanche para o plantão:** uma vez por dia, e a suspeita desce.
- **Passar um trote:** uma vez por dia, com 60% de chance de mandar os policiais da ronda para longe. Se não colar, a suspeita sobe.

Com coisa ilegal na mochila, ela sente o cheiro, e a suspeita sobe.

### Sumir com as provas

![O personagem mexendo na caixa de provas, com a barra de tempo em cima](prints/provas.webp)

O Paulinho vende o kit some-provas, em Esquemas, por R$ 350. Com ele na mochila, vá até a caixa entre os arquivos da delegacia quando ninguém estiver olhando, como na hora do café da delegada. São 5 segundos parado, e a suspeita desce 35. Se alguém vir, é prisão em flagrante.

## Assalto e armas

![Assaltante de touca e lenço vermelho parando o personagem à noite, com três respostas](prints/assalto.webp)

Depois das 20h, quem anda na rua com pacote ou com R$ 200 ou mais em dinheiro sujo pode ser assaltado. Quando ele anunciar, você pode:

- correr para casa ou para a pizzaria, ou para perto de um policial;
- apertar o número de uma arma da mochila, se ele estiver ao alcance;
- esperar e conversar: entregar tudo, mostrar a arma ou dizer que é do Paulinho 24 Horas, o que só cola para quem tem respeito.

Se der errado, você se machuca e perde os pacotes e parte do dinheiro sujo. Se espantar o assaltante, ganha respeito e o dinheiro que ele deixar cair.

| Arma | Preço | Chance | Alcance | Detalhe |
| --- | --- | --- | --- | --- |
| Estilingue | R$ 25 | 50% | Longe | |
| Taco de beisebol | R$ 80 | 70% | Perto | A polícia não liga |
| Peixeira | R$ 95 | 80% | Perto | Ilegal |
| Spray de pimenta | R$ 90 | 100% | Perto | Ilegal, só um uso |
| Soco inglês | R$ 120 | 85% | Bem perto | Ilegal |
| Três-oitão | R$ 1.500 | 100% | Longe | Ilegal. O tiro é para o alto, mas a suspeita sobe 25 |

As armas ficam no aplicativo do Paulinho, em Armas. Fora de um assalto, elas não fazem nada.

## As missões do Paulinho

![Aba do Paulinho no celular com a missão da Madrinha e quanto da praça é do Marreco](prints/missao.webp)

Conforme você vende, o Paulinho conta a história do bairro em seis missões: o caderninho perdido na praça, a Madrinha, o dedo-duro, a pasta da delegacia, a carga da madrugada e o pudim que fecha a sociedade. Elas pagam em dinheiro sujo e em respeito. A meta mostra o que fazer, e o ponto amarelo do mapa, aonde ir.

## Quem atrapalha

| | |
| --- | --- |
| ![Conversa com o Marreco, de boné branco e corrente, com quatro respostas](prints/rival.webp) | ![Conversa com a Dona Cida, de bobes no cabelo, com a opção de dar um pudim](prints/dona_cida.webp) |

- **Marreco:** vende na praça das 14h às 23h. Quanto mais da praça ele tem, menos pagam pelo seu pacote e mais o comprador demora. Vender bastante tira espaço dele. Dá também para pagar uma trégua, botar medo ou entregar ele para a polícia, o que custa respeito.
- **Dona Cida:** a vizinha que vê tudo. A porta dos fundos aberta e o cheiro das plantas deixam ela curiosa, e curiosa ela vem espiar. Se achar a porta aberta, conta para todo mundo. Um doce, uma boa conversa ou uma vassoura resolvem.
- **Cabo Nunes:** toda sexta ele passa na pizzaria para o cafezinho da semana. Quem paga fica sete dias sem revista e sem visita da polícia. O valor sobe R$ 50 por vez.

## Lavar o dinheiro

![Tela da máquina de lavar, com o valor, quanto sai limpo e quanto o caixa explica](prints/lavar.webp)

O dinheiro sujo vira limpo na máquina de lavar do bunker. Cada lavagem leva 40 segundos e perde 20% do valor: de R$ 100, saem R$ 80. Tudo no jogo se compra com dinheiro limpo, até o que é ilegal. O sujo só serve para suborno, silêncio e o salário do Tonho.

Cada pizza vendida abre espaço no caixa para explicar esse dinheiro. Dá para lavar mais do que isso, mas a suspeita sobe 1 a cada R$ 5 que passarem.

## Subornar um policial

![Conversa com um policial, com três valores e a chance de cada um](prints/suborno.webp)

Chegue perto de qualquer policial que estiver andando e aperte E para oferecer dinheiro sujo.

| Oferta | Chance de aceitar | Se aceitar |
| --- | --- | --- |
| R$ 50 | 45% | A suspeita desce 10 |
| R$ 100 | 65% | A suspeita desce 20 |
| R$ 200 | 85% | A suspeita desce 35 |

Se ele recusar, você fica com o dinheiro, mas a suspeita sobe 12. Quanto maior a suspeita, menor a chance de ele aceitar.

## A batida

Com a suspeita na metade, um policial entra para olhar. Com a barra cheia, vem a batida, e há três finais:

| O que você fez | O que acontece |
| --- | --- |
| Pagou R$ 200 de dinheiro sujo a um policial | Eles vão embora, e a suspeita cai pela metade |
| Trancou os fundos com um cadeado | Levam o que for ilegal na mochila e lacram a pizzaria por 4 horas do jogo |
| Nada | Acham a plantação. Levam as plantas, a mercadoria e metade do dinheiro sujo, lacram a pizzaria e você vai preso, com multa e fiança de R$ 400 ou mais |

O jogo não acaba: você sai da cela e recomeça a plantação. Cada passagem na ficha deixa a próxima multa e a próxima fiança mais caras.

## Crescer

No celular, o aplicativo Obras melhora a pizzaria e o bunker. Cada nível custa mais que o anterior, sempre em dinheiro limpo.

| Obra | O que faz | A partir de |
| --- | --- | --- |
| Forno turbo | Assa mais rápido e demora mais para queimar | R$ 350 |
| Receita da casa | Aumenta o preço da pizza | R$ 450 |
| Propaganda | Traz mais clientes | R$ 320 |
| Contador amigo | Cada pizza explica mais dinheiro na lavagem | R$ 550 |
| Irrigação | A terra fica molhada por mais tempo | R$ 400 |
| Luz de cultivo | As plantas crescem mais rápido | R$ 550 |
| Lavadora maior | Lava mais dinheiro de cada vez | R$ 480 |

### Aumentar o espaço

Estas obras mudam o mapa de verdade e têm limite:

| Obra | O que faz | A partir de |
| --- | --- | --- |
| Mesa na varanda | Põe mais uma mesa no gramado, até 3 | R$ 950 |
| Salão maior | Compra a casa do vizinho e derruba a parede, em 3 etapas de 2 mesas | R$ 1.900 |
| Cozinha maior | Abre uma sala nova atrás da cozinha | R$ 1.400 |
| Segundo forno | Assa duas pizzas ao mesmo tempo. Precisa da cozinha maior | R$ 1.300 |
| Segunda geladeira | Cada pizza sai com uma bebida, por mais R$ 5. Precisa da cozinha maior | R$ 950 |
| Bunker maior | Cava para o lado, em 2 etapas de 4 canteiros | R$ 1.500 |

![O salão no tamanho máximo, com oito mesas](prints/ampliada.webp)

| Cozinha com dois fornos | Bunker maior | Obras de espaço |
| --- | --- | --- |
| ![Cozinha nova com o segundo forno e a segunda geladeira](prints/cozinha.webp) | ![Bunker com dezesseis lugares e dois tanques](prints/bunker_maior.webp) | ![Celular com a lista de obras de espaço](prints/espaco.webp) |

![A varanda pronta à noite, com três mesas e varal de luzes](prints/varanda.webp)

| Metas | Obras |
| --- | --- |
| ![Comanda com a meta atual e a lista das metas já cumpridas](prints/metas.webp) | ![Lista de obras com preço e nível](prints/obras.webp) |

## O quarteirão

| Rua | Delegacia |
| --- | --- |
| ![Rua em frente à pizzaria](prints/rua.webp) | ![Delegacia com uma cela aberta](prints/delegacia.webp) |
| **Pizzaria à noite** | **Praça** |
| ![A rua da pizzaria à noite, com os postes acesos](prints/noite.webp) | ![Praça com fonte](prints/praca.webp) |

Um dia no jogo dura 20 minutos.

### Mercadinho, chuva e festas

| | |
| --- | --- |
| ![Prateleira do mercadinho com os preços](prints/mercadinho.webp) | ![A rua da pizzaria na chuva](prints/chuva.webp) |
| ![Barracas da feira na praça](prints/feira.webp) | ![Festa junina na praça à noite, com bandeirinhas e fogueira](prints/festa.webp) |

- **Mercadinho:** fica do lado da delegacia, das 7h às 21h, e é 30% mais barato que o Feirão. O que você compra vai na hora.
- **Chuva:** de dentro da pizzaria, dá para ver ela caindo lá fora. Menos gente e menos ladrão na rua, e a polícia só enxerga metade. É a melhor hora para uma entrega.
- **Feira:** todo domingo, das 7h às 14h, com tudo pela metade do preço.
- **Jogo do Brasil:** a pizzaria enche antes, e durante o jogo a polícia não olha para a rua.
- **Festa junina:** o pacote sai 20% mais caro.

O Grupo da Família avisa na véspera. Quem trata bem os vizinhos na rua também ouve boatos: o que a Dona Cida anda dizendo, quanto da praça é do Marreco e quando vai chover.

### A casa

| | |
| --- | --- |
| ![A casa bagunçada do começo, com caixas, roupa suja e goteira](prints/casa.webp) | ![A mesma casa depois da faxina e da reforma, com tapetes, quadros e aquário](prints/casa_nova.webp) |

A casa começa uma zona: caixa de pizza velha, roupa suja, lata e goteira. Dá para catar canto por canto ou varrer tudo com uma vassoura, e embaixo da bagunça tem coisa perdida. Dormir na casa suja descansa menos.

Depois da faxina, o aplicativo Obras libera três níveis de reforma. Casa arrumada recupera mais vida durante o sono, e o bairro desconfia menos: a suspeita cai mais rápido.

### Para que serve cada coisa

![Bola na rua: os vizinhos e um policial entram na pelada](prints/pelada.webp)

| Coisa | Para que serve |
| --- | --- |
| Radinho | Pega a frequência da polícia: os policiais aparecem no mapa até a pilha acabar |
| Bola | Na rua, uma vez por dia, junta os vizinhos e distrai a polícia por um minuto |
| Bigode falso | A polícia demora mais a reconhecer você |
| Chave de fenda | Conserta e faz a revisão do forno, da bicicleta e da máquina de lavar. Na caixa de luz do bunker, faz um gato: a conta some, mas a companhia pode descobrir |
| Fita isolante | Segura a luz do bunker ou da pizzaria por um bom tempo |
| Vassoura | Varre a casa toda e espanta a Dona Cida |
| Chinelo | Mata a praga das plantas |
| Pé de cabra | Abre a gaveta certa em uma das missões do Paulinho |
| Camisa amarela | No dia do jogo do Brasil, aumenta a popularidade |
| Nota de três reais | No mercadinho, uma por dia: ou vem troco em dinheiro limpo, ou a suspeita sobe |
| Relógio do Paraguai | Na rua, perto de alguém: ou a pessoa compra, ou a suspeita sobe |
| Gatonet | Na TV da pizzaria, os clientes esperam mais pela pizza |

### O que cada vizinho faz

Parando um morador na calçada, dá para fazer uma coisa que só existe com ele, uma vez por dia. O Tião conta onde está a polícia, a Val muda o seu cabelo, o Seu Jorge joga dominó.

### Banheiro

![O banheiro da sala dos fundos da pizzaria](prints/banheiro.webp)

Dá para usar o vaso em casa, na pizzaria e nas celas. Quem estava apertado sai aliviado e anda mais depressa por um tempo.

### Sono

A lua no canto da tela mostra a energia. Quem levanta às 9h aguenta até umas 5h da manhã.

| Situação | O que acontece |
| --- | --- |
| Dormir de noite, na cama de casa | Pula para as 9h, com a energia cheia |
| Cochilar de dia, com sono | Passa 4 horas do jogo e recupera metade |
| Tomar um cafezinho | Ganha 20 de energia |
| Energia abaixo de 25 | Você anda mais devagar, e os olhos vão fechando |
| Energia em 0 | Você apaga e acorda em casa, às 11h, machucado. Se foi na rua, levam os pacotes |

Virar a noite compensa às vezes: depois da meia-noite, as encomendas do Paulinho pagam 60% a mais.

## A geladeira

![Geladeira quase vazia, com banana, um pedaço de pizza e leite estragado](prints/geladeira.webp)

No começo, a de casa está quase vazia, com um leite que já venceu. Dá para comer na hora ou levar na mochila e usar depois.

## Celular

Pelo celular você conversa, compra e vê o dinheiro. Cada aplicativo imita uma coisa do bairro: o Feirão é um encarte de mercado, Obras é uma planta de engenheiro, e Metas é uma comanda. Nas lojas, cada produto é uma linha com o nome, o efeito, quanto você já tem e o preço. No Zipzop dá para responder, e o que você diz para a vizinha muda a suspeita. O banco mostra o extrato, mas o dinheiro sujo não aparece nele.

| Início | Zipzop | Banco |
| --- | --- | --- |
| ![Tela inicial do celular, com oito aplicativos, o dinheiro e o aluguel](prints/celular.webp) | ![Conversa com o Paulinho 24 Horas e duas respostas para escolher](prints/conversa.webp) | ![Saldo, dinheiro sujo e extrato](prints/banco.webp) |

### O caminhão do Feirão

![Caminhão do Feirão na frente da pizzaria, com as compras esperando](prints/caminhao.webp)

O que você compra no Feirão não chega na hora. Cerca de uma hora do jogo depois, um caminhão para na frente da pizzaria, e você busca as compras com E. Se ninguém for, ele volta no outro dia. Ferramenta e arma, só se compra outra depois de gastar a que você tem.

## Itens, mochila e baú

São 78 itens: comidas, ingredientes, sementes, ferramentas, coisas ilegais e armas.

![Mochila grande aberta, com doze lugares e os seis das teclas embaixo](prints/mochila.webp)

Você começa com seis espaços, nas teclas de 1 a 6. A mochila grande, no Feirão, em Coisas, custa R$ 380 e dá mais 12 lugares: aperte F para abrir. O que está nela conta como carregado, então a polícia também olha.

Para guardar, tem o baú de casa, a despensa da cozinha e, no bunker, a estante, o baú de sementes e um baú seu, bom para as armas. Todos aumentam: abra e aperte Q duas vezes. Cada aumento dá 6 lugares, por R$ 150, R$ 400 e R$ 900.

![O bunker, com o baú do jogador ao lado da estante](prints/bau_bunker.webp)

| Baú | Loja do celular |
| --- | --- |
| ![Baú aberto com vários itens](prints/bau.webp) | ![Aplicativo Feirão, com comidas à venda](prints/loja.webp) |

## Como jogar

1. Baixe a [Godot 4.8](https://godotengine.org/download), versão padrão (não a .NET).
2. Na tela inicial da Godot, clique em **Importar** e escolha o arquivo `project.godot` desta pasta.
3. Aperte **F5** e escolha **Novo jogo**.

| Tecla | Ação |
| --- | --- |
| WASD ou setas | Andar |
| E | Usar o que está perto, subir e descer da bicicleta, escolher nos menus |
| Q | Levar o item da geladeira na mochila, aumentar o baú, trocar de aba no celular, excluir um jogo salvo |
| C | Abrir e guardar o celular |
| F | Abrir e fechar a mochila grande |
| 1 a 6 | Usar o item da mochila, inclusive as armas |
| H | Esconder e mostrar as dicas |
| P | Pular o tutorial (duas vezes) |
| M | Ligar e desligar o som |
| F11 | Ligar e desligar a tela cheia |
| Esc | Voltar ou fechar o menu. Sem menu aberto, para o jogo: salvar, opções e sair |
| F9 | Ganhar dinheiro para testar (só ao rodar pela Godot) |

O jogo tem músicas diferentes para o dia, a noite, o bunker e a batida. O volume da música e dos efeitos muda em **Opções**, na tela inicial:

![Tela de opções, com o volume da música e dos efeitos](prints/opcoes.webp)

Para trocar um som, ponha em `audio/` um arquivo `.ogg` ou `.mp3` com o mesmo nome.

Os números do canto mostram a vida, a fome, a energia, o dinheiro limpo (verde) e o dinheiro sujo (roxo).

## Pastas

| Pasta | O que tem nela |
| --- | --- |
| `cenas/` | Bairro, bunker, pessoas, jogador e portas |
| `scripts/` | Código em GDScript |
| `arte/` | Sprites e tileset |
| `audio/` | Músicas e efeitos sonoros |
| `prints/` | Imagens deste README |
| `ferramentas/` | Scripts que geram a arte e o mapa, testam o jogo e tiram os prints |
