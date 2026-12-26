class_name Logros
extends RefCounted
## Contadores, logros por escalones, títulos, misiones diarias y semanales, contratos y retos por zona

## clave del contador -> [nombre, texto, escalones, título al completar]
const L := {
	"bajas": ["Cazador de noches", "Vence a %d criaturas", [100, 1000, 5000, 20000, 60000], "Azote de la noche"],
	"veteranas": ["Contra lo grande", "Vence a %d veteranas", [5, 25, 100, 400], "Domador de veteranas"],
	"gigantes": ["Tala de gigantes", "Vence a %d gigantes", [5, 40, 200, 800], "Tumbagigantes"],
	"rotos": ["Manos quietas", "Rompe %d objetos", [25, 200, 1000, 5000], "Rompelotodo"],
	"talados": ["Leña fresca", "Tira %d árboles o rocas", [10, 100, 500], "Tormenta en el bosque"],
	"legendarias": ["Cacería mayor", "Vence a %d bestias legendarias", [1, 5, 20, 60], "Sigue huellas"],
	"amuletos": ["Al cuello", "Consigue %d amuletos", [1, 4, 8, 12], "Coleccionista de reglas"],
	"atributos": ["Ni veloz ni blindada", "Vence a %d criaturas con atributo", [5, 40, 200, 800], "Contra todas"],
	"menores": ["Señores menores", "Vence a %d señores menores", [2, 15, 50, 150], "Sin rival"],
	"jefes": ["Coronas rotas", "Vence a %d jefes", [1, 10, 40, 120], "Rompecoronas"],
	"noches": ["Otra vez fuera", "Sal %d noches", [3, 20, 75, 200], "Incansable"],
	"alba": ["Ver amanecer", "Llega al alba %d veces", [1, 5, 20, 60], "Portador del alba"],
	"minutos": ["Vela larga", "Aguanta %d minutos en total", [30, 200, 800, 2500], "Vela eterna"],
	"cofres": ["Manos llenas", "Abre %d cofres", [5, 40, 150, 500], "Urraca mayor"],
	"frascos": ["Sorbo de suerte", "Recoge %d frascos", [5, 40, 150, 500], "Buen bebedor"],
	"ascuas": ["Recogebrasas", "Recoge %d ascuas", [200, 3000, 15000, 60000], "Corazón de brasa"],
	"niveles": ["Aprendizaje", "Sube %d niveles", [20, 200, 800, 2500], "Maestro de la llama"],
	"criticos": ["Donde más duele", "Da %d golpes críticos", [100, 2000, 12000, 50000], "Ojo certero"],
	"esquivas": ["Ni me rozaste", "Esquiva %d veces", [50, 500, 2500, 8000], "Hoja al viento"],
	"tisanas": ["Hora de la tisana", "Bebe %d tisanas", [10, 80, 300, 1000], "Tisanero"],
	"poderes": ["Con todas las fuerzas", "Usa %d golpes cargados", [20, 200, 1000, 4000], "Brazo cargado"],
	"definitivas": ["Que arda todo", "Usa %d definitivas", [5, 50, 250, 1000], "Fulgor vivo"],
	"artefactos": ["Trastos útiles", "Usa %d artefactos", [15, 150, 700, 2500], "Artificiero"],
	"equipo": ["Buen botín", "Encuentra %d piezas de equipo", [5, 50, 200, 700], "Coleccionista"],
	"del_alba": ["Color de amanecer", "Encuentra %d piezas del alba", [1, 5, 20, 60], "Vestido de alba"],
	"fundidas": ["A la fragua", "Funde %d piezas", [5, 50, 200, 600], "Fundidor"],
	"paradas": ["Justo a tiempo", "Para %d golpes en el momento justo", [5, 60, 300, 1200], "Muro de bronce"],
	"combos": ["Química", "Consigue %d combinaciones de estados", [10, 150, 800, 3000], "Alquimista"],
	"mascotas": ["Buena compañía", "Hazte amiga de %d criaturas", [1, 5, 10, 21], "Amiga de todas"],
	"cosecha": ["Manos de tierra", "Recoge %d materiales", [40, 400, 2000, 8000], "Recolectora"],
	"fabricados": ["Alquimia casera", "Fabrica %d consumibles", [3, 30, 150, 600], "Alquimista de campo"],
	"forjados": ["Al rojo vivo", "Forja %d veces", [2, 15, 60, 200], "Herrera"],
	"saltos": ["Con la capa abierta", "Salta %d veces", [30, 300, 1500, 5000], "Hoja de otoño"],
	"evos": ["Algo más", "Consigue %d evoluciones", [1, 10, 40, 120], "El que transforma"],
	"tocadas": ["Piel dura", "Recibe %d golpes", [50, 500, 2500, 10000], "Cicatrices"],
	"max_min": ["Aguante", "Aguanta %d minutos en una noche", [5, 10, 20, 30, 45], "Roca en la marea"],
	"max_bajas": ["Noche redonda", "Vence a %d criaturas en una noche", [200, 500, 1500, 3000, 6000], "Segador"],
	"max_niv": ["Llama alta", "Llega al nivel %d en una noche", [10, 20, 30, 40, 55], "Llama alta"],
	"osc_max": ["Más oscuro", "Llega al alba con oscuridad %d", [1, 3, 5, 7, 10], "Hijo de la oscuridad"],
	"sinfin": ["Sin mañana", "Aguanta %d minutos en la noche sin fin", [10, 18, 25, 40], "El que no duerme"],
	"viajes": ["De punta a punta", "Completa %d viajes", [1, 5, 20], "Caminante"],
	"asaltos": ["Uno tras otro", "Completa %d asaltos de jefes", [1, 5, 20], "Verdugo de señores"],
	"misiones": ["Encargos", "Cumple %d misiones", [3, 25, 100, 300], "De fiar"],
	"contratos": ["Letra pequeña", "Cumple %d contratos", [1, 10, 40, 120], "Palabra dada"],
	"retos": ["Marcas en el mapa", "Cumple %d retos de zona", [3, 10, 20, 30, 50], "Conocedor de las diez tierras"],
	"sucesos": ["La noche habla", "Resuelve %d sucesos", [3, 30, 150, 600], "Oído de la noche"],
	"roja": ["Bajo la luna roja", "Aguanta %d lunas rojas", [1, 8, 30, 100], "Luna de sangre"],
	"ruinas": ["Bajo la losa", "Vence %d ruinas", [1, 5, 20, 60], "Dueña de las llaves"],
	"tesoros": ["Cerraduras", "Abre %d cámaras del tesoro", [1, 5, 20, 60], "Ganzúa"],
	"capitulos": ["Cien noches", "Completa %d capítulos", [1, 3, 6, 10], "Quien soltó el sol"],
	"hondo": ["Hacia abajo", "Llega al piso %d de la mina", [5, 10, 25, 50], "Quien tocó fondo"],
	"pisos": ["Trampillas", "Baja %d pisos", [10, 60, 250, 1000], "Topo de farol"],
	"monturas": ["A lomos", "Doma %d monturas", [1, 4, 8, 11], "Jinete del alba"],
	"atropelladas": ["Paso, por favor", "Atropella a %d criaturas", [50, 500, 3000, 15000], "Sin frenos"],
	"crias": ["Nido lleno", "Cría %d mascotas", [1, 5, 15, 40], "Madre de colores"],
	"desafios": ["Misma noche para todos", "Cumple %d desafíos del día", [1, 7, 30, 100], "Puntual"],
	"senores": ["Audiencia", "Vence a %d señores del día", [1, 7, 30, 100], "Quien no se inclina"],
	"renacidas": ["Otra vez desde el principio", "Renace %d veces", [1, 3, 8], "Tres veces nacida"],
	"refugio": ["Un sitio al que volver", "Sube el Refugio a nivel %d", [2, 5, 8, 10], "Quien encendió el claro"],
	"expediciones": ["Buen viaje", "Recoge %d expediciones", [1, 10, 50, 200], "Capataz de caminos"],
	"aldeas": ["De farol en farol", "Enciende %d faroles de aldea", [2, 5, 9], "Quien conoce los caminos"],
	"av_enc": ["Buena mano", "Cobra %d encargos de tablón", [1, 10, 40, 150], "De confianza"],
	"av_senores": ["Diez silencios", "Vence a %d señores en la Aventura", [1, 5, 10], "Quien vio salir el sol"],
	"campamentos": ["Visita sorpresa", "Limpia %d campamentos", [1, 10, 40], "Pesadilla de tiendas"],
	"dominio": ["Mano hecha", "Llega a dominio %d con hacha, mazo o arco", [3, 6, 10], "Quien no suelta el arma"],
	"visitantes": ["Una por luna", "Vence a %d visitantes de temporada", [1, 6, 12], "Quien conoce las doce lunas"],
	"obra": ["Cubo a cubo", "Levanta una obra de %d cubos", [100, 1000, 5000], "Manos de cantera"],
	"duos": ["Mejor acompañada", "Juega %d noches a dos", [1, 5, 20], "Media llama"],
	"levantadas": ["Dame la mano", "Levanta a tu compañera %d veces", [1, 10, 50], "Quien no deja a nadie"],
	"cera_t": ["Colmena", "Gana %d de cera", [500, 5000, 25000, 100000], "Cerero mayor"]}
const ROM := ["I", "II", "III", "IV", "V"]

static var _todos: Array = []
## Lista plana: {id, n, d, k, meta, cera, chispas, titulo}
static func todos() -> Array:
	if not _todos.is_empty(): return _todos
	for k: String in L:
		var q: Array = L[k]
		for i in q[2].size():
			_todos.append({"id": "%s_%d" % [k, i], "n": "%s %s" % [q[0], ROM[i]], "d": sing(q[1] % q[2][i]), "k": k, "meta": q[2][i], "cera": [40, 90, 200, 450, 900][i], "chispas": [0, 1, 3, 6, 12][i], "titulo": q[3] if i == q[2].size() - 1 else ""})
	for c: String in Clases.ORDEN:
		var n: String = Clases.C[c]["n"]
		for q: Array in [["alba_", 1, "Llega al alba como %s", 150, 2], ["alba_", 5, "Llega al alba 5 veces como %s", 400, 5], ["bajas_", 5000, "Vence a 5000 criaturas como %s", 300, 4]]:
			_todos.append({"id": "%s%s_%d" % [q[0], c, q[1]], "n": "%s: %s" % [n, {1: "primer alba", 5: "oficio", 5000: "manos curtidas"}[q[1]]], "d": q[2] % n, "k": q[0] + c, "meta": q[1], "cera": q[3], "chispas": q[4], "titulo": "Gran %s" % n if q[1] == 5 else ""})
	for z: String in Zonas.todas():
		var n: String = Zonas.Z[z]["n"]
		for m: int in [1, 5]:
			_todos.append({"id": "alba_%s_%d" % [z, m], "n": "%s: %s" % [n, "amanecer" if m == 1 else "como en casa"], "d": "Llega al alba %s en %s" % ["una vez" if m == 1 else "5 veces", n], "k": "alba_" + z, "meta": m, "cera": 120 * m, "chispas": m, "titulo": "Guarda de %s" % n if m == 5 else ""})
	return _todos

