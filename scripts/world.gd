class_name World
extends Node3D
## Bosque de ceniza sin fin: trozos de 16 m sembrados según su posición, siempre iguales

const Mapas := preload("res://scripts/mapas.gd")
const SZ := 16.0
const RAD := 2
var mats: Array[ShaderMaterial] = []
var meshes := {}
var chunks := {}
var ground: MeshInstance3D
var seed_ := 1
var zona := "bosque"
var z := {}
var cs: Array[Color] = []
var n1 := FastNoiseLite.new()
var n2 := FastNoiseLite.new()
var mat_s: ShaderMaterial
var mapa = null      # 1.71: mapa con forma propia (un edificio) en vez de campo sin fin
var rui = null       # ruina por salas en vez de campo abierto
var n3 := FastNoiseLite.new()      # ríos
var n4 := FastNoiseLite.new()      # mesetas
var alts := {}       # trozo -> altura de cada casilla de medio metro (agua: -0.5)
var puentes := {}    # trozo -> [centro, dirección, media longitud]
var mat_r: ShaderMaterial
const CAUCE := 0.055
var cauce := CAUCE
var obs = null       # obstáculos de la partida
const RIOS := {"bosque": "3a7a9a", "marjal": "3a6a58", "cumbre": "a8d8f0", "galerias": "5a6ae0", "costa": "3a90a8", "selva": "2f8a7a", "quemada": "ff5a10", "capilla": "3a9ab8", "brasa": "ff5a10"}
const LAVA := ["quemada", "brasa"]
const SH_LAVA := """shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled, shadows_disabled;
varying vec3 wp; varying float ori;
float h2(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float ru(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; ori = COLOR.r; VERTEX.y += 0.03 * sin(TIME * 0.9 + wp.x * 0.7 + wp.z); }
void fragment(){
	vec2 c = floor(wp.xz * 4.0) / 4.0; float t = TIME * 0.14;
	float fl = ru(c * 0.55 + vec2(t, t * 0.6)) * 1.4;
	float n = ru(c * 1.5 + vec2(fl - t * 0.8, fl)); float m = ru(c * 3.4 - vec2(t * 0.7, fl)); float gr = h2(c * 4.0);
	float cos_ = smoothstep(0.4, 0.54, ru(c * 0.8 + vec2(fl * 0.6 + t * 0.5, -t * 0.3)));              // costra que flota
	vec3 a = mix(vec3(0.3, 0.012, 0.004), vec3(0.62, 0.06, 0.004), smoothstep(0.25, 0.7, n));
	a = mix(a, vec3(0.8, 0.17, 0.008), smoothstep(0.62, 0.95, n * 0.7 + m * 0.4));
	a = mix(a, vec3(0.9, 0.36, 0.03), step(0.93, gr) * step(0.45, n));                              // motas amarillas del bloque de fuego
	float gri = 1.0 - smoothstep(0.0, 0.07, abs(m - 0.5));                                          // grietas al rojo entre la costra
	vec3 cr = mix(vec3(0.05, 0.02, 0.02) * (0.7 + 0.6 * gr), vec3(0.75, 0.1, 0.01), gri * 0.8);
	a = mix(a, cr, cos_ * (1.0 - ori * 0.6)); a = mix(a, vec3(0.75, 0.15, 0.008), ori * (0.5 + 0.2 * sin(TIME * 2.0 + c.x + c.y)));
	float br = max(a.r - a.g * 0.2, 0.0);
	ALBEDO = a; EMISSION = a * (0.35 + 0.75 * br); ALPHA = 1.0;
}"""
const SH_RIO := """shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;
uniform vec3 col : source_color;
uniform vec3 cielo : source_color = vec3(0.1, 0.14, 0.2);
uniform bool hielo = false;
varying vec3 wp;
varying float ori;           // 1 en la orilla
float h2(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float ru(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; ori = COLOR.r; if (!hielo) VERTEX.y += 0.05 * sin(TIME * 1.8 + wp.x * 0.9 + wp.z * 1.3) + 0.03 * sin(TIME * 2.7 - wp.x * 1.7 + wp.z * 0.6); }
void fragment(){
	vec2 c = floor(wp.xz * 4.0) / 4.0;
	if (hielo) {
		float o = sin(c.x * 1.7) + sin(c.y * 1.3) + sin((c.x + c.y) * 0.8);
		float g = step(0.93, ru(c * 1.7)) + step(0.8, abs(fract(ru(c * 0.6) * 5.0) - 0.5) * 2.0) * 0.4;
		ALBEDO = col * (0.8 + 0.09 * o) + 0.1 * g; EMISSION = ALBEDO * 0.2; ALPHA = 0.95;
	} else {
		float t = TIME;
		// tres oleajes que se cruzan: dan la pendiente para reflejar
		float n = ru(c * 0.9 + vec2(t * 0.5, t * 0.2)) + ru(c * 1.7 - vec2(t * 0.35, t * 0.6)) * 0.6;
		float e = ru((c + vec2(0.25, 0.0)) * 0.9 + vec2(t * 0.5, t * 0.2)) + ru((c + vec2(0.25, 0.0)) * 1.7 - vec2(t * 0.35, t * 0.6)) * 0.6;
		float cre = smoothstep(0.92, 1.2, n);
		vec3 v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
		float fr = pow(1.0 - clamp(v.y, 0.0, 1.0), 2.0);
		vec3 hondo = col * (0.55 + 0.4 * n);
		vec3 a = mix(hondo, cielo * 2.2 + col * 0.25, clamp(0.12 + 0.75 * fr, 0.0, 0.8));
		a += vec3(0.75, 0.85, 1.0) * step(0.14, e - n) * step(0.9, n) * 0.5;      // destellos
		a += col * cre * 0.35;
		// espuma en la orilla, que va y viene
		float es = ori * step(0.66 - 0.14 * sin(t * 1.3 + wp.x * 0.5 + wp.z * 0.4), ru(c * 2.3 + vec2(t * 0.25, -t * 0.2)));
		a = mix(a, vec3(0.62, 0.78, 0.86), es * 0.6);
		ALBEDO = a; EMISSION = a * 0.2;
		ALPHA = mix(0.74, 0.93, max(max(es, cre * 0.6), fr));
	}
}"""
var solids := {}      # celda -> [[Vector2, radio]]

