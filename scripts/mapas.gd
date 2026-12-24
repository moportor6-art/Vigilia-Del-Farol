extends Node3D
## 1.71: mapas con forma propia, hechos con edificios del generador de Veloren (GPL 3.0) y tools/mapa_sitio.py.
## Carga solo los trozos cercanos y le quita a cada edificio lo de arriba cuando te taparía. (Sin class_name.)

const U := 0.6
var world
var nom := ""
var X := 0
var Y := 0
var cx := 0
var cy := 0
var tr := 40
var nt := Vector2i.ZERO
var ed := []               # edificios: Rect2 en metros
var D: PackedByteArray     # distancia al muro de cada celda, en pasos de 5 cm (0 = macizo)
var X2 := 0
var Y2 := 0
var G2: PackedByteArray    # celdas de 1,2 m por las que se puede andar
var S: PackedByteArray     # sala techada a la que pertenece cada celda
var DM: PackedByteArray    # como D, pero la lava también cuenta: por ahí no andan las criaturas
var LQ: PackedByteArray    # líquido de cada celda: 1 agua, 2 lava
var DL: PackedByteArray    # distancia al líquido, en pasos de 5 cm
var marea := 0.0           # metros de orilla que cubre ahora
var liqs := []
var tipo_liq := 0
var par := []              # lo de arriba: [0 muro / 1 techo, sala, caja]
var campo := {}
var _de := Vector2i(1 << 20, 0)
var tro := {}
var arr := []              # lo de arriba de cada edificio
var pos := Vector2.ZERO
var luces := []            # faroles: [sitio, nodo]
var omni := []
var _c := 0.0
var _m: ShaderMaterial
var abierto := true

func _ready() -> void:
	nom = world.zona
	_m = Art.mat(Art.SH_PROP)
	var f := FileAccess.open("res://modelos/mapa_%s.bin" % nom, FileAccess.READ)
	var tam := f.get_32()
	var b := f.get_buffer(f.get_length() - 4).decompress(tam, FileAccess.COMPRESSION_DEFLATE)
	X = b.decode_s32(0); Y = b.decode_s32(4); cx = b.decode_s32(8); cy = b.decode_s32(12); tr = b.decode_s32(16)
	nt = Vector2i(b.decode_s32(20), b.decode_s32(24))
	var n := b.decode_s32(28)
	var o := 32
	for i in n:
		var a0 := b.decode_s32(o); var a1 := b.decode_s32(o + 4); var b0 := b.decode_s32(o + 8); var b1 := b.decode_s32(o + 12)
		ed.append(Rect2((a0 - cx) * U, -(b1 - cy) * U, (a1 - a0) * U, (b1 - b0) * U)); o += 16
	X2 = b.decode_s32(o); Y2 = b.decode_s32(o + 4); o += 8
	D = b.slice(o, o + X * Y); o += X * Y
	G2 = b.slice(o, o + X2 * Y2); o += X2 * Y2
	S = b.slice(o, o + X * Y); o += X * Y
	var np := b.decode_s32(o); o += 4
	for i in np:
		par.append([b.decode_s32(o), b.decode_s32(o + 4), Rect2(b.decode_float(o + 8), b.decode_float(o + 12), b.decode_float(o + 16) - b.decode_float(o + 8), b.decode_float(o + 20) - b.decode_float(o + 12))]); o += 24
	_adornos(JSON.parse_string(b.slice(o + 4, o + 4 + b.decode_s32(o)).get_string_from_utf8()))
	o += 4 + b.decode_s32(o)
	DM = D
	if b.size() >= o + X * Y * 3:
		DM = b.slice(o, o + X * Y); LQ = b.slice(o + X * Y, o + X * Y * 2); DL = b.slice(o + X * Y * 2, o + X * Y * 3)
		if LQ.has(1): tipo_liq = 1
		elif LQ.has(2): tipo_liq = 2
		else: LQ = PackedByteArray()
		var k := 0
		while tipo_liq > 0:
			var me := _malla("liq%d" % k)
			if me == null: break
			var mi := MeshInstance3D.new(); mi.mesh = me; mi.material_override = world.mat_r; mi.position.y = -0.2; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(mi); liqs.append(mi); k += 1
	for i in par.size():
		var mi := MeshInstance3D.new()
		mi.mesh = _malla("a%d" % i); mi.material_override = _m
		mi.visible = false
		add_child(mi); arr.append(mi)
	_faroles()