static func suma(d: Dictionary, k: String, n := 1) -> void: d["cont"][k] = int(d["cont"].get(k, 0)) + n
static func maximo(d: Dictionary, k: String, n: int) -> void: d["cont"][k] = maxi(int(d["cont"].get(k, 0)), n)

static func premio(d: Dictionary, cera: int, chispas: int) -> void:
	d["cera"] = int(d["cera"]) + cera
	d["chispas"] = int(d["chispas"]) + chispas

const Cobro := preload("res://scripts/cobro.gd")
## Marca lo que se acaba de cumplir y lo deja por cobrar. Devuelve avisos [título, texto]
static func revisa(d: Dictionary) -> Array:
	var out := []
	var c: Dictionary = d["cont"]
	for q: Dictionary in todos():
		if not d["logros"].has(q["id"]) and int(c.get(q["k"], 0)) >= int(q["meta"]):
			d["logros"][q["id"]] = 1
			Cobro.apunta(d, q["id"], q["cera"], q["chispas"], q["titulo"])
			out.append(["Logro: " + q["n"], "Por cobrar: " + _pago(q["cera"], q["chispas"]) + (", título nuevo" if q["titulo"] != "" else "")])
	renueva(d)
	for g: String in ["dia", "sem"]:
		for m: Dictionary in d["mis"][g]:
			if not m["ok"] and int(c.get(m["k"], 0)) - int(m["ini"]) >= int(m["meta"]):
				m["ok"] = true
				Cobro.apunta(d, "mis_%s_%d_%s" % [g, d["mis"]["n_" + g], m["k"]], m["cera"], m["chispas"]); suma(d, "misiones")
				out.append(["Misión cumplida", "%s. Por cobrar: %s" % [texto(m), _pago(m["cera"], m["chispas"])]])
	return out

static func _pago(cera: int, ch: int) -> String: return "+%d de cera%s" % [cera, sing(" y %d chispas" % ch) if ch > 0 else ""]
static func texto(m: Dictionary) -> String: return sing(MIS[m["k"]][0] % int(m["meta"]))
## "1 jefes" → "1 jefe"
static func sing(t: String) -> String:
	var p := t.split(" ")
	for i in p.size() - 1:
		if p[i] == "1":
			if p[i + 1] == "veces": p[i] = "una"; p[i + 1] = "vez"
			elif p[i + 1].ends_with("ciones"): p[i + 1] = p[i + 1].trim_suffix("ciones") + "ción"
			else: p[i + 1] = p[i + 1].trim_suffix("s")
	return " ".join(p)

