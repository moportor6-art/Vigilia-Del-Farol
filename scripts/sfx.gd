class_name Sfx
extends Node
## Sonidos con voces limitadas para que 300 criaturas no saturen
var voces: Array[AudioStreamPlayer] = []
var cache := {}
var ult := {}
var i := 0
var actual := ""
var on := true
var mus: AudioStreamPlayer
## Grabados, de Veloren (tools/sonidos.py): nombre y cuántos hay
const S := [["trueno", 3], ["laud", 12], ["flauta", 12], ["tambor", 8], ["llama", 1], ["pira", 1], ["carga_f", 1], ["soplo", 1], ["bomba", 1], ["embate_f", 1], ["aura", 1], ["sismo", 2], ["escudo", 1], ["tajo_l", 1], ["aturde", 3], ["aire", 3], ["chapuzon", 1], ["aullido", 2], ["gemido", 2], ["ogro", 2], ["cabra", 1], ["leon", 1]]
## Definitiva de cada clase
const ULTI := {"vigia": ["llama", "fulgor"], "lenador": ["ogro", "embate"], "cazadora": ["aura", "disparo"], "farolero": ["pira", "bomba"], "sombra": ["soplo", "esquiva"], "campanera": ["sismo", "campana"], "boticaria": ["aura", "tisana"], "raizal": ["aura", "sismo"], "guardian": ["escudo", "sismo"], "escarcha": ["aturde", "fulgor"], "lancera": ["tajo_l", "embate_f"], "ballestero": ["carga_f", "bloqueo"]}
func ulti(cl: String) -> void:
	for n: String in ULTI.get(cl, ["fulgor"]): play(n, 0.05); voces[(i + voces.size() - 1) % voces.size()].volume_db += 3.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for k in 14:
		var p := AudioStreamPlayer.new()
		add_child(p)
		voces.append(p)
	for n: String in ["tajo", "golpe", "muerte", "ascua", "disparo", "campana", "nivel", "herida", "esquiva", "fulgor", "tisana", "jefe", "boton", "estallido"]:
		cache[n] = load("res://audio/%s.ogg" % n)
	for q: Array in [["tajo", 3], ["golpe", 4], ["disparo", 4, "flecha"], ["estallido", 1], ["esquiva", 2], ["pisoton", 2], ["trol", 2], ["reptil", 2], ["vibora", 2], ["seta", 1], ["ave", 1], ["fiera", 3], ["tragona", 1], ["antilope", 2], ["yak", 1], ["corte", 3], ["pesado", 1], ["fuego", 2], ["cetro", 1], ["embate", 1], ["bloqueo", 3], ["tierra", 3], ["nieve", 3], ["piedra", 3], ["agua", 3], ["voz", 1]]:
		var l := []
		for k in q[1]: l.append(load("res://audio/v_%s_%d.ogg" % [q[2] if q.size() > 2 else q[0], k + 1]))
		cache[q[0]] = l
	for q: Array in S:
		var l := []
		for k in q[1]: l.append(load("res://audio/s_%s_%d.ogg" % [q[0], k + 1]) if q[1] > 1 else load("res://audio/s_%s.ogg" % q[0]))
		cache[q[0]] = l
	mus = AudioStreamPlayer.new()
	mus.volume_db = -9.0
	add_child(mus)
	pista("musica")

## Cambia de canción (musica = menú, propia; m_* = de Veloren, ver CREDITOS.md)
## Volúmenes de Ajustes
func volumen() -> void:
	var a := Data.aj
	on = a["v_gen"] * a["v_efe"] > 0.001
	mus.volume_db = -7.0 + linear_to_db(maxf(0.0001, a["v_gen"] * a["v_mus"]))
	if cli != null: cli.volume_db = -13.0 + linear_to_db(maxf(0.0001, a["v_gen"] * a["v_amb"]))
	if amb != null: amb.volume_db = -15.0 + linear_to_db(maxf(0.0001, a["v_gen"] * a["v_amb"]))

func pista(n: String) -> void:
	if n == actual: return
	actual = n
	if reg != null: reg.apunta(["m", n])
	var sonaba := mus.playing
	var s: AudioStreamOggVorbis = load("res://audio/%s.ogg" % n)
	s.loop = true
	mus.stream = s
	if sonaba: mus.play()

var reg = null               # cooperativo por red
func play(n: String, sep := 0.03) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now - float(ult.get(n, -9.0)) < sep:
		return
	ult[n] = now
	if reg != null and n != "boton": reg.apunta(["s", n])
	if not on: return
	var p := voces[i]
	i = (i + 1) % voces.size()
	p.stream = cache[n].pick_random() if cache[n] is Array else cache[n]
	p.volume_db = -14.0 if n in ["tierra", "nieve", "piedra", "agua", "golpe", "ascua", "muerte", "tajo", "disparo", "corte", "pesado", "fuego", "cetro"] else -7.0
	p.volume_db += linear_to_db(maxf(0.0001, Data.aj["v_gen"] * Data.aj["v_efe"]))
	p.pitch_scale = randf_range(0.92, 1.08)
	p.play()

## Quejido del personaje, con el tono elegido
func grito(tono: int) -> void:
	if not on: return
	play("voz", 0.5)
	voces[(i + voces.size() - 1) % voces.size()].pitch_scale = [0.82, 1.0, 1.28, 1.5][tono] * randf_range(0.96, 1.04)

func voz(n: String, fuerte := false) -> void:
	if n == "" or not on: return
	play(n, 0.4)
	if fuerte: voces[(i + voces.size() - 1) % voces.size()].volume_db += 7.0

var amb: AudioStreamPlayer
func ambiente(z: String) -> void:
	if amb == null:
		amb = AudioStreamPlayer.new()
		add_child(amb)
		volumen()
	amb.stop(); clima("")
	if z == "": return
	var s: AudioStreamOggVorbis = load("res://audio/a_%s.ogg" % Zonas.Z.get(z, {}).get("eco", z))
	s.loop = true
	amb.stream = s
	amb.play()

## Lluvia y viento de fondo, encima del ambiente de la zona
var cli: AudioStreamPlayer
func clima(x: String) -> void:
	var q: String = {"lluvia": "lluvia", "tormenta": "lluvia", "viento": "viento", "nevada": "viento", "polvo": ""}.get(x, "")
	if cli == null: cli = AudioStreamPlayer.new(); add_child(cli)
	if q == "": cli.stop(); return
	var s: AudioStreamOggVorbis = load("res://audio/c_%s.ogg" % q)
	s.loop = true; cli.stream = s
	cli.volume_db = (-20.0 if x == "nevada" else -13.0) + linear_to_db(maxf(0.0001, Data.aj["v_gen"] * Data.aj["v_amb"]))
	cli.play()

func musica(si: bool) -> void:
	if si and not mus.playing: mus.play()
	elif not si: mus.stop()
