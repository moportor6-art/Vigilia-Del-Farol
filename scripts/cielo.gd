extends Node3D
## 0.99: cielo de cubos (estrellas, luna, nubes), bruma a ras de suelo y sonidos sueltos de cada zona.
## (Sin class_name: llega por el actualizador.)

const SH_CIELO := """shader_type sky;
render_mode use_half_res_pass;
uniform vec3 fondo : source_color;
uniform vec3 alto : source_color;
uniform vec3 nube : source_color;
uniform vec3 cl : source_color;
uniform vec3 dl = vec3(0.3, 0.42, -0.85);
uniform float fase = 0.3;       // sombra de la luna
uniform float nubes = 0.5;
uniform float estrellas = 1.0;
uniform float ver_luna = 1.0;
uniform float tam = 0.085;
float h2(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float ru(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
void sky() {
	vec3 d = EYEDIR;
	float y = max(d.y, 0.0);
	vec3 c = mix(fondo, alto, smoothstep(0.02, 0.6, y));
	// estrellas: casillas sobre las caras de un cubo
	vec3 a = abs(d); vec2 q; float ca;
	if (a.x > a.y && a.x > a.z) { q = d.yz / a.x; ca = d.x > 0.0 ? 1.0 : 2.0; }
	else if (a.y > a.z) { q = d.xz / a.y; ca = 3.0; }
	else { q = d.xy / a.z; ca = d.z > 0.0 ? 4.0 : 5.0; }
	vec2 k = floor(q * 95.0);
	float r = h2(k + ca * 37.0);
	if (r > 0.9915) c += vec3(0.75, 0.85, 1.0) * mix(vec3(1.0), vec3(1.0, 0.75, 0.55), step(0.997, r)) * estrellas * smoothstep(0.03, 0.25, d.y) * (0.6 + 0.4 * sin(TIME * (0.6 + r * 40.0 - 39.0) + r * 900.0)) * (r > 0.9975 ? 1.5 : 0.7);
	// luna cuadrada con cráteres y fase
	vec3 m = normalize(dl); vec3 u = normalize(cross(vec3(0, 1, 0), m)); vec3 v = cross(m, u);
	if (dot(d, m) > 0.0 && ver_luna > 0.0) {
		vec2 p = vec2(dot(d, u), dot(d, v)) / dot(d, m) / tam;
		float halo = exp(-dot(p, p) * 0.22);
		c += cl * halo * 0.22 * ver_luna;
		if (max(abs(p.x), abs(p.y)) < 1.0) {
			vec2 px = floor((p + 1.0) * 6.0);
			if (!((px.x < 1.0 || px.x > 10.0) && (px.y < 1.0 || px.y > 10.0))) {
				float cr = step(0.76, h2(px + 3.0)) * 0.22 + step(0.62, h2(floor(px / 2.0) + 11.0)) * 0.12;
				float so = px.x / 11.0 < fase ? 0.14 : 1.0;
				c = mix(c, cl * (1.25 - cr) * so + c * 0.2, ver_luna);
			}
		}
	}
	// nubes de cubos, en dos capas para que tengan grosor
	if (d.y > 0.015 && nubes > 0.0) {
		for (int i = 0; i < 2; i++) {
			float al = i == 0 ? 1.0 : 0.88;
			vec2 p = d.xz / (d.y + 0.06) * al * 5.0 + vec2(TIME * 0.12, TIME * 0.05);
			vec2 z = floor(p * 2.0) / 2.0;
			float n = ru(z * 0.34) * 0.68 + ru(z * 0.95 + 7.0) * 0.32;
			float op = step(1.0 - nubes * 0.62, n) * smoothstep(0.015, 0.16, d.y);
			float borde = clamp((n - (1.0 - nubes * 0.62)) * 7.0, 0.0, 1.0);
			c = mix(c, i == 0 ? nube * (0.72 - 0.25 * borde) : nube * (1.0 + 0.25 * (1.0 - borde)) + cl * 0.05, op * 0.78);
		}
	}
	COLOR = c;
}"""

const SH_BRUMA := """shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform vec3 col : source_color;
uniform float k = 0.4;
uniform vec3 hero;
varying vec3 wp;
float h2(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float ru(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = wp.xz + vec2(TIME * 0.35, TIME * 0.16);
	float n = ru(p * 0.16) * 0.65 + ru(p * 0.42 - TIME * 0.06) * 0.35;
	float l = length(wp.xz - hero.xz);
	ALBEDO = col;
	ALPHA = smoothstep(0.42, 0.8, n) * k * smoothstep(1.2, 5.0, l) * (1.0 - smoothstep(20.0, 28.0, l));
}"""

