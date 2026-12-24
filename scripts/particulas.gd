extends MultiMeshInstance3D
## 0.987: partículas de Veloren, con sus mismas fórmulas. Un solo dibujo para todas: anillo de cubos.
## (Sin class_name: llega por el actualizador.)
const P := preload("res://scripts/particulas_sh.gd")
var N := 2600
var i := 0
var reloj := 0.0
var mat: ShaderMaterial
var dens := 1.0

func _init() -> void:
	dens = clampf(float(Data.aj["particulas"]), 0.25, 1.6)
	N = 3600 if dens > 1.0 else 2600
	var b := BoxMesh.new(); b.size = Vector3.ONE
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	multimesh.mesh = b
	multimesh.instance_count = N
	multimesh.visible_instance_count = 0
	var sh := Shader.new(); sh.code = P.SH
	mat = ShaderMaterial.new(); mat.shader = sh
	material_override = mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3(-1e5, -50, -1e5), Vector3(2e5, 200, 2e5))

func tick(d: float) -> void:
	reloj += d
	mat.set_shader_parameter("reloj", reloj)

## n partículas repartidas en un disco (rad) de altura alto; dir = hacia dónde; abre = cuánto se dispersa (1 = esfera)
var reg = null               # cooperativo por red
func echa(que: String, p: Vector3, n: int, vida: float, rad := 0.0, dir := Vector3.ZERO, abre := 0.0, alto := 0.0, borde := false) -> void:
	var m: int = P.M.get(que, -1)
	if m < 0: return
	if reg != null: reg.apunta(["e", que, p, n, vida, rad, dir, abre, alto, borde])
	var k := maxi(1, roundi(n * dens))
	for j in k:
		var a := randf() * TAU
		var r := rad * (1.0 if borde else sqrt(randf()))
		var o := p + Vector3(cos(a) * r, randf() * alto, sin(a) * r)
		var v := dir
		if abre > 0.0:
			var u := Vector3(randfn(0, 1), randfn(0, 1), randfn(0, 1)).normalized()
			v = dir + u * abre * (dir.length() if dir != Vector3.ZERO else 1.0)
		multimesh.set_instance_transform(i, Transform3D(Basis(v if v != Vector3.ZERO else Vector3(0.001, 0, 0), Vector3.UP * 0.001, Vector3.BACK * 0.001), o))
		multimesh.set_instance_custom_data(i, Color(reloj - randf() * 0.03, vida * randf_range(0.75, 1.15), m, randf() * 97.0))
		i = (i + 1) % N
		multimesh.visible_instance_count = maxi(multimesh.visible_instance_count, i)
