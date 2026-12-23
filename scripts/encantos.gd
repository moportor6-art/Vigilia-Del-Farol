extends RefCounted
## 1.1: mesa de encantar. Hasta cinco por pieza, niveles I a V, se quitan cuando quieras, y halo en el arma.
## (Sin class_name: llega por el actualizador.)
const Consumo := preload("res://scripts/consumo.gd")
const TOPE := 5
const ROM := ["", "I", "II", "III", "IV", "V"]
## Dentro de un grupo solo cabe uno: hay que elegir
const GRUPO := {
	"filo": "daño", "azote": "daño", "insectos": "daño", "caza": "daño", "eco": "repetición", "chispa": "repetición", "presteza": "ritmo", "barrido": "ritmo", "lluvia": "flechas", "punta": "flechas",
	"guardia": "protección", "aislante": "protección", "puas": "contacto", "helada": "contacto", "m_furia": "maldición", "m_cristal": "maldición", "m_plomo": "maldición", "m_olvido": "maldición"}
const COL := {"fuego": "ff7a2a", "hielo": "7fd4ff", "veneno": "7ee04a", "rayo": "ffe24a", "sangre": "ff3347", "luz": "ffe9b0", "viento": "8ff5e0", "tierra": "d08a4a", "sombra": "a65aff"}
const DE := {"ascua": "fuego", "escarcha": "hielo", "ponzona": "veneno", "insectos": "veneno", "chispa": "rayo", "trueno": "rayo", "canal": "rayo", "sangria": "sangre", "sed": "sangre", "filo": "luz", "ojo": "luz", "verdugo": "luz", "caza": "luz", "azote": "luz", "saqueo": "luz",
	"presteza": "viento", "barrido": "viento", "embate": "viento", "eco": "viento", "carga": "viento", "lluvia": "viento", "punta": "viento", "caida": "tierra", "brecha": "tierra", "m_furia": "sombra", "m_cristal": "sombra", "m_plomo": "sombra", "m_olvido": "sombra"}
const NOMC := {"fuego": "naranja", "hielo": "azul claro", "veneno": "verde", "rayo": "amarillo", "sangre": "rojo", "luz": "blanco dorado", "viento": "turquesa", "tierra": "cobre", "sombra": "morado"}
## Material principal y secundario
const PIDE := {"fuego": ["savia", "madera"], "hielo": ["escarcha", "hierba"], "veneno": ["lirio", "seta"], "rayo": ["cobre", "hierro"], "sangre": ["seta", "hierro"], "luz": ["perla", "hierro"], "viento": ["hierba", "cobre"], "tierra": ["piedra", "hierro"], "sombra": ["cobalto", "seta"]}
const PIDE_A := {"guardia": ["hierro", "piedra"], "aislante": ["savia", "hierro"], "puas": ["hierro", "cobre"], "helada": ["escarcha", "hierro"], "vigor": ["hierba", "seta"], "velo": ["cobalto", "hierba"], "raudo": ["hierba", "cobre"], "sabio": ["perla", "seta"], "suerte": ["perla", "savia"], "sed": ["seta", "hierro"],
	"pluma": ["hierba", "perla"], "respira": ["perla", "hierba"], "zancada": ["lirio", "hierba"], "irrompible": ["piedra", "cobalto"], "reparacion": ["savia", "perla"], "alma": ["cobalto", "savia"], "sigilo": ["lirio", "cobalto"]}

static func huecos(it: Dictionary) -> int: return TOPE if it.has("u") else mini(TOPE, 2 + int(it["r"]) + int(it.get("hu", 0)))
static func puestos(it: Dictionary) -> Array: return it["e"].keys().filter(func(k): return int(it["e"][k]) > 0 and Items.ENC.has(k))
## "" si cabe; si no, por qué no
static func traba(it: Dictionary, id: String) -> String:
	if not Items.tipo(it) in Items.ENC[id]["por"]: return "No va en esta pieza"
	var l := puestos(it)
	if id in l: return ""
	if GRUPO.has(id):
		for k: String in l: if GRUPO.get(k, "") == GRUPO[id]: return "Choca con %s: solo uno de %s" % [Items.ENC[k]["n"], GRUPO[id]]
	return "Sin huecos: quita uno" if l.size() >= huecos(it) else ""
