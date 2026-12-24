extends RefCounted
## 2.1 Cooperativo por red. Quien abre la sala lleva la partida entera y manda "fotos" 15 veces por segundo; la otra solo dibuja.
## Las mallas sueltas (trampas, lava, torres, cofres...) se copian solas: cualquier nodo que exista allí aparece aquí.
const MIO := ["hp", "mhp", "esq", "esq_cd", "tis_cd", "tis_max", "ful", "niveles", "carga", "ult_t", "agu", "guardia", "rota", "escudo", "acd", "amax", "cargado", "nado", "barajas", "saltos", "destierros", "vetadas", "pcd", "pmax", "oculto", "hecho", "alto", "planea", "base_y", "mira", "corre", "roble"]
const TODOS := ["t", "niv", "xp", "bajas", "jefe_i", "vencidos", "criticos", "golpes", "dolor", "t_ant", "acabado", "asalto", "sac"]
const ANI := ["clip", "ct", "cx", "c_aim", "c_arco", "c_w", "c_dir", "golpe", "g_aim", "reves", "entero", "tiro", "t_aim", "rueda", "bebe", "alza", "dolor", "final", "aire", "sube", "planea", "nada", "escala", "guardia", "rota", "montada", "cadena", "carga", "hace", "u_vel", "u_rum"]
const RITMO := 1.0 / 15.0
const VE := 30.0
var g
var red
var soy := 0                 # 0 la que manda, 1 la que dibuja
var reg: Array = []          # lo que ha pasado desde la última foto
var _t := 0.0
var _ids := {}               # nodo -> [número, última posición, ajustes]
var _nid := 0
var _mk := {}                # mallas ya mandadas
var _sk := {}                # sombreadores ya mandados
var _uni := {}
var _ult := {}               # últimos valores mandados
var _eid := 0
# la que dibuja
var raiz: Node3D
var _nodos := {}
var _mallas := {}
var _somb := {}
var _en := {}
var _va := [[Vector2.ZERO, Vector2.ZERO], [Vector2.ZERO, Vector2.ZERO]]
var _int := 0.07
var _desde := 0.0
var luz_v := {}
var hz := 0.0

func _init(juego, r, quien: int) -> void: g = juego; red = r; soy = quien

func boton(id: String, si := true) -> void: red.dice(["k", id, si])
func apunta(x: Array) -> void: if reg.size() < 260: reg.append(x)

func conecta() -> void:
	g.numero.connect(func(p: Vector3, s: String, c: Color): if reg.size() < 120: apunta(["n", p, s, c]))
	g.aviso.connect(func(s: String): apunta(["a", s]))
	g.suceso.connect(func(a: String, b: String): apunta(["u", a, b]))
	g.botin.connect(func(_i): apunta(["b"]))
	g.sfx.reg = self; g.ef.p.reg = self

# ---------- La que manda ----------
func tick(d: float) -> void:
	_t += d
	if _t < RITMO: return
	_t = minf(_t - RITMO, RITMO)
	if red.atasco(): return
	red.foto(toma())

