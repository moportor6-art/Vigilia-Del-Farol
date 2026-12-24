extends RefCounted
## Clases de la segunda tanda: golpe cargado, definitiva, armas propias y aliados fijos. g = Game
## (Sin class_name: llega por el actualizador.)
var g
var torres: Array = []

func _init(juego) -> void: g = juego

## Con cetro o bastón, el tipo de daño lo pone la clase
func tipo() -> String:
	return {"escarcha": "hielo", "boticaria": "veneno", "raizal": "veneno"}.get(g.cl, "luz" if g.eq["arma"]["b"] == "cetro" else "fuego")

func definitiva(x: float, ex: float) -> void:
	match g.cl:
		"boticaria": g.ult_t = 7.0 + ex
		"raizal": for i in 6: torre("brote", g.pos + Vector2.from_angle(TAU * i / 6.0) * 3.4, 9.0 + ex, x * 0.3, true)
		"guardian": g.ult_t = 6.0 + ex; g.inv = maxf(g.inv, g.ult_t)
		"escarcha":
			g.ult_t = 6.0 + ex
			for e in g.cerca(g.pos, 13.0): g._congela(e, 3.0); g.herir(e, x * 0.5, Vector2.ZERO, "hielo")
		"lancera": g.ult_t = 5.0 + ex
		"ballestero": for i in 5: torre("torreta", g.pos + Vector2.from_angle(TAU * i / 5.0) * 2.6, 9.0 + ex, x * 0.3, true)

func definitiva_paso(x: float) -> void:
	var pos: Vector2 = g.pos
	match g.cl:
		"boticaria":
			g.ult_c = 0.5
			g.fx(3, pos, 6.0, 0.7, Color(0.5, 0.8, 0.3, 0.45))
			g.hp = minf(g.mhp, g.hp + g.mhp * 0.02)
			for e in g.cerca(pos, 5.8): g._envenena(e, x * 0.22, 2.5); e.lento = maxf(e.lento, 0.8); g.herir(e, x * 0.1, Vector2.ZERO, "veneno")
		"guardian":
			g.ult_c = 0.6
			g.fx(0, pos, 3.4, 0.5, Color("cfd6e2"), 0.0, 0.5)
			for e in g.cerca(pos, 3.2): g._aturde(e, 0.5); g.herir(e, x * 0.35, (e.p - pos).normalized() * 9.0, "impacto")
		"escarcha":
			g.ult_c = 0.25
			var l: Array = g.cerca(pos, 11.0)
			if l.is_empty(): return
			var o = l.pick_random()
			g.fx(0, o.p, 1.6, 0.3, Color("9fd8ff")); g._brota("hielo", o.p, 0.9, 0.3)
			for e in g.cerca(o.p, 1.6): g._congela(e, 0.4); g.herir(e, x * 0.35, Vector2.ZERO, "hielo")
		"lancera":
			g.ult_c = 0.16
			g.fx(1, pos, 2.6, 0.2, Color("ffe08a"), atan2(-g.mira.x, -g.mira.y), 0.8)
			for e in g.cerca(pos, 2.5): g._toque(e, x * 0.24, (e.p - pos).normalized() * 6.0, "arma")

