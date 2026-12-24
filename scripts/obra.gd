extends Node3D
## 2.2: construcción libre. Un solar de 20 por 20 metros, cubos de medio metro, adornos y seis obras guardadas. Todo abierto desde el principio.
const N := Vector3i(40, 28, 40)
const U := 0.5
const TR := 8
const MAT := [["Tierra", "7a5a3c"], ["Hierba", "6f9a4a"], ["Arena", "dcc48a"], ["Nieve", "e6eef6"], ["Piedra", "84868c"], ["Piedra oscura", "4c5060"], ["Losa", "b0aca4"], ["Ladrillo", "a45540"], ["Teja", "8e3f34"], ["Teja azul", "3f5a9a"],
	["Tabla", "b08654"], ["Viga", "5e4226"], ["Ceniza", "6a5868"], ["Cal", "efe8d8"], ["Adobe", "d2a070"], ["Musgo", "4e6a3c"], ["Hoja", "3f8a48"], ["Hoja de otoño", "d06a30"], ["Paja", "d8b04e"], ["Hielo", "9ad4ee"],
	["Rojo", "c8403c"], ["Naranja", "e08a3a"], ["Amarillo", "eecb4a"], ["Verde", "58b058"], ["Turquesa", "3cb0a8"], ["Azul", "4a78d0"], ["Morado", "8a5ac8"], ["Rosa", "e88ab0"], ["Blanco", "f4f4f2"], ["Gris", "9a9ea8"], ["Negro", "24262e"], ["Oro", "e8b83c"],
	["Vidrio encendido", "ffcf7a", 0.9], ["Llama", "ff8a3a", 1.3], ["Cristal azul", "7ac8ff", 0.9], ["Seta de luz", "8affc0", 0.8]]
const ADO := {"d_fogata": "Fogata", "d_farola": "Farola", "d_faro_calle": "Faro de calle", "d_cofre": "Cofre", "d_barril": "Barril", "d_caja_g": "Caja", "d_tienda": "Tienda", "d_campana": "Campana", "d_estandarte": "Estandarte", "d_pendon": "Pendón", "d_cirios": "Cirios", "d_altar": "Altar", "d_portal": "Portal", "d_estatua": "Estatua", "d_pino1": "Pino", "d_alamo1": "Álamo", "d_sauce1": "Sauce", "d_palma1": "Palmera", "d_ocre1": "Árbol ocre", "d_seco1": "Árbol seco", "d_florroja": "Flor roja", "d_florblanca": "Flor blanca", "d_florlila": "Flor lila", "d_helecho1": "Helecho", "d_junco1": "Juncos", "d_hongo1": "Seta", "d_hongo2": "Seta alta", "d_cacto1": "Cacto", "d_coral1": "Coral", "d_hielo1": "Hielo", "d_gema1": "Gema", "d_gema2": "Gema grande", "d_roca1": "Roca", "d_roca2": "Roca plana", "d_menhir1": "Menhir", "d_tocon1": "Tocón", "x_o_furniture_street_lamp_0": "Farol de pie", "x_o_farms_fence_0": "Valla", "x_o_beehive_beehive": "Colmena", "x_o_hay_hay": "Heno", "x_o_sign_basic": "Cartel", "x_o_crafting_station_forge": "Forja", "x_o_crafting_station_anvil": "Yunque", "x_o_crafting_station_cooking_pot": "Olla", "x_o_furniture_bench_coastal_0": "Banco", "x_o_furniture_chair_wood_woodland": "Silla", "x_o_furniture_table_arabic_small": "Mesa"}
const HER := [["pon", "Poner"], ["quita", "Quitar"], ["pinta", "Pintar"], ["caja", "Caja"], ["ado", "Adorno"]]
var main
var hud
var C := {}                  # celda -> material
var A := []                  # [adorno, celda, giro, nodo]
var ranura := 0
var her := "pon"
var mat := 4
var ado := 0
var gi := 0
var espejo := false
var hecho := []              # para deshacer
var rehecho := []
var anda := false
var cur := Vector3i(20, 0, 20)
var con_mando := false
var _tr := {}
var _suc := {}
var _marca: MeshInstance3D
var _caja0 = null
var yaw := 0.6
var pit := 0.75
var dist := 24.0
var mira := Vector3(0, 2, 0)
var _de := {}                # dedos
var _mov := 0.0
var _pin := 0.0
var _mpos := Vector2.ZERO
var ui: CanvasLayer
var _pal: Control
var _bh := {}
var _nota: Label
var _p := Vector3.ZERO       # paseo
var _vy := 0.0
var _st := -1
var _so := Vector2.ZERO
var _sp := Vector2.ZERO
var _luces := []
var _bm := 0.0
var _antes := []

