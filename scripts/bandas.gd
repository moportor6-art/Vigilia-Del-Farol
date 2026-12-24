extends RefCounted
## 1.72: los pueblos pequeños. Bandas con jefe, escudos delante, tiradores detrás y chamán, y campamentos que se asaltan.
## (Sin class_name: llega por el actualizador.)

const Marcha := preload("res://scripts/marcha.gd")
## zona -> [pueblo, jefe, nombre del jefe, ataques, delante, detrás, chamán]
const T := {
	"bosque": ["gnarling", "gnarling_jefe", "Gran Raíz", ["embiste", "llamar"], ["gnarling_hacha", "gnarling_daga"], ["gnarling_dardo"], "espiritu"],
	"marjal": ["de duendes", "duende_rufian", "El Cobrador", ["embiste", "pisoton"], ["duende_bruto", "duende_rufian"], ["duende_tira"], "gnomo"],
	"dunas": ["gnoll", "gnoll_daga", "Primer Colmillo", ["embiste", "barrido"], ["gnoll_daga"], ["gnoll_arco"], "gnoll_chaman"],
	"cumbre": ["adlet", "boreal_martillo", "Rompealudes", ["pisoton", "embiste"], ["adlet_lanza", "adlet_pico"], ["adlet_arco", "boreal_arco"], "espiritu"],
	"galerias": ["de enanos", "enano", "Capataz Sordo", ["pisoton", "embiste"], ["enano"], ["duende_tira"], "gnomo"],
	"costa": ["sahagin", "sahagin_lanza", "Arponero Mayor", ["embiste", "barrido"], ["sahagin_lanza"], ["sahagin_arco"], "sahagin_mago"],
	"selva": ["kappa", "kappa", "Abuelo Kappa", ["pisoton", "aliento"], ["kappa"], ["gnarling_dardo"], "espiritu"],
	"quemada": ["cenicienta", "ceniza_hacha", "Última Brasa", ["embiste", "aliento"], ["ceniza_hacha"], ["ceniza_mago"], "guardallama"],
	"cielo": ["mirmidona", "mirmidon_hacha", "La Estratega", ["embiste", "barrido"], ["mirmidon_lanza"], ["mirmidon_arco"], "espiritu"],
	"fondo": ["sahagin", "sahagin_lanza", "Arponero Hundido", ["embiste", "anillo"], ["sahagin_lanza"], ["sahagin_arco"], "sahagin_mago"],
	"castillo": ["jiangshi", "jiangshi", "El que Salta Primero", ["embiste", "anillo"], ["jiangshi"], ["arlequin"], "brujo"],
	"guarida": ["del culto", "brujo", "Novicio Mayor", ["anillo", "haz"], ["husk"], ["brujo"], "brujo"],
	"capilla": ["sahagin", "sahagin_lanza", "Campanero", ["embiste", "barrido"], ["sahagin_lanza"], ["sahagin_arco"], "sahagin_mago"],
	"brasa": ["cenicienta", "ceniza_hacha", "Capataz de Brasa", ["embiste", "aliento"], ["ceniza_hacha", "enano"], ["ceniza_mago"], "guardallama"],
	"templo": ["hueca", "haniwa_guardia", "Cabo de Barro", ["embiste", "pisoton"], ["haniwa_soldado", "haniwa_guardia"], ["haniwa_arquero"], ""]}
const CON_CAMPO := ["bosque", "marjal", "dunas", "cumbre", "costa", "selva", "quemada", "cielo", "fondo", "galerias"]

var g
var l := {}                 # número -> {m, j, p, est (0 dormida, 1 alerta), campo, t, oy}
var sig := 1
var prox := 170.0
var mm: MultiMesh
var vencidas := 0

func _init(juego) -> void: g = juego

