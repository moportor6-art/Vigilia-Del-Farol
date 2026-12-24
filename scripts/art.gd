class_name Art
extends RefCounted
## Todo el arte 3D del juego se construye aquí por código: formas facetadas con color por vértice.
## COLOR.a = brillo propio · UV.x = grupo de paso (0, 0.5, 1) · UV.y = cuánto se mueve · UV2.x = aleteo

var v := PackedVector3Array()
var n := PackedVector3Array()
var c := PackedColorArray()
var uv := PackedVector2Array()
var uv2 := PackedVector2Array()
var rng := RandomNumberGenerator.new()
var step := 0.5
var sway := 0.0
var flap := 0.0

func _init(sd := 1) -> void:
	rng.seed = sd

func tri(a: Vector3, b: Vector3, d: Vector3, col: Color) -> void:
	var nn := (d - a).cross(b - a)
	if nn.length_squared() < 0.0000001:
		return
	nn = nn.normalized()
	var k := rng.randf_range(0.93, 1.07)
	var cc := Color(col.r * k, col.g * k, col.b * k, col.a)
	for p: Vector3 in [a, b, d]:
		v.append(p); n.append(nn); c.append(cc)
		uv.append(Vector2(step, sway)); uv2.append(Vector2(flap * absf(p.x), 0.45))

static func rgb(hex: String, glow := 0.0) -> Color:
	var k := Color(hex).srgb_to_linear()
	k.a = glow
	return k

var vox := {}      # celda -> [color, grupo, paso, aleteo]
var u := 0.1       # tamaño del cubo

func _put(k: Vector3i, col: Color) -> void:
	vox[k] = [col, step, sway, flap]

func blob(o: Vector3, r: Vector3, col: Color, _seg := 8, _rings := 5, jit := 0.0, cut := -1.0) -> void:
	r = r.max(Vector3.ONE * u * 0.55)
	var a := Vector3i(((o - r) / u).floor())
	var b := Vector3i(((o + r) / u).ceil())
	for x in range(a.x, b.x + 1):
		for y in range(a.y, b.y + 1):
			for z in range(a.z, b.z + 1):
				var q := ((Vector3(x, y, z) + Vector3.ONE * 0.5) * u - o) / r
				if q.y >= cut and q.length() < 1.0 + rng.randf_range(-jit, jit):
					_put(Vector3i(x, y, z), col)

func tube(a: Vector3, b: Vector3, ra: float, rb: float, col: Color, _seg := 6, col2 = null, _jit := 0.0) -> void:
	var m := maxf(ra, rb) + u
	var lo := Vector3i(((a.min(b) - Vector3.ONE * m) / u).floor())
	var hi := Vector3i(((a.max(b) + Vector3.ONE * m) / u).ceil())
	var d := b - a
	var l2 := maxf(d.length_squared(), 0.0001)
	for x in range(lo.x, hi.x + 1):
		for y in range(lo.y, hi.y + 1):
			for z in range(lo.z, hi.z + 1):
				var p := (Vector3(x, y, z) + Vector3.ONE * 0.5) * u
				var t := (p - a).dot(d) / l2
				if t < -0.02 or t > 1.02:
					continue
				if p.distance_to(a + d * t) < maxf(lerpf(ra, rb, t), u * 0.62):
					var k: Color = col if col2 == null else col.lerp(col2, t)
					k.a = col.a
					_put(Vector3i(x, y, z), k)

const DIRS := [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]
func _cubos() -> void:
	for k: Vector3i in vox:
		var e: Array = vox[k]
		var j := rng.randf_range(0.88, 1.1)
		var cc := Color(e[0].r * j, e[0].g * j, e[0].b * j, e[0].a)
		for d: Vector3i in DIRS:
			if vox.has(k + d):
				continue
			cara(Vector3(k) * u, d, Vector3.ONE * u, cc, e[1], e[2], e[3])

func cara(o: Vector3, d: Vector3i, s: Vector3, cc: Color, g := 0.5, w := 0.0, f := 0.0) -> void:
	var nn := Vector3(d)
	var t := Vector3(absi(d.y) + absi(d.z), absi(d.x), 0)
	var b := Vector3(0, absi(d.z), absi(d.x) + absi(d.y))
	var p := o + nn.max(Vector3.ZERO) * s
	var q := [p, p + t * s, p + (t + b) * s, p + b * s]
	if t.cross(b).dot(nn) > 0.0:
		q.reverse()
	for i: int in [0, 1, 2, 0, 2, 3]:
		v.append(q[i]); n.append(nn); c.append(cc)
		uv.append(Vector2(g, w)); uv2.append(Vector2(f * absf(q[i].x), 0.45))