static func ado_hay() -> Array: return ADO.keys().filter(func(q): return FileAccess.file_exists("res://modelos/%s.malla.res.bin" % q))
static func de(d: Dictionary) -> Array:
	if not d.get("obras") is Array: d["obras"] = []
	while d["obras"].size() < 6: d["obras"].append({})
	return d["obras"]

# ---------- Guardar, leer y pasar ----------
static func a_texto(c: Dictionary, a: Array) -> String:
	var b := PackedByteArray(); b.resize(N.x * N.y * N.z)
	for k: Vector3i in c: b[k.x + N.x * (k.z + N.z * k.y)] = int(c[k]) + 1
	var l := []
	for q: Array in a: l.append([q[0], q[1].x, q[1].y, q[1].z, q[2]])
	var t := JSON.stringify(l).to_utf8_buffer(); var h := PackedByteArray(); h.resize(4); h.encode_u32(0, t.size())
	return "VF1:" + Marshalls.raw_to_base64((h + t + b).compress(FileAccess.COMPRESSION_DEFLATE))
static func de_texto(s: String) -> Array:           # [cubos, adornos] o vacío si no vale
	s = s.strip_edges()
	if not s.begins_with("VF1:") or s.length() > 400000: return []
	var r := Marshalls.base64_to_raw(s.substr(4))
	if r.is_empty(): return []
	var n := N.x * N.y * N.z
	var b := r.decompress_dynamic(n + 70000, FileAccess.COMPRESSION_DEFLATE)
	if b.size() < n + 4: return []
	var t := b.decode_u32(0)
	if t != b.size() - n - 4: return []
	var c := {}; var j = JSON.parse_string(b.slice(4, 4 + t).get_string_from_utf8())
	for i in n:
		var m: int = b[4 + t + i]
		if m > 0 and m <= MAT.size(): c[Vector3i(i % N.x, i / (N.x * N.z), (i / N.x) % N.z)] = m - 1
	var a := []; var hay := ado_hay()
	if j is Array:
		for q in j: if q is Array and q.size() == 5 and q[0] is String and q[0] in hay and q.slice(1).all(func(x): return x is float) and dentro(Vector3i(q[1], q[2], q[3])) and a.size() < 300: a.append([q[0], Vector3i(q[1], q[2], q[3]), int(q[4]) % 4])
	return [c, a]
static func dentro(k: Vector3i) -> bool: return k.x >= 0 and k.y >= 0 and k.z >= 0 and k.x < N.x and k.y < N.y and k.z < N.z

## Tres principios para no empezar de cero
static func muestra(que: String) -> Dictionary:
	var c := {}
	var caja := func(a: Vector3i, b: Vector3i, m: int, hueca := true) -> void:
		for x in range(a.x, b.x + 1): for y in range(a.y, b.y + 1): for z in range(a.z, b.z + 1):
			if hueca and x > a.x and x < b.x and z > a.z and z < b.z: continue
			c[Vector3i(x, y, z)] = m
	match que:
		"casa":
			caja.call(Vector3i(13, 0, 14), Vector3i(26, 0, 25), 4, false)
			caja.call(Vector3i(14, 1, 15), Vector3i(25, 6, 24), 13)
			for x: int in [14, 25]: for z: int in [15, 24]: for y in range(1, 7): c[Vector3i(x, y, z)] = 11
			for q: Vector3i in [Vector3i(17, 3, 24), Vector3i(18, 3, 24), Vector3i(17, 4, 24), Vector3i(18, 4, 24), Vector3i(14, 3, 19), Vector3i(14, 4, 19), Vector3i(14, 3, 20), Vector3i(14, 4, 20), Vector3i(25, 3, 19), Vector3i(25, 4, 19)]: c[q] = 32
			for y in range(1, 5): for x: int in [21, 22]: c.erase(Vector3i(x, y, 24))
			for f in 7: for x in range(13, 27): for z: int in [14 + f, 25 - f]: c[Vector3i(x, 7 + f - (1 if f > 5 else 0), z)] = 8
			for f in 6: for z in range(15 + f, 25 - f): for x: int in [14, 25]: c[Vector3i(x, 7 + f, z)] = c.get(Vector3i(x, 7 + f, z), 13)
		"faro":
			for y in 24:
				var r := 5.2 - y * 0.12
				for x in range(12, 29): for z in range(12, 29):
					var q := Vector2(x - 20, z - 20).length()
					if q <= r and (q > r - 1.3 or y == 0 or y == 19): c[Vector3i(x, y, z)] = 33 if y in [20, 21, 22] and q > r - 1.3 else 8 if y >= 23 else (28 if (y / 4) % 2 == 0 else 20)
			for y in range(1, 5): for x: int in [19, 20]: for z in range(23, 27): c.erase(Vector3i(x, y, z))
		"puente":
			for x in N.x:
				var y := roundi(6.0 * sin(PI * (x + 0.5) / N.x))
				for z in range(17, 23):
					c[Vector3i(x, y, z)] = 6
					if y > 0: c[Vector3i(x, y - 1, z)] = 4
				for z: int in [17, 22]: c[Vector3i(x, y + 1, z)] = 5
				if x % 8 == 4: for z: int in [17, 22]: c[Vector3i(x, y + 2, z)] = 32
	return c

