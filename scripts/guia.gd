extends Node3D
## 2.21: halo de guía. Un aro de luz a tus pies con tres flechas hacia el objetivo y una columna de luz donde está.
## Rodea muros en minas y mapas, y en las ruinas va de puerta en puerta.
const COL := {"meta": "ffcf6a", "jefe": "ff6a5a", "encargo": "8fe6ff", "cobro": "8df08a", "marca": "ffffff", "suceso": "d0a0ff"}
var g
var q := {}                  # {p, t, c} objetivo de ahora
var ir := Vector2.INF        # punto al que apuntan las flechas (la esquina siguiente si hay muros)
var _aro: MeshInstance3D
var _fl := []
var _haz: MeshInstance3D
var _mh: ShaderMaterial
var _t := 0.0
var _al := 0.0
var _di := Vector2.UP
var _campo := {}
var _cm := Vector2i(1 << 20, 0)
var _ct := 0.0

func _ready() -> void:
	add_to_group("propio")            # cada pantalla pinta el suyo: no viaja por la red
	_aro = g._disco(2, Color(COL["meta"]), 1.15); add_child(_aro)
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_normal(Vector3.UP)
	for l: Array in [[Vector3(0, 0, -0.5), Vector3(0.5, 0, 0.1), Vector3(0.5, 0, 0.45)], [Vector3(0, 0, -0.5), Vector3(0.5, 0, 0.45), Vector3(0, 0, -0.12)], [Vector3(0, 0, -0.5), Vector3(0, 0, -0.12), Vector3(-0.5, 0, 0.45)], [Vector3(0, 0, -0.5), Vector3(-0.5, 0, 0.45), Vector3(-0.5, 0, 0.1)]]:
		for v: Vector3 in l: st.add_vertex(v)
	var me := st.commit()
	for i in 3:
		var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.disable_fog = true
		var n: MeshInstance3D = g._mi(me, m); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n); _fl.append(n)
		var so: MeshInstance3D = g._mi(me, m.duplicate()); so.material_override.render_priority = -1; so.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; so.scale = Vector3(1.32, 1, 1.32); so.position = Vector3(0, -0.01, 0.0); n.add_child(so)      # filo oscuro: se ve también sobre nieve
	var c := CylinderMesh.new(); c.top_radius = 0.9; c.bottom_radius = 1.1; c.height = 9.0; c.cap_top = false; c.cap_bottom = false; c.radial_segments = 20; c.rings = 1
	_mh = Art.mat("shader_type spatial;\nrender_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;\nuniform vec4 tint : source_color = vec4(1.0);\nuniform float al = 1.0;\nvarying float h;\nvoid vertex(){ h = VERTEX.y / 9.0 + 0.5; }\nvoid fragment(){ ALBEDO = tint.rgb; ALPHA = al * 0.55 * pow(1.0 - h, 1.6) * (0.8 + 0.2 * sin(TIME * 3.0 - h * 9.0)); }")
	_haz = g._mi(c, _mh); _haz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_haz)
	visible = false

## Qué toca ahora: {p, t, c, cerca (metros a los que ya no hace falta)} o vacío
func busca() -> Dictionary:
	if g.acabado: return {}
	if g.av != null: return g.av.guia()
	var s: Dictionary = g.noc.s if g.noc != null else {}
	if not s.is_empty() and s.has("p") and not s["k"] in ["cerco", "estrellas", "meteoros"]: return {"p": s["p"], "t": "", "c": "suceso"}
	if not g.ret.ras.is_empty() and int(g.ret.ras["i"]) < 3: return {"p": g.ret.ras["p"], "t": "", "c": "suceso"}
	if g.modo == "mina" and g.rui != null:
		if g.rui.meta() != Vector2.INF: return {"p": g.rui.meta(), "t": "Baja por la trampilla", "c": "meta", "cerca": 2.0}
		if g.rui.fondo(): return {"p": g.rui.guar.p, "t": "", "c": "jefe"} if g.rui.guar != null and g.rui.guar.hp > 0.0 else {"p": g.rui.elev, "t": "Sube al montacargas", "c": "meta", "cerca": 2.0} if g.rui.elev != Vector2.INF else {}
		return _mas_cerca(func(_e): return true, "")
	if g.modo == "ruina" and g.rui != null: return _ruina()
	for e in [g.jefe, g.menor]: if e != null and e.hp > 0.0 and e.est != 6: return {"p": e.p, "t": "", "c": "jefe", "cerca": 11.0}
	return {}