const ALTO := {"x_b_sea_lantern": 1.1, "x_o_lantern_seashell": 1.6, "x_o_wizard_candle": 0.9, "x_o_furniture_forge": 1.6, "x_o_crafting_station": 1.2, "x_o_chests_chest": 1.0, "x_b_terracotta_statue": 2.9, "x_o_furniture_bookshelf": 2.1, "x_o_furniture_diningtable": 0.95, "x_o_grave_grave": 1.15, "x_b_haniwa_sentry": 1.9, "x_o_chests_chest_haniwa_urn": 1.0, "x_o_furniture_terracotta_statue": 2.0}
func _adornos(q: Dictionary) -> void:
	for i in q["m"].size():
		var id: String = q["m"][i]
		var l: Array = q["a"].filter(func(a): return int(a[0]) == i)
		var me := Art.archivo(id)
		var a := me.get_aabb()
		var e := 1.0
		for k: String in ALTO: if id.begins_with(k): e = ALTO[k] / a.size.y
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = me; mm.instance_count = l.size()
		for j in l.size():
			var s: float = e * float(l[j][4])
			mm.set_instance_color(j, Color(0.3, 0.62, 2.2) if "statue" in id and nom == "castillo" else Color.WHITE)       # el barro, vuelto piedra
			mm.set_instance_transform(j, Transform3D(Basis(Vector3.UP, l[j][3]).scaled(Vector3.ONE * s), Vector3(l[j][1], (-a.position.y * s if e != 1.0 else -0.12), l[j][2])))
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm; mi.material_override = _m
		add_child(mi)

var _f: FileAccess
var _ix := {}
var _o := 0
func _malla(q: String) -> ArrayMesh:
	if _f == null:
		_f = FileAccess.open("res://modelos/mapa_%s_m.bin" % nom, FileAccess.READ)
		_ix = JSON.parse_string(_f.get_buffer(_f.get_32()).get_string_from_utf8()); _o = _f.get_position()
	if not _ix.has(q): return null
	_f.seek(_o + int(_ix[q][0]))
	var m := _f.get_32(); var tam := _f.get_32()
	var d := Art.infla(_f.get_buffer(int(_ix[q][1]) - 8), tam)
	var a := Art.new()
	a.v = d.slice(0, m * 12).to_vector3_array(); a.n = d.slice(m * 12, m * 24).to_vector3_array()
	a.c = d.slice(m * 24, m * 40).to_color_array(); a.uv = d.slice(m * 40, m * 48).to_vector2_array(); a.uv2 = d.slice(m * 48, m * 56).to_vector2_array()
	return a.mesh()

func _faroles() -> void:
	for r: Rect2 in ed:
		if r.size.x > 40.0: continue
		for q: Vector2 in ([Vector2(-0.1, 0.22), Vector2(1.1, 0.78), Vector2(0.78, -0.1), Vector2(0.22, 1.1)] if nom == "templo" else [Vector2(-0.12, 0.5), Vector2(1.12, 0.5), Vector2(0.5, -0.14), Vector2(0.5, 1.14)]):       # sin tapar las puertas
			var p := fuera(r.position + r.size * q, 0.8)
			if luces.any(func(l): return l[0].distance_to(p) < 11.0): continue
			var n := MeshInstance3D.new()
			n.mesh = Art.archivo("d_faro_calle"); n.material_override = Art.mat(Art.SH_BODY)
			n.position = Vector3(p.x, 0, p.y)
			add_child(n); luces.append([p, n])
	for i in 4:
		var l := OmniLight3D.new()
		l.light_color = Color(Zonas.Z[nom].get("farol", "ffb060")); l.light_energy = 0.0; l.omni_range = 11.0; l.omni_attenuation = 1.1
		add_child(l); omni.append(l)