static func coste(id: String, n: int) -> Dictionary:       # subir de n a n + 1
	var q: Array = PIDE_A[id] if PIDE_A.has(id) and not DE.has(id) else PIDE[DE.get(id, "luz")]
	var o := {q[0]: 2 + 2 * n, q[1]: 2 + n}
	if n >= 2: o["gema"] = n - 1
	return o
static func coste_hueco(it: Dictionary) -> Dictionary:
	var n := huecos(it)
	return {"gema": 2 * n, "hierro": 4 * n, "cobalto": n}
## 1.2: cuanto más alto, más falla. Cada esencia suma un 10 %; cada fallo seguido, un 5 %. Nunca pasa de 95 (el nivel I no falla)
const EXITO := [100, 80, 55, 30, 15]
const POR_ES := 10
const POR_FALLO := 5
static var mas := 0          # esencias que quieres gastar por intento
static var dice := ["", true]
static func fallos(it: Dictionary, id: String) -> int: return int(it["fs"].get(id, 0)) if it.get("fs") is Dictionary else 0
static func base_ex(it: Dictionary, id: String) -> int:
	var n := int(it["e"].get(id, 0))
	return 100 if n <= 0 else mini(95, int(EXITO[mini(4, n)]) + POR_FALLO * fallos(it, id))
static func usa_es(d: Dictionary, it: Dictionary, id: String) -> int:       # no gasta de más
	return 0 if base_ex(it, id) >= 95 else mini(mini(mas, int(Consumo.mat(d).get("esencia", 0))), ceili((95.0 - base_ex(it, id)) / POR_ES))
static func exito(d: Dictionary, it: Dictionary, id: String) -> int:
	var b := base_ex(it, id)
	return b if b >= 95 else mini(95, b + POR_ES * usa_es(d, it, id))
## 0 no se pudo, 1 salió, 2 falló (se pierden los materiales, nunca el nivel ni el arma)
static func intenta(d: Dictionary, it: Dictionary, id: String) -> int:
	var n := int(it["e"].get(id, 0))
	if n >= TOPE or traba(it, id) != "" or not Consumo.puede(d, coste(id, n)): return 0
	var ex := exito(d, it, id); var es := usa_es(d, it, id)
	if es > 0: Consumo.mat(d)["esencia"] = int(Consumo.mat(d)["esencia"]) - es
	if not it.get("fs") is Dictionary: it["fs"] = {}
	if randi() % 100 < ex:
		sube(d, it, id); it["fs"].erase(id); dice = ["%s sube a %s" % [Items.ENC[id]["n"], ROM[n + 1]], true]; return 1
	Consumo.paga(d, coste(id, n)); it["fs"][id] = fallos(it, id) + 1
	dice = ["Falló %s %s. El próximo intento tiene un %d %% más" % [Items.ENC[id]["n"], ROM[n + 1], POR_FALLO], false]
	return 2

static func sube(d: Dictionary, it: Dictionary, id: String) -> bool:
	var n := int(it["e"].get(id, 0))
	var c := coste(id, n)
	if n >= TOPE or traba(it, id) != "" or not Consumo.puede(d, c): return false
	Consumo.paga(d, c)
	it["e"][id] = n + 1
	if not it.get("fo") is Dictionary: it["fo"] = {}
	it["fo"][id] = int(it["fo"].get(id, 0)) + 1                  # hecho con materiales: al fundir no da chispas
	return true
