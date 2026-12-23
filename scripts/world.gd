class_name World
extends Node3D
## Bosque de ceniza sin fin: trozos de 16 m sembrados según su posición, siempre iguales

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
var rui = null       # ruina por salas en vez de campo abierto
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
	mat_s = Art.mat(Art.SH_PROP, {"fijo": true})
	z = Zonas.Z[zona]
	for h: String in z["suelo"]: cs.append(Art.rgb(h))
	for id: String in z["deco"]:
		var blando: bool = z["deco"][id][2] == 0
		var m := Art.mat(Art.SH_PROP, {"wind": 0.12 if blando else 0.01})
		mats.append(m)
		meshes[id] = (Art.prop("hito") if id == "hito" else Art.archivo("d_" + id)).duplicate()
		meshes[id].surface_set_material(0, m)

func focus(hero: Vector3, cam: Vector3) -> void:
	if rui != null: return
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
			solids.erase(k)

func _make(k: Vector2i) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = hash(Vector3i(k.x, k.y, seed_))
	var node := Node3D.new()
	node.position = Vector3(k.x * SZ, 0, k.y * SZ)
	add_child(node)
	chunks[k] = node
	node.add_child(_suelo(k))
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
				list.append([w, rad])
			xs.append(Transform3D(Basis(Vector3.UP, r.randf() * TAU if id != "hito" else PI).scaled(Vector3.ONE * s), Vector3(p.x, -0.12, p.y)))
		if xs.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = meshes[id]
		mm.instance_count = xs.size()
		for i in xs.size():
			mm.set_instance_transform(i, xs[i])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		if z["deco"][id][2] == 0:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(mi)
	solids[k] = list

## Saca un círculo de los troncos y rocas
func push_out(p: Vector2, rad: float) -> Vector2:
	if rui != null: return rui.fuera(p, rad)
	var c := Vector2i(floori(p.x / SZ), floori(p.y / SZ))
	for x in range(c.x - 1, c.x + 2):
		for y in range(c.y - 1, c.y + 2):
			for s: Array in solids.get(Vector2i(x, y), []):
				var d: Vector2 = p - s[0]
				var m: float = s[1] + rad
				if d.length_squared() < m * m:
					p = s[0] + (d.normalized() if d.length_squared() > 0.0001 else Vector2.RIGHT) * m
	return p

## Suelo de cubos de medio metro con pequeños escalones (solo visuales)
func _alto(x: int, z: int) -> float:
	return -0.1 * floorf((n1.get_noise_2d(x * 2.2, z * 2.2) + 1.0) * 1.6 + (hash(Vector2i(x, z)) % 100) * 0.004)

func _suelo(k: Vector2i) -> MeshInstance3D:
	var a := Art.new()
	var c0 := cs[0]; var c1 := cs[1]; var c2 := cs[2]; var c3 := cs[3]
	for i in 32:
		for j in 32:
			var x := k.x * 32 + i
			var z := k.y * 32 + j
			var h := _alto(x, z)
			var r := float(hash(Vector2i(z, x)) % 1000) / 1000.0
			var m := n1.get_noise_2d(x * 0.8, z * 0.8)
			var col := c0 if m < 0.02 + r * 0.1 else c1
			if n1.get_noise_2d(x * 3.0 + 400, z * 3.0) > 0.3: col = c2
			if absf(n2.get_noise_2d(x * 0.8, z * 0.8)) < 0.045: col = c3
			col = col * (0.86 + 0.24 * r)
			col.a = 0.0
			var o := Vector3(i * 0.5, h - 0.4, j * 0.5)
			var s := Vector3(0.5, 0.4, 0.5)
			a.cara(o, Vector3i.UP, s, col)
			for d: Vector3i in [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]:
				if _alto(x + d.x, z + d.z) < h - 0.01:
					a.cara(o, d, s, col * Color(0.8, 0.8, 0.8, 0))
	var mi := MeshInstance3D.new()
	mi.mesh = a.mesh()
	mi.material_override = mat_s
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi
