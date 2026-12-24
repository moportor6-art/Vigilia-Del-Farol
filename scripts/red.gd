extends Node
## 2.1 Salas para dos. Por wifi (la sala se anuncia sola) o por código, con un servidor pequeño que solo pasa mensajes.
const Espejo := preload("res://scripts/espejo.gd")
const PUERTO := 24777
const ANUNCIO := 24778
const LETRAS := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
signal cambia(texto: String)
signal salas
var main
var modo := ""               # "", "abre", "busca", "une"
var manda := false           # soy quien lleva la partida
var ws: WebSocketPeer
var srv: TCPServer
var udp: PacketPeerUDP
var codigo := ""
var lista := {}              # ip -> [nombre, zona, versión, hora]
var esp = null               # espejo de la partida en marcha
var otro := {}               # personaje de la otra
var estado := ""
var url := ""
var lista_ya := false        # la otra ya ha cargado
var _pa := false
var ret := 0.0               # segundos de espera por la carta de la otra
var enviado := 0
var carta := []
var _an := 0.0
var _mv := 0.0
var _uso := 0.0
var _hola := false
var _espera := 0.0
var _vivo := 0.0
var _http: HTTPRequest

func _init() -> void: process_mode = Node.PROCESS_MODE_ALWAYS

func _ready() -> void:
	_http = HTTPRequest.new(); add_child(_http); _http.timeout = 8.0
	_http.request_completed.connect(func(_r: int, c: int, _h, b: PackedByteArray):
		var t := b.get_string_from_utf8().strip_edges()
		if c == 200 and (t.begins_with("wss://") or t.begins_with("ws://")): url = t; salas.emit())
	var f := FileAccess.get_file_as_string("res://actualizador_url.txt").strip_edges()
	if f.begins_with("http") and not OS.has_environment("SOLO"): _http.request(f + "servidor.txt")

func _di(t: String) -> void: estado = t; cambia.emit(t)
func version() -> String: return str(Updater.current_version())
func activa() -> bool: return esp != null
func ip() -> String:
	var l: Array = Array(IP.get_local_addresses()).filter(func(q): return q.count(".") == 3 and (q.begins_with("192.168.") or q.begins_with("10.") or q.begins_with("172.")))
	l.sort_custom(func(a, b): return a.begins_with("192.168.") and not b.begins_with("192.168."))
	return l[0] if not l.is_empty() else "127.0.0.1"

func corta() -> void:
	if ws != null: ws.close()
	if srv != null: srv.stop()
	if udp != null: udp.close()
	ws = null; srv = null; udp = null; modo = ""; codigo = ""; _hola = false; carta = []; otro = {}; manda = false; _espera = 0.0; lista_ya = false; _pa = false
	if esp != null and main.sfx.reg == esp: main.sfx.reg = null
	esp = null

func _nuevo() -> WebSocketPeer:
	var w := WebSocketPeer.new()
	w.inbound_buffer_size = 1 << 21; w.outbound_buffer_size = 1 << 21; w.max_queued_packets = 4096
	return w

# ---------- Abrir y entrar ----------
func abre_wifi() -> void:
	corta(); manda = true; modo = "abre"
	srv = TCPServer.new()
	if srv.listen(PUERTO) != OK: corta(); _di("No se pudo abrir la sala: el puerto está ocupado"); return
	udp = PacketPeerUDP.new(); udp.set_broadcast_enabled(true)
	_di("Sala %s abierta. Espera a que entre" % ip().get_slice(".", 3))
func busca() -> void:
	if modo != "": return
	modo = "busca"; lista.clear(); udp = PacketPeerUDP.new()
	if udp.bind(ANUNCIO) != OK: udp = null
func entra_wifi(donde: String) -> void:
	corta(); modo = "une"
	if donde.is_valid_int(): donde = ip().get_slice(".", 0) + "." + ip().get_slice(".", 1) + "." + ip().get_slice(".", 2) + "." + donde
	ws = _nuevo(); _espera = 8.0
	if ws.connect_to_url("ws://%s:%d" % [donde, PUERTO]) != OK: corta(); _di("No se pudo entrar"); return
	_di("Entrando en la sala")
func abre_codigo() -> void:
	corta(); manda = true; modo = "abre"; ws = _nuevo(); _espera = 70.0
	if ws.connect_to_url(url) != OK: corta(); _di("El servidor no contesta"); return
	_di("Pidiendo un código. La primera vez el servidor tarda hasta un minuto en despertar")
func entra_codigo(c: String) -> void:
	c = c.strip_edges().to_upper()
	if c.length() != 5: _di("El código tiene cinco letras"); return
	corta(); modo = "une"; codigo = c; ws = _nuevo(); _espera = 70.0
	if ws.connect_to_url(url) != OK: corta(); _di("El servidor no contesta"); return
	_di("Buscando la sala %s" % c)

func dice(x: Array) -> void:
	if ws != null and ws.get_ready_state() == WebSocketPeer.STATE_OPEN: ws.send(var_to_bytes(x))
func foto(b: PackedByteArray) -> void:
	if ws == null or ws.get_ready_state() != WebSocketPeer.STATE_OPEN: return
	var c := b.compress(FileAccess.COMPRESSION_ZSTD); var p := PackedByteArray(); p.resize(4); p.encode_u32(0, b.size())
	enviado += p.size() + c.size(); ws.send(var_to_bytes(["F", p + c]))
func atasco() -> bool: return not lista_ya or ws == null or ws.get_current_outbound_buffered_amount() > 120000

func _process(d: float) -> void:
	if modo == "busca":
		while udp != null and udp.get_available_packet_count() > 0:
			var q = JSON.parse_string(udp.get_packet().get_string_from_utf8()); var de := udp.get_packet_ip()
			if q is Dictionary and q.get("j") == "vigilia":
				var nu: bool = not lista.has(de)
				lista[de] = [str(q.get("n", "")).left(16), str(q.get("z", "")).left(30), str(q.get("v", "")).left(8), Time.get_ticks_msec()]
				if nu: salas.emit()
		for k: String in lista.keys(): if Time.get_ticks_msec() - lista[k][3] > 5000: lista.erase(k); salas.emit()
		return
	if srv != null and ws == null:
		_an -= d
		if _an <= 0.0:
			_an = 1.0
			var a := JSON.stringify({"j": "vigilia", "n": Data.pj(main.datos)["nombre"], "z": Zonas.Z[main.datos["zona"]]["n"], "v": version()}).to_utf8_buffer()
			for de: String in ["255.255.255.255", ip().get_slice(".", 0) + "." + ip().get_slice(".", 1) + "." + ip().get_slice(".", 2) + ".255"]:
				udp.set_dest_address(de, ANUNCIO); udp.put_packet(a)
		if srv.is_connection_available():
			ws = _nuevo(); ws.accept_stream(srv.take_connection()); _espera = 8.0
	if ws == null: return
	ws.poll()
	var e := ws.get_ready_state()
	if _espera > 0.0:
		_espera -= d
		if _espera <= 0.0 and e != WebSocketPeer.STATE_OPEN: _fuera("No contesta nadie"); return
	if e == WebSocketPeer.STATE_CLOSED: _fuera("Se cortó la conexión"); return
	if e != WebSocketPeer.STATE_OPEN: return
	if not _hola:
		_hola = true; _vivo = 0.0
		if srv != null: pass
		elif codigo != "" and not manda: ws.send_text(JSON.stringify({"entra": codigo}))
		elif manda: ws.send_text(JSON.stringify({"crea": 1}))
		if not manda and codigo == "": _presenta()
	while ws != null and ws.get_available_packet_count() > 0:
		var b := ws.get_packet(); _vivo = 0.0
		if ws.was_string_packet(): _servidor(JSON.parse_string(b.get_string_from_utf8()))
		else:
			var x = bytes_to_var(b)
			if x is Array and not x.is_empty(): _llega(x)
	if esp == null: return
	_vivo += d
	if _vivo > 12.0: _fuera("La otra parte no contesta"); return
	_an -= d
	if _an <= 0.0: _an = 1.0; dice(["."])
	if manda:
		var pa: bool = get_tree().paused
		if not carta.is_empty():
			ret -= d
			if ret <= 0.0: _llega(["elige", carta[0]])
		if pa != _pa:
			_pa = pa
			if carta.is_empty(): dice(["quieta", "%s está eligiendo" % Data.pj(main.datos)["nombre"] if main.game.eligiendo else "En pausa"] if pa else ["sigue"])
	else:
		_mv -= d
		if _mv <= 0.0 and is_instance_valid(main.game): _mv = 1.0 / 25.0; dice(["v", Vector2.ZERO if get_tree().paused else main.game.mover, main.game.corre])

func _presenta() -> void: dice(["hola", version(), limpio(Data.pj(main.datos)), {Data.pj(main.datos)["clase"]: main.datos.get("maes", {}).get(Data.pj(main.datos)["clase"], {})}, main.datos.get("tec", {})])

func _servidor(q) -> void:
	if not q is Dictionary: return
	if q.has("sala"): codigo = str(q["sala"]); _espera = 0.0; _di("Código: %s. Díselo a quien vaya a entrar" % codigo)
	elif q.has("listo") and not manda: _presenta()
	elif q.has("error"): _fuera(str(q["error"]).left(80))
	elif q.has("fuera"): _fuera("La otra parte se ha ido")