# ---------- Montaje ----------
func _ready() -> void:
	hud = main.hud
	main.world.visible = false; main.game.set_process(false)
	main.game.hero.visible = false; main.game.cie.visible = false; main.game.ef.p.visible = false
	var su := MeshInstance3D.new(); var a := Art.new(9)
	for x in range(-4, N.x + 4): for z in range(-4, N.z + 4):
		var f: bool = x < 0 or z < 0 or x >= N.x or z >= N.z
		var c := Art.rgb("5a7a44" if f else "76a052" if (x / 4 + z / 4) % 2 == 0 else "6d964b")
		a.cara(Vector3(x - N.x / 2, -1, z - N.z / 2) * U, Vector3i.UP, Vector3.ONE * U, c * (0.95 + 0.1 * float(hash(Vector2i(x, z)) % 100) / 100.0))
	su.mesh = a.mesh(); su.material_override = Art.mat(Art.SH_BODY); add_child(su)
	_marca = MeshInstance3D.new(); var bo := BoxMesh.new(); bo.size = Vector3.ONE; _marca.mesh = bo
	var mt := StandardMaterial3D.new(); mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mt.albedo_color = Color(1, 0.85, 0.5, 0.35); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.no_depth_test = false
	_marca.material_override = mt; _marca.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _marca.visible = false; add_child(_marca)
	_antes = [main.sol.light_energy, main.sol.light_color, main.env.background_color, main.env.fog_light_color, main.env.ambient_light_color, main.env.ambient_light_energy, main.env.fog_depth_begin, main.env.fog_depth_end]
	main.sol.light_energy = 0.95; main.sol.light_color = Color("fff0d8"); main.env.background_color = Color("9ac4e8"); main.env.fog_light_color = Color("9ac4e8"); main.env.ambient_light_color = Color("c8d4e8"); main.env.ambient_light_energy = 0.7
	main.env.fog_depth_begin = 60.0; main.env.fog_depth_end = 140.0
	main.game.luz.visible = false; main.game.luz_h.visible = false
	ui = CanvasLayer.new(); ui.layer = 5; add_child(ui)
	carga(ranura)

func _exit_tree() -> void:
	for i in 8:
		var q: Array = [["sol", "light_energy"], ["sol", "light_color"], ["env", "background_color"], ["env", "fog_light_color"], ["env", "ambient_light_color"], ["env", "ambient_light_energy"], ["env", "fog_depth_begin"], ["env", "fog_depth_end"]][i]
		if is_instance_valid(main) and main.get(q[0]) != null: main.get(q[0]).set(q[1], _antes[i])

func carga(i: int) -> void:
	ranura = i
	var o: Dictionary = de(main.datos)[i]
	var r: Array = de_texto(str(o.get("c", ""))) if o.has("c") else []
	_todo(r[0] if not r.is_empty() else {}, r[1] if not r.is_empty() else [])
	hecho.clear(); rehecho.clear(); _botones()

func _todo(c: Dictionary, a: Array) -> void:
	for q: Array in A: q[3].queue_free()
	A.clear(); C = c
	for q: Array in a: _pon_ado(q[0], q[1], q[2])
	for x in 5: for y in 4: for z in 5: _suc[Vector3i(x, y, z)] = 1

func guarda(di := true) -> void:
	var l := de(main.datos)
	if C.is_empty() and A.is_empty(): l[ranura] = {}
	else: l[ranura] = {"c": a_texto(C, A), "n": C.size()}; Logros.maximo(main.datos, "obra", C.size())
	Data.save_store(main.datos)
	if di: _di("Guardada en la obra %d" % (ranura + 1)); main.sfx.play("nivel")

func _pon_ado(id: String, k: Vector3i, g: int) -> void:
	var n := MeshInstance3D.new(); n.mesh = Art.archivo(id); n.material_override = Art.mat(Art.SH_BODY)
	n.position = pos(k) + Vector3(U / 2, 0, U / 2); n.rotation.y = g * PI / 2; add_child(n)
	if id in ["d_fogata", "d_farola", "d_faro_calle", "x_o_furniture_street_lamp_0", "d_cirios"] and A.filter(func(q): return q[3].get_child_count() > 0).size() < 8:
		var l := OmniLight3D.new(); l.light_color = Color("ffb866"); l.light_energy = 1.4; l.omni_range = 6.0; l.position.y = 1.6; n.add_child(l)
	A.append([id, k, g, n])
static func pos(k: Vector3i) -> Vector3: return Vector3(k.x - N.x / 2, k.y, k.z - N.z / 2) * U