func _ready() -> void:
	ground = MeshInstance3D.new()
	var p := PlaneMesh.new()
	p.size = Vector2(120, 120)
	ground.mesh = p
	ground.material_override = Art.mat(Art.SH_GROUND)
	ground.visible = false
	add_child(ground)
	n1.seed = seed_; n1.frequency = 0.035
	n2.seed = seed_ + 7; n2.frequency = 0.016
	for q: FastNoiseLite in [n3, n4]: q.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH; q.fractal_type = FastNoiseLite.FRACTAL_NONE
	n3.seed = seed_ + 19; n3.frequency = 0.0095
	n4.seed = seed_ + 31; n4.frequency = 0.045
	if RIOS.has(zona):
		var sh := Shader.new(); sh.code = SH_LAVA if zona in LAVA else SH_RIO
		if zona == "quemada": cauce = 0.034            # ríos más estrechos: se saltan planeando
		mat_r = ShaderMaterial.new(); mat_r.shader = sh
		if not zona in LAVA: mat_r.set_shader_parameter("col", Color(RIOS[zona])); mat_r.set_shader_parameter("hielo", zona == "cumbre")
	mat_s = Art.mat(Art.SH_PROP, {"fijo": true})
	z = Zonas.Z[zona]
	if FileAccess.file_exists("res://modelos/mapa_%s.bin" % zona): mapa = Mapas.new(); mapa.world = self; add_child(mapa)
	for h: String in z["suelo"]: cs.append(Art.rgb(h))
	for id: String in z["deco"]:
		var blando: bool = z["deco"][id][2] == 0
		var m := Art.mat(Art.SH_PROP, {"wind": 0.12 if blando else 0.01})
		mats.append(m)
		meshes[id] = (Art.prop("hito") if id == "hito" else Art.archivo("d_" + id)).duplicate()
		meshes[id].surface_set_material(0, m)