func _fuera(t: String) -> void:
	var g = main.game; var ha: bool = esp != null; var yo := manda
	corta(); _di(t)
	if not ha or not is_instance_valid(g): return
	if yo:
		if g.duo != null:
			if g.duo.dentro: g.duo.cambia()
			for k: String in ["hero", "luz", "halo"]: g.duo.B[k].queue_free()
			for e in g.en: e.qui = 0
			g.duo = null
		if g.eligiendo and main.hud.esperando: g.eligiendo = false
		if main.hud.esperando: main.hud.fin_espera()
		if g.hp <= 0.0 and not g.acabado: g._acabar(false)
		g.suceso.emit(t, "La noche sigue contigo sola")
	elif not g.acabado:
		get_tree().paused = false; g.acabado = true; g.suceso.emit(t, "Lo ganado hasta aquí es tuyo"); main.hud.ver_fin(false)

# ---------- Mensajes ----------
func _llega(x: Array) -> void:
	var g = main.game
	match x[0]:
		"hola":
			if not manda or esp != null or x.size() < 4: return
			if str(x[1]) != version(): dice(["no", "Tenéis versiones distintas: %s y %s. Actualizad las dos" % [version(), str(x[1]).left(8)]]); _di("Quien quiere entrar tiene otra versión"); return
			var p = limpio(x[2])
			if p.is_empty(): dice(["no", "Ese personaje no se puede leer"]); return
			p["maes"] = maestria(x[3], p["clase"]); p["tec"] = tecnicas(x[4] if x.size() > 4 else null, p["clase"])
			otro = p; main.jugar_red.call_deferred(self)
		"no": _fuera(str(x[1]).left(120))
		"empieza":
			if manda or not x[1] is Dictionary: return
			var q: Dictionary = x[1]
			if not Zonas.Z.has(q.get("zona")) or not q.get("modo") in ["noche", "sinfin", "jefes", "calma"]: return
			otro = limpio(q["pj"]); main.entra_red.call_deferred(self, q)
		"lista": lista_ya = true
		"F":
			if manda or esp == null or not x[1] is PackedByteArray or x[1].size() < 5: return
			var t: int = mini(x[1].decode_u32(0), 1 << 24)
			esp.pon(x[1].slice(4).decompress(t, FileAccess.COMPRESSION_ZSTD))
		"v": if manda and esp != null and is_instance_valid(g) and g.duo != null and x[1] is Vector2 and x[1].is_finite():
				g.duo.B["mover"] = x[1].limit_length(1.0) if g.duo.en_pie(1) else Vector2.ZERO
				g.duo.B["corre"] = bool(x[2]) and g.duo.B["esq"] <= 0.0 and g.duo.B["agu"] > (2.0 if g.duo.B["corre"] else 15.0) and x[1].length() > 0.15
		"k": if manda and esp != null and is_instance_valid(g) and g.duo != null and not get_tree().paused: g.duo.boton(str(x[1]), bool(x[2]))
		"cartas": if not manda and esp != null and x[1] is Array: carta = x[1]; main.hud.cartas_red(x[1].filter(func(q): return Data.MEJORAS.has(q)))
		"elige", "baraja", "salta", "destierra": if manda and esp != null and not carta.is_empty(): _elige(x)
		"quieta": if not manda and esp != null: main.hud.espera(str(x[1]).left(60))
		"sigue": if not manda and esp != null: main.hud.fin_espera()
		"fin":
			if manda or esp == null: return
			g.acabado = true; g.hp = maxf(g.hp, 1.0) if x[1] else 0.0
			get_tree().paused = false; g.fin.emit(bool(x[1])); corta()

## Le tocan cartas a la otra: aquí se para todo hasta que elija
func pide_carta() -> void:
	var g = main.game; var o := [[]]
	g.duo.con(1, func(): o[0] = g.opciones(); if o[0].is_empty(): g.curar(20.0))
	if o[0].is_empty(): return
	carta = o[0]; ret = 30.0; g.eligiendo = true
	dice(["cartas", carta]); main.hud.espera("%s está eligiendo mejora" % g.duo.nombre)

func _elige(x: Array) -> void:
	var g = main.game
	match x[0]:
		"elige":
			if not x[1] in carta: return
			g.duo.con(1, func(): g.elegir(x[1]))
		"baraja":
			if g.duo.B["barajas"] <= 0: return
			g.duo.con(1, func(): carta = g.baraja(carta))
			dice(["cartas", carta]); return
		"destierra":
			if g.duo.B["destierros"] <= 0 or not x[1] in carta: return
			g.duo.con(1, func():
				g.destierra(x[1]); var l := []
				for q: String in carta.filter(func(y): return y != x[1]) + g.opciones(carta): if not q in l and l.size() < 3: l.append(q)
				carta = l)
			dice(["cartas", carta]); return
		"salta":
			if g.duo.B["saltos"] <= 0: return
			g.duo.con(1, func(): g.salta_mejora())
	carta = []; g.eligiendo = false; main.hud.fin_espera(); dice(["sigue"])