func toma() -> PackedByteArray:
	var o := {}
	var he := []
	for i in 2:
		var otro: bool = (i == 1) != g.duo.dentro
		var h = g.duo.B["hero"] if otro else g.hero
		var di := {}
		for k: String in MIO:
			var v = g.duo.B[k] if otro else g.get(k)
			if _nuevo("%d%s" % [i, k], v): di[k] = v
		var an := {}
		for k: String in ANI:
			var v = h.get(k)
			if _nuevo("%da%s" % [i, k], v): an[k] = v
		he.append([g.duo.p(i), h.position.y, di, an, g.duo.caida[i], g.duo.ayuda[i], (g.duo.B["luz"] if otro else g.luz).light_energy])
	o["h"] = he
	var gl := {}
	for k: String in TODOS:
		var v = g.get(k)
		if _nuevo(k, v): gl[k] = v
	o["g"] = gl
	var ce: Vector2 = g.duo.p(1)
	# criaturas
	var b := StreamPeerBuffer.new(); var nom := []; var n := 0
	b.put_u16(0)
	for e in g.en:
		if e.p.distance_squared_to(ce) > VE * VE or e.b.has("eco"): continue
		if not e.has_meta("n"): _eid = (_eid + 1) % 65000; e.set_meta("n", _eid)
		var j: int = nom.find(e.id)
		if j < 0: j = nom.size(); nom.append(e.id)
		b.put_u16(e.get_meta("n")); b.put_u8(j)
		b.put_16(clampi(roundi((e.p.x - ce.x) * 900.0), -32000, 32000)); b.put_16(clampi(roundi((e.p.y - ce.y) * 900.0), -32000, 32000))
		b.put_16(roundi(e.y * 500.0)); b.put_u8(roundi(fposmod(e.rot, TAU) / TAU * 255.0)); b.put_u8(roundi(fposmod(e.ph, TAU) / TAU * 255.0))
		b.put_u8(clampi(roundi(e.fl * 100.0), 0, 255)); b.put_u8(clampi(roundi(e.cam * 100.0), 0, 255)); b.put_16(clampi(roundi(e.g * 1000.0), -32000, 32000))
		b.put_8(clampi(roundi(e.lad * 100.0), -127, 127)); b.put_u8(clampi(roundi(e.esc * 40.0), 0, 255)); b.put_u8(e.est if e.est != 6 else 7 if e.ult == "pasada" else 6)
		b.put_u8(1 if e.fri[0] >= 1.0 else 0)
		n += 1
	b.seek(0); b.put_u16(n)
	o["e"] = b.data_array; o["en"] = nom
	for q: Array in [["j", g.jefe], ["m", g.menor]]:
		if q[1] != null and q[1].hp > 0.0: o[q[0]] = [q[1].get_meta("n", -1), q[1].hp, q[1].mhp, q[1].titulo, q[1].fase]
	var pr := []
	for q: Dictionary in g.proys:
		if pr.size() < 160: pr.append([q["p"], q["v"], 1 if q.has("arco") else 2 if q.has("fue") else 0, q.get("tp", ""), float(q.get("g", 1.7 if q["bus"] == null else 1.0))])
	o["p"] = pr
	var es := PackedVector2Array()
	for q: Dictionary in g.espor: if es.size() < 300: es.append(q["p"]); es.append(q["v"])
	o["s"] = es
	var ob := PackedVector2Array(); var ov := PackedByteArray()
	for q: Array in g.orbes:
		if ob.size() < 220 and q[0].distance_squared_to(ce) < 500.0: ob.append(q[0]); ov.append(clampi(int(q[1]), 0, 255))
	o["o"] = ob; o["ov"] = ov
	o["z"] = [g.sol.light_energy, g.sol.light_color, g.env.ambient_light_energy, g.env.ambient_light_color, g.env.background_color, g.env.fog_light_color, g.env.fog_depth_begin - g.fog_x, g.env.fog_depth_end - g.fog_x]
	_nodos_de(o, ce)
	o["r"] = reg; reg = []
	return var_to_bytes(o)

func _nuevo(k: String, v) -> bool:
	var h: int = hash(v)
	if _ult.get(k) == h: return false
	_ult[k] = h; return true

## Todas las mallas sueltas de la partida, con lo que cambia desde la foto anterior
func _nodos_de(o: Dictionary, ce: Vector2) -> void:
	var fu := {g.hero: 1, g.duo.B["hero"]: 1, g.duo.B["luz"]: 1}
	for f: Array in g.fxs: fu[f[0]] = 1
	var vis := {}; var nu := []; var mv := []; var pa := []; var ma := []; var so := []
	var pila: Array = [g]
	while not pila.is_empty():
		var p: Node = pila.pop_back()
		for c: Node in p.get_children():
			if fu.has(c) or c.is_in_group("propio") or c is Node3D and not c.visible: continue
			if c.get_child_count() > 0: pila.append(c)
			var uno := false
			if c is MultiMeshInstance3D:
				uno = c.multimesh != null and c.multimesh.instance_count == 1 and c.multimesh.visible_instance_count == 1 and c.multimesh.use_custom_data
				if not uno: continue
			elif not c is MeshInstance3D: continue
			var me: Mesh = c.multimesh.mesh if uno else c.mesh
			if me == null: continue
			var xf: Transform3D = c.global_transform
			if uno: xf = xf * c.multimesh.get_instance_transform(0)
			if absf(xf.origin.x - ce.x) > VE + 8.0 or absf(xf.origin.z - ce.y) > VE + 8.0 or xf.origin.y < -9.0: continue
			var id := c.get_instance_id()
			vis[id] = 1
			var cu: Color = c.multimesh.get_instance_custom_data(0) if uno else Color.BLACK
			if not _ids.has(id):
				_nid += 1
				var mt: Material = c.material_override
				if mt == null and me.get_surface_count() > 0: mt = me.surface_get_material(0)
				var aj := _ajustes(mt, so)
				_ids[id] = [_nid, xf, aj, mt, cu]
				nu.append([_nid, _malla(me, ma), aj, xf, uno, cu])
			else:
				var q: Array = _ids[id]
				if not (q[1] as Transform3D).is_equal_approx(xf) or uno and q[4] != cu: q[1] = xf; q[4] = cu; mv.append([q[0], xf, cu] if uno else [q[0], xf])
				if q[2][0] == "s" and (q[3] as ShaderMaterial).shader == Art._sh.get(Art.SH_FX):
					var a2 := _ajustes(q[3], so)
					if a2 != q[2]: q[2] = a2; pa.append([q[0], a2])
	var fuera := PackedInt32Array()
	for id in _ids.keys(): if not vis.has(id): fuera.append(_ids[id][0]); _ids.erase(id)
	if not ma.is_empty(): o["ma"] = ma
	if not so.is_empty(): o["so"] = so
	if not nu.is_empty(): o["nu"] = nu
	if not mv.is_empty(): o["mv"] = mv
	if not pa.is_empty(): o["pa"] = pa
	if not fuera.is_empty(): o["fu"] = fuera