static func devuelve(it: Dictionary, id: String) -> Dictionary:       # la mitad de los materiales gastados
	var o := {}
	var n := int(it["e"].get(id, 0)); var f := int(it.get("fo", {}).get(id, 0)) if it.get("fo") is Dictionary else 0
	for k in range(n - f, n):
		var c := coste(id, k)
		for m: String in c: o[m] = float(o.get(m, 0.0)) + c[m] * 0.5
	for m: String in o.keys():
		o[m] = floori(o[m])
		if o[m] < 1: o.erase(m)
	return o
static func chispas(it: Dictionary, id: String) -> int:
	var s := 0
	var f := int(it["fo"].get(id, 0)) if it.get("fo") is Dictionary else 0
	for i in int(it["e"].get(id, 0)) - f: s += Items.coste_enc(i)
	return s
static func quita(d: Dictionary, it: Dictionary, id: String) -> void:
	var o := devuelve(it, id)
	for m: String in o: Consumo.mat(d)[m] = int(Consumo.mat(d).get(m, 0)) + int(o[m])
	d["chispas"] = int(d["chispas"]) + chispas(it, id)
	it["e"].erase(id)
	if it.get("fs") is Dictionary: it["fs"].erase(id)
	if it.get("fo") is Dictionary: it["fo"].erase(id)

# ---------- Halo ----------
## [color A, color B, nivel mayor, lleno]. El más alto manda; si empatan dos, alterna
static func halo(it) -> Array:
	if it == null: return []
	var l := puestos(it).filter(func(k): return DE.has(k))
	if l.is_empty(): return []
	l.sort_custom(func(a, b): return int(it["e"][a]) > int(it["e"][b]))
	var n := int(it["e"][l[0]])
	var a := Color(COL[DE[l[0]]]); var b := a
	for k: String in l: if int(it["e"][k]) == n and DE[k] != DE[l[0]]: b = Color(COL[DE[k]]); break
	return [a, b, n, puestos(it).size() >= TOPE]

const SH := """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_CULL, shadows_disabled, fog_disabled;
uniform vec3 ca : source_color; uniform vec3 cb : source_color;
uniform float n = 1.0;        // nivel, 1 a 5
uniform float grueso = 0.0;
uniform float lleno = 0.0;
uniform vec3 cen; uniform float alto = 1.0;
varying vec3 lp;
void vertex() { lp = VERTEX; vec3 q = VERTEX - cen; q.y = 0.0; q /= length(q) + 0.03; q.y = clamp((VERTEX.y - cen.y) / alto * 2.0, -1.0, 1.0) * 0.8; VERTEX += q * grueso * (1.0 + 0.25 * sin(TIME * 5.0 + VERTEX.y * 9.0)); }
void fragment() {
	float mz = smoothstep(-0.35, 0.35, sin(TIME * 1.6));
	vec3 c = mix(ca, cb, mz);
	float lat = 0.72 + 0.28 * sin(TIME * (1.6 + n * 0.5));
	vec3 k = floor(lp * 22.0);
	float r = fract(sin(dot(k, vec3(12.9, 78.2, 37.7))) * 43758.5);
	float ch = step(0.93 - 0.02 * n, fract(r + TIME * 0.35)) * step(3.0, n);
	float ola = pow(0.5 + 0.5 * sin(lp.y * 9.0 - TIME * 4.0 + r), 3.0);
	float br = grueso > 0.0 ? 0.05 + 0.042 * n : 0.06 + 0.055 * n;
	float a = br * lat * (0.6 + 0.9 * ola) + ch * 0.35;
	if (lleno > 0.5) {               // cinco puestos: destello que recorre la hoja
		float x = fract((lp.y - cen.y) / alto * 0.7 + (lp.x + lp.z) * 0.8 - TIME * 0.55);
		a += (smoothstep(0.0, 0.05, x) * (1.0 - smoothstep(0.05, 0.2, x))) * 0.65; c = mix(c, vec3(1.0), 0.35 * step(x, 0.2));
	}
	ALBEDO = c * FUERZA; ALPHA = clamp(a * FUERZA, 0.0, 0.9);
}"""
static var _sh := {}
static func _mat(h: Array, m: Mesh, g: float, f: float) -> ShaderMaterial:
	var k := "%s%.1f" % ["cull_front" if g > 0.0 else "cull_back", f]
	if not _sh.has(k): _sh[k] = Shader.new(); _sh[k].code = SH.replace("cull_CULL", k.left(k.length() - 3)).replace("FUERZA", "%.2f" % f)
	var s := ShaderMaterial.new(); s.shader = _sh[k]; var a := m.get_aabb()
	for q: Array in [["ca", h[0]], ["cb", h[1]], ["n", float(h[2])], ["grueso", g], ["lleno", 1.0 if h[3] else 0.0], ["cen", a.get_center()], ["alto", maxf(0.2, a.size.y)]]: s.set_shader_parameter(q[0], q[1])
	return s
