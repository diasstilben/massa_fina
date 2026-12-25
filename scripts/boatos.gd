class_name Boatos
## O que se ouve na calçada: quem é bem tratado às vezes conta uma coisa que ajuda.


## Um boato verdadeiro sobre agora, ou vazio se ninguém sabe de nada.
static func um() -> String:
	var lista: Array[String] = []
	if Estado.no_esquema:
		if Estado.curiosidade >= 45.0:
			lista.append("Ó, a Dona Cida anda perguntando dos seus fundos.")
		if Estado.rival > 0.0:
			lista.append("Aquele Marreco já manda em %d%% da praça." % roundi(Estado.rival))
		if Estado.suspeita >= 45.0:
			lista.append("Ouvi a polícia falando da sua pizzaria. Cuidado.")
		if Relogio.dia_da_semana() == "Qui" and Estado.contadores.get("especial", 0) >= Propina.VENDAS:
			lista.append("Amanhã o Cabo Nunes passa recolhendo o cafezinho.")
	var amanha := Calendario.do_dia(Relogio.dia() + 1)
	if amanha:
		lista.append("Amanhã tem %s, viu?" % {"feira": "feira na praça", "jogo": "jogo do Brasil", "festa": "festa junina"}[amanha])
	if Relogio.minutos < Estado.chuva_de and Estado.chuva_de - Relogio.minutos < 360.0:
		lista.append("Meu cabelo armou: hoje ainda chove.")
	return lista.pick_random() if lista else ""