## La llama el mundo en cada fotograma
func focus(h: Vector3, cam: Vector3) -> void:
	pos = Vector2(h.x, h.z)
	_m.set_shader_parameter("hero", h); _m.set_shader_parameter("cam", cam)
	var lado := tr * U
	var c := Vector2i(floori((pos.x / U + cx) / tr), floori((-pos.y / U + cy) / tr))
	var hecho := false
	for x in range(c.x - 1, c.x + 2):
		for y in range(c.y - 1, c.y + 3):
			var k := Vector2i(x, y)
			if x < 0 or y < 0 or x >= nt.x or y >= nt.y or tro.has(k) or hecho and tro.size() > 11: continue
			var mi := MeshInstance3D.new()
			mi.mesh = _malla("%d_%d" % [x, y]); mi.material_override = _m
			add_child(mi); tro[k] = mi; hecho = true
	for k: Vector2i in tro.keys():
		if absi(k.x - c.x) > 2 or k.y - c.y > 3 or c.y - k.y > 2: tro[k].queue_free(); tro.erase(k)
	# lo de arriba: solo si el edificio queda detrás de ti según la cámara, y no estás dentro
	var fr := (pos - Vector2(cam.x, cam.z)).normalized()
	var mia := _s(pos)
	for i in par.size():
		var r: Rect2 = par[i][2]
		var q := pos.clamp(r.position, r.end) - pos
		arr[i].visible = q.dot(fr) > (0.6 if par[i][0] == 0 else 1.2) and q.length() < 44.0 and (par[i][0] == 0 or par[i][1] != mia)
	luces.sort_custom(func(a, b): return a[0].distance_squared_to(pos) < b[0].distance_squared_to(pos)) if Engine.get_process_frames() % 20 == 0 else null
	for i in mini(4, luces.size()):
		var q: Vector2 = luces[i][0]
		var l: OmniLight3D = omni[i]
		if l.position.distance_to(Vector3(q.x, 3.0, q.y)) > 0.1: l.light_energy = 0.0; l.position = Vector3(q.x, 3.0, q.y)
		l.light_energy = lerpf(l.light_energy, 2.6 if q.distance_to(pos) < 26.0 else 0.0, 0.08)

func _s(p: Vector2) -> int:
	var x := floori(p.x / U + cx); var y := floori(-p.y / U + cy)
	return S[y * X + x] if x >= 0 and y >= 0 and x < X and y < Y else 0
func libre(p: Vector2) -> bool: return _d(floori(p.x / U + cx), floori(-p.y / U + cy)) > 0
## ¿Hay línea recta entre dos puntos?
func ve(a: Vector2, b: Vector2) -> bool:
	var n := ceili(a.distance_to(b) / 0.55)
	for i in range(1, n): if not libre(a.lerp(b, float(i) / n)): return false
	return true
func _d(x: int, y: int) -> int: return D[y * X + x] if x >= 0 and y >= 0 and x < X and y < Y else 0

## Líquido bajo un punto, contando la marea
func liq(p: Vector2) -> int:
	if LQ.is_empty(): return 0
	var x := floori(p.x / U + cx); var y := floori(-p.y / U + cy)
	if x < 0 or y < 0 or x >= X or y >= Y: return 0
	if LQ[y * X + x] > 0: return LQ[y * X + x]
	return tipo_liq if marea > 0.05 and DL[y * X + x] * 0.05 < marea else 0
func sube(m: float) -> void:
	marea = m
	for q in liqs: q.position.y = lerpf(-0.2, 0.07, clampf(m / 1.0, 0.0, 1.0))
func _dm(x: int, y: int) -> int: return DM[y * X + x] if x >= 0 and y >= 0 and x < X and y < Y else 0

## Saca un círculo de los muros
func fuera(p: Vector2, rad: float) -> Vector2:
	var r := minf(rad, 1.5)
	var ix := floori(p.x / U + cx); var iy := floori(-p.y / U + cy)
	var v := _d(ix, iy)
	if v * 0.05 > r + 0.5: return p
	if v == 0:                       # dentro de un muro: a la celda libre más próxima
		var mej := 1e9; var q := p
		for an in range(1, 60):
			for x in range(-an, an + 1):
				for y in ([-an, an] if absi(x) != an else range(-an, an + 1)):
					if _d(ix + x, iy + y) > 0:
						var c := Vector2((ix + x + 0.5 - cx) * U, -(iy + y + 0.5 - cy) * U)
						var di := c.distance_squared_to(p)
						if di < mej: mej = di; q = c
			if mej < 1e8 and an > 1: break
		p = q
		ix = floori(p.x / U + cx); iy = floori(-p.y / U + cy)
	var k := ceili(r / U)
	for pasa in 2:
		for x in range(ix - k, ix + k + 1):
			for y in range(iy - k, iy + k + 1):
				if _d(x, y) > 0: continue
				var a := Vector2((x - cx) * U, -(y + 1 - cy) * U)
				var c := p.clamp(a, a + Vector2(U, U))
				var d := p - c
				if d.length_squared() < r * r and d.length_squared() > 1e-6: p = c + d.normalized() * r
	return p