func _malla(m: Mesh, ma: Array) -> int:
	var k := m.get_instance_id()
	if not _mk.has(k):
		_mk[k] = _mk.size() + 1
		var id = Art._cache.find_key(m)
		if id != null and FileAccess.file_exists("res://modelos/%s.malla.res.bin" % str(id)): ma.append([_mk[k], str(id)])
		else:
			var l := []
			for i in m.get_surface_count():
				l.append(m.surface_get_arrays(i))
			ma.append([_mk[k], l])
	return _mk[k]

func _ajustes(m: Material, so: Array) -> Array:
	if m is ShaderMaterial and m.shader != null:
		var s: Shader = m.shader; var k := s.get_instance_id()
		if not _sk.has(k):
			_sk[k] = _sk.size() + 1; so.append([_sk[k], s.code])
			_uni[k] = s.get_shader_uniform_list().map(func(q): return q["name"])
		var d := {}
		for q: String in _uni[k]:
			var v = m.get_shader_parameter(q)
			if v != null and not v is Object: d[q] = v
		return ["s", _sk[k], d]
	if m is StandardMaterial3D: return ["m", m.albedo_color, m.transparency, m.emission if m.emission_enabled else Color.BLACK, m.shading_mode, m.cull_mode]
	return ["m", Color.WHITE, 0, Color.BLACK, 1, 0]

# ---------- La que dibuja ----------
func limpia() -> void:
	for c: Node in g.get_children():
		if c == g.hero or c == g.duo.B["hero"] or c == g.luz or c == g.duo.B["luz"] or c is MultiMeshInstance3D or c == g.ef.p or c == g.cie or c == g.gui: continue
		if c is Node3D: c.visible = false
	g.masc = null; g.mon = null; g.comp = null; g.con_b = null; g.ban = null; g.viv = null
	raiz = Node3D.new(); g.add_child(raiz)

func _hay(id: String) -> bool:
	if g.fichas.has(id): return true
	if not FileAccess.file_exists("res://modelos/%s.malla.res.bin" % id) and not id in ["bufido", "vejiga"]: return false
	g.carga_especie(id, "andar"); return true