static var _lin := []
static func malla(c: Dictionary, a0 := Vector3i.ZERO, a1 := N) -> ArrayMesh:
	if _lin.is_empty(): for q: Array in MAT: _lin.append(Art.rgb(q[1], q[2] if q.size() > 2 else 0.0))
	var a := Art.new(3); var hay := false
	for x in range(a0.x, a1.x): for y in range(a0.y, a1.y): for z in range(a0.z, a1.z):
		var k := Vector3i(x, y, z)
		if not c.has(k): continue
		var co: Color = _lin[c[k]]; var g := co.a; co = co * (0.92 + 0.13 * float(hash(k) % 100) / 100.0); co.a = g
		for d: Vector3i in Art.DIRS:
			if not c.has(k + d) and not (y == 0 and d.y < 0): a.cara(pos(k), d, Vector3.ONE * U, co); hay = true
	return a.mesh() if hay else null

func _process(d: float) -> void:
	var n := 0
	for t: Vector3i in _suc.keys():
		_suc.erase(t); n += 1
		if not _tr.has(t): _tr[t] = MeshInstance3D.new(); _tr[t].material_override = Art.mat(Art.SH_BODY); add_child(_tr[t])
		_tr[t].mesh = malla(C, t * TR, (t * TR + Vector3i.ONE * TR).min(N))
		if n >= 14: break
	if anda: _pasea(d); return
	var pa := Vector2(float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)), float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
	if pa != Vector2.ZERO: _corre_vista(pa * d * 12.0)
	mira.y = clampf(mira.y + d * 8.0 * (float(Input.is_physical_key_pressed(KEY_E)) - float(Input.is_physical_key_pressed(KEY_Q))), 0.0, 13.0)
	_con_mando(d)
	main.cam.fov = 42.0; main.cam.h_offset = 0.0; main.cam.v_offset = 0.0
	main.cam.position = mira + Vector3(sin(yaw) * cos(pit), sin(pit), cos(yaw) * cos(pit)) * dist
	main.cam.look_at(mira)
	_senala()

func _corre_vista(v: Vector2) -> void:
	var q := v.rotated(-yaw); mira.x = clampf(mira.x + q.x, -11, 11); mira.z = clampf(mira.z + q.y, -11, 11)

# ---------- Señalar ----------
## Recorre los cubos por donde pasa la mirada: [cubo tocado, cara] o nada
func rayo(o: Vector3, d: Vector3) -> Array:
	o = o / U + Vector3(N.x / 2, 0, N.z / 2); d = d.normalized()
	var k := Vector3i(o.floor()); var pa := Vector3i(1 if d.x > 0 else -1, 1 if d.y > 0 else -1, 1 if d.z > 0 else -1)
	var td := Vector3(absf(1.0 / d.x) if d.x != 0 else 1e9, absf(1.0 / d.y) if d.y != 0 else 1e9, absf(1.0 / d.z) if d.z != 0 else 1e9)
	var tm := Vector3((float(k.x + (1 if pa.x > 0 else 0)) - o.x) / d.x if d.x != 0 else 1e9, (float(k.y + (1 if pa.y > 0 else 0)) - o.y) / d.y if d.y != 0 else 1e9, (float(k.z + (1 if pa.z > 0 else 0)) - o.z) / d.z if d.z != 0 else 1e9)
	var ca := Vector3i.UP
	for _i in 320:
		if C.has(k): return [k, ca]
		if k.y < 0: return [k, Vector3i.UP] if k.y == -1 and dentro(k + Vector3i.UP) else []
		if tm.x < tm.y and tm.x < tm.z: k.x += pa.x; tm.x += td.x; ca = Vector3i(-pa.x, 0, 0)
		elif tm.y < tm.z: k.y += pa.y; tm.y += td.y; ca = Vector3i(0, -pa.y, 0)
		else: k.z += pa.z; tm.z += td.z; ca = Vector3i(0, 0, -pa.z)
	return []
func _apunta(p: Vector2) -> Array:
	var r := rayo(main.cam.project_ray_origin(p), main.cam.project_ray_normal(p))
	if r.is_empty(): return []
	return [r[0], r[0] + r[1]]
func _senala() -> void:
	var a := cur; var b := cur; var ve := con_mando
	if not con_mando:
		if hud.tactil and _caja0 == null: _marca.visible = false; return
		var r := _apunta(_mpos)
		ve = not r.is_empty() and (her in ["pon", "caja", "ado"] and dentro(r[1]) or C.has(r[0]))
		if ve: a = r[1] if her in ["pon", "caja", "ado"] else r[0]; b = a
	if _caja0 != null: ve = true; b = _caja0; if hud.tactil and not con_mando: a = b
	_marca.visible = ve
	if ve:
		var lo := a.min(b); var hi := a.max(b) + Vector3i.ONE
		_marca.position = (pos(lo) + pos(hi)) / 2.0; _marca.scale = Vector3(hi - lo) * U + Vector3.ONE * 0.04
		_marca.material_override.albedo_color = Color(1, 0.4, 0.35, 0.4) if her == "quita" else Color(Color(MAT[mat][1]), 0.55) if her != "ado" else Color(0.6, 0.9, 1, 0.35)

# ---------- Cambiar cubos ----------
func _anota(l: Dictionary, ad = null) -> void:        # celda -> [antes, después]
	if l.is_empty() and ad == null: return
	hecho.append([l, ad]); rehecho.clear()
	if hecho.size() > 80: hecho.pop_front()
	_aplica(l, 1); main.sfx.play("piedra", 0.04)
func _aplica(l: Dictionary, i: int) -> void:
	for k: Vector3i in l:
		if l[k][i] < 0: C.erase(k)
		else: C[k] = l[k][i]
		for d: Vector3i in [Vector3i.ZERO] + Art.DIRS: if dentro(k + d): _suc[(k + d) / TR] = 1
func _cambia(celdas: Array, m: int) -> void:
	var l := {}
	for k: Vector3i in celdas:
		for q: Vector3i in ([k, Vector3i(N.x - 1 - k.x, k.y, k.z)] if espejo else [k]):
			if dentro(q) and C.get(q, -1) != m and (her != "pinta" or C.has(q)): l[q] = [C.get(q, -1), m]
	_anota(l)
func usa(r: Array, borra := false) -> void:           # r = [cubo tocado, hueco de al lado]
	if r.is_empty(): return
	var h := "quita" if borra else her
	match h:
		"pon": if dentro(r[1]): _cambia([r[1]], mat)
		"quita":
			for i in A.size(): if A[i][1] == r[1] or A[i][1] == r[0] + Vector3i.UP:
				var q: Array = A[i]; q[3].queue_free(); A.remove_at(i); _anota({}, ["quita", q[0], q[1], q[2]]); return
			if C.has(r[0]): _cambia([r[0]], -1)
		"pinta": if C.has(r[0]): _cambia([r[0]], mat)
		"ado":
			if dentro(r[1]) and A.size() < 300 and not A.any(func(q): return q[1] == r[1]): _pon_ado(ado_hay()[ado], r[1], gi); _anota({}, ["pon", ado_hay()[ado], r[1], gi])
		"caja":
			if not dentro(r[1]): return
			if _caja0 == null: _caja0 = r[1]; _di("Ahora la otra esquina"); return
			var a: Vector3i = _caja0.min(r[1]); var b: Vector3i = _caja0.max(r[1]); _caja0 = null; var l := []
			for x in range(a.x, b.x + 1): for y in range(a.y, b.y + 1): for z in range(a.z, b.z + 1): l.append(Vector3i(x, y, z))
			_cambia(l, mat); _di("%d cubos" % l.size())
func deshaz(vuelve := false) -> void:
	var de_: Array = rehecho if vuelve else hecho
	if de_.is_empty(): return
	var q: Array = de_.pop_back(); (hecho if vuelve else rehecho).append(q)
	_aplica(q[0], 1 if vuelve else 0)
	if q[1] != null:
		if (q[1][0] == "pon") == vuelve: _pon_ado(q[1][1], q[1][2], q[1][3])
		else: for i in A.size(): if A[i][1] == q[1][2]: A[i][3].queue_free(); A.remove_at(i); break