static var recorta := false       # la calidad automática lo pide si faltan FPS
static func pon(mi: MeshInstance3D, it) -> void:
	for c in mi.get_children(): if c.name.begins_with("halo"): c.free()
	mi.material_overlay = null
	var h := halo(it); var aj := int(Data.aj.get("halo", 2))
	if recorta: aj = mini(aj, 1)
	if h.is_empty() or aj == 0: return
	var f := 0.55 if aj == 1 else 1.0
	mi.material_overlay = _mat(h, mi.mesh, 0.0, f)
	if h[2] >= 2:          # aura por fuera, más gruesa con el nivel
		mi.material_overlay.next_pass = _mat(h, mi.mesh, 0.012 + 0.0095 * h[2], f)
	if h[2] >= 4 and aj == 2:
		var p := CPUParticles3D.new(); p.name = "halo"; var a := mi.mesh.get_aabb(); var b := BoxMesh.new(); b.size = Vector3.ONE * 0.05
		var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = h[0] * 1.6; b.material = m
		p.mesh = b; p.layers = mi.layers; p.amount = 8 if h[2] == 4 else 16; p.lifetime = 0.7; p.local_coords = false
		p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; p.emission_box_extents = a.size * Vector3(0.5, 0.35, 0.5); p.position = a.get_center() + Vector3(0, a.size.y * 0.15, 0)
		p.direction = Vector3.UP; p.spread = 40.0; p.gravity = Vector3(0, 0.8, 0); p.initial_velocity_min = 0.1; p.initial_velocity_max = 0.5; p.scale_amount_min = 0.4
		var cu := Curve.new(); cu.add_point(Vector2(0, 1)); cu.add_point(Vector2(1, 0)); p.scale_amount_curve = cu
		mi.add_child(p)

