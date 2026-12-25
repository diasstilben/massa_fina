extends Node
## Toca tudo que se ouve no jogo. Fica disponível no jogo inteiro com o nome Som.
## Para trocar um som, ponha em audio/ um arquivo com o mesmo nome (ogg, mp3 ou wav).

signal mudou_mudo(mudo: bool)

const PASTA := "res://audio/"
const TIPOS_DE_ARQUIVO: Array[String] = [".ogg", ".mp3", ".wav", ".res"]
const MAXIMO := 10
## Quantos efeitos ao mesmo tempo.
const VOZES := 14
## O mesmo efeito duas vezes no mesmo instante só soa mais alto.
const INTERVALO := 0.04
## Volume de cada som, em decibéis. Os que não estão aqui usam VOLUME_COMUM.
const VOLUME_COMUM := -9.0
const VOLUMES := {
	"passo": -22.0, "tique": -20.0, "clique": -16.0, "abrir": -15.0, "fechar": -15.0, "voz": -17.0, "aviso": -14.0, "roupa": -14.0,
	"sirene": -12.0, "telefone": -15.0, "meta": -10.0, "flagrante": -4.0,
	"musica_tema": -13.0, "musica_dia": -19.0, "musica_noite": -18.0, "musica_bunker": -17.0, "musica_tensa": -14.0,
	"laco_fogo": -8.0, "laco_moto": -21.0, "laco_carro": -19.0, "laco_lavadora": -17.0, "laco_passaros": -22.0, "laco_grilos": -26.0, "laco_chuva": -17.0,
}
## Estes mudam um pouco de tom a cada vez, para não cansar.
const VARIAM: Array[String] = ["passo", "comer", "plantar", "regar", "colher", "porta_abre", "porta_fecha"]
const TROCA_DE_MUSICA := 1.2 # segundos
## Até onde se ouve bem, e onde o som some, em pixels.
const PERTO := 150.0
const LONGE := 560.0
## Um som contínuo para se ninguém pedir de novo nesse tempo.
const VALIDADE := 0.12

## Volume escolhido na tela inicial, de 0 a 10.
var volume_da_musica := 7:
	set(valor):
		volume_da_musica = clampi(valor, 0, MAXIMO)
		_acertar_volumes()
var volume_dos_efeitos := 8:
	set(valor):
		volume_dos_efeitos = clampi(valor, 0, MAXIMO)
		_acertar_volumes()
var mudo := false:
	set(valor):
		mudo = valor
		_acertar_volumes()
## Onde ficam guardadas as opções de som. Não é o save do jogo.
var arquivo := "user://opcoes.cfg"
## Quantas vezes cada som tocou.
var tocados: Dictionary[String, int] = {}

var _sons: Dictionary[String, AudioStream] = {}
var _efeitos: Array[AudioStreamPlayer] = []
var _vez := 0
var _ultima_vez: Dictionary[String, float] = {}
var _musica := ""
## As duas se revezam: uma entra enquanto a outra sai.
var _tocadores: Array[AudioStreamPlayer] = []
var _nomes := ["", ""]
var _forcas := [0.0, 0.0]
var _atual := 0
## Cada som contínuo: tocador, forca, alvo, tom e ate quando vale.
var _lacos: Dictionary[String, Dictionary] = {}
var _tempo := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for nome: String in ["Musica", "Efeitos"]:
		if AudioServer.get_bus_index(nome) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, nome)
	for i in VOZES:
		_efeitos.append(_tocador("Efeitos"))
	for i in 2:
		_tocadores.append(_tocador("Musica"))
	ler_opcoes()


func _exit_tree() -> void:
	for tocador: AudioStreamPlayer in find_children("*", "AudioStreamPlayer", true, false):
		tocador.stop()
		tocador.stream = null


func _tocador(canal: String) -> AudioStreamPlayer:
	var tocador := AudioStreamPlayer.new()
	tocador.bus = canal
	add_child(tocador)
	return tocador


## O som com esse nome, ou null.
func som(nome: String) -> AudioStream:
	if not _sons.has(nome):
		for tipo in TIPOS_DE_ARQUIVO:
			if ResourceLoader.exists(PASTA + nome + tipo):
				_sons[nome] = load(PASTA + nome + tipo)
				break
		if not _sons.has(nome):
			push_warning("Sem som: " + nome)
			_sons[nome] = null
		elif nome.begins_with("musica_") or nome.begins_with("laco_"):
			_repetir(_sons[nome])
	return _sons[nome]


func _repetir(qual: AudioStream) -> void:
	# Em wav, o fim da volta vem marcado de ferramentas/guardar_musicas.gd
	if qual is AudioStreamOggVorbis or qual is AudioStreamMP3:
		qual.loop = true


# --- efeitos ---

## Ganho em decibéis, somado ao volume normal dele. Tom 2 é uma oitava acima.
func tocar(nome: String, ganho := 0.0, tom := 1.0) -> void:
	var qual := som(nome)
	if qual == null or _tempo - _ultima_vez.get(nome, -1.0) < INTERVALO:
		return
	_ultima_vez[nome] = _tempo
	tocados[nome] = tocados.get(nome, 0) + 1
	var tocador := _livre()
	tocador.stream = qual
	tocador.volume_db = VOLUMES.get(nome, VOLUME_COMUM) + ganho
	tocador.pitch_scale = tom * (randf_range(0.9, 1.1) if nome in VARIAM else 1.0)
	tocador.play()