func _mas_cerca(vale: Callable, t: String) -> Dictionary:
	var m = null
	for e in g.en: if e.hp > 0.0 and vale.call(e) and (m == null or e.p.distance_squared_to(g.pos) < m.p.distance_squared_to(g.pos)): m = e
	return {"p": m.p, "t": t, "c": "encargo", "cerca": 9.0} if m != null else {}

# ---------- Ruinas: de sala en sala ----------
var _pto := Vector2.INF
func _ruina() -> Dictionary:
	var r = g.rui
	if r.fin >= 0.0 or r.salas[r.act]["est"] == 1: return {}
	var yo := -1
	for i in r.salas.size(): if r._sala(i).grow(0.3).has_point(g.pos): yo = i
	var pas := {}
	if yo < 0:
		for p: Dictionary in r.pasos: if (p["r"] as Rect2).grow(0.5).has_point(g.pos): pas = p
		if pas.is_empty(): return {}
	var de := {}; var cola: Array = [yo] if yo >= 0 else [pas["a"], pas["b"]]
	for k: int in cola: de[k] = -1
	var mejor := -1; var i := 0
	while i < cola.size():
		var o: int = cola[i]; i += 1
		if r.salas[o]["est"] == 0:
			var v := func(k: int) -> int: return 0 if r.salas[k]["tipo"] == "tesoro" else 2 if r.salas[k]["tipo"] == "jefe" else 1
			if mejor < 0 or v.call(o) < v.call(mejor): mejor = o
		for p: Dictionary in r.pasos:
			if p["llave"] or not o in [p["a"], p["b"]]: continue
			var n: int = p["b"] if p["a"] == o else p["a"]
			if not de.has(n): de[n] = o; cola.append(n)
	if mejor < 0: return {}
	var sig := mejor
	while de[sig] != -1 and de[sig] != yo: sig = de[sig]
	_pto = r.salas[sig]["c"]
	if yo >= 0:                        # primero la puerta, luego el pasillo
		var u: Vector2 = (_pto - r.salas[yo]["c"]).normalized(); var pu: Vector2 = r.salas[yo]["c"] + u * (r.M - 0.5)
		if (g.pos - pu).dot(u) < -0.6 and absf((g.pos - pu).dot(u.orthogonal())) > 0.7: _pto = pu
	return {"p": r.salas[mejor]["c"], "t": r.NOM[r.salas[mejor]["tipo"]] if r.salas[mejor]["vista"] or r.salas[mejor]["tipo"] in ["tesoro", "jefe"] else "Sala sin explorar", "c": "jefe" if r.salas[mejor]["tipo"] == "jefe" else "meta", "cerca": 1.0}

# ---------- Rodear muros ----------
func _celda(p: Vector2) -> Vector2i: return g.world.mapa._cel(p) if g.world.mapa != null else Vector2i(roundi(p.x), roundi(p.y))
func _sitio(k: Vector2i) -> Vector2:
	var m = g.world.mapa
	return Vector2(k) if m == null else Vector2(((k.x + 0.5) * 2.0 - m.cx) * m.U, -((k.y + 0.5) * 2.0 - m.cy) * m.U)
func _pisa(k: Vector2i) -> bool: return g.world.mapa._g2(k) if g.world.mapa != null else g.rui.F.has(k)
var _nu := {}                # la cuenta en marcha: se hace a trozos para no dar tirones
var _cola: Array[Vector2i] = []
var _ci := 0
func _cuenta() -> void:
	if _cola.is_empty(): return
	var y := _celda(g.pos); var n := 0
	while _ci < _cola.size() and n < 700:
		var o := _cola[_ci]; _ci += 1; n += 1; var v: int = _nu[o] + 1
		for e: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]: if not _nu.has(o + e) and _pisa(o + e): _nu[o + e] = v; _cola.append(o + e)
	if _ci >= _cola.size() or _nu.has(y) and int(_nu[_cola[_ci]]) > int(_nu[y]) + 8: _campo = _nu; _nu = {}; _cola = []