static var _cache := {}
static func archivo(id: String) -> ArrayMesh:
	if _cache.has(id): return _cache[id]
	var f := FileAccess.open("res://modelos/%s.malla.res.bin" % id, FileAccess.READ)
	var m := f.get_32()
	var tam := f.get_32()
	var d := infla(f.get_buffer(f.get_length() - 8), tam)
	var a := Art.new()
	a.v = d.slice(0, m * 12).to_vector3_array()
	a.n = d.slice(m * 12, m * 24).to_vector3_array()
	a.c = d.slice(m * 24, m * 40).to_color_array()
	a.uv = d.slice(m * 40, m * 48).to_vector2_array()
	a.uv2 = d.slice(m * 48, m * 56).to_vector2_array()
	_cache[id] = a.mesh()
	return _cache[id]

## Pieza de personaje con sus colores. mat (en UV.x): 1 piel, 2 pelo, 3-4 ojo, 5-6 sombra y luz de piel, 0 tela
static func pieza(id: String, col: Dictionary, tinte := "", tapa := AABB()) -> ArrayMesh:
	var k := "%s|%s|%s|%s" % [id, col, tinte, tapa]
	if _cache.has(k): return _cache[k]
	var o: Array = archivo("q_" + id).surface_get_arrays(0)
	var v: PackedVector3Array = o[Mesh.ARRAY_VERTEX]
	var c: PackedColorArray = o[Mesh.ARRAY_COLOR]
	var u: PackedVector2Array = o[Mesh.ARRAY_TEX_UV]
	var piel := Color(col["piel"]); var pelo := Color(col["pelo"]); var ojo := Color(col["ojos"])
	var fijo := {1: piel, 3: ojo.darkened(0.45), 4: ojo, 5: piel.darkened(0.2), 6: piel.lightened(0.12)}
	var media := 0.0
	if tinte != "":
		for i in range(0, c.size(), 3): media += _lum(c[i])
		media = maxf(0.05, media / (c.size() / 3.0))
	for i in c.size():
		var m := roundi(u[i].x)
		if fijo.has(m): c[i] = _guarda(fijo[m])
		elif m == 2: c[i] = _guarda(pelo * (_lum(c[i]) * 1.82))
		elif tinte != "": c[i] = _guarda(Color(tinte) * clampf(_lum(c[i]) / media, 0.35, 1.7))
	o[Mesh.ARRAY_COLOR] = c
	o[Mesh.ARRAY_TANGENT] = null; o[Mesh.ARRAY_INDEX] = null
	if tapa.size.y > 0.0:        # el pelo que queda dentro del sombrero no se dibuja
		var q := [PackedVector3Array(), PackedVector3Array(), PackedColorArray(), PackedVector2Array(), PackedVector2Array()]
		var n: PackedVector3Array = o[Mesh.ARRAY_NORMAL]; var u2: PackedVector2Array = o[Mesh.ARRAY_TEX_UV2]
		for i in range(0, v.size(), 3):
			if tapa.has_point((v[i] + v[i + 1] + v[i + 2]) / 3.0): continue
			for j in 3: q[0].append(v[i + j]); q[1].append(n[i + j]); q[2].append(c[i + j]); q[3].append(u[i + j]); q[4].append(u2[i + j])
		o[Mesh.ARRAY_VERTEX] = q[0]; o[Mesh.ARRAY_NORMAL] = q[1]; o[Mesh.ARRAY_COLOR] = q[2]; o[Mesh.ARRAY_TEX_UV] = q[3]; o[Mesh.ARRAY_TEX_UV2] = q[4]
	var r := ArrayMesh.new()
	if (o[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() > 0: r.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, o)
	if _cache.size() > 900: _cache.clear()
	_cache[k] = r
	return r

static func _lum(c: Color) -> float:
	return pow(maxf(0.0, (c.r * 0.3 + c.g * 0.59 + c.b * 0.11 - 0.03) / 1.35), 1.0 / 2.2)

static func _guarda(c: Color) -> Color:
	return Color(minf(1.0, pow(clampf(c.r, 0, 1), 2.2) * 1.35 + 0.03), minf(1.0, pow(clampf(c.g, 0, 1), 2.2) * 1.35 + 0.03), minf(1.0, pow(clampf(c.b, 0, 1), 2.2) * 1.35 + 0.03), 0.0)

func _skin(g: Array, c0: Color, c1: Color) -> void:
	for i in g.size() - 1:
		var m: int = g[i].size()
		var k := c0.lerp(c1, float(i) / maxf(1.0, g.size() - 1.0))
		k.a = c0.a
		for j in m:
			var a: Vector3 = g[i][j]
			var b: Vector3 = g[i][(j + 1) % m]
			var d: Vector3 = g[i + 1][j]
			var e: Vector3 = g[i + 1][(j + 1) % m]
			tri2(a, b, d, k, g)
			tri2(b, e, d, k, g)

## Orienta el triángulo hacia fuera respecto al centro de la forma
func tri2(a: Vector3, b: Vector3, d: Vector3, col: Color, g: Array) -> void:
	var o := Vector3.ZERO
	var cnt := 0
	for row: Array in [g[0], g[-1]]:
		for p: Vector3 in row:
			o += p; cnt += 1
	o /= cnt
	if (d - a).cross(b - a).dot((a + b + d) / 3.0 - o) < 0.0:
		tri(a, d, b, col)
	else:
		tri(a, b, d, col)

func quad2(a: Vector3, b: Vector3, d: Vector3, e: Vector3, col: Color) -> void:
	tri(a, b, d, col); tri(a, d, e, col); tri(a, d, b, col); tri(a, e, d, col)

func mesh() -> ArrayMesh:
	_cubos()
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = n; arr[Mesh.ARRAY_COLOR] = c
	arr[Mesh.ARRAY_TEX_UV] = uv; arr[Mesh.ARRAY_TEX_UV2] = uv2
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m

func leg(x: float, z: float, h: float, r: float, col: Color, side: float) -> void:
	step = side; sway = 1.0
	tube(Vector3(x, h, z), Vector3(x * 1.15, 0.0, z), r, r * 0.8, col, 5)
	blob(Vector3(x * 1.15, 0.06, z - r * 0.7), Vector3(r * 1.3, 0.07, r * 1.9), col.darkened(0.2), 6, 3)
	step = 0.5; sway = 0.0

func eyes(y: float, z: float, dx: float, r: float, col: Color) -> void:
	for s: float in [-1.0, 1.0]:
		blob(Vector3(dx * s, y, z), Vector3(r, r * 1.25, r * 0.6), col, 6, 4)

# ---------- Criaturas (miran a -Z) ----------
static func creature(id: String) -> ArrayMesh:
	if FileAccess.file_exists("res://modelos/%s.malla.res.bin" % id):
		return archivo(id)
	var a := Art.new(id.hash())
	match id:
		"seta":
			a.leg(-0.17, 0, 0.35, 0.1, rgb("b9a58c"), 0.0); a.leg(0.17, 0, 0.35, 0.1, rgb("b9a58c"), 1.0)
			a.tube(Vector3(0, 0.25, 0), Vector3(0, 0.85, 0), 0.32, 0.22, rgb("d9c7a8"), 8, rgb("c4ad8a"), 0.08)
			a.blob(Vector3(0, 0.78, 0), Vector3(0.62, 0.52, 0.62), rgb("5c4a86"), 9, 4, 0.05, -0.12)
			a.tube(Vector3(0, 1.2, 0), Vector3(0.18, 1.62, 0.1), 0.2, 0.02, rgb("7a62a8"), 6)
			for i in 6:
				var t := TAU * i / 6.0 + 0.4
				a.blob(Vector3(cos(t) * 0.42, 1.08 + 0.1 * (i % 2), sin(t) * 0.42), Vector3(0.05, 0.05, 0.05), rgb("7ff5c8", 1.3), 4, 3)
			a.eyes(0.58, -0.27, 0.12, 0.055, rgb("ffd36b", 2.2))
		"polilla":
			a.blob(Vector3(0, 0.95, 0), Vector3(0.15, 0.16, 0.36), rgb("8c7a9c"), 7, 4, 0.06)
			a.blob(Vector3(0, 1.02, -0.32), Vector3(0.15, 0.14, 0.13), rgb("cbbbd6"), 7, 4)
			for s: float in [-1.0, 1.0]:
				a.flap = 1.0
				a.quad2(Vector3(0.08 * s, 1.0, -0.2), Vector3(0.85 * s, 1.05, -0.45), Vector3(0.75 * s, 1.02, 0.12), Vector3(0.08 * s, 1.0, 0.12), rgb("6f5d94"))
				a.quad2(Vector3(0.08 * s, 0.99, 0.05), Vector3(0.62 * s, 1.0, 0.15), Vector3(0.45 * s, 1.0, 0.55), Vector3(0.08 * s, 0.99, 0.28), rgb("a77fa8"))
				a.quad2(Vector3(0.48 * s, 1.07, -0.24), Vector3(0.64 * s, 1.07, -0.28), Vector3(0.62 * s, 1.07, -0.1), Vector3(0.48 * s, 1.07, -0.1), rgb("ffb45e", 0.9))
				a.flap = 0.0
				a.tube(Vector3(0.06 * s, 1.12, -0.4), Vector3(0.2 * s, 1.35, -0.6), 0.02, 0.01, rgb("cbbbd6"), 4)
			a.eyes(1.04, -0.43, 0.08, 0.045, rgb("9dfff0", 2.0))
		"raiz":
			for i in 5:
				var t := TAU * i / 5.0
				a.step = 1.0 if i % 2 else 0.0; a.sway = 0.7
				a.tube(Vector3(cos(t) * 0.25, 0.45, sin(t) * 0.25), Vector3(cos(t) * 0.75, 0.02, sin(t) * 0.75), 0.15, 0.04, rgb("4d3c33"), 5)
			a.step = 0.5; a.sway = 0.0
			a.tube(Vector3(0, 0.3, 0), Vector3(0, 1.45, 0), 0.55, 0.42, rgb("5b4639"), 9, rgb("6d5444"), 0.12)
			a.tube(Vector3(0, 1.44, 0), Vector3(0, 1.5, 0), 0.4, 0.34, rgb("b38b5d"), 9)
			a.tube(Vector3(-0.4, 1.0, 0), Vector3(-0.95, 1.5, -0.25), 0.14, 0.05, rgb("5b4639"), 5)
			a.tube(Vector3(0.4, 0.95, 0), Vector3(0.95, 1.25, -0.35), 0.14, 0.05, rgb("5b4639"), 5)
			for i in 4:
				a.blob(Vector3(-0.95 + 0.1 * i, 1.5 + 0.06 * (i % 2), -0.25), Vector3(0.14, 0.09, 0.14), rgb("6f8f55"), 6, 3, 0.1)
			a.eyes(1.0, -0.47, 0.17, 0.08, rgb("ff8a3d", 2.4))
		"bufido":
			a.leg(-0.2, 0.05, 0.3, 0.09, rgb("7d8c7a"), 0.0); a.leg(0.2, 0.05, 0.3, 0.09, rgb("7d8c7a"), 1.0)
			a.blob(Vector3(0, 0.72, 0), Vector3(0.52, 0.5, 0.5), rgb("8fa58a"), 9, 6, 0.06)
			a.tube(Vector3(0, 0.75, -0.38), Vector3(0, 0.82, -0.78), 0.2, 0.26, rgb("b7c79a"), 8)
			a.blob(Vector3(0, 0.82, -0.78), Vector3(0.17, 0.17, 0.05), rgb("c9f06a", 1.4), 7, 3)
			for i in 7:
				var t := TAU * i / 7.0
				a.tube(Vector3(cos(t) * 0.3, 1.08, sin(t) * 0.3), Vector3(cos(t) * 0.42, 1.36, sin(t) * 0.42), 0.05, 0.0, rgb("dfe8b8"), 4)
			a.eyes(1.02, -0.36, 0.22, 0.06, rgb("eaffa0", 1.8))
		"vejiga":
			for i in 3:
				a.leg([-0.25, 0.25, 0.0][i], [-0.1, -0.1, 0.25][i], 0.3, 0.07, rgb("5a2f3d"), [0.0, 1.0, 0.5][i])
			a.blob(Vector3(0, 0.75, 0), Vector3(0.48, 0.55, 0.48), rgb("c2475a", 0.35), 9, 6, 0.05)
			for i in 5:
				var t := TAU * i / 5.0 + 0.3
				a.blob(Vector3(cos(t) * 0.42, 0.7 + 0.2 * sin(i * 2.1), sin(t) * 0.42), Vector3(0.12, 0.14, 0.12), rgb("ffb07a", 1.6), 6, 3)
			a.tube(Vector3(0, 1.22, 0), Vector3(0.12, 1.6, 0), 0.08, 0.02, rgb("5a2f3d"), 5)
			a.eyes(0.86, -0.43, 0.14, 0.06, rgb("fff0c0", 2.0))
		"ciervo":
			for i in 4:
				a.leg([-0.4, 0.4, -0.4, 0.4][i], [-0.75, -0.75, 0.8, 0.8][i], 1.35, 0.13, rgb("3d3a42"), [0.0, 1.0, 1.0, 0.0][i])
			a.blob(Vector3(0, 1.75, 0), Vector3(0.62, 0.62, 1.25), rgb("4d4a54"), 9, 6, 0.08)
			for i in 5:
				a.tube(Vector3(-0.5, 1.75, -0.7 + i * 0.33), Vector3(0, 2.38, -0.7 + i * 0.33), 0.06, 0.05, rgb("d8d2c4"), 4)
				a.tube(Vector3(0.5, 1.75, -0.7 + i * 0.33), Vector3(0, 2.38, -0.7 + i * 0.33), 0.06, 0.05, rgb("d8d2c4"), 4)
			a.blob(Vector3(0, 1.85, -0.2), Vector3(0.3, 0.34, 0.4), rgb("ff7a2e", 2.0), 7, 4, 0.1)
			a.tube(Vector3(0, 2.0, -1.0), Vector3(0, 2.75, -1.6), 0.34, 0.22, rgb("4d4a54"), 7)
			a.tube(Vector3(0, 2.85, -1.45), Vector3(0, 2.6, -2.2), 0.28, 0.12, rgb("d8d2c4"), 7)
			for s: float in [-1.0, 1.0]:
				var p := Vector3(0.14 * s, 3.0, -1.5)
				for q: Vector3 in [Vector3(0.6 * s, 3.6, -1.4), Vector3(0.8 * s, 4.2, -1.7), Vector3(0.6 * s, 4.7, -1.9)]:
					a.tube(p, q, 0.08, 0.06, rgb("cbb99b"), 5)
					a.tube(q, q + Vector3(0.4 * s, 0.35, -0.15), 0.05, 0.0, rgb("ffb45e", 0.8), 4)
					p = q
			a.eyes(2.88, -1.7, 0.2, 0.07, rgb("ffcf5c", 3.0))
	return a.mesh()

# ---------- Mundo ----------
static func prop(id: String) -> ArrayMesh:
	var a := Art.new(id.hash())
	a.u = {"arbol": 0.24, "pino": 0.24, "roca": 0.2, "hierba": 0.07, "flor": 0.08}.get(id, 0.1)
	match id:
		"rayo":
			a.tube(Vector3(0, 0.3, 0), Vector3(0, 4.5, 0), 0.07, 0.04, rgb("ffffff", 2.2))
			a.blob(Vector3(0, 0.35, 0), Vector3(0.26, 0.26, 0.26), rgb("ffffff", 0.8))
		"bomba":
			a.blob(Vector3(0, 0.25, 0), Vector3(0.24, 0.24, 0.24), rgb("6b4a34"))
			a.tube(Vector3(0, 0.45, 0), Vector3(0.05, 0.65, 0), 0.05, 0.04, rgb("ff8a3d", 2.5))
		"brasero":
			a.tube(Vector3(0, 0, 0), Vector3(0, 0.35, 0), 0.2, 0.42, rgb("4a4f5c"))
			a.blob(Vector3(0, 0.5, 0), Vector3(0.3, 0.34, 0.3), rgb("ff9a3c", 2.6), 8, 5, 0.2)
		"arbol":
			a.tube(Vector3(0, -0.2, 0), Vector3(0.15, 2.2, 0.1), 0.38, 0.22, rgb("4a4147"), 7, null, 0.12)
			a.tube(Vector3(0.15, 2.1, 0.1), Vector3(-0.2, 4.4, 0.0), 0.22, 0.06, rgb("574c50"), 6)
			for i in 5:
				var t := TAU * i / 5.0
				var h := 2.3 + 0.35 * i
				var e := Vector3(cos(t) * 1.35, h + 0.8, sin(t) * 1.35)
				a.tube(Vector3(0.05, h, 0.05), e, 0.1, 0.04, rgb("574c50"), 5)
				a.blob(e, Vector3(0.95, 0.5, 0.95), rgb("8b4a35") if i % 2 else rgb("a8623a"), 7, 4, 0.14, -0.35)
			a.blob(Vector3(-0.2, 4.5, 0), Vector3(1.05, 0.65, 1.05), rgb("b9733f"), 8, 4, 0.14, -0.35)
		"pino":
			a.tube(Vector3(0, -0.2, 0), Vector3(0, 1.2, 0), 0.26, 0.2, rgb("3f3739"), 6)
			for i in 4:
				a.tube(Vector3(0, 0.9 + i * 0.95, 0), Vector3(0.05, 2.5 + i * 0.95, 0), 1.35 - i * 0.28, 0.05, rgb("2d5550").lerp(rgb("4a7a68"), i / 3.0), 8, null, 0.1)
		"roca":
			a.blob(Vector3(0, 0.3, 0), Vector3(0.95, 0.75, 0.75), rgb("676b78"), 7, 4, 0.16)
			a.blob(Vector3(0.6, 0.15, 0.4), Vector3(0.45, 0.4, 0.5), rgb("585c69"), 6, 4, 0.16)
			a.blob(Vector3(-0.1, 0.88, 0), Vector3(0.6, 0.16, 0.5), rgb("5f7a4e"), 7, 3, 0.15)
		"hito":  # piedra tallada con runa que brilla
			a.tube(Vector3(0, -0.1, 0), Vector3(0.08, 1.9, 0), 0.42, 0.28, rgb("70757f"), 5, null, 0.08)
			a.tube(Vector3(0, 0.95, -0.34), Vector3(0.03, 1.5, -0.3), 0.05, 0.05, rgb("7ff5e0", 2.5), 4)
			a.tube(Vector3(0.0, 0.95, -0.34), Vector3(0.2, 1.2, -0.31), 0.04, 0.04, rgb("7ff5e0", 2.5), 4)
			a.tube(Vector3(0.03, 1.5, -0.3), Vector3(-0.17, 1.25, -0.32), 0.04, 0.04, rgb("7ff5e0", 2.5), 4)
		"hierba":
			a.step = 0.5
			for i in 9:
				var o := Vector3(a.rng.randf_range(-0.4, 0.4), 0, a.rng.randf_range(-0.4, 0.4))
				var q := Vector3(a.rng.randf_range(-0.12, 0.12), a.rng.randf_range(0.25, 0.5), a.rng.randf_range(-0.12, 0.12))
				a.tube(o, o + q, 0.02, 0.02, rgb("8d9a55"))
		"flor":
			for i in 3:
				var o := Vector3(0.25 * cos(i * 2.1), 0, 0.25 * sin(i * 2.1))
				a.tube(o, o + Vector3(0, 0.35 + 0.1 * i, 0), 0.02, 0.015, rgb("56704a"), 4)
				a.blob(o + Vector3(0, 0.4 + 0.1 * i, 0), Vector3(0.09, 0.1, 0.09), rgb("7fd8ff", 1.5), 5, 3)
		"ascua":
			a.blob(Vector3(0, 0.3, 0), Vector3(0.13, 0.2, 0.13), rgb("ff9a3c", 2.6), 5, 2)
		"proy":
			a.blob(Vector3.ZERO, Vector3(0.15, 0.15, 0.34), rgb("ffc46b", 3.5), 6, 4)
		"espora":
			a.blob(Vector3.ZERO, Vector3(0.24, 0.24, 0.24), rgb("c9f06a", 2.6), 7, 4, 0.12)
		"cofre":
			a.tube(Vector3(-0.45, 0.28, 0), Vector3(0.45, 0.28, 0), 0.34, 0.34, rgb("6b4a34"), 6)
			a.tube(Vector3(-0.12, 0.28, 0), Vector3(0.12, 0.28, 0), 0.37, 0.37, rgb("ffc46b", 1.2), 6)
		"frasco":
			a.blob(Vector3(0, 0.3, 0), Vector3(0.22, 0.24, 0.22), rgb("ff6b7f", 1.6), 7, 4)
			a.tube(Vector3(0, 0.48, 0), Vector3(0, 0.66, 0), 0.08, 0.1, rgb("d9c7a8"), 6)
	return a.mesh()

## Héroe: {cuerpo, piernas, baston}
static func farol(llama := "ffbf5e") -> ArrayMesh:
	var s := Art.new(5)   # farol de mano, propio
	s.u = 0.055
	s.tube(Vector3(0, 0.98, -0.4), Vector3(0, 1.06, -0.4), 0.17, 0.05, rgb("3a3f4c"))
	s.blob(Vector3(0, 0.82, -0.4), Vector3(0.12, 0.16, 0.12), rgb(llama, 5.0))
	for i in 4:
		var t := TAU * i / 4.0 + 0.78
		s.tube(Vector3(cos(t) * 0.14, 0.66, -0.4 + sin(t) * 0.14), Vector3(cos(t) * 0.14, 1.0, -0.4 + sin(t) * 0.14), 0.015, 0.015, rgb("3a3f4c"))
	s.tube(Vector3(0, 0.6, -0.4), Vector3(0, 0.67, -0.4), 0.13, 0.17, rgb("3a3f4c"))
	s.tube(Vector3(0, 1.1, -0.4), Vector3(0, 1.2, -0.4), 0.05, 0.05, rgb("d99a4e"))
	return s.mesh()

const SH_BODY := """shader_type spatial;
render_mode cull_back, diffuse_lambert_wrap, specular_disabled;
uniform float flash = 0.0;
uniform bool inst = false;
uniform float bote = 0.0;
uniform float balanceo = 0.0;
uniform float onda = 0.0;
uniform float galope = 0.0;
uniform float brinco = 0.0;
uniform float alza = 1.0;
uniform float lado = 0.0;
uniform float velo = 0.0;
uniform vec3 tinte = vec3(1.0);
uniform float tine = 0.0;     // crías de color raro
// animaciones de Veloren: tres columnas por hueso, 85 filas (ver tools/bestias_anim.py)
uniform bool real = false;
uniform bool vuela_r = false;
uniform sampler2D huesos : filter_linear, repeat_disable;
varying float fl;
mat4 hueso(float b, float fila) {
	float y = (fila + 0.5) / 85.0;
	vec4 a = textureLod(huesos, vec2((b * 3.0 + 0.5) / 48.0, y), 0.0);
	vec4 c = textureLod(huesos, vec2((b * 3.0 + 1.5) / 48.0, y), 0.0);
	vec4 d = textureLod(huesos, vec2((b * 3.0 + 2.5) / 48.0, y), 0.0);
	return transpose(mat4(a, c, d, vec4(0.0, 0.0, 0.0, 1.0)));
}
void vertex(){
	fl = inst ? INSTANCE_CUSTOM.y : flash;
	if (inst && real) {
		float b = floor(UV.x);
		float g = INSTANCE_CUSTOM.w;
		float amp = vuela_r ? 1.0 : clamp(INSTANCE_CUSTOM.z, 0.0, 1.0);
		float rep = fract(TIME * 0.21 + MODEL_MATRIX[3].x * 0.137 + MODEL_MATRIX[3].z * 0.071) * 12.0;
		mat4 m;
		if (g >= 20.0) m = hueso(b, 76.0 + fract(TIME * 0.8 + MODEL_MATRIX[3].x) * 8.0);
		else {
			m = amp < 0.02 ? hueso(b, rep) : hueso(b, 13.0 + fract(INSTANCE_CUSTOM.x / TAU) * 24.0);
			if (amp >= 0.02 && amp < 0.98) { mat4 r = hueso(b, rep); m = mat4(mix(r[0], m[0], amp), mix(r[1], m[1], amp), mix(r[2], m[2], amp), mix(r[3], m[3], amp)); }
			float base = g >= 10.0 ? 57.0 : 38.0;
			float h = g >= 10.0 ? g - 10.0 : g;
			if (h > 0.001) {
				float w = smoothstep(0.0, 0.35, h) * (1.0 - smoothstep(2.45, 3.0, h));
				mat4 a = hueso(b, base + clamp(h, 0.0, 3.0) * 6.0);
				m = mat4(mix(m[0], a[0], w), mix(m[1], a[1], w), mix(m[2], a[2], w), mix(m[3], a[3], w));
			}
		}
		VERTEX = (m * vec4(VERTEX, 1.0)).xyz;
		NORMAL = normalize(mat3(m) * NORMAL);
		VERTEX.xz *= 1.0 + fl * 0.1;
		VERTEX.y *= 1.0 - fl * 0.08;
	} else if (inst) {
		float ph = INSTANCE_CUSTOM.x;
		float amp = INSTANCE_CUSTOM.z;
		float g = INSTANCE_CUSTOM.w;   // gesto: 0-1 aviso, 1-2 golpe, 2-3 recuperación
		float ar = g < 1.0 ? 2.4 * g : g < 2.0 ? mix(2.4, 0.7, g - 1.0) : 0.7 * (3.0 - g);
		float in_ = g < 1.0 ? -g : g < 2.0 ? mix(-1.0, 1.0, g - 1.0) : 3.0 - g;
		float H = max(UV2.y, 0.05);
		float w = clamp((H - VERTEX.y) / H, 0.0, 1.0);
		float pie = step(0.6, UV.y);
		float bra = step(0.3, UV.y) * (1.0 - pie);
		float p = ph + (1.0 - UV.x) * 3.14159;
		// pata: adelanta el pie levantado y lo trae apoyado
		float av = sin(p) * w * H * 0.62 * amp * UV.y;
		VERTEX.z -= av * (1.0 - lado * pie);
		VERTEX.x += av * lado * pie;
		VERTEX.y += max(0.0, cos(p)) * w * H * 0.3 * alza * amp * pie;
		// brazos: giran desde el hombro
		if (bra > 0.5) {
			float s = sin(ar), c = cos(ar);
			vec2 q = vec2(VERTEX.z, VERTEX.y - H);
			VERTEX.z = q.x * c + q.y * s;
			VERTEX.y = H + q.y * c - q.x * s;
			q = vec2(NORMAL.z, NORMAL.y);
			NORMAL.z = q.x * c + q.y * s;
			NORMAL.y = q.y * c - q.x * s;
		}
		float cu = 1.0 - pie;
		VERTEX.y += cu * bote * (0.5 - 0.5 * cos(ph * 2.0)) * amp + UV2.x * sin(ph * 2.2) * 0.55;
		VERTEX.y += brinco * abs(sin(ph * 0.5)) * amp - VERTEX.z * sin(ph) * galope * amp * cu;
		VERTEX.x += onda * sin(ph - VERTEX.z * 2.6) * amp + VERTEX.y * sin(ph) * balanceo * amp;
		VERTEX.z -= in_ * VERTEX.y * 0.42;
		VERTEX.y *= 1.0 - (g < 1.0 ? g : max(0.0, 2.0 - g)) * 0.16;
		VERTEX.xz *= 1.0 + fl * 0.1;
		VERTEX.y *= 1.0 - fl * 0.08;
	}
}
void fragment(){
	ALBEDO = mix(COLOR.rgb, tinte * (0.12 + 1.5 * dot(COLOR.rgb, vec3(0.35, 0.5, 0.15))), tine);
	ROUGHNESS = 1.0;
	if (velo > 0.0) { if (mod(floor(FRAGCOORD.x) + floor(FRAGCOORD.y), 2.0) < 1.0) discard; ALBEDO = mix(ALBEDO, vec3(0.12, 0.08, 0.3), 0.75); }
	EMISSION = COLOR.rgb * COLOR.a + vec3(1.0, 0.6, 0.35) * min(fl, 1.0) * 0.32;
}"""

const SH_PROP := """shader_type spatial;
render_mode cull_back, diffuse_lambert_wrap, specular_disabled;
uniform vec3 hero;
uniform vec3 cam;
uniform float wind = 0.0;
uniform bool fijo = false;
varying vec3 wp;
void vertex(){
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float k = wind * VERTEX.y;
	VERTEX.x += sin(TIME * 1.7 + wp.x * 0.7 + wp.z * 0.4) * k;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment(){
	vec3 a = hero + vec3(0.0, 1.0, 0.0);
	vec3 d = cam - a;
	float t = clamp(dot(wp - a, d) / dot(d, d), 0.0, 1.0);
	float r = distance(wp, a + d * t);
	if (t > 0.03 && !fijo) {
		float m = fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715))));
		if (smoothstep(1.0, 2.6, r) < m * 0.9 + 0.05) discard;
	}
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 1.0;
	EMISSION = COLOR.rgb * COLOR.a;
}"""

const SH_GROUND := """shader_type spatial;
render_mode diffuse_lambert_wrap, specular_disabled;
varying vec3 wp;
float h(vec2 p){ p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }
float ns(vec2 p){ vec2 i = floor(p), f = fract(p); f = f*f*(3.0-2.0*f);
	return mix(mix(h(i), h(i+vec2(1,0)), f.x), mix(h(i+vec2(0,1)), h(i+vec2(1,1)), f.x), f.y); }
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment(){
	vec2 p = wp.xz + 512.0;
	float a = ns(p * 0.11) * 0.65 + ns(p * 0.34) * 0.35;
	float b = ns(p * 1.6);
	float s = ns(p * 5.0);
	vec3 moss = vec3(0.105, 0.135, 0.075), ash = vec3(0.17, 0.155, 0.16), leaf = vec3(0.24, 0.115, 0.055);
	vec3 col = mix(moss, ash, smoothstep(0.42, 0.62, a + b * 0.12));
	col = mix(col, leaf, smoothstep(0.62, 0.72, b) * smoothstep(0.35, 0.65, ns(p * 0.2 + 40.0)) * 0.7);
	float sendero = abs(ns(p * 0.045 + 9.0) - 0.5);
	col = mix(vec3(0.21, 0.165, 0.12), col, smoothstep(0.018, 0.045, sendero + b * 0.012));
	ALBEDO = col * (0.82 + 0.36 * s);
	ROUGHNESS = 1.0;
}"""

const SH_FX := """shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec4 tint : source_color = vec4(1.0, 0.7, 0.3, 1.0);
uniform float k = 0.0;
uniform int modo = 0;
void fragment(){
	vec2 q = (UV - 0.5) * 2.0;
	float r = length(q), a = 0.0;
	if (modo == 0) {            // anillo que se abre
		a = smoothstep(0.16, 0.0, abs(r - mix(0.15, 0.92, k))) * (1.0 - k);
	} else if (modo == 1) {     // tajo en arco
		float an = atan(q.x, -q.y);
		float w = mix(-1.5, 1.5, k);
		a = smoothstep(0.55, 0.9, r) * smoothstep(1.0, 0.92, r) * smoothstep(w - 1.6, w, an) * step(an, w) * (1.0 - k * k);
	} else if (modo == 2) {     // aura constante
		a = (smoothstep(0.7, 0.97, r) * 0.6 + 0.07) * smoothstep(1.0, 0.96, r) * (0.8 + 0.2 * sin(TIME * 4.0 + r * 9.0));
	} else {                    // aviso de peligro
		a = (step(r, k) * 0.3 + smoothstep(0.92, 0.97, r) * 0.8) * step(r, 1.0);
	}
	ALBEDO = tint.rgb * 1.05;
	ALPHA = clamp(a * tint.a, 0.0, 1.0);
}"""

## Los modelos van en deflate o, desde la 1.71, en zstd, que pesa menos
static func infla(b: PackedByteArray, tam: int) -> PackedByteArray:
	return b.decompress(tam, FileAccess.COMPRESSION_ZSTD if b.size() > 4 and b.decode_u32(0) == 0xFD2FB528 else FileAccess.COMPRESSION_DEFLATE)
static var _sh := {}       # un solo sombreador por código: crear uno por efecto daba tirones
static func mat(code: String, params := {}) -> ShaderMaterial:
	if not _sh.has(code):
		_sh[code] = Shader.new()
		_sh[code].code = code
	var s: Shader = _sh[code]
	var m := ShaderMaterial.new()
	m.shader = s
	for k: String in params:
		m.set_shader_parameter(k, params[k])
	return m