## Um que não esteja tocando ou, com todos ocupados, o próximo da fila.
func _livre() -> AudioStreamPlayer:
	for tocador in _efeitos:
		if not tocador.playing:
			return tocador
	_vez = (_vez + 1) % VOZES
	return _efeitos[_vez]


## Quanto mais longe do meio da tela, mais baixo.
func tocar_perto(nome: String, onde: Vector2) -> void:
	var forca := perto(onde)
	if forca > 0.02:
		tocar(nome, linear_to_db(forca))


## 1 do lado de quem joga, 0 onde já não se ouve.
func perto(onde: Vector2) -> float:
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return 0.0
	var distancia := camera.get_screen_center_position().distance_to(onde)
	return pow(1.0 - clampf((distancia - PERTO) / (LONGE - PERTO), 0.0, 1.0), 2.0)


## Som contínuo, como o fogo. Quem usa pede de novo a cada quadro, e ele para sozinho.
func laco(nome: String, forca: float, tom := 1.0) -> void:
	if not _lacos.has(nome):
		if forca <= 0.02:
			return
		_lacos[nome] = {"tocador": _tocador("Efeitos"), "forca": 0.0, "alvo": 0.0, "tom": tom, "ate": 0.0}
		_lacos[nome].tocador.stream = som(nome)
	var dados := _lacos[nome]
	# Dois fornos acesos: vale o que está mais perto
	if dados.ate < _tempo + VALIDADE or forca > dados.alvo:
		dados.alvo = forca
		dados.tom = tom
	dados.ate = _tempo + VALIDADE


func forca_do_laco(nome: String) -> float:
	return _lacos[nome].forca if _lacos.has(nome) else 0.0


# --- música ---

## Troca de música aos poucos. Vazio fica em silêncio.
func musica(nome: String) -> void:
	if nome == _musica:
		return
	_musica = nome
	_atual = 1 - _atual
	# Se ela ainda estava saindo, só volta
	if nome and _nomes[_atual] != nome:
		_nomes[_atual] = nome
		_forcas[_atual] = 0.0
		_tocadores[_atual].stream = som("musica_" + nome)
		_tocadores[_atual].volume_db = -80.0
		_tocadores[_atual].play()


func qual_musica() -> String:
	return _musica


func _physics_process(delta: float) -> void:
	_tempo += delta
	for i in 2:
		var alvo := 1.0 if i == _atual and _musica else 0.0
		_forcas[i] = move_toward(_forcas[i], alvo, delta / TROCA_DE_MUSICA)
		if _forcas[i] > 0.0:
			_tocadores[i].volume_db = VOLUMES["musica_" + _nomes[i]] + linear_to_db(_forcas[i])
		elif _nomes[i] and alvo == 0.0:
			_tocadores[i].stop()
			_nomes[i] = ""
	for nome in _lacos:
		var dados := _lacos[nome]
		if dados.ate < _tempo:
			dados.alvo = 0.0
		dados.forca = move_toward(dados.forca, dados.alvo, delta * 3.0)
		var tocador: AudioStreamPlayer = dados.tocador
		if dados.forca > 0.0:
			tocador.volume_db = VOLUMES[nome] + linear_to_db(dados.forca)
			tocador.pitch_scale = lerpf(tocador.pitch_scale, dados.tom, 0.15)
			if not tocador.playing:
				tocador.play()
		elif tocador.playing:
			tocador.stop()


# --- volume ---

func _acertar_volumes() -> void:
	for canal: Array in [["Musica", volume_da_musica], ["Efeitos", volume_dos_efeitos]]:
		var i := AudioServer.get_bus_index(canal[0])
		if i >= 0:
			AudioServer.set_bus_mute(i, mudo or canal[1] == 0)
			# Ao quadrado, o ouvido sente os passos mais iguais
			AudioServer.set_bus_volume_db(i, linear_to_db(maxf(pow(canal[1] / float(MAXIMO), 2.0), 0.0001)))


func guardar_opcoes() -> void:
	var opcoes := ConfigFile.new()
	opcoes.set_value("som", "musica", volume_da_musica)
	opcoes.set_value("som", "efeitos", volume_dos_efeitos)
	opcoes.set_value("som", "mudo", mudo)
	opcoes.save(arquivo)


func ler_opcoes() -> void:
	var opcoes := ConfigFile.new()
	opcoes.load(arquivo)
	volume_da_musica = opcoes.get_value("som", "musica", volume_da_musica)
	volume_dos_efeitos = opcoes.get_value("som", "efeitos", volume_dos_efeitos)
	mudo = opcoes.get_value("som", "mudo", mudo)


## M liga e desliga o som em qualquer lugar.
func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo() and event.physical_keycode == KEY_M:
		mudo = not mudo
		guardar_opcoes()
		mudou_mudo.emit(mudo)