func _rodea(a: Vector2, d: float) -> Vector2:
	_ct -= d
	var k := _celda(a)
	if k != _cm and _ct <= 0.0 and _cola.is_empty() or not _campo.has(_celda(g.pos)) and _ct <= -1.0 and _cola.is_empty():
		_ct = 1.5; _cm = k; _nu = {}; _ci = 0
		for x in range(-2, 3): for y in range(-2, 3): if _pisa(k + Vector2i(x, y)) and _cola.is_empty(): _cola.append(k + Vector2i(x, y)); _nu[k + Vector2i(x, y)] = 0
		if _cola.is_empty(): return a
	var y := _celda(g.pos)
	if not _campo.has(y) or _campo[y] < 4: return a
	for _i in 4:                       # unos pasos por delante, para que no tiemble
		var me := y
		for x in range(-1, 2): for z in range(-1, 2):
			var o := y + Vector2i(x, z)
			if _campo.get(o, 9999) < _campo[me] and (x == 0 or z == 0 or _pisa(y + Vector2i(x, 0)) and _pisa(y + Vector2i(0, z))): me = o
		y = me
	return _sitio(y)

## Al aire libre: si delante hay un árbol, una casa o una roca, las flechas lo rodean
var _lado := 1.0
func _libre(u: Vector2) -> bool:
	for r: float in [0.7, 1.4, 2.1, 2.8]:
		var p: Vector2 = g.pos + u * r
		if g.world.push_out(p, 0.45).distance_squared_to(p) > 0.004 or g.obs != null and g.obs.fuera(p, 0.4).distance_squared_to(p) > 0.004: return false
	return true
func _esquina(a: Vector2) -> Vector2:
	var u: Vector2 = (a - g.pos).normalized()
	if g.pos.distance_to(a) < 4.0 or _libre(u): return a
	for k: float in [0.4, 0.8, 1.2, 1.6, 2.1]: for l: float in [_lado, -_lado]:
		if _libre(u.rotated(k * l)): _lado = l; return g.pos + u.rotated(k * l) * 4.0
	return a

func tick(d: float) -> void:
	_t -= d
	_cuenta()
	if _t <= 0.0:
		_t = 0.2; _pto = Vector2.INF
		q = busca() if Data.aj["guia"] and not g.demo and g.modo != "refugio" else {}
		if not q.is_empty() and q["p"] != Vector2.INF:
			ir = _pto if _pto != Vector2.INF else _rodea(q["p"], 0.2) if g.world.mapa != null or g.modo == "mina" else _esquina(q["p"])
	var hay: bool = not q.is_empty() and q["p"] != Vector2.INF
	var di: float = g.pos.distance_to(q["p"]) if hay else 0.0
	_al = move_toward(_al, 1.0 if hay and di > float(q.get("cerca", 5.0)) else 0.0, d * 3.0)
	visible = _al > 0.01 or hay
	if not visible: return
	var c: Color = Color(COL[q.get("c", "meta")]) if hay else _aro.material_override.get_shader_parameter("tint")
	if hay and (ir - g.pos).length() > 0.3: _di = Vector2.from_angle(lerp_angle(_di.angle(), (ir - g.pos).angle(), 1.0 - exp(-d * 9.0)))
	var y: float = maxf(0.0, g.world.y(g.pos)) if g.world.mapa == null and g.rui == null else 0.0
	_aro.visible = _al > 0.01; _aro.position = Vector3(g.pos.x, y + 0.09, g.pos.y); _aro.scale = Vector3(2.7, 1, 2.7) * (1.0 + 0.02 * sin(g.t * 3.0)); _aro.material_override.set_shader_parameter("tint", Color(c, 0.22 * _al))
	for i in 3:
		var p: Vector2 = g.pos + _di * (3.1 + 0.6 * i); var n: MeshInstance3D = _fl[i]; n.visible = _al > 0.01
		n.position = Vector3(p.x, (maxf(0.0, g.world.y(p)) if g.world.mapa == null and g.rui == null else 0.0) + 0.16, p.y); n.rotation.y = atan2(-_di.x, -_di.y); n.scale = Vector3.ONE * (0.95 - 0.14 * i)
		var f: float = _al * (0.45 + 0.55 * maxf(0.0, sin(g.t * 5.0 - i * 0.9)))
		n.material_override.albedo_color = Color(c, f); n.get_child(0).material_override.albedo_color = Color(0.05, 0.05, 0.1, f * 0.75)
	_haz.visible = hay and di < 60.0 and q.get("c", "") != "jefe"
	if _haz.visible:
		var yh: float = maxf(0.0, g.world.y(q["p"])) if g.world.mapa == null and g.rui == null else 0.0
		_haz.position = Vector3(q["p"].x, yh + 4.4, q["p"].y); _mh.set_shader_parameter("tint", c); _mh.set_shader_parameter("al", clampf((di - 2.0) / 5.0, 0.15, 1.0))