func focus(hero: Vector3, cam: Vector3) -> void:
	if rui != null:
		if mapa != null: mapa.queue_free(); mapa = null
		return
	if mapa != null: mapa.focus(hero, cam); return
	ground.position = Vector3(snappedf(hero.x, 4), 0, snappedf(hero.z, 4))
	for m in mats:
		m.set_shader_parameter("hero", hero)
		m.set_shader_parameter("cam", cam)
	var c := Vector2i(floori(hero.x / SZ), floori(hero.z / SZ))
	var made := false
	for x in range(c.x - RAD, c.x + RAD + 1):
		for y in range(c.y - RAD, c.y + RAD + 1):
			var k := Vector2i(x, y)
			if not chunks.has(k) and (not made or chunks.size() < 25):
				_make(k)
				made = true
	for k: Vector2i in chunks.keys():
		if maxi(absi(k.x - c.x), absi(k.y - c.y)) > RAD + 1:
			chunks[k].queue_free()
			chunks.erase(k)
			solids.erase(k); alts.erase(k); puentes.erase(k)

func _make(k: Vector2i) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = hash(Vector3i(k.x, k.y, seed_))
	var node := Node3D.new()
	node.position = Vector3(k.x * SZ, 0, k.y * SZ)
	add_child(node)
	chunks[k] = node
	var su := _suelo(k)
	_puente(k, node)
	node.add_child(su)
	var list := []
	for id: String in z["deco"]:
		var q: Array = z["deco"][id]
		var n := r.randi_range(q[0], q[1])
		if q.size() > 3 and r.randf() > q[3]: n = 0
		var xs: Array[Transform3D] = []
		for i in n:
			var p := Vector2(r.randf() * SZ, r.randf() * SZ)
			var s := r.randf_range(0.8, 1.25)
			var w := p + Vector2(k) * SZ
			var rad: float = q[2] * s
			if rad > 0.0:
				if w.length() < 5.0 or list.any(func(o): return o[0].distance_to(w) < 2.6):
					continue
				if y(w) < -0.1 or absf(n3.get_noise_2dv(w)) < cauce + 0.02 and RIOS.has(zona): continue
				list.append([w, rad, null, xs.size(), id])        # malla e índice, por si se tala
			elif y(w) < -0.1: continue
			xs.append(Transform3D(Basis(Vector3.UP, r.randf() * TAU if id != "hito" else PI).scaled(Vector3.ONE * s), Vector3(p.x, -0.12 + maxf(0.0, y(w)), p.y)))
		if xs.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = meshes[id]
		mm.instance_count = xs.size()
		for li: Array in list: if li[4] == id: li[2] = mm
		for i in xs.size():
			mm.set_instance_transform(i, xs[i])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		if z["deco"][id][2] == 0:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(mi)
	solids[k] = list

## Altura de la casilla (de medio metro): meseta 1 o 2, agua -0.5
func _nivel(x: int, z_: int) -> float:
	var p := Vector2(x + 0.5, z_ + 0.5) * 0.5
	if p.length_squared() < 64.0: return 0.0
	var r := 1.0
	if RIOS.has(zona):
		r = absf(n3.get_noise_2dv(p))
		if r < cauce: return -1.0 if r < cauce * 0.42 and zona not in ["cumbre", "quemada"] and not LAVA.has(zona) else -0.5
	if r < cauce * 1.9: return 0.0
	var m := n4.get_noise_2d(floorf(p.x) + 0.5, floorf(p.y) + 0.5)
	return 2.0 if m > 0.74 else 1.0 if m > 0.56 else 0.0

## Altura del terreno bajo un punto, puentes incluidos
func y(p: Vector2) -> float:
	if rui != null or mapa != null: return 0.0
	var k := Vector2i(floori(p.x / SZ), floori(p.y / SZ))
	var h: float = alts[k][clampi(floori(p.y * 2.0 - k.y * 32.0), 0, 31) * 32 + clampi(floori(p.x * 2.0 - k.x * 32.0), 0, 31)] if alts.has(k) else _nivel(floori(p.x * 2.0), floori(p.y * 2.0))
	if h < 0.0:
		if zona == "cumbre": return -0.12
		if en_puente(p): return 0.16
	return h
