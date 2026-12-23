extends SceneTree
# Rejilla de mallas: IDS=a,b,c SAL=png COL=n ESC=metros por casilla
var f := 0
func _initialize():
	var w := Node3D.new(); root.add_child(w)
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color("56657a")
	e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color.WHITE; e.environment.ambient_light_energy = 0.7; w.add_child(e)
	var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-40, 20, 0); w.add_child(s)
	var ids := OS.get_environment("IDS").split(","); var c := int(OS.get_environment("COL")) if OS.get_environment("COL") != "" else 10
	var fi := ceili(ids.size() / float(c))
	for i in ids.size():
		var m := MeshInstance3D.new(); m.mesh = Art.archivo(ids[i]); m.material_override = Art.mat(Art.SH_BODY); w.add_child(m)
		var a := m.mesh.get_aabb(); var k := 1.6 / maxf(a.size.x, maxf(a.size.y, a.size.z))
		var q := Vector3((i % c - (c - 1) / 2.0) * 2.0, ((fi - 1) / 2.0 - i / c) * 2.3, 0)
		m.transform = Transform3D(Basis(Vector3.UP, 0.7).scaled(Vector3.ONE * k), q) * Transform3D(Basis(), -a.get_center())
		var t := Label3D.new(); t.text = ids[i].trim_prefix("x_").right(20); t.font_size = 28; t.position = q + Vector3(0, -1.05, 1); w.add_child(t)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = fi * 2.3; w.add_child(cam); cam.position = Vector3(0, 0, 12); cam.current = true
func _process(_d):
	f += 1
	if f == 4: root.get_texture().get_image().save_png(OS.get_environment("SAL")); quit()
	return false