# ---------- Pantalla (Taller y Refugio) ----------
static var ran := "arma"
static func pinta(l: Control, hud, d: Dictionary, rehace: Callable) -> void:
	var eq: Dictionary = d["equipo"]
	if eq.get(ran) == null: ran = "arma"
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); l.add_child(h)
	for k: String in ["arma", "arco", "armadura"]:
		if eq.get(k) == null: continue
		var b: Button = hud._bot(Items.nombre(eq[k]), func(): ran = k; rehace.call(), 250, 21); if k == ran: hud.encendido(b)
		h.add_child(b)
	var it: Dictionary = eq[ran]
	var mio := puestos(it)
	var ha := halo(it) if ran != "armadura" else []
	var t: String = "%d de %d huecos. Lo que lees es por cada nivel." % [mio.size(), huecos(it)]
	if not ha.is_empty(): t += "  Halo %s, nivel %s." % [NOMC[DE[mio.filter(func(x): return DE.has(x) and int(it["e"][x]) == ha[2])[0]]], ROM[clampi(ha[2], 0, 5)]]
	l.add_child(hud._txt(t, 22, Hud.PAPEL))
	if dice[0] != "": l.add_child(hud._txt(dice[0], 24, Color("8df08a") if dice[1] else Color("ff8f8f"))); dice = ["", true]
	var tengo := int(Consumo.mat(d).get("esencia", 0)); mas = clampi(mas, 0, mini(9, tengo))
	_fila(l, hud, "Esencias de alba por intento: %d" % mas, "Tienes %d. Cada una sube el éxito un %d %%, hasta 95. Las sueltan los jefes; las demás criaturas, muy rara vez." % [tengo, POR_ES], Color("ffd9f5"), [["−", mas > 0, func(): mas -= 1; rehace.call()], ["+", mas < mini(9, tengo), func(): mas += 1; rehace.call()]])
	if huecos(it) < TOPE:
		var ch := coste_hueco(it)
		_fila(l, hud, "Abrir otro hueco", "Hasta %d por pieza. Pide %s" % [TOPE, Consumo.pide(ch)], Hud.PAPEL, [["Abrir", Consumo.puede(d, ch), func(): Consumo.paga(d, ch); it["hu"] = int(it.get("hu", 0)) + 1; rehace.call(1)]])
	for id: String in mio:
		var n := int(it["e"][id]); var c := coste(id, n); var de := devuelve(it, id); var cs := chispas(it, id)
		var vu := ([Consumo.pide(de)] if not de.is_empty() else []) + (["%d chispa%s" % [cs, "" if cs == 1 else "s"]] if cs > 0 else [])
		_fila(l, hud, "%s %s" % [Items.ENC[id]["n"], ROM[clampi(n, 0, 5)]], "%s. %s%s" % [Items.ENC[id]["d"], "Al máximo. " if n >= TOPE else "Éxito %d %%. Subir pide %s. " % [exito(d, it, id), Consumo.pide(c) + (" y %d de esencia" % usa_es(d, it, id) if usa_es(d, it, id) > 0 else "")], "Quitar devuelve %s" % ", ".join(vu) if not vu.is_empty() else ""], _col(id),
			[["Subir a %s" % ROM[mini(5, n + 1)] if n < TOPE else "Máximo", n < TOPE and Consumo.puede(d, c), func(): rehace.call(intenta(d, it, id))], ["Quitar", true, func(): quita(d, it, id); rehace.call(1)]])
	l.add_child(hud._txt("Disponibles", 26, Hud.LLAMA, true))
	var li := Items.ENC.keys().filter(func(x): return Items.tipo(it) in Items.ENC[x]["por"] and not x in mio)
	var orden := func(x: String) -> int: return 0 if traba(it, x) == "" and Consumo.puede(d, coste(x, 0)) else 1 if traba(it, x) == "" else 2
	li.sort_custom(func(a, b): return orden.call(a) < orden.call(b) if orden.call(a) != orden.call(b) else Items.ENC[a]["n"] < Items.ENC[b]["n"])
	for id: String in li:
		var tr := traba(it, id); var c := coste(id, 0)
		_fila(l, hud, Items.ENC[id]["n"], "%s. %s" % [Items.ENC[id]["d"], tr if tr != "" else "Pide %s" % Consumo.pide(c)], _col(id), [["Poner", tr == "" and Consumo.puede(d, c), func(): rehace.call(intenta(d, it, id))]])
static func _col(id: String) -> Color: return Color(COL[DE[id]]) if DE.has(id) else Color("cfd6e2")
static func _fila(l: Control, hud, t: String, sub: String, col: Color, bs: Array) -> void:
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); l.add_child(h)
	var q := ColorRect.new(); q.color = col; q.custom_minimum_size = Vector2(8, 54); h.add_child(q)
	var v := VBoxContainer.new(); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(v)
	v.add_child(hud._txt(t, 23, col))
	var s: Label = hud._txt(sub, 18, Color("b9c3d6")); s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(s)
	for x: Array in bs:
		var b: Button = hud._bot(x[0], x[2], 150, 20); b.disabled = not x[1]; h.add_child(b)