## Especies que trae la zona, para cargarlas al empezar
static func de(zona: String) -> Dictionary:
	if not T.has(zona): return {}
	var q: Array = T[zona]; var o := {}
	for id: String in q[4] + [q[1]]: o[id] = "andar"
	for id: String in q[5]: o[id] = "tira"
	if q[6] != "" and not o.has(q[6]): o[q[6]] = "tira"
	return o

func activa() -> bool: return l.values().any(func(b): return b["est"] == 1)

## campo: duermen junto al fuego. n: escudos y tiradores
func crea(p: Vector2, campo := false) -> Dictionary:
	var q: Array = T[g.zona]
	var mi: float = g.tt() / 60.0
	var mul := 1.0 + mi * 0.2 + mi * mi * 0.022
	var b := {"m": [], "j": null, "p": p, "est": 0 if campo else 1, "campo": campo, "t": 0.0, "oy": 0.0}
	var n := sig; sig += 1
	var del := 3 + mini(3, int(mi / 6.0)); var det := 2 + mini(2, int(mi / 9.0))
	var ro := []
	for i in del: ro.append(["escudo", q[4][i % q[4].size()]])
	for i in det: ro.append(["arco", q[5][i % q[5].size()]])
	if q[6] != "": ro.append(["chaman", q[6]])
	ro.append(["jefe", q[1]])
	for i in ro.size():
		var a := TAU * i / ro.size()
		var e = g.crear(ro[i][1], p + Vector2.from_angle(a) * (2.6 if campo else 2.0), mul)
		if e.esc > 1.3: e.esc = 1.0; e.hp /= 7.0; e.r /= 1.5; e.dmg /= 1.4; e.xp /= 8     # aquí no hay veteranas sueltas
		var pa: Dictionary = Zonas.PAPEL["tira" if ro[i][0] in ["arco", "chaman"] else "andar"]      # pesa lo que pide su papel, no su especie
		e.hp *= pa["hp"] / e.b["hp"]; e.dmg *= pa["dmg"] / e.b["dmg"]; e.vel *= pa["vel"] / e.b["vel"]
		e.b = e.b.duplicate(); e.b["banda"] = n; e.b["rol"] = ro[i][0]
		e.b.erase("salto"); e.b.erase("bum")
		match ro[i][0]:
			"escudo": e.hp *= 2.0; e.xp = 3; e.b.erase("tiro"); e.b["escudo"] = e.hp * 0.7; e.b["esc0"] = e.hp * 0.7
			"arco": e.xp = 3; e.b["tiro"] = 3.4
			"chaman": e.hp *= 1.3; e.xp = 6; e.b.erase("tiro"); e.b["cura"] = 3.0
			"jefe":
				e.b.erase("tiro"); e.b["menor"] = true; e.b["ataques"] = q[3]; e.titulo = q[2]
				e.esc = 1.4; e.r *= 1.35; e.hp *= 15.0; e.vel = 2.7; e.dmg *= 1.25; e.xp = 18; e.cd = 2.5; b["j"] = e
		e.mhp = e.hp; e.dir = (p - e.p).normalized(); e.rot = atan2(-e.dir.x, -e.dir.y); e.ph = randf() * TAU
		b["m"].append(e)
	l[n] = b
	return b

func tick(d: float) -> void:
	if g.modo in ["noche", "sinfin", "viaje"] and T.has(g.zona):
		var tapa: bool = g.jefe != null and g.jefe.hp > 0.0
		prox -= d * (0.0 if tapa or activa() else 1.0)
		if prox <= 0.0:
			prox = randf_range(150.0, 200.0)
			var b := crea(g.world.push_out(g.pos + Vector2.from_angle(randf() * TAU) * 15.0, 1.6))
			g.sfx.play("jefe"); g.suceso.emit("Banda " + T[g.zona][0], "Escudos delante: rodéalos o usa un mazo. Al chamán, primero")
			b["alta"] = true
	for n in l.keys():
		var b: Dictionary = l[n]
		b["m"] = b["m"].filter(func(e): return e.hp > 0.0 and not e.fuera)
		b["t"] += d
		if b["m"].is_empty(): l.erase(n); _vencida(b); continue
		if b["est"] == 0:
			if b["m"].any(func(e): return e.hp < e.mhp - 0.5 or g.oculto <= 0.0 and e.p.distance_squared_to(g.pos) < 30.0): alerta(b)
			continue
		if b["j"] != null and (b["j"].hp <= 0.0 or b["j"].fuera):          # sin jefe, se desordenan
			b["j"] = null
			for e in b["m"]: g._aturde(e, 1.6); e.b["suelta"] = true
			g.suceso.emit("Se han quedado sin jefe", "Aprovecha: no saben qué hacer")