# ---------- Misiones ----------
## contador -> [texto, meta diaria, meta semanal]
const MIS := {"bajas": ["Vence a %d criaturas", 600, 6000], "jefes": ["Vence a %d jefes", 1, 8], "veteranas": ["Vence a %d veteranas", 4, 30], "gigantes": ["Vence a %d gigantes", 3, 25],
	"cofres": ["Abre %d cofres", 4, 30], "niveles": ["Sube %d niveles", 25, 200], "criticos": ["Da %d críticos", 150, 1500], "esquivas": ["Esquiva %d veces", 40, 300], "poderes": ["Usa %d golpes cargados", 25, 180],
	"definitivas": ["Usa %d definitivas", 5, 40], "artefactos": ["Usa %d artefactos", 12, 90], "minutos": ["Aguanta %d minutos", 15, 100], "equipo": ["Encuentra %d piezas", 4, 30], "fundidas": ["Funde %d piezas", 3, 20],
	"ascuas": ["Recoge %d ascuas", 500, 5000], "menores": ["Vence a %d señores menores", 2, 12], "paradas": ["Para %d golpes justo a tiempo", 10, 80], "cosecha": ["Recoge %d materiales", 30, 220], "combos": ["Consigue %d combinaciones", 25, 200], "evos": ["Consigue %d evoluciones", 1, 6]}

static func hoy() -> int:
	return int((Time.get_unix_time_from_system() + float(Time.get_time_zone_from_system()["bias"]) * 60.0) / 86400.0)

static func renueva(d: Dictionary) -> void:
	var h := hoy()
	var s := (h + 3) / 7
	for q: Array in [["dia", h, 1], ["sem", s, 2]]:
		if int(d["mis"].get("n_" + q[0], -1)) == q[1]: continue
		d["mis"]["n_" + q[0]] = q[1]
		var r := RandomNumberGenerator.new()
		r.seed = hash("%s%d" % [q[0], q[1]])
		var ks: Array = MIS.keys()
		var l := []
		while l.size() < 3:
			var k: String = ks[r.randi() % ks.size()]
			ks.erase(k)
			l.append({"k": k, "meta": MIS[k][q[2]], "ini": int(d["cont"].get(k, 0)), "ok": false, "cera": 90 if q[2] == 1 else 450, "chispas": 1 if q[2] == 1 else 6})
		d["mis"][q[0]] = l

# ---------- Contratos ----------
const CON := {
	"seco": ["Garganta seca", "Sin tisana.", 160, 2], "manos": ["Manos vacías", "Sin artefactos.", 140, 2], "fragil": ["Vidrio fino", "Con la mitad de vida.", 220, 3], "cerca": ["Brazo dormido", "Sin golpe cargado.", 160, 2],
	"prisa": ["Tienen prisa", "Las criaturas corren un 20 % más.", 180, 3], "apagado": ["Farol flojo", "Sin definitiva.", 140, 2], "duras": ["Costra gorda", "Las criaturas tienen un 40 % más de vida.", 200, 3], "quieto": ["Botas de plomo", "Sin esquivar.", 200, 3],
	"bestia": ["Rastro de bestia", "Vence a la bestia legendaria.", 260, 4]}
const CON_MIN := 8        # minutos que hay que aguantar

static func contratos_hoy() -> Array:
	var r := RandomNumberGenerator.new()
	r.seed = hash("con%d" % hoy())
	var ks: Array = CON.keys().filter(func(k): return k != "bestia")
	var l := []
	for i in 2: l.append(ks.pop_at(r.randi() % ks.size()))
	l.append("bestia")            # la cacería está siempre
	return l

# ---------- Retos por zona ----------
const RETOS := [["min8", "Aguanta 15 minutos"], ["jefe3", "Vence al tercer jefe"], ["b1200", "2.500 bajas en una noche"], ["seco", "Llega al alba sin tisana"], ["osc3", "Llega al alba en Difícil"]]

# ---------- Oscuridad: cada nivel añade su regla a las anteriores ----------
const OSC := ["", "Las criaturas tienen un 20 % más de vida.", "Pegan un 15 % más fuerte.", "Salen tres veces más veteranas.", "Se mueven un 10 % más rápido.", "La tisana tarda un 40 % más.",
	"Avisan menos antes de golpear.", "Los jefes tienen un 40 % más de vida.", "Subir de nivel cuesta un 15 % más.", "La zona se revuelve mucho más seguido.", "Cada jefe trae a su sombra y dos ataques nuevos."]
const MODOS := {"noche": ["Noche", "30 minutos y tres jefes hasta el alba."], "sinfin": ["Noche sin fin", "Sin alba: aguanta todo lo que puedas."], "jefes": ["Asalto de jefes", "Seis señores seguidos y casi nadie más."],
	"ruina": ["Ruinas", "Siete salas con trampas, una llave y un jefe que no sale en otra parte."], "mina": ["Mina Honda", "Cincuenta pisos. Cada piso da una mejora; cada cinco, guardián y elevador."], "viaje": ["Viaje", "Las zonas que tengas abiertas, seguidas, con un jefe en cada una."], "final": ["El Taller de Vidrio", "El último combate, en tres formas. Se abre al terminar la historia."], "calma": ["Paseo tranquilo", "Sin jefes y sin morir. Da poca cera."]}