## zona -> [nubes, bruma (0 a 1), estrellas, luna a la vista]
const ZONA := {"guarida": [0.0, 0.3, 0.3, 0.6], "capilla": [0.6, 0.35, 1.1, 1.0], "brasa": [0.1, 0.25, 0.6, 0.7], "nido": [0.0, 0.3, 0.2, 0.5], "templo": [0.3, 0.12, 1.1, 1.0], "castillo": [0.35, 0.3, 0.9, 1.0], "bosque": [0.45, 0.22, 1.0, 1.0], "marjal": [0.8, 0.5, 0.35, 0.7], "dunas": [0.12, 0.0, 1.3, 1.0], "cumbre": [0.55, 0.25, 1.2, 1.0], "galerias": [0.0, 0.3, 0.0, 0.0], "costa": [0.4, 0.2, 1.1, 1.0], "selva": [0.6, 0.32, 0.6, 0.8], "quemada": [0.85, 0.28, 0.2, 0.5], "cielo": [0.35, 0.3, 1.6, 1.0], "fondo": [0.0, 0.25, 0.0, 0.0]}
const LUNA := {"creciente": ["e8ecff", 0.42], "llena": ["fff6dc", 0.0], "nueva": ["8a94b8", 0.86], "azul": ["8ac8ff", 0.0], "dorada": ["ffd070", 0.0]}
## zona -> [[sonido, cada cuántos segundos, volumen en dB]]
const VOCES := {"guarida": [["gemido", 26.0, -24.0]], "capilla": [["gemido", 48.0, -27.0]], "brasa": [["aullido", 90.0, -30.0]], "nido": [["grillo", 0.9, -26.0], ["gemido", 60.0, -28.0]], "templo": [["grillo", 1.3, -26.0], ["aullido", 80.0, -28.0]], "castillo": [["gemido", 34.0, -25.0], ["aullido", 60.0, -26.0]], "bosque": [["grillo", 1.1, -25.0], ["pajaro", 24.0, -24.0], ["aullido", 70.0, -26.0]], "marjal": [["grillo", 0.7, -24.0], ["gemido", 60.0, -26.0]], "dunas": [["grillo", 2.6, -28.0], ["leon", 95.0, -28.0]],
	"cumbre": [["aullido", 45.0, -25.0], ["gemido", 80.0, -28.0]], "costa": [["pajaro", 20.0, -24.0], ["grillo", 2.0, -28.0]], "selva": [["pajaro", 9.0, -22.0], ["grillo", 0.8, -25.0], ["ogro", 90.0, -28.0]], "cielo": [["pajaro", 26.0, -25.0]], "quemada": [["ogro", 70.0, -27.0]], "galerias": [["gemido", 50.0, -27.0]], "fondo": []}

var g                        # juego
var mat: ShaderMaterial
var sky: Sky
var br: MeshInstance3D
var brm: ShaderMaterial
var env: Environment
var rel := {}
var voz: AudioStreamPlayer
var rio: AudioStreamPlayer
var fue: AudioStreamPlayer
var _c := 0.0
var cerca_a := 0.0

func _init(juego) -> void:
	g = juego
	env = g.env
	mat = ShaderMaterial.new(); var s := Shader.new(); s.code = SH_CIELO; mat.shader = s
	sky = Sky.new(); sky.sky_material = mat; sky.radiance_size = Sky.RADIANCE_SIZE_32; sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	env.sky = sky; env.fog_sky_affect = 0.0; env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	var z: Array = ZONA.get(g.zona, ZONA["bosque"])
	if float(z[1]) > 0.0:
		br = MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2(60, 60); br.mesh = p
		brm = ShaderMaterial.new(); var t := Shader.new(); t.code = SH_BRUMA; brm.shader = t
		br.material_override = brm; br.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; br.position.y = 0.42
		add_child(br)
	for q: Array in VOCES.get(g.zona, []): rel[q[0]] = randf_range(0.2, 1.0) * float(q[1])
	voz = AudioStreamPlayer.new(); add_child(voz)
	for q: String in ["rio", "fuego"]:
		var a := AudioStreamPlayer.new(); var o: AudioStreamOggVorbis = load("res://audio/s_%s.ogg" % q); o.loop = true; a.stream = o; a.volume_db = -60.0; add_child(a)
		if q == "rio": rio = a
		else: fue = a