func cargado(x: float, dir: Vector2) -> void:
	match g.cl:
		"boticaria":
			g.sfx.play("disparo")
			for i in 3: g._suelo(g.pos + dir.rotated((i - 1) * 0.55) * 4.0, 2.1 * g.m_area(), 5.0, x * 0.14, "humo", Color("8fd060"))
		"raizal":
			g.sfx.play("piedra")
			for i in 6:
				var p: Vector2 = g.pos + dir * (1.4 + i * 1.35)
				g._brota("raiz", p, 1.3, 1.4)
				for e in g.cerca(p, 1.35): e.rai = maxf(e.rai, 2.2); g.herir(e, x * 0.6, Vector2.ZERO, "impacto")
		"guardian", "lancera":
			var lan: bool = g.cl == "lancera"
			g.sfx.play("tajo"); g.sfx.play("esquiva")
			var ini: Vector2 = g.pos
			g.pos = g.world.push_out(g.pos + dir * (7.0 if lan else 4.0), 0.4)
			g.inv = maxf(g.inv, 0.45)
			for i in 5: g.fx(1 if lan else 0, ini.lerp(g.pos, i / 4.0), 1.9, 0.3, Color(Clases.C[g.cl]["col"]), atan2(-dir.x, -dir.y), 0.7)
			for e in g.en.duplicate():
				if e.hp > 0.0 and Geometry2D.get_closest_point_to_segment(e.p, ini, g.pos).distance_to(e.p) < (1.3 if lan else 1.7) + e.r:
					if not lan: g._aturde(e, 1.3)
					g._toque(e, x * (1.1 if lan else 0.75), dir * (3.0 if lan else 13.0), "arma")
		"escarcha":
			g.sfx.play("fulgor")
			for i in 5: g.proys.append({"f": g.fte, "p": g.pos, "v": dir.rotated((i - 2) * 0.16) * 18.0, "d": x * 0.6, "vida": 0.7, "bus": null, "pasa": 9, "hit": {}, "ar": true, "tp": "hielo", "hie": 0.6, "ti": "hielo", "g": 1.3})
		"ballestero":
			g.sfx.play("piedra")
			torre("torreta", g.pos + dir * 1.4, 12.0, x * 0.32)

func armas(d: float, ar: float, dm: float) -> void:
	var pos: Vector2 = g.pos
	var n: int = g.lv("frascos")
	g.fte = "frascos"
	if n > 0 and g._listo("frascos", d, 3.0):
		var ya := {}
		for i in 3 if g.lv("e_frascos") > 0 else 1:
			var ob = g.mas_cerca(pos, 8.0, ya)
			if ob == null: break
			ya[ob] = 1
			g._suelo(ob.p, (1.5 + 0.12 * n) * ar, 3.2, (3.0 + 1.6 * n) * dm, "humo", Color("8fd060"))
			g.herir(ob, (12.0 + 6.0 * n) * dm, Vector2.ZERO, "veneno")
	if g.cl == "raizal":
		n = g.lv("brotes_a")
		g.fte = "brotes_a"
		if g._listo("brotes_a", d, 5.0 - 0.25 * n):
			var ev: bool = g.lv("e_brotes_a") > 0
			for i in 1 + n / 3: torre("brote", g.world.push_out(pos + Vector2.from_angle(randf() * TAU) * randf_range(1.5, 3.0), 0.4), 14.0 if ev else 7.0, (8.0 + 3.5 * n) * dm * (1.0 + g.bono("dmg_arma")), ev)
	n = g.lv("puas_e")
	g.fte = "puas_e"
	if n > 0 and g._listo("puas_e", d, 1.3):
		var r := (1.9 + 0.12 * n) * ar
		var l: Array = g.cerca(pos, r)
		if not l.is_empty(): g.fx(0, pos, r * 1.1, 0.25, Color("cfd6e2"), 0.0, 0.6)
		for e in l:
			if g.lv("e_puas_e") > 0: g._aturde(e, 0.4); g._sangra(e, 6.0, 2.0)
			g.herir(e, (12.0 + 6.0 * n) * dm, (e.p - pos).normalized() * 3.0, "punta")
	n = g.lv("carambanos")
	g.fte = "carambanos"
	if n > 0 and g._listo("carambanos", d, 0.35 if g.lv("e_carambanos") > 0 else 1.5):
		var l: Array = g.cerca(pos, 9.0)
		l.shuffle()
		for e in l.slice(0, 1 if g.lv("e_carambanos") > 0 else 1 + n / 2):
			g.fx(0, e.p, 1.3, 0.3, Color("9fd8ff")); g._brota("hielo", e.p, 0.8, 0.35)
			for o in g.cerca(e.p, 1.3 * ar): g._congela(o, 0.3); g.herir(o, (9.0 + 4.0 * n) * dm, Vector2.ZERO, "hielo")
	n = g.lv("jabalinas")
	g.fte = "jabalinas"
	if n > 0 and g.mas_cerca(pos, 9.0) != null and g._listo("jabalinas", d, 2.0):
		var di: Vector2 = (g.mas_cerca(pos, 9.0).p - pos).normalized()
		var k := 1 + n / 3
		for v: Vector2 in ([di, -di, di.orthogonal(), -di.orthogonal()] if g.lv("e_jabalinas") > 0 else [di]):
			for i in k: g.proys.append({"f": g.fte, "p": pos, "v": v.rotated((i - (k - 1) / 2.0) * 0.15) * 17.0, "d": (13.0 + 5.5 * n) * dm, "vida": 0.75, "bus": null, "pasa": 8, "hit": {}, "tp": "asta", "ti": "punta", "g": 1.0, "ar": true})
	n = g.lv("petardos")
	g.fte = "petardos"
	if n > 0 and g.mas_cerca(pos, 10.0) != null and g._listo("petardos", d, 2.6):
		var di: Vector2 = (g.mas_cerca(pos, 10.0).p - pos).normalized()
		var k := 1 + n / 4
		for i in k: g.proys.append({"f": g.fte, "p": pos, "v": di.rotated((i - (k - 1) / 2.0) * 0.3) * 15.0, "d": (15.0 + 6.0 * n) * dm, "vida": 0.7, "bus": null, "pasa": 0, "hit": {}, "bola": (1.6 + 0.08 * n) * ar, "g": 0.8, "fue": true, "ar": true, "fuego": 5.0 * dm if g.lv("e_petardos") > 0 else 0.0})

