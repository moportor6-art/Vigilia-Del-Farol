extends RefCounted
## 1.9: un vecino a sueldo te acompaña una noche. Pelea a su manera; si cae, se levanta al rato.
const Heroe4 := preload("res://scripts/heroe.gd")
## id -> [nombre, clase, precio, nivel del Refugio, texto, arma]
const C := {
	"rufo": ["Rufo, leñador", "lenador", 120, 4, "Hachazos anchos. Aguanta mucho.", "hacha0"],
	"elia": ["Elia, arquera", "cazadora", 120, 4, "Flechas de lejos, sin parar.", "daga0"],
	"yara": ["Yara, curandera", "boticaria", 180, 5, "Te cura cada pocos segundos y ataca poco.", "baston0"],
	"dano": ["Dano, guardia", "guardian", 220, 7, "Aturde y se lleva los golpes por ti.", "maza0"],
	"noa": ["Noa, hechicera", "farolero", 260, 7, "Fuego en área.", "baston0"],
	"vela": ["Vela, sombra", "sombra", 320, 9, "Rápida. Remata a las debilitadas.", "daga0"]}
var g
var id := ""
var h: Node3D
var p := Vector2.ZERO
var rot := 0.0
var hp := 1.0
var mhp := 1.0
var cae := 0.0
var cd := 1.0
var cura := 5.0
var y := 0.0

static func crea(juego, quien: String):
	if not C.has(quien): return null
	var x = load("res://scripts/companero.gd").new()
	x.g = juego; x.id = quien
	seed(hash(quien) + 11)
	var a := Pjs.aspecto(); Clases.al_azar(a); a["ropa"] = Clases.C[C[quien][1]]["ropa"].duplicate(); a["tintes"] = Clases.C[C[quien][1]]["tintes"].duplicate()
	randomize()
	x.h = Heroe4.new(); juego.add_child(x.h)
	var base: String = C[quien][5]
	x.h.base = Clases.C[C[quien][1]]["arma"]; x.h.postura = Heroe4.Golpes.ARMA.get(x.h.base, ["pose_sword1"])[0]; x.h.fam = Items.fam({"b": x.h.base, "r": 0})
	if a.get("farol", "") == "": a["farol"] = Clases.LUZ[C[quien][1]][0]
	x.h.vestir(a, Art.archivo(Items.malla({"b": x.h.base, "r": 1, "p": 1, "e": {}, "id": 0})), Art.archivo(Items.malla({"b": "arco_corto", "r": 0, "p": 1, "e": {}, "id": 0})), Art.mat(Art.SH_BODY))
	if quien == "elia": x.h.tira = "arco"
	x.h.scale = Vector3.ONE * 1.12
	x.p = juego.pos + Vector2(-1.4, 0.8)
	x.hp = 140.0; x.mhp = 140.0
	return x

func tick(d: float) -> void:
	mhp = 120.0 + 14.0 * g.niv
	if cae > 0.0:
		cae -= d; h.rota = true; h.paso(d, 0.0, rot); _pon(d)
		if cae <= 0.0: hp = mhp; h.rota = false; g.fx(0, p, 1.6, 0.4, Color("8df08a"))
		return
	hp = minf(mhp, hp + 1.5 * d); cd -= d; cura -= d
	var q: Array = C[id]
	var lejos: bool = id in ["elia", "noa", "yara"]
	var o = g.mas_cerca(p, 7.5 if lejos else 5.5)
	if o != null and o.p.distance_to(g.pos) > 11.0: o = null
	var meta: Vector2 = g.pos + Vector2(g.mira.y, -g.mira.x) * 1.5 - g.mira * 0.9
	if o != null:
		var di: float = o.p.distance_to(p)
		meta = o.p - (o.p - p).normalized() * (o.r + 0.75) if not lejos else p - (o.p - p).normalized() * 2.0 if di < 3.2 else p
	var v := meta - p
	if v.length() > 17.0 or g.world.mapa != null and p.distance_to(g.pos) > 13.0: p = g.pos + Vector2(1.2, 0.6); v = Vector2.ZERO
	var vel: float = minf(6.3, v.length() * 3.0) if v.length() > 0.3 else 0.0
	if vel > 0.0:
		var np: Vector2 = p + v.normalized() * vel * d
		np = g.world.push_out(np, 0.35)
		if g.world.mapa != null: np = g.world.mapa.dentro(np)
		p = np
	var cara: Vector2 = (o.p - p) if o != null else v if vel > 0.2 else g.mira
	if cara.length() > 0.05: rot = atan2(-cara.x, -cara.y)
	h.golpe = minf(1.0, h.golpe + d * 2.8)
	h.paso(d, vel, rot); _pon(d)
	# lo que le pegan: contacto y proyectiles, a ritmo
	for e in g.cerca(p, 1.0):
		if e.est != 0 or e.atu <= 0.0: hp -= e.dmg * d * (0.22 if id == "dano" else 0.4)
	if hp <= 0.0:
		cae = 18.0; g.numero.emit(Vector3(p.x, 2.3, p.y), "%s cae" % q[0].split(",")[0], Color("ff9a8a")); return
	if g.acabado: return
	g.fte = "companero"
	var x: float = (10.0 + 1.9 * g.niv) * g.m_dmg()
	if id == "yara" and cura <= 0.0:
		cura = 6.5
		if g.hp < g.mhp * 0.95: g.curar(g.mhp * 0.045); g.fx(0, g.pos, 1.6, 0.5, Color("8df08a")); h.atacar(g.pos - p, false)
	if o == null or cd > 0.0: return
	var di: Vector2 = (o.p - p).normalized()
	match id:
		"elia":
			cd = 0.7; h.disparar(di); g.sfx.play("disparo", 0.15)
			g.proys.append({"f": g.fte, "p": p, "v": di * 18.0, "d": x * 0.9, "vida": 0.8, "bus": null, "pasa": 1, "hit": {}, "tp": "flecha"})
		"yara":
			cd = 1.7; h.atacar(di, false)
			g.proys.append({"f": g.fte, "p": p, "v": di * 11.0, "d": x * 0.7, "vida": 0.9, "bus": o, "pasa": 0, "hit": {}, "tp": "veneno"})
		"noa":
			cd = 2.1; h.atacar(di, false); g.fx(0, o.p, 1.9, 0.35, Color("ff7a4a")); g._estalla(o.p, 1.8, x * 1.05)
		_:
			if o.p.distance_to(p) > o.r + 1.5: return
			cd = {"rufo": 1.15, "dano": 1.3}.get(id, 0.55)
			h.atacar(di, id == "rufo")
			g.fx(1, p, 1.9, 0.18, Color("fff0c8"), rot, 0.6); g.sfx.play("tajo", 0.2)
			for e in g.cerca(p + di * 0.9, 2.0 if id == "rufo" else 1.4):
				var k: float = 1.4 if id == "vela" and (e.ven[1] > 0.0 or e.que[1] > 0.0 or e.lento > 0.0 or e.atu > 0.0) else 1.0
				g.herir(e, x * {"rufo": 1.25, "dano": 0.95, "vela": 0.8}.get(id, 1.0) * k, di * 3.0, "corte" if id != "dano" else "impacto")
				if id == "dano" and randf() < 0.3: g._aturde(e, 0.8)

func _pon(d: float) -> void:
	y = move_toward(y, maxf(-0.5, g.world.y(p)), d * 9.0)
	h.position = Vector3(p.x, y, p.y)