func alerta(b: Dictionary) -> void:
	b["est"] = 1; b["t"] = 0.0
	g.sfx.play("jefe"); g.sac = 0.3
	for e in b["m"]: e.est = 0; e.cd = randf_range(0.8, 2.0); e.ph = randf() * TAU; if e.b["rol"] == "jefe": e.cd = 2.5
	if b["j"] != null and (g.menor == null or g.menor.hp <= 0.0): g.menor = b["j"]
	g.suceso.emit("¡Te han visto!", "Todo el campamento en pie")

func _vencida(b: Dictionary) -> void:
	vencidas += 1; b["fin"] = true
	if g.acabado: return
	g.cuenta("bandas")
	g._extra("frasco", g.world.push_out(g.pos + Vector2(1.5, 0), 0.6))
	if not b["campo"]: g.suceso.emit("Banda vencida", "Han dejado un frasco")

## Quita las que siguen dormidas (se acabó el tiempo o se quedó lejos)
func levanta(b: Dictionary) -> void:
	if b["est"] == 1: return
	for e in b["m"]: e.hp = 0.0; e.fuera = true
	for n in l.keys(): if is_same(l[n], b): l.erase(n)

func dormida(e) -> bool: return l.has(e.b["banda"]) and l[e.b["banda"]]["est"] == 0

## Lo que hacen mientras no te ven: el primero hace la ronda, los demás miran el fuego
func calma(e, _d: float) -> Vector2:
	var b: Dictionary = l[e.b["banda"]]
	e.est = 0; e.g = 0.0
	var a: Vector2 = e.p - b["p"]
	if is_same(b["m"][0], e):
		var v := a.orthogonal().normalized() * 0.9 + a.normalized() * (4.6 - a.length()) * 0.6
		e.dir = v.normalized(); return v
	e.dir = -a.normalized()
	return Vector2.ZERO

## Corrige el paso de cada una según su papel
func mueve(e, v: Vector2, dir: Vector2, dist: float, d: float) -> Vector2:
	if not l.has(e.b["banda"]) or e.b.has("suelta") or e.est >= 10: return v
	var b: Dictionary = l[e.b["banda"]]
	match e.b["rol"]:
		"escudo":
			if b["j"] == null or fmod(b["t"], 8.5) > 4.5 or dist < 2.2 or dist > 13.0: return v           # cargan
			var i: int = b["m"].find(e)
			var ref: Vector2 = (b["j"].p - g.pos).normalized()
			var des: float = (i - 1.5) * 0.34
			var q: Vector2 = g.pos + ref.rotated(des) * 4.4 - e.p
			return q.limit_length(1.0) * e.vel * 1.25 if q.length() > 0.35 else Vector2.ZERO
		"chaman":
			if e.b["cura"] < 0.0:                      # canaliza
				e.b["canal"] -= d
				e.g = clampf(1.0 - e.b["canal"], 0.0, 1.0)
				var o = e.b.get("a_quien")
				if e.b["canal"] <= 0.0:
					e.b["cura"] = 5.5; e.g = 0.0
					if o != null and o.hp > 0.0:
						var x: float = minf(o.mhp - o.hp, o.mhp * (0.07 if o.b["rol"] == "jefe" else 0.4))
						o.hp += x; g.fx(0, o.p, 1.6, 0.5, Color("8df08a")); g.numero.emit(Vector3(o.p.x, 2.2, o.p.y), "+%d" % int(x), Color("8df08a"))
						if o.b.has("esc0") and not o.b.has("escudo"): o.b["escudo"] = o.b["esc0"] * 0.4
					e.b.erase("a_quien")
				return Vector2.ZERO
			e.b["cura"] -= d
			if e.b["cura"] < 0.0:
				var peor = null; var k := 0.85
				for o in b["m"]: if not is_same(o, e) and o.hp / o.mhp < k and o.p.distance_squared_to(e.p) < 144.0: k = o.hp / o.mhp; peor = o
				if peor == null: e.b["cura"] = 1.0
				else:
					e.b["canal"] = 1.0; e.b["a_quien"] = peor
					g.fx(3, peor.p, 1.6, 1.0, Color("5fe07a")); g.fx(3, e.p, 1.1, 1.0, Color("5fe07a"))
			return -dir * e.vel if dist < 7.0 else v if dist > 10.0 else dir.orthogonal() * e.vel * 0.5
		"arco":
			if b["j"] != null and dist < 6.0: return -dir * e.vel * 0.9
	return v