## Torretas y brotes: aliados fijos que atacan solos
func torre(que: String, p: Vector2, dura: float, x: float, fuerte := false) -> void:
	var tor := que == "torreta"
	var mias := torres.filter(func(q): return q["q"] == que and not q["f"])
	if not fuerte and mias.size() >= (3 if tor else 6): mias[0]["t"] = 0.0
	var n: MeshInstance3D = g._mi(Art.archivo("x_b_crossbow_bone0" if tor else "brote"), Art.mat(Art.SH_BODY))
	n.scale = Vector3.ONE * (0.8 if tor else 1.25 if fuerte else 0.9)
	n.position = Vector3(p.x, (0.62 if tor else 0.0) + g.world.ras(p), p.y)
	if tor:
		var b: MeshInstance3D = g._mi(Art.archivo("x_b_crossbow_bone1"), Art.mat(Art.SH_BODY))
		b.position.y = -0.76
		n.add_child(b)
	g.add_child(n)
	g.fx(0, p, 1.4, 0.35, Color("e0b070") if tor else Color("a8d070"))
	torres.append({"q": que, "n": n, "p": p, "t": dura * (1.25 if g.cl == "ballestero" else 1.0), "c": randf() * 0.4, "d": x, "f": fuerte, "y": n.position.y, "o": g.fte if g.fte in ["ulti", "brotes_a"] else "torres"})

func paso(d: float) -> void:
	if torres.is_empty(): return
	for q: Dictionary in torres:
		q["t"] -= d; q["c"] -= d
		q["n"].position.y = q["y"] - 1.5 * clampf(1.0 - q["t"] * 3.0, 0.0, 1.0)
		if q["t"] <= 0.0: q["n"].queue_free(); continue
		if q["c"] > 0.0: continue
		g.fte = q["o"]
		var tor: bool = q["q"] == "torreta"
		var o = g.mas_cerca(q["p"], 9.0 if tor else 2.7)
		if o == null: q["c"] = 0.2; continue
		var di: Vector2 = (o.p - q["p"]).normalized()
		q["n"].rotation.y = atan2(-di.x, -di.y)
		if tor:
			q["c"] = 0.8
			g.sfx.play("disparo", 0.1)
			g.proys.append({"f": g.fte, "p": q["p"], "v": di * 20.0, "d": q["d"] * (1.0 + g.bono("dmg_arco")), "vida": 0.6, "bus": null, "pasa": 1 + int(g.bono("pasa")), "hit": {}, "arco": true})
		else:
			q["c"] = 1.0
			g.fx(0, q["p"], 2.7, 0.25, Color("a8d070"), 0.0, 0.5)
			for e in g.cerca(q["p"], 2.6):
				if q["f"] or randf() < 0.35: e.rai = maxf(e.rai, 0.7)
				g.herir(e, q["d"], Vector2.ZERO, "impacto")
	torres = torres.filter(func(q): return q["t"] > 0.0)
