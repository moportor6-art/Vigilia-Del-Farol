extends SceneTree
# Hoja de marcha: por especie, 4 momentos del paso, aviso, golpe y caída. IDS=a,b,c HOJA=png
const Marcha := preload("res://scripts/marcha.gd")
var f := 0; var cam := Camera3D.new(); var mi := MultiMeshInstance3D.new(); var ids; var im; var L := 200
func _initialize():
	ids = OS.get_environment("IDS").split(","); im = Image.create(8 * L, ids.size() * L, false, Image.FORMAT_RGB8)
	var l := DirectionalLight3D.new(); l.rotation = Vector3(-0.9, 0.5, 0); l.shadow_enabled = true; root.add_child(l)
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR
	e.environment.background_color = Color("5b6a58"); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.environment.ambient_light_color = Color.WHITE; e.environment.ambient_light_energy = 0.5; root.add_child(e)
	var s := MeshInstance3D.new(); s.mesh = PlaneMesh.new(); s.mesh.size = Vector2(30, 30); root.add_child(s)
	cam.fov = 28; root.add_child(cam); root.add_child(mi)
func _process(_d):
	var n := f / 2; var fi := n / 8; var co := n % 8
	if fi >= ids.size(): im.save_png(OS.get_environment("HOJA")); quit(); return false
	if f % 2 == 0:
		if co == 0:
			var me = Art.creature(ids[fi]); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = me; mm.instance_count = 1
			mi.multimesh = mm; mi.material_override = Art.mat(Art.SH_BODY, Marcha.de(ids[fi]))
			var a: AABB = me.get_aabb(); var k := maxf(a.size.y + a.position.y, maxf(a.size.z, a.size.x)) * 1.15
			cam.position = Vector3(-2.4, 1.25, -1.1) * k; cam.look_at(Vector3(0, 0.36 * k, 0))
		var g: float = [0, 0, 0, 0, 0.95, 1.9, 0, 0][co]
		var c: float = [0, PI / 2, PI, PI * 1.5, 0, 0, 0, 0][co]
		var ca: float = [0, 0, 0, 0, 0, 0, 0.5, 1.0][co]
		mi.multimesh.set_instance_transform(0, Transform3D(Basis(Vector3.BACK, ca * 1.5), Vector3(0, 0.2 * ca, 0)))
		mi.multimesh.set_instance_custom_data(0, Color(c, 0.0, 1.0 if co < 4 else 0.0, g))
	else:
		var q := root.get_texture().get_image(); q.convert(Image.FORMAT_RGB8); im.blit_rect(q, Rect2i(0, 0, L, L), Vector2i(co * L, fi * L))
	f += 1
	return false