# ---------- Mandos ----------
func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch:
		hud.tactil = true; con_mando = false
		if anda:
			if ev.pressed and ev.position.x < get_viewport().get_visible_rect().size.x * 0.5 and _st < 0: _st = ev.index; _so = ev.position; _sp = _so
			elif ev.pressed and _st != ev.index: _salta()
			elif not ev.pressed and ev.index == _st: _st = -1
			return
		if ev.pressed: _de[ev.index] = ev.position; _mov = 0.0 if _de.size() == 1 else 99.0; _pin = 0.0
		else:
			_de.erase(ev.index); _pin = 0.0
			if _mov < 14.0 and _de.is_empty(): usa(_apunta(ev.position))
	elif ev is InputEventScreenDrag:
		if anda:
			if ev.index == _st: _sp = ev.position
			else: yaw -= ev.relative.x * 0.006; pit = clampf(pit + ev.relative.y * 0.004, 0.1, 1.2)
			return
		_mov += ev.relative.length()
		if _de.size() == 1 and _mov >= 14.0: yaw -= ev.relative.x * 0.006; pit = clampf(pit + ev.relative.y * 0.005, 0.12, 1.5)
		elif _de.size() == 2:
			_de[ev.index] = ev.position; var p: Array = _de.values(); var l: float = p[0].distance_to(p[1])
			if _pin > 0.0: dist = clampf(dist * _pin / maxf(1.0, l), 4.0, 40.0)
			_pin = l; _corre_vista(-ev.relative * 0.5 * dist * 0.0012)
	elif ev is InputEventMouseMotion:
		_mpos = ev.position; con_mando = false; if ev.relative.length() > 0.0 and ev.device >= 0: hud.tactil = false
		if ev.button_mask & (MOUSE_BUTTON_MASK_RIGHT | MOUSE_BUTTON_MASK_MIDDLE) or anda and ev.button_mask & MOUSE_BUTTON_MASK_LEFT: _mov += ev.relative.length(); yaw -= ev.relative.x * 0.006; pit = clampf(pit + ev.relative.y * 0.005, 0.12, 1.5)
	elif ev is InputEventMouseButton and not hud.tactil:
		if ev.button_index == MOUSE_BUTTON_WHEEL_UP: dist = maxf(4.0, dist * 0.9)
		elif ev.button_index == MOUSE_BUTTON_WHEEL_DOWN: dist = minf(40.0, dist * 1.1)
		elif anda: return
		elif ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed: usa(_apunta(ev.position))
		elif ev.button_index == MOUSE_BUTTON_RIGHT:
			if ev.pressed: _mov = 0.0
			elif _mov < 6.0: usa(_apunta(ev.position), true)
	elif ev is InputEventKey and ev.pressed:
		if anda:
			if ev.physical_keycode == KEY_SPACE: _salta()
			elif ev.physical_keycode == KEY_ESCAPE: pasea(false)
			return
		if ev.ctrl_pressed and ev.physical_keycode == KEY_Z: deshaz(ev.shift_pressed)
		elif ev.ctrl_pressed and ev.physical_keycode == KEY_Y: deshaz(true)
		elif not ev.echo and ev.physical_keycode >= KEY_1 and ev.physical_keycode <= KEY_5: _elige(HER[ev.physical_keycode - KEY_1][0])
		elif ev.physical_keycode == KEY_R: gi = (gi + 1) % 4
	elif ev is InputEventJoypadButton and ev.pressed:
		if anda:
			if ev.button_index == JOY_BUTTON_A: _salta()
			elif ev.button_index == JOY_BUTTON_B: pasea(false)
			return
		con_mando = true
		match ev.button_index:
			JOY_BUTTON_A: usa([cur if her in ["quita", "pinta"] else cur + Vector3i.DOWN, cur])
			JOY_BUTTON_B: usa([cur, cur], true)
			JOY_BUTTON_X: deshaz()
			JOY_BUTTON_Y: _elige(HER[(HER.map(func(q): return q[0]).find(her) + 1) % HER.size()][0])
			JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER:
				var s := 1 if ev.button_index == JOY_BUTTON_RIGHT_SHOULDER else -1
				if her == "ado": ado = posmod(ado + s, ado_hay().size()); _di(ADO[ado_hay()[ado]])
				else: mat = posmod(mat + s, MAT.size()); _di(MAT[mat][0])
				_botones()
			JOY_BUTTON_START: pasea(true)
	if ev is InputEvent and not ev is InputEventMouseMotion: get_viewport().set_input_as_handled()
func _con_mando(d: float) -> void:
	if Input.get_connected_joypads().is_empty(): return
	var r := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	if r.length() > 0.25: yaw -= r.x * d * 2.4; pit = clampf(pit + r.y * d * 1.8, 0.12, 1.5)
	_bm -= d
	var l := Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y)); var y := int(Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT) > 0.5) - int(Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT) > 0.5)
	if _bm > 0.0 or l.length() < 0.5 and y == 0: return
	_bm = 0.13; con_mando = true
	var v := l.rotated(-yaw) if l.length() >= 0.5 else Vector2.ZERO
	cur += Vector3i(signi(roundi(v.x)), y, signi(roundi(v.y))); cur = cur.clamp(Vector3i.ZERO, N - Vector3i.ONE); mira = mira.lerp(pos(cur), 0.35)

# ---------- Pasear por dentro ----------
func pasea(si: bool) -> void:
	anda = si; _caja0 = null; _marca.visible = false; _st = -1
	var h = main.game.hero; h.visible = si; h.final = 0; h.hace = ""
	if si: _p = Vector3(0.25, 14.0, 9.25); _vy = 0.0; pit = 0.35
	if si and not _choca(Vector3(0.25, 0.02, 9.25)): _p.y = 0.02
	_botones()
	if si: _di("Toca a la derecha para saltar" if hud.tactil else "Espacio para saltar")
func _salta() -> void: if _choca(_p + Vector3(0, -0.06, 0)) or _p.y <= 0.01: _vy = 6.4
func _choca(q: Vector3) -> bool:
	for x: float in [-0.22, 0.22]: for z: float in [-0.22, 0.22]: for y: float in [0.0, 0.5, 0.95]:
		if C.has(Vector3i(((q + Vector3(x, y, z)) / U + Vector3(N.x / 2, 0, N.z / 2)).floor())): return true
	return false
