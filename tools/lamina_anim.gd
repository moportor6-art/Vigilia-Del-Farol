extends SceneTree
# Criaturas con sus animaciones reales. IDS=a,b SAL=png ; columnas: reposo, 3 del paso, 3 de ataque, 2 especial, aturdida
var f := 0; var l := []
func _initialize():
	var w := Node3D.new(); root.add_child(w); var MA = load("res://scripts/marcha.gd")
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color("56657a")
	e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color.WHITE; e.environment.ambient_light_energy = 0.7; w.add_child(e)
	var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-50, 200, 0); w.add_child(s)
	var ids := OS.get_environment("IDS").split(",")
	var fa := [[0, 0, 0], [0.3, 1, 0], [2.4, 1, 0], [4.4, 1, 0], [0, 0, 0.9], [0, 0, 1.6], [0, 0, 2.1], [0, 0, 11.0], [0, 0, 11.7], [0, 0, 20.0]]
	for i in ids.size():
		var me := Art.archivo(ids[i]); var k := 1.9 / maxf(me.get_aabb().size.y * 1.2, maxf(me.get_aabb().size.x, me.get_aabb().size.z) * 0.8)
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = me; mm.instance_count = fa.size()
		for j in fa.size():
			mm.set_instance_transform(j, Transform3D(Basis(Vector3.UP, PI * 0.72).scaled(Vector3.ONE * k), Vector3((j - 4.5) * 2.7, -(i - (ids.size() - 1) / 2.0) * 2.5 - 0.9, 0)))
			mm.set_instance_custom_data(j, Color(fa[j][0], 0, fa[j][1], fa[j][2]))
		var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.material_override = Art.mat(Art.SH_BODY, MA.de(ids[i])); w.add_child(n)
		var t := Label3D.new(); t.text = ids[i]; t.font_size = 44; t.position = Vector3(-12.6, -(i - (ids.size() - 1) / 2.0) * 2.5 - 1.05, 3); w.add_child(t)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = ids.size() * 2.5; w.add_child(cam); cam.look_at_from_position(Vector3(0, 4, 14), Vector3.ZERO); cam.current = true
func _process(_d):
	f += 1
	if f == 4: root.get_texture().get_image().save_png(OS.get_environment("SAL")); quit()
	return false
