extends RefCounted
## 1.9: consejos cortos la primera vez que pasa cada cosa. Uno cada vez, y nunca repite.
const L := {
	"vida": ["Tisana", "Cura casi la mitad de tu vida y te quita los males. Tarda en volver", true],
	"agu": ["Aguante", "Correr, esquivar y cubrirte lo gastan. Para un momento y vuelve", true],
	"ful": ["Definitiva lista", "Ya puedes soltar lo mejor de tu clase", true],
	"cerca": ["Demasiadas encima", "Esquivar te hace intocable un instante: úsalo para salir", true],
	"vet": ["Veterana", "La que brilla lleva un atributo. Aguanta más y suelta un cofre", true],
	"jefe": ["Un jefe", "Lo rojo del suelo avisa de dónde va a pegar. Sal de ahí", true],
	"suceso": ["Algo pasa cerca", "Sigue la flecha si quieres premio. No es obligatorio", true],
	"evo": ["Arma al máximo", "Con su pareja de mejora se transforma en otra mejor", true],
	"agua": ["Agua", "Te frena y moja. En lo hondo se nada", true],
	"banda": ["Banda con escudos", "De frente paran casi todo. Rodéalas, y al chamán primero", false],
	"camp": ["Campamento dormido", "Tu primer golpe hace el doble si no te han visto", false],
	"mal": ["Te han hecho algo", "Mira abajo cuánto dura. La tisana lo quita", false],
	"encargo": ["Alguien te llama", "Acércate para aceptar. Tres seguidos dan cofre y equipo", false],
	"montura": ["Montura", "Te lleva más rápido y atropella. Vuelve al rato de bajar", true],
	"lava": ["Lava", "Quema por cada pisada. Las criaturas la rodean: aprovéchalo", false],
	"comp": ["No vas sola", "Tu compañero pelea a su manera. Si cae, se levanta en 18 segundos", false]}
var g
var _t := 6.0
var vis := []

func _init(juego) -> void:
	g = juego
	var d: Dictionary = g.datos
	if not d.get("cons") is Array:            # quien ya lleva muchas noches no necesita lo básico
		d["cons"] = L.keys().filter(func(k): return L[k][2]) if int(d["cont"].get("noches", 0)) > 12 else []
	vis = d["cons"]

func tick(d: float) -> void:
	_t -= d
	if _t > 0.0 or vis.size() >= L.size() or not Data.aj["consejos"] or g.acabado: return
	_t = 1.0
	for k: String in L:
		if k in vis or not _pasa(k): continue
		vis.append(k); _t = 14.0
		g.suceso.emit(L[k][0], L[k][1])
		return

func _pasa(k: String) -> bool:
	match k:
		"vida": return g.hp < g.mhp * 0.45 and g.tis_cd <= 0.0
		"agu": return g.agu < 12.0
		"ful": return g.ful >= 1.0
		"cerca": return g.cerca(g.pos, 2.4).size() >= 6
		"vet": return g.en.any(func(e): return e.esc > 1.3 and not e.b.has("menor") and not e.b.has("jefe") and e.p.distance_to(g.pos) < 9.0)
		"jefe": return g.jefe != null and g.jefe.hp > 0.0
		"suceso": return g.noc != null and not g.noc.s.is_empty() and not g.noc.s["k"] in ["encargo", "asalto"]
		"evo": return g.niveles.keys().any(func(q): return Data.MEJORAS[q].has("arma") and int(g.niveles[q]) >= int(Data.MEJORAS[q]["max"]))
		"agua": return g.world.agua(g.pos)
		"banda": return g.ban != null and g.ban.activa()
		"camp": return g.noc != null and g.noc.s.get("k", "") == "asalto"
		"encargo": return g.noc != null and g.noc.s.get("k", "") == "encargo"
		"mal": return g.mal != null and not g.mal.l.is_empty()
		"montura": return g.mon != null and g.mon.va
		"lava": return g.zona == "quemada" and g.t > 20.0 or g.zona == "brasa"
		"comp": return g.comp != null
	return false
