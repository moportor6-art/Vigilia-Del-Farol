extends SceneTree
# Lámina de modelos: VIG_IDS=a,b,c VIG_OUT=png  VIG_COL=columnas VIG_FASE_AN=fase
var f := 0
func _initialize():
	var ids := OS.get_environment("VIG_IDS").split(","); var col := int(OS.get_environment("VIG_COL")) if OS.get_environment("VIG_COL") != "" else 8
	var w := Node3D.new(); root.add_child(w)
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color("56657a")
	e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color.WHITE; e.environment.ambient_light_energy = 0.7; w.add_child(e)
	var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-50, 200, 0); w.add_child(s)
	var fil := ceili(float(ids.size()) / col)
	for i in ids.size():
		var m := MeshInstance3D.new(); m.mesh = Art.archivo(ids[i]); m.material_override = Art.mat(Art.SH_BODY, {"phase": float(OS.get_environment("VIG_FASE_AN"))})
		var b := m.mesh.get_aabb(); var k := 1.7 / maxf(b.size.y * 1.1, maxf(b.size.x, b.size.z) * 0.8); m.scale = Vector3.ONE * k
		m.rotation.y = PI * 0.8; w.add_child(m)
		var c := Vector3((i % col - (col - 1) / 2.0) * 2.0, -(i / col - (fil - 1) / 2.0) * 2.0, 0)
		m.position = c - m.basis * b.get_center()
		var l := Label3D.new(); l.text = ids[i]; l.font_size = 36; l.position = c + Vector3(0, -0.9, 1.5); w.add_child(l)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = fil * 2.0; cam.position = Vector3(0, 0, 0); w.add_child(cam); cam.look_at_from_position(Vector3(0, 4, 12), Vector3.ZERO); cam.current = true
func _process(_d):
	f += 1
	if f == 4: root.get_texture().get_image().save_png(OS.get_environment("VIG_OUT")); quit()
	return false