## Para discos y marcas: nunca bajo el agua
func ras(p: Vector2) -> float: return maxf(-0.12, y(p))
func agua(p: Vector2) -> bool:
	if mapa != null: return mapa.liq(p) == 1
	return zona not in ["cumbre", "quemada"] and y(p) < -0.3
## Lava bajo un punto (ríos de la Tierra Quemada y fosos de ruinas y minas)
func lava(p: Vector2) -> bool:
	if rui != null: return rui.fosos.any(func(q): return q[0].distance_to(p) < q[1] * 0.9) if "fosos" in rui else false
	if mapa != null: return mapa.liq(p) == 2
	return zona == "quemada" and y(p) < -0.3
func hay_lava() -> bool: return zona in LAVA or rui != null and "fosos" in rui and not rui.fosos.is_empty()
func hielo(p: Vector2) -> bool: return zona == "cumbre" and rui == null and y(p) < -0.1

func en_puente(p: Vector2) -> bool:
	for q: Array in puentes.values():
		var d: Vector2 = p - q[0]
		if absf(d.dot(q[1])) < q[2] and absf(d.cross(q[1])) < 1.5: return true
	return false

## Un puente de tablas donde el río cruza por el medio del trozo
func _puente(k: Vector2i, node: Node3D) -> void:
	if not RIOS.has(zona) or zona == "cumbre" or hash(Vector3i(k.x, 5, k.y)) % 5 > (4 if zona == "quemada" else 2): return
	for i in 36:
		var p := Vector2(k) * SZ + Vector2(3.0 + (i % 6) * 2.0, 3.0 + (i / 6) * 2.0)
		if absf(n3.get_noise_2dv(p)) > 0.012: continue
		var u := Vector2(n3.get_noise_2d(p.x + 1.0, p.y) - n3.get_noise_2d(p.x - 1.0, p.y), n3.get_noise_2d(p.x, p.y + 1.0) - n3.get_noise_2d(p.x, p.y - 1.0)).normalized()
		var a := 0.0; var b := 0.0
		while a < 9.0 and absf(n3.get_noise_2dv(p + u * a)) < cauce: a += 0.5
		while b < 9.0 and absf(n3.get_noise_2dv(p - u * b)) < cauce: b += 0.5
		if a >= 9.0 or b >= 9.0: continue
		var c := p + u * (a - b) * 0.5
		var l := (a + b) * 0.5 + 0.9
		puentes[k] = [c, u, l]
		var ar := Art.new()
		var n := int(l * 2.0 / 0.5)
		for t in n:
			var co := Art.rgb("8a6238" if zona != "quemada" else "4a4248") * (0.8 + 0.25 * float(hash(Vector2i(t, k.x)) % 100) / 100.0); co.a = 0.0
			for d: Vector3i in Art.DIRS: ar.cara(Vector3(-l + t * 0.5, 0.0, -1.5), d, Vector3(0.44, 0.16, 3.0), co)
		for e in 2:
			var z0 := -1.62 if e == 0 else 1.5
			for t in int(l) + 1:
				for d: Vector3i in Art.DIRS: ar.cara(Vector3(-l + t * 2.0 * l / (int(l) + 0.001) - 0.08, 0.0, z0), d, Vector3(0.16, 0.8, 0.12), Art.rgb("5e4226") * Color(1, 1, 1, 0))
			for d: Vector3i in Art.DIRS: ar.cara(Vector3(-l, 0.62, z0), d, Vector3(l * 2.0, 0.12, 0.12), Art.rgb("74502c") * Color(1, 1, 1, 0))
		var mi := MeshInstance3D.new()
		mi.mesh = ar.mesh(); mi.material_override = mat_s
		mi.position = Vector3(c.x - k.x * SZ, 0, c.y - k.y * SZ); mi.rotation.y = -u.angle()
		node.add_child(mi)
		return

## Saca un círculo de los troncos y rocas
func push_out(p: Vector2, rad: float) -> Vector2:
	if rui != null: return rui.fuera(p, rad)
	if mapa != null: return mapa.fuera(p, rad)
	var c := Vector2i(floori(p.x / SZ), floori(p.y / SZ))
	for x in range(c.x - 1, c.x + 2):
		for y in range(c.y - 1, c.y + 2):
			for s: Array in solids.get(Vector2i(x, y), []):
				var d: Vector2 = p - s[0]
				var m: float = s[1] + rad
				if d.length_squared() < m * m:
					p = s[0] + (d.normalized() if d.length_squared() > 0.0001 else Vector2.RIGHT) * m
	return p

## Suelo de cubos de medio metro: escalones, mesetas y cauces
func _suelo(k: Vector2i) -> MeshInstance3D:
	var a := Art.new()
	var ag := Art.new()
	var c0 := cs[0]; var c1 := cs[1]; var c2 := cs[2]; var c3 := cs[3]
	# alturas con un borde de más, para no preguntar cada casilla cinco veces
	var A := PackedFloat32Array(); A.resize(34 * 34)
	var N := PackedFloat32Array(); N.resize(1024)
	for j in 34:
		for i in 34:
			var x := k.x * 32 + i - 1; var z_ := k.y * 32 + j - 1
			var nv := _nivel(x, z_)
			A[j * 34 + i] = (nv if nv >= 0.0 else -0.75) - 0.1 * floorf((n1.get_noise_2d(x * 2.2, z_ * 2.2) + 1.0) * 1.6 + (hash(Vector2i(x, z_)) % 100) * 0.004)
			if i > 0 and j > 0 and i < 33 and j < 33: N[(j - 1) * 32 + i - 1] = nv
	alts[k] = N
	var hay := false
	for i in 32:
		for j in 32:
			var x := k.x * 32 + i
			var z := k.y * 32 + j
			var h := A[(j + 1) * 34 + i + 1]
			var nv := N[j * 32 + i]
			var r := float(hash(Vector2i(z, x)) % 1000) / 1000.0
			var m := n1.get_noise_2d(x * 0.8, z * 0.8)
			var col := c0 if m < 0.02 + r * 0.1 else c1
			if n1.get_noise_2d(x * 3.0 + 400, z * 3.0) > 0.3: col = c2
			if absf(n2.get_noise_2d(x * 0.8, z * 0.8)) < 0.045: col = c3
			if nv >= 1.0: col = col.lerp(c2, 0.35) * (1.0 + 0.1 * nv)
			col = col * (0.86 + 0.24 * r)
			col.a = 0.0
			var s := Vector3(0.5, 0.4, 0.5)
			a.cara(Vector3(i * 0.5, h - 0.4, j * 0.5), Vector3i.UP, s, col)
			for d: Vector3i in [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]:
				var h2 := A[(j + 1 + d.z) * 34 + i + 1 + d.x]
				if h2 < h - 0.01: a.cara(Vector3(i * 0.5, h2, j * 0.5), d, Vector3(0.5, h - h2, 0.5), (col if h - h2 < 0.5 else c2.lerp(col, 0.4)) * Color(0.8, 0.8, 0.8, 0))
			if nv < 0.0:
				hay = true
				var q := j * 34 + i           # esquina de la ventana de 3 x 3
				var ori := 0.0
				for w in [0, 1, 2, 34, 36, 68, 69, 70]: if A[q + w] > -0.5: ori = 1.0
				ag.cara(Vector3(i * 0.5, -0.62, j * 0.5), Vector3i.UP, s, Color(ori, 0, 0))
	var mi := MeshInstance3D.new()
	mi.mesh = a.mesh()
	mi.material_override = mat_s
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if hay:
		var w := MeshInstance3D.new()
		w.mesh = ag.mesh(); w.material_override = mat_r
		w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.add_child(w)
	return mi
