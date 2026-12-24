extends RefCounted
## 1.8: lo que te pueden hacer. Maldición, golpe de calor, amnesia y convertirte en rana. La tisana los quita todos.
const M := {
	"maldita": ["Maldición", "Te curas la mitad y recibes un 10 % más", "c48aff", 8.0],
	"calor": ["Golpe de calor", "Aguante a la mitad. El agua lo quita", "ff9a4a", 9.0],
	"amnesia": ["Amnesia", "Has olvidado una de tus armas", "8fb8ff", 7.0],
	"rana": ["Rana", "No puedes atacar, pero corres y duele menos", "8df08a", 3.5]}
const DA := {"maldita": ["brujo", "jiangshi", "maldito", "husk", "huesos", "obispo"], "amnesia": ["espiritu", "gnoll_chaman", "limo_morado", "kelpie", "ceniza_mago", "arlequin"], "rana": ["gnomo", "sahagin_mago", "duende_rufian", "kappa"]}
const CALUROSAS := ["dunas", "quemada", "brasa"]
var g
var l := {}                 # mal -> segundos
var olvido := ""
var sol := 0.0              # calor acumulado, 0 a 1
var pausa := 0.0
var _r: MeshInstance3D

func _init(juego) -> void: g = juego
func hay(k: String) -> bool: return float(l.get(k, 0.0)) > 0.0

func toca(e) -> void:
	if e == null or pausa > 0.0 or g.modo in ["calma", "refugio"] or g.tt() < 90.0: return
	for k: String in DA:
		if e.id in DA[k] and randf() < (0.14 if k == "rana" else 0.24): pon(k); return

func pon(k: String) -> void:
	if g.acabado or hay(k): return
	if k == "amnesia":
		var a: Array = g.niveles.keys().filter(func(q): return Data.MEJORAS[q].has("arma"))
		if a.is_empty(): return
		olvido = a.pick_random()
	l[k] = float(M[k][3]); pausa = 14.0
	g.numero.emit(g.hero.position + Vector3(0, 2.5, 0), M[k][0], Color(M[k][2]))
	g.fx(0, g.pos, 1.8, 0.5, Color(M[k][2])); g.sfx.play("campana", 0.1); g.cuenta("males")
	if k == "rana": g.carga = -1.0; g.guardia = false

func quita() -> void:
	l.clear(); sol = 0.0; olvido = ""

func calla(id: String) -> bool: return hay("rana") or hay("amnesia") and id == olvido

func tick(d: float) -> void:
	pausa = maxf(0.0, pausa - d)
	for k: String in l.keys():
		l[k] -= d
		if l[k] <= 0.0: l.erase(k)
	if g.zona in CALUROSAS and not g.modo in ["calma", "refugio"]:
		var agua: bool = g.world.agua(g.pos) and g.zona == "dunas"
		sol = clampf(sol + d * (-0.6 if agua else 0.05 if g.corre else -0.045), 0.0, 1.0)
		if agua: l.erase("calor")
		if sol >= 1.0: sol = 0.0; pausa = 0.0; pon("calor")
	var ra := hay("rana")
	if ra and _r == null:
		_r = g._mi(Art.archivo("rana"), Art.mat(Art.SH_BODY)); g.add_child(_r)
	if _r != null:
		if _r.visible != ra: g.fx(0, g.pos, 1.4, 0.35, Color("8df08a"))
		_r.visible = ra
		if ra: _r.transform = Transform3D(Basis(Vector3.UP, atan2(-g.mira.x, -g.mira.y)).scaled(Vector3.ONE * 1.1), g.hero.position + Vector3(0, absf(sin(g.t * 9.0)) * 0.35 * minf(1.0, g.mover.length()), 0))
	g.hero.visible = not ra