func _pasea(d: float) -> void:
	d = minf(d, 0.05)
	var m := Vector2(float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)), float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
	if _st >= 0: m = (_sp - _so) / 80.0
	if not Input.get_connected_joypads().is_empty():
		var j := Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y)); if j.length() > 0.25: m = j
		yaw -= Input.get_joy_axis(0, JOY_AXIS_RIGHT_X) * d * 2.4 if absf(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X)) > 0.25 else 0.0
	mueve(m, d)
	var ce := _p + Vector3(0, 1.0, 0); var di := Vector3(sin(yaw) * cos(pit), sin(pit), cos(yaw) * cos(pit)); var le := 5.0
	var r := 0.6
	while r < 5.0:
		if C.has(Vector3i(((ce + di * r) / U + Vector3(N.x / 2, 0, N.z / 2)).floor())): le = maxf(0.7, r - 0.35); break
		r += 0.2
	main.cam.fov = 55.0; main.cam.position = main.cam.position.lerp(ce + di * le, minf(1.0, d * 14.0)); main.cam.look_at(ce)
func mueve(m: Vector2, d: float) -> void:
	var v := m.limit_length(1.0).rotated(-yaw) * 4.2
	for e: Vector3 in [Vector3(v.x * d, 0, 0), Vector3(0, 0, v.y * d)]:
		if not _choca(_p + e): _p += e
		elif _vy <= 0.0 and not _choca(_p + e + Vector3(0, U + 0.02, 0)) and (_p.y <= 0.02 or _choca(_p + Vector3(0, -0.06, 0))): _p += e + Vector3(0, U + 0.02, 0)      # medio metro se sube andando
	_vy -= 18.0 * d
	var y := _p.y + _vy * d
	if y <= 0.0: _p.y = 0.0; _vy = 0.0
	elif _choca(Vector3(_p.x, y, _p.z)): _vy = 0.0 if _vy <= 0.0 else -0.1
	else: _p.y = y
	_p.x = clampf(_p.x, -11.5, 11.5); _p.z = clampf(_p.z, -11.5, 11.5)
	var h = main.game.hero; h.position = _p; h.aire = 0.0 if _p.y <= 0.01 or absf(_vy) < 0.5 else 0.5; h.sube = _vy
	h.paso(d, v.length(), atan2(-v.x, -v.y) if v.length() > 0.3 else h.yaw)

# ---------- Botones ----------
func _di(t: String) -> void: if is_instance_valid(_nota): _nota.text = t
func _elige(h: String) -> void: her = h; _caja0 = null; _botones()
func _botones() -> void:
	if ui == null: return
	for x: Node in ui.get_children(): x.queue_free()
	var r := Control.new(); r.set_anchors_preset(Control.PRESET_FULL_RECT); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(r); r.theme = hud.raiz.theme
	var ar := HBoxContainer.new(); r.add_child(ar); ar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE); ar.offset_left = 24; ar.offset_right = -24; ar.offset_top = 14; ar.add_theme_constant_override("separation", 10)
	var b := func(t: String, fn: Callable, w: float, on := false) -> Button:
		var q: Button = hud._bot(t, fn, w, 20); q.custom_minimum_size.y = 50; q.focus_mode = Control.FOCUS_NONE
		if on: hud.encendido(q)
		return q
	if anda:
		ar.add_child(b.call("Volver a construir", pasea.bind(false), 230)); _pon_nota(r); return
	ar.add_child(b.call("Salir", func(): guarda(false); main.menu(), 110))
	ar.add_child(b.call("Obra %d" % (ranura + 1), _obras, 120)); ar.add_child(b.call("Pasear", pasea.bind(true), 120))
	var es := Control.new(); es.size_flags_horizontal = Control.SIZE_EXPAND_FILL; es.mouse_filter = Control.MOUSE_FILTER_IGNORE; ar.add_child(es)
	ar.add_child(b.call("Espejo", func(): espejo = not espejo; _botones(), 120, espejo)); ar.add_child(b.call("Deshacer", deshaz, 130)); ar.add_child(b.call("Rehacer", deshaz.bind(true), 120))
	var iz := VBoxContainer.new(); r.add_child(iz); iz.position = Vector2(24, 84); iz.add_theme_constant_override("separation", 8)
	for q: Array in HER: iz.add_child(b.call(q[1], _elige.bind(q[0]), 130, her == q[0]))
	if her == "ado": iz.add_child(b.call("Girar", func(): gi = (gi + 1) % 4; _di("%d grados" % (gi * 90)), 130))
	var sc := ScrollContainer.new(); r.add_child(sc); sc.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); sc.offset_left = 24; sc.offset_right = -24; sc.offset_top = -92; sc.offset_bottom = -10
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var l := HBoxContainer.new(); l.add_theme_constant_override("separation", 6); sc.add_child(l)
	if her == "ado":
		var hay := ado_hay()
		for i in hay.size():
			var q: Button = b.call("", func(): ado = i; _sel(l, i), 64, i == ado); q.custom_minimum_size.y = 64; l.add_child(q)
			q.text = ADO[hay[i]]; q.custom_minimum_size.x = 118; q.add_theme_font_size_override("font_size", 17)
	elif her != "quita":
		for i in MAT.size():
			var q := Button.new(); q.custom_minimum_size = Vector2(56, 64); q.focus_mode = Control.FOCUS_NONE; q.tooltip_text = MAT[i][0]
			q.draw.connect(func():
				q.draw_rect(Rect2(3, 3, q.size.x - 6, q.size.y - 6), Color("ffd890") if mat == i else Color("1a202c"))
				q.draw_rect(Rect2(8, 8, q.size.x - 16, q.size.y - 16), Color(MAT[i][1])); q.draw_rect(Rect2(8, 8, q.size.x - 16, 8), Color(MAT[i][1]).lightened(0.25))
				if MAT[i].size() > 2: q.draw_circle(Vector2(q.size.x / 2, q.size.y / 2 + 3), 6, Color.WHITE))
			q.pressed.connect(func(): mat = i; _di(MAT[i][0]); for x: Control in l.get_children(): x.queue_redraw())
			l.add_child(q)
	_pon_nota(r)