## Lo que llega de fuera se mira pieza a pieza: nada raro entra en la partida
static func _ent(v, a: int, b: int) -> int: return clampi(int(v), a, b) if v is int or v is float and is_finite(v) else a
static func limpio(p) -> Dictionary:
	if not p is Dictionary or not p.get("clase") is String or not Clases.C.has(p["clase"]) or not p.get("asp") is Dictionary or not p.get("equipo") is Dictionary: return {}
	var o: Dictionary = Clases.nuevo(p["clase"], p["nombre"].left(16) if p.get("nombre") is String else "Dos"); var a: Dictionary = o["asp"]; var b: Dictionary = p["asp"]
	a["cab"] = _ent(b.get("cab"), 0, 5); a["cuerpo"] = _ent(b.get("cuerpo"), 0, 1); a["voz"] = _ent(b.get("voz"), 0, 3); a["pose"] = _ent(b.get("pose"), 0, 8)
	if b.get("alto") is float: a["alto"] = clampf(b["alto"], 0.8, 1.25) if is_finite(b["alto"]) else 1.0
	a["armadura"] = b.get("armadura") is bool and b["armadura"]
	for k: String in ["piel", "pelo", "ojos", "llama"]: if b.get(k) is String and Color.html_is_valid(b[k]): a[k] = b[k]
	for q: Array in [["pelo_f", Piezas.PELO], ["barba", Piezas.BARBA], ["acc", Piezas.ACC]]: if b.get(q[0]) is String and (b[q[0]] == "" or b[q[0]] in q[1]): a[q[0]] = b[q[0]]
	var ojos: Array = Piezas.OJOS.get("%d%d" % [a["cab"], a["cuerpo"]], [])
	if b.get("ojo") is String and b["ojo"] in ojos: a["ojo"] = b["ojo"]
	elif not ojos.is_empty(): a["ojo"] = ojos[0]
	if b.get("farol") is String and Clases.FAROLES.has(b["farol"]): a["farol"] = b["farol"]
	if b.get("ala") is String and Clases.ALAS.has(b["ala"]): a["ala"] = b["ala"]
	if b.get("ropa") is Dictionary:
		for h: String in a["ropa"]: if b["ropa"].get(h) is String and (b["ropa"][h] == "" and h in Pjs.PUEDE_NADA or b["ropa"][h] in Pjs.LISTA.get(h, [])): a["ropa"][h] = b["ropa"][h]
	if b.get("tintes") is Dictionary:
		a["tintes"] = {}
		for h in b["tintes"]: if h is String and Pjs.LISTA.has(h) and b["tintes"][h] is String and Color.html_is_valid(b["tintes"][h]): a["tintes"][h] = b["tintes"][h]
	for h: String in o["equipo"]:
		var it = p["equipo"].get(h)
		if not it is Dictionary:
			if h.begins_with("art"): o["equipo"][h] = null
			continue
		if not it.get("b") is String or not Items.BASES.has(it["b"]) or Items.BASES[it["b"]]["t"] != ("art" if h.begins_with("art") else h): continue
		var q: Dictionary = Items.crear(it["b"], _ent(it.get("r"), 0, 3), _ent(it.get("p"), 1, 40)); q.erase("s"); q["id"] = _ent(it.get("id"), 0, 1 << 40)
		if it.get("u") is String and Items.Arsenal.UNICOS.has(it["u"]): q["u"] = it["u"]
		if it.get("s") is String and Items.Arsenal.CONJ.has(it["s"]): q["s"] = it["s"]
		if it.get("e") is Dictionary:
			for k in it["e"]: if k is String and Items.ENC.has(k): q["e"][k] = _ent(it["e"][k], 0, 6)
		o["equipo"][h] = q
	return o
static func tecnicas(t, cl: String) -> Dictionary:
	var o := {"xp": {}, "c": {}, "r": {}}; var Te = load("res://scripts/tecnicas.gd")
	if t is Dictionary:
		for k: String in ["c", "r"]:
			if t.get(k) is Dictionary: for f: String in Te.FAM: if t[k].get(cl + "." + f) is String and Te.T.has(t[k][cl + "." + f]): o[k][cl + "." + f] = t[k][cl + "." + f]
	return o
static func maestria(m, cl: String) -> Dictionary:
	var t := {}
	if m is Dictionary and m.get(cl) is Dictionary and m[cl].get("t") is Dictionary:
		for k in m[cl]["t"]: if k is String and t.size() < 40: t[k] = _ent(m[cl]["t"][k], 0, 5)
	return {cl: {"xp": 0, "t": t}}