func pon(by: PackedByteArray) -> void:
	var o = bytes_to_var(by)
	if not o is Dictionary or not o.has("h"): return
	_int = lerpf(_int, clampf(_desde, 0.03, 0.25), 0.15); _desde = 0.0
	for k: String in o["g"]: if k in TODOS and k != "acabado": g.set(k, o["g"][k])
	for i in 2:
		var q: Array = o["h"][i]; var mia: bool = i == 1          # aquí la segunda soy yo
		for k: String in q[2]:
			if not k in MIO: continue
			if not mia: g.duo.B[k] = q[2][k]
			elif k != "corre": g.set(k, q[2][k])
		var h = g.hero if mia else g.duo.B["hero"]
		for k: String in q[3]:
			if not k in ANI: continue
			var a = h.get(k); var v = q[3][k]
			if v is float and k in ["cx", "golpe", "tiro", "bebe", "alza", "dolor", "rueda"] and absf(v - float(a)) < 0.22: continue
			h.set(k, v)
		var x: int = 0 if mia else 1
		_va[x][0] = g.duo.p(x); _va[x][1] = q[0]
		h.position.y = lerpf(h.position.y, q[1], 0.6)
		g.duo.caida[x] = q[4]; g.duo.ayuda[x] = q[5]; luz_v[x] = q[6]
	_criaturas(o)
	g.proys.clear()
	for q: Array in o["p"]:
		var d := {"p": q[0], "v": q[1], "g": q[4], "bus": null}
		if q[2] == 1: d["arco"] = true
		elif q[2] == 2: d["fue"] = true
		if q[3] != "": d["tp"] = q[3]
		g.proys.append(d)
	g.espor.clear()
	for i in range(0, o["s"].size(), 2): g.espor.append({"p": o["s"][i], "v": o["s"][i + 1], "vida": 9.0})
	g.orbes.clear()
	for i in o["o"].size(): g.orbes.append([o["o"][i], int(o["ov"][i]), 0.0, 0])
	luz_v["z"] = o["z"]
	for q: Array in o.get("ma", []):
		if q[1] is String: _mallas[q[0]] = Art.archivo(q[1])
		else:
			var m := ArrayMesh.new()
			for a: Array in q[1]: m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
			_mallas[q[0]] = m
	for q: Array in o.get("so", []): _somb[q[0]] = q[1]
	for id: int in o.get("fu", []): if _nodos.has(id): _nodos[id][0].queue_free(); _nodos.erase(id)
	for q: Array in o.get("nu", []):
		var n: Node3D
		var mt := _material(q[2])
		if q[4]:
			var mm: MultiMesh = MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = _mallas.get(q[1]); mm.instance_count = 1
			mm.set_instance_transform(0, Transform3D()); mm.set_instance_custom_data(0, q[5])
			n = MultiMeshInstance3D.new(); n.multimesh = mm; n.material_override = mt
		else: n = g._mi(_mallas.get(q[1]), mt)
		if mt is ShaderMaterial and mt.shader == Art._sh.get(Art.SH_FX): (n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		raiz.add_child(n); n.transform = q[3]
		_nodos[q[0]] = [n, q[3], false]
	for q: Array in o.get("mv", []):
		if not _nodos.has(q[0]): continue
		_nodos[q[0]][1] = q[1]; _nodos[q[0]][2] = true
		if q.size() > 2: _nodos[q[0]][0].multimesh.set_instance_custom_data(0, q[2])
	for q: Array in o.get("pa", []):
		if _nodos.has(q[0]) and q[1][0] == "s":
			for k: String in q[1][2]: _nodos[q[0]][0].material_override.set_shader_parameter(k, q[1][2][k])
	for r: Array in o["r"]: _suceso(r)

func _material(a: Array) -> Material:
	if a[0] == "s": return Art.mat(_somb.get(a[1], Art.SH_BODY), a[2])
	var m := StandardMaterial3D.new()
	m.albedo_color = a[1]; m.transparency = a[2]; m.shading_mode = a[4]; m.cull_mode = a[5]
	if a[3] != Color.BLACK: m.emission_enabled = true; m.emission = a[3]
	return m

func _criaturas(o: Dictionary) -> void:
	var b := StreamPeerBuffer.new(); b.data_array = o["e"]
	var ce: Vector2 = _va[0][1]; var vis := {}; var l: Array = []
	for _i in b.get_u16():
		var id := b.get_u16(); var es: String = o["en"][b.get_u8()]
		var p := ce + Vector2(b.get_16(), b.get_16()) / 900.0
		var y := b.get_16() / 500.0; var rot := b.get_u8() / 255.0 * TAU; var ph := b.get_u8() / 255.0 * TAU
		var fl := b.get_u8() / 100.0; var cam := b.get_u8() / 100.0; var ge := b.get_16() / 1000.0
		var lad := b.get_8() / 100.0; var esc := b.get_u8() / 40.0; var est := b.get_u8(); var hie := b.get_u8()
		if not _hay(es): continue
		var q: Array = _en.get(id, [])
		if q.is_empty() or q[0].id != es:
			var e = g.E.new(); e.id = es; e.b = g.fichas[es]; e.p = p; e.rot = rot; e.ph = ph; e.r = e.b["r"]; e.hp = 1.0; e.mhp = 1.0
			q = [e, p, p, rot, ph]; _en[id] = q
		var c = q[0]
		q[1] = c.p; q[2] = p; q[3] = rot; q[4] = ph
		c.y = y; c.fl = fl; c.cam = cam; c.g = ge; c.lad = lad; c.esc = esc; c.fri[0] = float(hie)
		c.est = mini(est, 6); c.ult = "pasada" if est == 7 else ""
		vis[id] = 1; l.append(c)
	for id in _en.keys(): if not vis.has(id): _en.erase(id)
	g.en.assign(l)
	for q: Array in [["j", "jefe"], ["m", "menor"]]:
		var v = null
		if o.has(q[0]) and _en.has(o[q[0]][0]):
			v = _en[o[q[0]][0]][0]; v.hp = o[q[0]][1]; v.mhp = o[q[0]][2]; v.titulo = o[q[0]][3]; v.fase = o[q[0]][4]
		g.set(q[1], v)

func _suceso(r: Array) -> void:
	if g.get_tree().paused and r[0] in ["f", "e", "s", "n", "c"]: return
	match r[0]:
		"f": g.fx(r[1], r[2], r[3], r[4], r[5], r[6], r[7])
		"e": g.ef.p.echa(r[1], r[2], r[3], r[4], r[5], r[6], r[7], r[8], r[9])
		"s": if g.sfx.cache.has(r[1]): g.sfx.play(r[1])
		"m": g.sfx.pista(r[1])
		"n": g.numero.emit(r[1], r[2], r[3])
		"a": g.aviso.emit(r[1])
		"u": g.suceso.emit(r[1], r[2])
		"c": if _hay(r[1]["id"]): g.caidos.append(r[1])
		"b":                          # a cada una lo suyo: la misma suerte, otra pieza
			g._guardar_botin(Items.azar(Items.poder(g.eq), 0))

## Sustituye a todo el _process de la partida
func dibuja(d: float) -> void:
	_desde += d
	var k := clampf(_desde / _int, 0.0, 1.25)
	# yo me muevo ya, sin esperar a que conteste la otra parte
	if g.duo.caida[0] <= 0.0 and g.esq <= 0.0 and not g.eligiendo:
		g.pos = g.world.push_out(g.pos + (g.mover as Vector2) * float(g.hero.u_vel if g.mover.length() > 0.1 else 0.0) * d, 0.5)
	var dif: Vector2 = _va[0][1] - g.pos
	if dif.length() > 4.0: g.pos = _va[0][1]
	else: g.pos += dif * (1.0 - exp(-d * (16.0 if g.esq > 0.0 else 4.0)))
	g.duo.B["pos"] = (_va[1][0] as Vector2).lerp(_va[1][1], k)
	for q: Array in _en.values():
		var e = q[0]
		e.p = (q[1] as Vector2).lerp(q[2], k); e.rot = lerp_angle(e.rot, q[3], 1.0 - exp(-d * 14.0)); e.ph = lerp_angle(e.ph, q[4], 1.0 - exp(-d * 18.0))
	for q: Dictionary in g.proys: q["p"] += q["v"] * d
	for q: Dictionary in g.espor: q["p"] += q["v"] * d
	for q: Array in _nodos.values():
		if not q[2]: continue
		var n: Node3D = q[0]; var a: Transform3D = n.transform; var z: Transform3D = q[1]
		if a.origin.distance_squared_to(z.origin) > 9.0 or absf(a.basis.determinant()) < 0.0001 or absf(z.basis.determinant()) < 0.0001: n.transform = z; q[2] = false
		else:
			n.transform = Transform3D(Basis(a.basis.x.lerp(z.basis.x, 0.35), a.basis.y.lerp(z.basis.y, 0.35), a.basis.z.lerp(z.basis.z, 0.35)), a.origin.lerp(z.origin, 1.0 - exp(-d * 18.0)))
			if n.transform.is_equal_approx(z): q[2] = false
	for i in 2:
		var h = g.hero if i == 0 else g.duo.B["hero"]; var p: Vector2 = g.duo.p(i); var lu = g.luz if i == 0 else g.duo.B["luz"]
		h.position.x = p.x; h.position.z = p.y
		h.paso(d, h.u_vel if i == 1 or g.mover.length() > 0.1 or h.rueda > 0.0 else 0.0, h.u_rum)
		lu.position = h.position + Vector3(0, 2.4, 0); lu.light_energy = float(luz_v.get(i, 3.0))
	g.t += d
	g._dibujar(d)
	if luz_v.has("z"):
		var z: Array = luz_v["z"]; var w := 1.0 - exp(-d * 6.0)
		g.sol.light_energy = z[0]; g.sol.light_color = z[1]; g.env.ambient_light_energy = z[2]; g.env.ambient_light_color = z[3]
		g.env.background_color = z[4]; g.env.fog_light_color = z[5]
		g.env.fog_depth_begin = lerpf(g.env.fog_depth_begin, z[6] + g.fog_x, w); g.env.fog_depth_end = lerpf(g.env.fog_depth_end, z[7] + g.fog_x, w)