## Un escudo para lo que llega de frente. El mazo lo parte
func para(e, x: float, kb: Vector2, ti: String) -> float:
	if dormida(e): return x * 2.0                           # por sorpresa
	if not e.b.has("escudo") or e.atu > 0.0: return x
	var fr := Vector2(-sin(e.rot), -cos(e.rot))
	var de_: Vector2 = -kb.normalized() if kb.length() > 0.1 else (g.pos - e.p).normalized()
	if fr.dot(de_) < 0.25 or ti == "veneno": return x
	e.b["escudo"] -= x * (3.0 if ti == "impacto" else 1.0)
	if e.b["escudo"] <= 0.0:
		e.b.erase("escudo"); g._aturde(e, 1.0); g.sfx.play("estallido", 0.1); g.fx(0, e.p, 1.6, 0.3, Color("d8a868"))
		g.numero.emit(Vector3(e.p.x, 2.2, e.p.y), "¡Escudo roto!", Color("ffd890"))
	return x * 0.2

func dibuja() -> void:
	if mm == null:
		if l.is_empty(): return
		mm = g._mm(Art.archivo("x_a_shield_wood_0"), Art.mat(Art.SH_BODY), 24, false)
	var n := 0
	for k in l:
		for e in l[k]["m"]:
			if not e.b.has("escudo") or n >= 24: continue
			var ba := Basis(Vector3.UP, e.rot)
			var y: float = e.y + (0.75 if l[k]["est"] == 1 else 0.35) * e.esc
			mm.set_instance_transform(n, Transform3D(ba.scaled(Vector3.ONE * 1.25), Vector3(e.p.x, y, e.p.y) + ba * Vector3(-0.12, 0.0, -e.r * 0.95))); n += 1
	mm.visible_instance_count = n

# ---------- Campamento ----------
## Un claro llano y despejado, o INF
func sitio() -> Vector2:
	var me := Vector2.INF; var mv := 1e9
	for i in 24:
		var p: Vector2 = g.pos + Vector2.from_angle(randf() * TAU) * randf_range(17.0, 24.0)
		var q: Vector2 = g.world.push_out(p, 2.0)
		if g.world.mapa != null and (not g.world.mapa.libre(q) or g.world.mapa.liq(q) > 0): continue
		var y0: float = g.world.y(q); var v := 0.0
		if y0 < -0.1: continue
		for k in 8: v = maxf(v, absf(g.world.y(q + Vector2.from_angle(TAU * k / 8.0) * 4.5) - y0))
		v += p.distance_to(q) * 0.3
		if v < mv: mv = v; me = q
	return me if mv < 1.2 else Vector2.INF