func _sel(l: Control, _i: int) -> void: (func(): var s: int = l.get_parent().scroll_horizontal; _botones(); await get_tree().process_frame; for q: Node in ui.find_children("*", "ScrollContainer", true, false): if not q.is_queued_for_deletion(): q.scroll_horizontal = s).call_deferred()
func _pon_nota(r: Control) -> void:
	_nota = hud._txt("", 21); _nota.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); _nota.grow_horizontal = Control.GROW_DIRECTION_BOTH; _nota.offset_top = -132; _nota.offset_bottom = -102
	_nota.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _nota.mouse_filter = Control.MOUSE_FILTER_IGNORE; r.add_child(_nota)

func _obras() -> void:
	guarda(false)
	for x: Node in ui.get_children(): x.queue_free()
	var f := ColorRect.new(); f.color = Color(0.04, 0.05, 0.08, 0.86); f.set_anchors_preset(Control.PRESET_FULL_RECT); f.theme = hud.raiz.theme; ui.add_child(f)
	var v: VBoxContainer = hud._caja(f, true, 14)
	v.add_child(hud._txt("Tus obras", 44, Hud.LLAMA, true))
	var g := GridContainer.new(); g.columns = 3; g.add_theme_constant_override("h_separation", 12); g.add_theme_constant_override("v_separation", 12); v.add_child(g)
	var l := de(main.datos)
	for i in 6:
		var q: Button = hud._bot("Obra %d\n%s" % [i + 1, "%d cubos" % int(l[i]["n"]) if l[i].has("c") else "vacía"], carga.bind(i), 250, 21); q.custom_minimum_size.y = 76; g.add_child(q)
		if i == ranura: hud.encendido(q)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 12); v.add_child(h)
	for q: Array in [["Casa", "casa"], ["Faro", "faro"], ["Puente", "puente"]]: h.add_child(hud._bot("Empezar con %s" % q[0].to_lower(), _cambia_todo.bind(muestra.bind(q[1])), 250, 19))
	var h2 := HBoxContainer.new(); h2.add_theme_constant_override("separation", 12); v.add_child(h2)
	h2.add_child(hud._bot("Vaciar", _cambia_todo.bind(func(): return {}), 160, 19))
	h2.add_child(hud._bot("Copiar código", func(): DisplayServer.clipboard_set(a_texto(C, A)); hud.avisa("Código copiado. Pégalo donde quieras compartirlo"), 200, 19))
	h2.add_child(hud._bot("Pegar código", func():
		var r := de_texto(DisplayServer.clipboard_get())
		if r.is_empty(): hud.avisa("Lo copiado no es el código de una obra"); return
		_todo(r[0], r[1]); hecho.clear(); rehecho.clear(); _botones(), 200, 19))
	h2.add_child(hud._bot("Seguir", _botones, 160, 19))
	var ma: bool = int(main.datos.get("maqueta", -1)) == ranura
	v.add_child(hud._bot("Su maqueta está en el Refugio" if ma else "Poner su maqueta en el Refugio", func(): main.datos["maqueta"] = ranura; guarda(false); _obras(), 420, 19))
func _cambia_todo(fn: Callable) -> void:
	var l := {}; var nu: Dictionary = fn.call()
	for k: Vector3i in C: l[k] = [C[k], nu.get(k, -1)]
	for k: Vector3i in nu: l[k] = [C.get(k, -1), nu[k]]
	_anota(l); _botones(); _di("Con Deshacer vuelve lo que había")