## Sitio libre a esa misma distancia, girando; para que nada nazca dentro de un muro
func sitio(p: Vector2, rad := 0.6) -> Vector2:
	var a := p - pos
	for i in 9:
		var q := pos + a.rotated((i + 1) / 2 * (0.7 if i % 2 else -0.7))
		if _dm(floori(q.x / U + cx), floori(-q.y / U + cy)) * 0.05 > rad: return q
	return fuera(p, rad)
func dentro(p: Vector2) -> Vector2: return p.clamp(Vector2(4 - cx, 4 + cy - Y) * U + Vector2.ONE * 0.6, Vector2(X - 4 - cx, cy - 4) * U - Vector2.ONE * 0.6)
## Plano para el minimapa
func plano() -> ImageTexture:
	if _pl == null:
		var im := Image.create(X, Y, false, Image.FORMAT_RGBA8)
		for y in Y: for x in X: if D[y * X + x] == 0: im.set_pixel(x, Y - 1 - y, Color(0.75, 0.72, 0.85, 0.7))
		_pl = ImageTexture.create_from_image(im)
	return _pl
var _pl: ImageTexture
func uv(p: Vector2) -> Vector2: return Vector2((p.x / U + cx) / X, 1.0 - (-p.y / U + cy) / Y)

func _g2(k: Vector2i) -> bool: return k.x >= 0 and k.y >= 0 and k.x < X2 and k.y < Y2 and G2[k.y * X2 + k.x] > 0
func _cel(p: Vector2) -> Vector2i: return Vector2i(floori((p.x / U + cx) / 2.0), floori((-p.y / U + cy) / 2.0))

## Pasos hasta la portadora, para rodear muros. Se rehace solo cuando cambia de celda
func _inunda() -> void:
	var k := _cel(pos)
	if k == _de: return
	if not _g2(k):
		for v: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)]: if _g2(k + v): k += v; break
	_de = _cel(pos)
	campo = {k: 0}
	var cola: Array[Vector2i] = [k]
	var i := 0
	while i < cola.size():
		var o := cola[i]; i += 1
		var v: int = campo[o] + 1
		if v > 20: break
		for e: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if not campo.has(o + e) and _g2(o + e): campo[o + e] = v; cola.append(o + e)

func paso(d: float) -> void:
	_c -= d
	if _c <= 0.0: _c = 0.25; _inunda()

## Rumbo de una criatura: recto si tiene campo libre; si no, por donde se llega antes
func guia(p: Vector2, dir: Vector2) -> Vector2:
	var ix := floori(p.x / U + cx); var iy := floori(-p.y / U + cy)
	if _dm(ix, iy) > 60 and p.distance_to(pos) < 9.0: return dir
	var a := p + dir * 1.6; var b := p + dir * 3.2
	if _dm(floori(a.x / U + cx), floori(-a.y / U + cy)) > 6 and _dm(floori(b.x / U + cx), floori(-b.y / U + cy)) > 6 and (p.distance_to(pos) < 5.0 or _dm(floori((p.x + dir.x * 5.0) / U + cx), floori(-(p.y + dir.y * 5.0) / U + cy)) > 6): return dir
	var k := _cel(p)
	var n: int = campo.get(k, 9999)
	var mej := n; var q := k
	for x in range(-1, 2):
		for y in range(-1, 2):
			var o := k + Vector2i(x, y)
			var v: int = campo.get(o, 9999)
			if v < mej and (x == 0 or y == 0 or _g2(k + Vector2i(x, 0)) and _g2(k + Vector2i(0, y))): mej = v; q = o
	if q == k: return dir
	return (Vector2(((q.x + 0.5) * 2.0 - cx) * U, -((q.y + 0.5) * 2.0 - cy) * U) - p).normalized()