func _exit_tree() -> void:
	env.background_mode = Environment.BG_COLOR

## Cada fotograma, después de poner el color del fondo
func paso(d: float) -> void:
	var vi := int(Data.aj["vista"])
	var se_ve: bool = g.demo or vi >= 4 or g.cam.rotation.x > -0.5
	env.background_mode = Environment.BG_SKY if se_ve else Environment.BG_COLOR
	var z: Array = ZONA.get(g.zona, ZONA["bosque"])
	var fo: Color = env.background_color
	if se_ve:
		var no = g.noc
		var l: Array = LUNA.get(no.luna if no != null else "creciente", LUNA["creciente"])
		var cu := 1.0 if no != null and no.tiempo in ["lluvia", "tormenta", "nevada", "niebla"] else 0.0
		mat.set_shader_parameter("fondo", fo)
		mat.set_shader_parameter("alto", fo.lerp(Color("060914"), 0.62))
		mat.set_shader_parameter("nube", fo.lerp(Color("8fa0c8"), 0.2))
		mat.set_shader_parameter("cl", Color(l[0]).lerp(Color("ff4a3a"), g.rojo))
		mat.set_shader_parameter("fase", l[1])
		mat.set_shader_parameter("nubes", lerpf(z[0], 1.0, cu * 0.7))
		mat.set_shader_parameter("estrellas", float(z[2]) * (1.0 - 0.8 * cu) * (1.0 - clampf(fo.v - 0.3, 0.0, 0.3) * 3.0))
		mat.set_shader_parameter("ver_luna", float(z[3]) * (1.0 - 0.6 * cu))
		mat.set_shader_parameter("dl", Vector3(-0.02, 0.17, -0.9) if g.demo else Vector3(0.3, 0.23 - 0.11 * minf(1.0, g.t / Data.DURACION), -0.85))
	if br != null:
		br.visible = int(Data.aj["detalle"]) > 0
		br.position.x = g.pos.x; br.position.z = g.pos.y
		brm.set_shader_parameter("hero", Vector3(g.pos.x, 0, g.pos.y))
		brm.set_shader_parameter("col", fo.lerp(Color(g.z["amb"]), 0.55))
		brm.set_shader_parameter("k", clampf(float(z[1]) + 0.4 * g.nieb, 0.0, 0.8))
	if g.world.mat_r != null: g.world.mat_r.set_shader_parameter("cielo", fo)
	_suena(d)

func _suena(d: float) -> void:
	var v: float = Data.aj["v_gen"] * Data.aj["v_amb"]
	if g.demo or v < 0.001:
		if rio.playing: rio.stop()
		if fue.playing: fue.stop()
		return
	_c -= d
	if _c <= 0.0:          # cuánta agua hay alrededor
		_c = 0.35; cerca_a = 0.0
		for i in 8:
			for r: float in [1.5, 4.0, 7.5]:
				if g.world.agua(g.pos + Vector2.from_angle(TAU * i / 8.0) * r): cerca_a = maxf(cerca_a, 1.0 - r / 10.0)
		var f := 9.0
		for c: Vector2 in g.lumbres(): f = minf(f, c.distance_to(g.pos))
		fue.set_meta("k", clampf(1.0 - f / 8.0, 0.0, 1.0))
	for q: Array in [[rio, cerca_a, -12.0], [fue, float(fue.get_meta("k", 0.0)), -13.0]]:
		var a: AudioStreamPlayer = q[0]
		a.volume_db = move_toward(a.volume_db, float(q[2]) + linear_to_db(maxf(0.0005, float(q[1]) * v)), d * 40.0)
		if a.volume_db > -45.0 and not a.playing: a.play()
		elif a.volume_db <= -50.0 and a.playing: a.stop()
	for q: Array in VOCES.get(g.zona, []):
		rel[q[0]] -= d
		if rel[q[0]] <= 0.0:
			rel[q[0]] = float(q[1]) * randf_range(0.6, 1.4)
			var n: int = {"grillo": 3, "pajaro": 10, "aullido": 2, "gemido": 2, "ogro": 2}.get(q[0], 0)
			if q[0] == "pajaro" and voz.playing: continue
			voz.stream = load("res://audio/s_%s%s.ogg" % [q[0], "_%d" % randi_range(1, n) if n > 0 else ""])
			voz.volume_db = float(q[2]) + linear_to_db(v); voz.pitch_scale = randf_range(0.92, 1.06) if q[0] in ["grillo", "pajaro"] else randf_range(0.7, 0.85)
			voz.play()
