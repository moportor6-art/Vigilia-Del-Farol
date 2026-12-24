extends RefCounted
## 2.0: casas de cubos vistas por fuera, con entramado, ventanas encendidas y tejado. Una malla por estilo y tamaño.
## estilo -> [muro, viga, tejado, tejado oscuro]
const EST := {"bosque": ["c9b28a", "5e4226", "9a4a34", "7a3828"], "marjal": ["8a9a78", "4a4a34", "5a6a3a", "46542e"], "dunas": ["d8b078", "a07848", "c88a4a", "a86e38"], "cumbre": ["a8b4c4", "4a4048", "e4ecf4", "b8c8dc"],
	"galerias": ["7a6a98", "3e345a", "4a5ab0", "38468a"], "costa": ["e0dcc8", "4a6a80", "3a8a94", "2c6a74"], "selva": ["a88a5a", "5a4028", "4a8a3a", "386a2c"], "quemada": ["6a5650", "2e2428", "8a3020", "5e2018"],
	"cielo": ["f0ece4", "b09a6a", "7aa8d8", "5a88b8"], "fondo": ["8ab0a8", "2c4a5a", "3a6a9a", "2a5078"]}
static var _m := {}

static func malla(b: String, v: int) -> ArrayMesh:
	var k := b + str(v % 3)
	if _m.has(k): return _m[k]
	var e: Array = EST[b]
	var w: int = [10, 12, 9][v % 3]; var l: int = [8, 9, 10][v % 3]; var h: int = [6, 6, 9][v % 3]        # medios metros
	var C := {}
	for x in w: for z in l: for y in h:
		var bx := x == 0 or x == w - 1; var bz := z == 0 or z == l - 1
		if not bx and not bz: continue
		var viga := bx and bz or y == h - 1 or y == 0 or h > 7 and y == 5
		var c: Color = Art.rgb("77747a") if y == 0 else Art.rgb(e[1] if viga else e[0])
		var ven := y in ([2, 3] if h < 8 else [2, 3, 6, 7]) and not viga and ((x if bz else z) % 4 in [1, 2] and (x if bz else z) > 1 and (x if bz else z) < (w if bz else l) - 2)
		if bz and z == l - 1 and absi(x * 2 - w + 1) < 3 and y in [1, 2, 3]: c = Art.rgb("4a3020"); ven = false        # puerta
		elif ven: c = Art.rgb("ffcf7a", 0.9)
		C[Vector3i(x, y, z)] = c
	var f := 0
	while f * 2 <= w + 2:                       # tejado a dos aguas con alero
		for z in range(-1, l + 1):
			for x: int in [-1 + f, w - f]:
				if x < -1 or -1 + f > w - f: continue
				C[Vector3i(x, h + f - 1 if f > 0 else h - 1, z)] = Art.rgb(e[2] if (z + f) % 3 else e[3])
				if f > 0: C[Vector3i(x, h + f - 2, z)] = Art.rgb(e[3])
		if f > 0: for z: int in [0, l - 1]: for x in range(f, w - f): C[Vector3i(x, h + f - 1, z)] = Art.rgb(e[0])
		f += 1
	for y in range(h, h + f + 1): for q: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]: C[Vector3i(w - 4 + q.x, y, 1 + q.y)] = Art.rgb("6a6470")       # chimenea
	var a := Art.new(3)
	for p: Vector3i in C:
		var c: Color = C[p]; var g := c.a; c = c * (0.9 + 0.14 * float(hash(p) % 100) / 100.0); c.a = g
		for d: Vector3i in Art.DIRS: if not C.has(p + d): a.cara(Vector3(p.x - w / 2.0, p.y, p.z - l / 2.0) * 0.5, d, Vector3.ONE * 0.5, c)
	_m[k] = a.mesh()
	return _m[k]
static func medida(v: int) -> Vector2: return Vector2([10, 12, 9][v % 3], [8, 9, 10][v % 3]) * 0.25
