class_name Game
extends Node3D
## La partida: héroe, criaturas (un MultiMesh por especie), armas, ascuas y jefes

signal subir_nivel
signal fin(gano: bool)
signal aviso(t: String)
signal botin(it: Dictionary)
signal suceso(titulo: String, texto: String)
signal numero(pos: Vector3, txt: String, col: Color)

class E:
	var id: String
	var p: Vector2
	var hp: float
	var mhp: float
	var vel: float
	var dmg: float
	var r: float
	var ph := 0.0
	var y := 0.0; var yt := 0.0   # altura del terreno
	var fl := 0.0
	var rot := 0.0
	var kb := Vector2.ZERO
	var cd := 0.0
	var est := 0
	var t := 0.0
	var dir := Vector2.ZERO
	var esc := 1.0
	var halo := 0.0
	var luc := 0.0
	var xp := 1
	var fuera := false
	var titulo := ""
	var b := {}
	var ult := ""
	var p0 := Vector2.ZERO     # sitio fijo (muñecos)
	var n := 0
	var qui := 0              # a por quién va (cooperativo)
	var sub := 0.0
	var at := 0.0             # gesto de ataque
	var marca: MeshInstance3D
	var lento := 0.0
	var va := Vector2.ZERO    # velocidad real, con inercia
	var cam := 0.0            # fuerza del paso, 0 a 1
	var g := 0.0              # gesto: 0-1 aviso, 1-2 golpe, 2-3 recuperación
	var lad := 0.0            # se ladea al girar
	var atu := 0.0            # aturdida
	var ven := [0.0, 0.0]     # veneno: daño por segundo, tiempo
	var que := [0.0, 0.0]     # quemadura
	var dot := 0.0
	var san := [0.0, 0.0]     # sangrado
	var fri := [0.0, 0.0]     # hielo: carga (1 = congelada), tiempo
	var rai := 0.0            # raíces
	var mar := 0.0            # marcada
	var moj := 0.0            # mojada
	var fase := 0             # de los jefes: 0, 1 y 2
	var atr := []             # atributos de veterana
	var prisa := 0.0          # tótems: corre más, aguanta más
	var prot := 0.0
	var cupo := 1e12          # daño que aún puede recibir este segundo (jefes)

const Marcha := preload("res://scripts/marcha.gd")
var caidos: Array = []     # criaturas que caen: {id, p, rot, esc, ph, t, dur, eje, r, vuela}
const Dific := preload("res://scripts/dificultad.gd")
const Peligros := preload("res://scripts/peligros.gd")
const TOPE := 320
var pel
var empuje := Vector2.ZERO
var frenada := 0.0
var menor: E
var menor_i := 0
var pie := 0.0
var zona := "bosque"
var z := {}
var fichas := {}          # criatura -> datos
var topes := {}
var cnts := {}
var voz_t := 0.0
var vencidos := 0
var world: World
var sfx: Sfx
var datos := {}
var taller := {}
var eq := {}
var w := {}               # base del arma puesta
var red := 0.0
var acd := [0.0, 0.0, 0.0]
var amax := [1.0, 1.0, 1.0]
var bombas: Array = []    # {n, p, t, d}
var zonas: Array = []     # {n, f, p, t, d, c}
var escudo := 0.0
var escudo_d := 0.0
var disco_e: MeshInstance3D
var drop_cd := 20.0
var hp_eq := 0.0
var cam: Camera3D
var sol: DirectionalLight3D
var env: Environment
var luz: OmniLight3D
var luz_h: OmniLight3D
const Heroe := preload("res://scripts/heroe.gd")
var hero: Heroe
var mat_h: ShaderMaterial
var hp := 100.0
var mhp := 100.0
var pos := Vector2.ZERO
var mover := Vector2.ZERO
var mira := Vector2(0, -1)
var hfl := 0.0
var inv := 0.0
var esq := 0.0
var esq_cd := 0.0
var esq_dir := Vector2.ZERO
var tis_cd := 0.0
var tis_max := 30.0
var ful := 0.0
var t := 0.0
var niv := 1
var xp := 0
var bajas := 0
var acabado := false
var niveles := {}          # mejora -> nivel
var pend := 0
var cds := {}
var en: Array[E] = []
var grid := {}
var mms := {}
var mms_l := {}           # versión simple, para multitudes
var fog_x := 0.0
var base_y := 0.0          # altura del terreno bajo la heroína
var trepa := 0.0
var giro_c := 0.0          # giro de la cámara (isométrica y al hombro)
var nieb := 0.0
var rojo := 0.0
var tri := {}             # triángulos de cada modelo completo
var r_det := 9.0          # radio con modelo completo; se ajusta solo al presupuesto
const PRESU := 240000
var orbes: Array = []      # [pos, valor, vel, tipo]
var mm_orbe: MultiMesh
var mm_proy: MultiMesh
var mm_esp: MultiMesh
var proys: Array = []      # {p, v, d, vida, bus, pasa, hit}
var espor: Array = []      # {p, v, d, vida}
var extras: Array = []     # cofres y frascos [nodo, pos, tipo]
var fxs: Array = []        # [nodo, mat, t, dur]
var halo: MeshInstance3D
var spawn := 0.0
var jefe_i := 0
var jefe: E
var sac := 0.0
var par := 0
var demo := false
# --- clase, modo y reglas ---
var cl := "vigia"
var bo := {}               # bonos sumados: clase + mejoras
var modo := "noche"
var causa := ""
var dolor := {}             # quién te ha herido, y cuánto
var osc := 0
var con := ""              # contrato aceptado
var dur := Data.DURACION
var etapa := 0             # viaje
var rutas: Array = []
var previo := {}           # lo que se conserva al pasar de zona
var t_ant := 0.0           # segundos de zonas anteriores
var pcd := 0.0             # golpe cargado
var pmax := 6.0
var carga := -1.0          # -1 = no está cargando
var ult_t := 0.0           # definitiva en marcha
var ult_c := 0.0
var ult_n := 0
var oculto := 0.0
var rastro := Vector2.ZERO # donde creen que estás
var suelos: Array = []     # fuego, luz y pinchos: {p, r, t, d, c, cada, n, ef}
var expl: Array = []       # estallidos en espera
var asalto := 0
var asalto_c := 3.0
var sf_jefe := 1860.0
var rev := 0.0
var sin_tis := true
const Bestias := preload("res://scripts/bestias.gd")
var plato := {}            # lo que comiste en el Refugio
const Encantos := preload("res://scripts/encantos.gd")
var quieta := 0.0          # segundos sin hacer nada
var agu := 100.0           # aguante
var agu_t := 0.0
var corre := false         # mantener esquivar
var guardia := false
var g_t := 9.0             # tiempo desde que se levantó la guardia
var rota := 0.0            # guardia rota
var contra := 0.0          # ventana del contragolpe
var alto := 0.0            # altura del salto
var vy := 0.0
var planea := false
var paso_c := 0            # cadena de golpes
var paso_t := 0.0
var regue := Vector2.ZERO
var mm_fle: MultiMesh
var mm_fue: MultiMesh
var mm_hie: MultiMesh
const TP := {"hielo": "x_a_projectile_icicle_bolt", "veneno": "x_a_projectile_poison_ball", "luz": "x_a_projectile_nature_bolt", "asta": "x_a_projectile_adlet_spear", "bola_h": "x_a_projectile_ice_bomb", "hoja": "x_a_projectile_leaf"}
var mm_tp := {}
signal logro(titulo: String, texto: String)
signal siguiente
# --- 1.4: noche a medias, mejoras a la carta y daño por fuente ---
const Pausada := preload("res://scripts/pausada.gd")
const Cifras := preload("res://scripts/cifras.gd")
const Reto := preload("res://scripts/reto.gd")
var ret := Reto.new(self)
var _en_eco := false
const Obst := preload("res://scripts/obstaculos.gd")
var obs: Node3D
const Auto := preload("res://scripts/auto.gd")
var au := Auto.new(self)
var vuelve := {}           # noche guardada que hay que poner al empezar
var eligiendo := false     # hay una mejora sin elegir en pantalla
var barajas := 2
var saltos := 2
var destierros := 1
var vetadas := []
var hecho := {}            # fuente -> daño
var fte := ""              # de dónde viene el daño que se está haciendo
var golpes := 0
var criticos := 0
func _apunta(k: String, x: float) -> void: hecho[k] = float(hecho.get(k, 0.0)) + x

func bono(k: String) -> float: return float(bo.get(k, 0.0))
func cuenta(k: String, n := 1) -> void:
	if not demo: Logros.suma(datos, k, n)

func _bonos() -> void:
	bo = Clases.C[cl]["b"].duplicate()
	for id: String in niveles:
		var m: Dictionary = Data.MEJORAS[id]
		if m.has("b"):
			for k: String in m["b"]: bo[k] = float(bo.get(k, 0.0)) + float(m["b"][k]) * niveles[id]
	Items.Arsenal.suma(eq, bo)
	if prest.has("mio"): Talentos.suma(prest if prest.has("maes") else datos, cl, bo)
	if prest.is_empty():
		Talentos.suma(datos, cl, bo)
		Mascotas.suma(datos, bo)
		Largo.suma(datos, cl, bo)
		Temporada.suma(datos, bo)
		Aldea.suma(datos, bo, deseo)
	if noc != null: noc.suma(bo)
	ret.suma(bo)
	for k: String in plato: bo[k] = float(bo.get(k, 0.0)) + float(plato[k])
	maes = Talentos.nivel(datos, cl)[0] if prest.is_empty() else 0
	cl2 = Largo.seg(datos, cl) if prest.is_empty() else ""
	pmax = (tec.espera() if tec.c != "" else float(Clases.C[cl]["pod"][2])) * maxf(0.4, 1.0 - bono("poder_cd"))
	var v := (100.0 + 10.0 * int(taller.get("vida", 0)) + hp_eq + 20.0 * lv("abrigo") + bono("hp")) * (0.5 if con == "fragil" else 1.0) * ret.vida()
	if v > mhp and t > 0.0: hp += v - mhp
	mhp = v
	hp = mhp if t <= 0.0 else minf(hp, mhp)

## Tiempo que manda en la dificultad
func tt() -> float:
	if av != null: return av.dureza()
	return noche_t() * 0.45 if modo == "calma" else 130.0 + 75.0 * rui.hechas() + t * 0.35 if modo == "ruina" and rui != null else 50.0 + 17.0 * piso if modo == "mina" else 220.0 + 160.0 * (rui.hechas() if rui != null else 0) if modo == "final" else t + 105.0 * etapa if modo == "viaje" else 200.0 + 90.0 * asalto if modo == "jefes" else noche_t()

## La noche dura el doble que antes, pero la dureza no: sube rápido al principio y luego se reparte
func noche_t() -> float: return 1700.0 * t / Data.DURACION

func _ready() -> void:
	tis_max = 30.0 - 3.0 * int(taller.get("tisana", 0))
	niveles["farol"] = 1
	mat_h = Art.mat(Art.SH_BODY)
	hero = Heroe.new()
	hero.scale = Vector3.ONE * 1.18
	add_child(hero)
	if modo == "viaje" and not demo:
		dur = 200.0
	elif modo in ["sinfin", "jefes", "ruina", "mina", "refugio", "final", "aventura"]: dur = 1e9
	if esp == "diario": dur = 720.0
	if osc >= 5: tis_max *= 1.4
	if not demo: ret.empieza()
	equipar()
	env.ambient_light_color = Color(Zonas.Z[zona]["amb"])
	luz = OmniLight3D.new()
	luz.light_color = Color(Data.pj(datos)["asp"]["llama"]).lerp(Color("ffb866"), 0.35)
	luz.light_energy = 3.2
	luz.omni_range = 13.0
	luz.omni_attenuation = 1.1
	luz.light_cull_mask = 0xFFFFFFFD
	add_child(luz)
	luz_h = luz.duplicate()
	luz_h.light_cull_mask = 2
	luz_h.light_energy = 1.0
	luz_h.position.y = 2.4
	luz_h.position.z = 1.2
	hero.add_child(luz_h)
	z = Zonas.Z[zona].duplicate(); z["esp"] = Zonas.sorteo(zona)
	if modo in ["noche", "sinfin", "jefes"] and not demo:            # cada dificultad, con su luz
		var di: int = Dific.de(osc)
		if di >= 2: for q: String in ["cielo", "amb", "luz"]: z[q] = Color(z[q]).lerp(Color("2a2050" if di == 2 else "8a1a20"), {"cielo": 0.35, "amb": 0.22, "luz": 0.2}[q]).to_html(false)
	if modo == "refugio": z["esp"] = {"andar": ["muneco"], "rapido": ["muneco"]}; z["cielo"] = "e8a878"; z["amb"] = "c8b8c0"; z["luz"] = "ffe0b8"
	if modo == "ruina" and not demo:
		z = z.duplicate()
		var qr: Array = Ruinas.R[zona]
		z["jefe"] = qr[1]; z["jefes"] = [qr[2], qr[2], qr[2]]
	for pap: String in z["esp"]:
		for id: String in z["esp"][pap]: if not fichas.has(id): fichas[id] = Zonas.ficha(id, pap)
	if modo in ["noche", "sinfin"] and not demo:
		for qi: String in [Reto.LEY[zona][0], Reto.ETERNA]:
			if not fichas.has(qi): fichas[qi] = Zonas.ficha(qi, "duro")
	if modo == "final":
		z["cielo"] = "141a30"; z["amb"] = "8a90c0"; z["jefe"] = "verdugo"; z["jefes"] = ["", "", ""]
		for qf: Array in Final.FORMA: fichas[qf[0]] = Zonas.ficha(qf[0], "jefe")
		fichas["fenix"]["vuelo"] = true
	for q: Array in Peligros.MENORES[zona]:
		if not fichas.has(q[0]): fichas[q[0]] = Zonas.ficha(q[0], "salta")
		if "picado" in q[3]: fichas[q[0]]["vuelo"] = true
	fichas[z["jefe"]] = Zonas.ficha(z["jefe"], "jefe")
	fichas[z["jefe"]]["ataques"] = Final.FORMA[0][3] if modo == "final" else Peligros.ATAQUES[z["jefe"]] if Peligros.ATAQUES.has(z["jefe"]) else Ruinas.R[zona][3]
	if z["jefe"] in ["dragon", "guiverno_nube"]: fichas[z["jefe"]]["vuelo"] = true
	var tri_b: Dictionary = Bandas.de(zona) if modo in ["noche", "sinfin", "viaje"] and not demo else {}
	for qb: String in tri_b: if not fichas.has(qb): fichas[qb] = Zonas.ficha(qb, tri_b[qb])
	if not demo:
		var de_v: Dictionary = Vivo.de(datos, zona)
		for qv: String in de_v: if not fichas.has(qv): fichas[qv] = Zonas.ficha(qv, de_v[qv])
	for id: String in fichas: _prepara(id)
	ef = Efectos.new(self)
	cie = Cielo.new(self); add_child(cie)
	if not demo: masc = Mascotas.new(self); mon = Monturas.new(self)
	mm_orbe = _mm(Art.prop("ascua"), Art.mat(Art.SH_BODY), 400, false)
	mm_proy = _mm(Art.prop("proy"), Art.mat(Art.SH_BODY), 160, false)
	mm_fle = _mm(Art.archivo("x_a_projectile_simple_arrow"), Art.mat(Art.SH_BODY), 90, false)
	mm_fue = _mm(Art.archivo("x_a_projectile_fire_bolt_0"), Art.mat(Art.SH_BODY), 60, false)
	var cub := BoxMesh.new()
	var mh := StandardMaterial3D.new()
	mh.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mh.albedo_color = Color(0.62, 0.86, 1.0, 0.45)
	mh.emission_enabled = true; mh.emission = Color(0.3, 0.55, 0.8)
	mm_hie = _mm(cub, mh, 60, false)
	for q: String in TP: mm_tp[q] = _mm(Art.archivo(TP[q]), Art.mat(Art.SH_BODY), 60, false)
	mm_esp = _mm(Art.prop("espora"), Art.mat(Art.SH_BODY), 160, false)
	env.fog_depth_begin = 19.0
	env.fog_depth_end = 40.0
	if not demo:
		con_b = Consumo.new(self)
		noc = Noche.new(self) if not modo in ["ruina", "mina", "refugio", "final"] else null
		ban = Bandas.new(self)
		tem = Temporada.new(self)
		viv = Vivo.new(self); mal = Males.new(self); cons = preload("res://scripts/consejos.gd").new(self)
		if modo != "refugio" and prest.is_empty() and datos.get("ref") is Dictionary:
			if vuelve.is_empty() and previo.is_empty(): deseo = str(datos["ref"].get("deseo", ""))
			comp = Companero.crea(self, str(datos["ref"].get("comp", "")))
		_bonos()
		pel = Peligros.new()
		pel.g = self
		add_child(pel)
		obs = Obst.new(); obs.g = self; add_child(obs)
		sfx.ambiente(zona)
	if modo in ["ruina", "mina", "refugio", "final"] and not demo:
		pel.tipo = ""; pel.nube.emitting = false; pel.nube.visible = false
		masc.salvaje = {"fin": true}
		rui = Ruinas.new() if modo == "ruina" else Refugio.new() if modo == "refugio" else Final.new() if modo == "final" else Minas.new(); rui.g = self
		world.rui = rui
		add_child(rui)
	var ra: int = Largo.rango(datos) if not demo else 0
	if ra > 0:
		var au_r := _disco(2, Color(Color(Largo.RANGOS[ra][2]), 0.55), 0.62 + 0.05 * ra); au_r.position.y = 0.06; hero.add_child(au_r)
	if not demo and modo != "refugio": gui = preload("res://scripts/guia.gd").new(); gui.g = self; add_child(gui)
	halo = _disco(2, Color("ffb050"), 1.0)
	halo.visible = false
	add_child(halo)
	if not duo_pj.is_empty() and not demo and modo in ["noche", "sinfin", "jefes", "calma"] and esp == "": duo = Duo.new(self, duo_pj, duo_red != null); duo.red = duo_red
	if modo == "aventura" and not demo: av = Aventura.new(); av.g = self; world.av_n = av; add_child(av)
	if not previo.is_empty():
		for k: String in ["niveles", "niv", "pend", "xp", "bajas", "ful", "etapa", "rutas", "t_ant", "sin_tis", "vencidos", "barajas", "saltos", "destierros", "vetadas", "hecho", "golpes", "criticos", "deseo"]: if previo.has(k): set(k, previo[k])
		t = 0.01                       # ya empezada: no cura al entrar
		equipar()
		hp = minf(mhp, float(previo["hp"]) + mhp * 0.35)
	if not vuelve.is_empty(): Pausada.pon(self, vuelve)
	elif not previo.is_empty() or demo: pass
	else:
		cuenta("noches")
		if modo == "jefes": pend = 6 if esp == "" else 14
		if esp == "duelo": niv += 12
		if esp == "diario" and noc != null: noc.pon_tiempo(Largo.desafio(dia_n)["tiempo"]); noc.cam_t = 1e9
		if modo == "final": pend = 20; niv += 14
		if modo == "mina": pend = mini(18, (piso - 1) / 2); niv += (piso - 1) * 2 / 3

## Malla, lotes y tope de una especie. La invasión las carga a mitad de noche
func _prepara(id: String) -> void:
	var me := Art.creature(id) if id in ["bufido", "vejiga"] else Art.archivo(id)
	fichas[id]["zan"] = Marcha.paso_real(id, float(fichas[id]["vel"])) if Marcha.real(id) else Marcha.zancada(me)
	fichas[id]["lado"] = float(Marcha.de(id).get("lado", 0.0)) > 0.0
	tri[id] = me.get_faces().size() / 3
	topes[id] = 3 if fichas[id].has("jefe") else clampi(int(330000.0 / maxf(1.0, tri[id])), 8, TOPE)
	mms[id] = _mm(me, Art.mat(Art.SH_BODY, Marcha.de(id)), topes[id], true)
	if not demo and FileAccess.file_exists("res://modelos/l_%s.malla.res.bin" % id):
		mms_l[id] = _mm(Art.archivo("l_" + id), Art.mat(Art.SH_BODY, Marcha.de(id)), topes[id], true)

func carga_especie(id: String, papel: String) -> void:
	if fichas.has(id): return
	fichas[id] = Zonas.ficha(id, papel); _prepara(id)

## Aplica lo que llevas puesto (al empezar y al cambiarlo en la pausa)
func equipar() -> void:
	var pj: Dictionary = Data.pj(datos) if prest.is_empty() else prest
	eq = datos["equipo"] if prest.is_empty() else prest["equipo"]
	cl = pj["clase"]
	w = Items.BASES[eq["arma"]["b"]]
	var ar: Dictionary = eq["armadura"]
	hp_eq = Items.BASES[ar["b"]]["hp"] * Items.mult(ar)
	_bonos()
	red = Items.red(ar) + 0.04 * Items.enc_total(eq, "guardia")
	hero.fam = Items.fam(eq["arma"])
	var a: Dictionary = pj["asp"]
	if a["armadura"]:                 # enseñar la armadura puesta en vez de la ropa elegida
		a = a.duplicate(true)
		a["tintes"] = {}
		var q: Array = {"capa": ["leather_plate", "adventurer"], "cota": ["mail_steel", "mail_steel"], "tunica": ["cloth_moonweave", "cloth_moonweave"]}[ar["b"]]
		if ar.has("s"): q = [Items.Arsenal.CONJ[ar["s"]]["ropa"], q[1]]      # el conjunto se ve
		for h: String in ["pecho", "pantalon", "botas", "guantes", "hombreras", "espalda"]:
			a["ropa"][h] = q[0] if q[0] in Pjs.LISTA[h] else q[1]
	a = a.duplicate()
	if a.get("farol", "") == "": a["farol"] = Clases.LUZ[cl][0]
	if a.get("ala", "") == "": a["ala"] = Clases.LUZ[cl][1]
	hero.scale = Vector3.ONE * 1.18 * float(a["alto"])
	hero.base = eq["arma"]["b"]
	hero.postura = Heroe.Golpes.ARMA.get(hero.base, ["pose_sword1"])[0]
	hero.tira = "" if eq.get("arco") == null else "ballesta" if "ballesta" in eq["arco"]["b"] else "arco"
	hero.con_escudo = cl == "guardian"; hero.esc_r = 1 if int(eq["arma"]["r"]) > 1 else 0
	hero.poder_c = Heroe.Golpes.PODER.get(cl, "")
	tec.pon(); _bonos()
	hero.brilla = Items.color(eq["arma"]) if int(eq["arma"]["r"]) > 0 else Color("fff0c8")
	var ma: String = Items.malla(eq["arma"])
	if cl == "escarcha" and hero.base == "baston" and not eq["arma"].has("u"): ma = "x_a_staff_%s_frostwood" % ["brand", "longpole", "grandstaff", "ornate"][int(eq["arma"]["r"])]
	hero.vestir(a, Art.archivo(ma), Art.archivo(Items.malla(eq["arco"] if eq.get("arco") != null else {"b": "arco_corto", "r": 0})), mat_h)
	Encantos.pon(hero.arma, eq["arma"]); Encantos.pon(hero.arco, eq.get("arco"))
	var ha: Array = Encantos.halo(eq["arma"])
	if not ha.is_empty() and int(Data.aj["halo"]) > 0: hero.brilla = ha[0]
	if luz != null: luz.light_color = Color(a["llama"]).lerp(Color("ffb866"), 0.35)
	for i in 3:
		var x = eq.get("art%d" % (i + 1))
		amax[i] = 1.0 if x == null else Items.BASES[x["b"]]["cdr"] * (1.0 - float(Items.BASES[ar["b"]].get("art", 0.0)))

func enc(ran: String, id: String) -> int:
	return Items.nivel_enc(eq[ran], id) if eq.get(ran) != null else 0

func _mi(m: Mesh, mt: Material) -> MeshInstance3D:
	var i := MeshInstance3D.new()
	i.mesh = m
	i.material_override = mt
	return i

func _mm(m: Mesh, mt: Material, n: int, custom: bool) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = custom
	mm.mesh = m
	mm.instance_count = n
	mm.visible_instance_count = 0
	var i := MultiMeshInstance3D.new()
	i.multimesh = mm
	i.material_override = mt
	i.custom_aabb = AABB(Vector3(-1e5, -10, -1e5), Vector3(2e5, 40, 2e5))
	if not custom:
		i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(i)
	return mm

static var _plano: PlaneMesh
func _disco(modo: int, col: Color, rad: float) -> MeshInstance3D:
	if _plano == null:
		_plano = PlaneMesh.new()
		_plano.size = Vector2(2, 2)
	var i := _mi(_plano, Art.mat(Art.SH_FX, {"tint": col, "modo": modo}))
	i.scale = Vector3(rad, 1, rad)
	i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return i

func fx(modo: int, p: Vector2, rad: float, dur: float, col: Color, rot := 0.0, y := 0.12) -> MeshInstance3D:
	if reg != null: reg.apunta(["f", modo, p, rad, dur, col, rot, y])
	var i := _disco(modo, col, rad)
	i.position = Vector3(p.x, y + world.ras(p) + randf() * 0.03, p.y)
	i.rotation.y = rot
	add_child(i)
	fxs.append([i, i.material_override, 0.0, dur])
	return i

# ---------- Valores ----------
func lv(id: String) -> int: return int(niveles.get(id, 0))
func m_dmg() -> float: return ret.dano() * tec.dano() * (1.4 if cuerno > 0.0 else 1.0) * (1.3 if con_b != null and con_b.furia > 0.0 else 1.0) * {"lenador": 0.74, "farolero": 0.84, "campanera": 0.88, "vigia": 0.94, "boticaria": 0.82, "raizal": 0.82, "ballestero": 0.5, "lancera": 1.1}.get(cl, 1.0) * (1.0 + bono("furia") * (1.0 - hp / mhp)) * (1.0 + 0.12 * lv("aceite")) * (1.0 + 0.04 * lv("s_fuerza")) * (1.0 + 0.05 * int(taller.get("dano", 0)))
func m_area() -> float: return 1.0 + 0.12 * lv("cristal")
func m_cd() -> float: return pow(0.92, lv("mecha"))
func m_vel() -> float: return 5.0 * (1.3 if mal != null and mal.hay("rana") else 1.0) * (mon.vel() if mon != null else 1.0) * (0.55 if carga >= 0.0 else minf(0.85, 0.4 * (1.0 + 0.2 * enc("armadura", "sigilo"))) if guardia else 0.5 if rota > 0.0 else 1.45 if corre and agu > 0.0 else 1.35 if planea else 1.5 if viento > 0.0 else 1.3 if con_b != null and con_b.paso_v > 0.0 else 1.65 if ult_t > 0.0 and cl == "lancera" else 1.2 if ult_t > 0.0 and cl == "lenador" else 1.0) * (1.0 + bono("vel") + 0.07 * lv("botas") + 0.03 * int(taller.get("vel", 0)) + float(Items.BASES[eq["armadura"]["b"]].get("vel", 0.0)))
func iman() -> float: return 0.9 if ret.amu == "sordo" else 2.4 * (1.0 + 0.35 * lv("iman"))
func xp_sig() -> int: return int((1 + niv * 4 + int(niv * niv * 0.42)) * (1.15 if osc >= 8 else 1.0) * (3.2 if av != null else 1.0))

# ---------- Bucle ----------
func _process(d: float) -> void:
	if cli != null: cli.dibuja(d); return
	_paso(d)
	if reg != null and duo != null: reg.tick(d)

func _paso(d: float) -> void:
	if acabado:
		_dibujar(d)
		return
	d = minf(d, 0.05)
	t += d
	par += 1
	fte = "entorno"
	if duo != null:
		duo.reparte(d)
		if duo.en_pie(0): _heroe(d); _aparecer(d)
		else: duo._tirada(d); _aparecer(d)
		_criaturas(d)
		duo.cambia(); _criaturas(d); duo.cambia()
		if duo.en_pie(0): _armas(d); _artefactos(d); _clase(d)
		duo.paso(d)
	else:
		_heroe(d)
		_aparecer(d)
		_criaturas(d)
		_armas(d)
		_artefactos(d)
		_clase(d)
	_proyectiles(d)
	fte = "entorno"
	pel.paso(d)
	pel.efectos(d)
	obs.paso(d)
	_recoger(d)
	_dibujar(d)
	if not demo: ret.tick(d); au.tick(d)
	if pend > 0 and not acabado:
		pend -= 1
		if au.activo("au_mej"): au.elige()
		else: subir_nivel.emit()
	elif duo != null and int(duo.B["pend"]) > 0 and not acabado: duo.elige()
	rev -= d
	if rev <= 0.0:
		rev = 2.0
		Logros.maximo(datos, "max_bajas", bajas); Logros.maximo(datos, "max_niv", niv); Logros.maximo(datos, "max_min", int((t + t_ant) / 60.0))
		_logros()
	if cap >= 0 and not cap_ok:
		_cap_t -= d
		if _cap_t <= 0.0:
			_cap_t = 0.5
			if Historia.lleva(self) >= 1.0:
				cap_ok = true; _cap_t = 3.0
				aviso.emit("Capítulo cumplido"); sfx.play("nivel")
	elif cap_ok and modo != "ruina":
		_cap_t -= d; inv = 1.0
		if _cap_t <= 0.0 and not acabado: _acabar(true)
	if t >= dur and (jefe == null or jefe.hp <= 0.0):
		if modo == "viaje" and etapa < rutas.size() - 1:
			acabado = true
			siguiente.emit()
		else: _acabar(true)

func _logros() -> void:
	for q: Array in Logros.revisa(datos) + Temporada.revisa(datos): logro.emit(q[0], q[1])

func _acabar(g: bool) -> void:
	if not g and con_b != null and con_b.revive(): return
	if duo != null and not g and duo.cae(): return
	if av != null: if not g: av.despierta()
	if av != null: return
	acabado = true
	if not g and viv != null: viv.guarda_eco()
	carga = -1.0
	hero.carga = -1.0
	fin.emit(g)

func _heroe(d: float) -> void:
	inv = maxf(0, inv - d); esq_cd = maxf(0, esq_cd - d); tis_cd = maxf(0, tis_cd - d); hfl = maxf(0, hfl - d * 5)
	if hp < mhp:
		hp = minf(mhp, hp + 0.5 * lv("raicilla") * d)
	g_t += d; contra = maxf(0.0, contra - d); rota = maxf(0.0, rota - d); paso_t = maxf(0.0, paso_t - d)
	agu_t -= d
	cuerno = maxf(0.0, cuerno - d); viento = maxf(0.0, viento - d)
	if corre and (agu <= 0.0 or mover.length() < 0.15 or guardia): corre = false
	if corre and alto <= 0.0: _gasta(15.0 * d)
	if planea: _gasta(13.0 * d * (1.0 - 0.12 * enc("armadura", "pluma")))
	if agu_t <= 0.0: agu = minf(100.0, agu + (10.0 if guardia else 24.0) * (0.5 if mal != null and mal.hay("calor") else 1.0) * d)
	if guardia and (carga >= 0.0 or esq > 0.0 or rota > 0.0): guardia = false
	if alto > 0.0 or vy > 0.0:
		if planea and agu <= 0.0: planea = false
		vy = maxf(vy - 4.0 * d, -1.3) if planea and vy <= 0.0 else vy - 22.0 * d
		alto = maxf(0.0, alto + vy * d)
		if alto <= 0.0:
			alto = 0.0; vy = 0.0; planea = false
			sfx.play("tierra", 0.1); fx(0, pos, 1.3, 0.25, Color("d8c8a0"))
	var rod: bool = mon != null and not mon.rodeo.is_empty()
	var mt: bool = mon != null and mon.va
	if rod: carga = -1.0; guardia = false; corre = false
	if mt: corre = false; guardia = false
	var v := (Vector2.ZERO if rod else mover.limit_length(1.0)) * m_vel() * (1.12 if world.hielo(pos) and alto <= 0.0 else 1.0)
	if esq > 0.0:
		esq -= d
		v = esq_dir * 15.0
	elif mover.length() > 0.15:
		mira = mover.normalized()
	frenada = maxf(0.0, frenada - d)
	if esq <= 0.0 and alto <= 0.3: v *= pel.freno() * (0.5 if frenada > 0.0 else 1.0) * (1.0 if not world.agua(pos) or mt and (mon.rasgo("nada") or mon.rasgo("vuela")) else minf(0.98, 0.6 + 0.072 * enc("armadura", "zancada")))
	empuje = empuje.lerp(Vector2.ZERO, minf(1, d * 5))
	var vue: bool = mt and mon.rasgo("vuela")
	var np: Vector2 = pos + (v + empuje + pel.viento) * d
	if not vue: np = world.push_out(np, 0.4); np = obs.fuera(np, 0.35)
	if world.mapa != null: np = world.mapa.dentro(np); world.mapa.paso(d)
	var y0: float = maxf(0.0, world.y(pos)); var y1: float = maxf(0.0, world.y(np))
	if not vue and not (mt and mon.rasgo("trepa")) and y1 > y0 + alto + 0.35:                       # un escalón: se salta, o se sube empujando un momento
		trepa += d
		if trepa > 0.18 * (y1 - y0) + 0.06 and v.length() > 1.0: trepa = 0.0; alto = 0.0; vy = 0.0; sfx.play("tierra", 0.2)
		else:
			var ax := Vector2(np.x, pos.y); var ay := Vector2(pos.x, np.y)
			np = ax if world.y(ax) <= y0 + alto + 0.35 else ay if world.y(ay) <= y0 + alto + 0.35 else pos
	else: trepa = maxf(0.0, trepa - d * 2.0)
	y1 = maxf(0.0, world.y(np))
	if alto > 0.0 or y1 < y0 - 0.3: alto = maxf(0.0, y0 + alto - y1)
	pos = np
	nado = world.mapa == null and world.agua(pos) and world.y(pos) < -0.7 and alto <= 0.0 and not mt
	base_y = move_toward(base_y, -0.95 if nado else maxf(-0.5, world.y(pos)), d * (4.0 if nado else 9.0)) if alto <= 0.0 else maxf(-0.5, world.y(pos))
	if nado:
		if corre: corre = false
		e_agua -= d * v.length()
		if e_agua <= 0.0: e_agua = 2.2; sfx.play("agua", 0.1); fx(0, pos, 1.2, 0.5, Color("bfe8ff"))
	hero.nada = nado; hero.escala = trepa > 0.0 and alto <= 0.0 and v.length() > 0.5
	pie += v.length() * d
	if pie > 1.45 and esq <= 0.0 and alto <= 0.0 and not nado:
		pie = 0.0
		sfx.play("agua" if pel.hay_charco(pos) or world.agua(pos) else {"cumbre": "nieve", "galerias": "piedra", "castillo": "piedra", "templo": "piedra", "guarida": "piedra", "capilla": "piedra", "brasa": "piedra", "nido": "tierra", "quemada": "piedra", "fondo": "agua"}.get(zona, "tierra"), 0.1)
	mat_h.set_shader_parameter("flash", hfl)
	var si: float = mon.silla() if mon != null else 0.0
	hero.montada = si > 0.0
	hero.position = Vector3(pos.x, base_y + alto + si, pos.y)
	hero.aire = alto; hero.sube = vy; hero.planea = planea; hero.guardia = guardia; hero.rota = rota > 0.0
	hero.rueda = clampf(esq / 0.32, 0.0, 1.0)
	quieta = 0.0 if v.length() > 0.2 or hfl > 0.0 or hero.clip != "" or guardia or acabado or carga >= 0.0 else quieta + d
	if quieta > 3.0 and not mt and alto <= 0.0 and mas_cerca(pos, 9.0) == null: hero.hace = "acaricia" if masc != null and masc.id != "" and masc.p.distance_to(pos) < 2.6 else "sienta" if quieta > 9.0 else ""
	else: hero.hace = ""
	hero.paso(d, v.length() if esq <= 0.0 else 0.0, atan2(-mira.x, -mira.y))
	luz.position = hero.position + Vector3(0, 2.4, 0)
	luz.light_energy = 3.0 + 0.25 * sin(t * 9.0) + 0.15 * sin(t * 23.0)

func esquivar() -> void:
	if cli != null: cli.boton("esquiva"); return
	if esq_cd > 0.0 or acabado or alto > 0.0:
		return
	if agu < 15.0:
		return
	if con == "quieto": return
	carga = -1.0
	cuenta("esquivas")
	if bono("esq_dmg") > 0.0: fte = "esquiva"; _suelo(pos, 1.7, 2.6, bono("esq_dmg") * m_dmg(), "quema" if cl != "cazadora" else "", Color("ffc067") if cl != "cazadora" else Color("9adf7a"))
	_gasta(30.0); guardia = false
	esq = 0.32; esq_cd = 0.75 * maxf(0.4, 1.0 - bono("esq_cd")) * maxf(0.5, 1.0 - 0.12 * enc("armadura", "raudo")); inv = maxf(inv, 0.42)
	esq_dir = mover.normalized() if mover.length() > 0.15 else mira
	sfx.play("esquiva"); ef.voltereta(pos)

func _gasta(x: float) -> void:
	if viento > 0.0: return
	agu = maxf(0.0, agu - x); agu_t = 0.7

## Salto; en el aire abre o cierra la capa
func saltar() -> void:
	if cli != null: cli.boton("salto"); return
	if acabado or esq > 0.0 or mon != null and not mon.rodeo.is_empty(): return
	if alto > 0.0:
		planea = not planea and agu > 5.0
		if planea: sfx.play("esquiva"); vy = minf(vy, 1.0)
		return
	if agu < 12.0: return
	_gasta(14.0); cuenta("saltos")
	guardia = false
	vy = 7.6; alto = 0.01
	sfx.play("esquiva", 0.1)

func _par() -> float: return 0.42 if cl == "guardian" else 0.28
func cubrir(si: bool) -> void:
	if cli != null: cli.boton("guardia", si); return
	if si and not guardia and rota <= 0.0 and alto <= 0.0 and esq <= 0.0 and not acabado and agu > 3.0:
		guardia = true; g_t = 0.0; corre = false; carga = -1.0
	elif not si: guardia = false

func tisana() -> void:
	if cli != null: cli.boton("tisana"); return
	if tis_cd > 0.0 or acabado or hp >= mhp or con == "seco" or ret.amu == "arena":
		return
	cuenta("tisanas"); sin_tis = false
	tis_cd = tis_max
	if mal != null: mal.quita()
	curar(mhp * 0.45)
	hero.bebe = 0.0
	sfx.play("tisana"); ef.cura(pos)
	fx(0, pos, 2.0, 0.6, Color("ff7f92"))

func curar(x: float) -> void:
	if acabado: return
	if mal != null and mal.hay("maldita"): x *= 0.5
	hp = minf(mhp, hp + x)
	numero.emit(hero.position + Vector3(0, 2.2, 0), "+%d" % int(x), Color("8df08a"))

## Definitiva: cada clase tiene la suya
func fulgor() -> void:
	if cli != null: cli.boton("fulgor"); return
	if ful < 1.0 or acabado or con == "apagado":
		return
	ful = 0.0; fte = "ulti"
	if not _en_eco: ret.eco()
	cuenta("definitivas"); ef.ulti(cl)
	sfx.ulti(cl)
	sac = 0.7
	espor.clear()
	aviso.emit(Clases.C[cl]["ult"][0])
	var x := (55.0 + 5.0 * niv) * m_dmg()
	var ex := bono("ulti_t") + (2.0 if maes >= 15 else 0.0)      # maestría 15: definitiva mayor
	if maes >= 15: x *= 1.35
	ult_c = 0.0; ult_n = 0
	obs.golpea(pos, 7.0, x); obs.tala(pos, 4.5, mira)
	for i in 2: fx(0, pos, 11.0 - i * 2.5, 0.8 + i * 0.15, Color(Color(Clases.C[cl]["col"]), 0.42))
	match cl:
		"vigia":
			_suelo(pos, 5.5, 7.0 + ex, x * 0.24, "luz", Color("ffd38a"))
			for e in cerca(pos, 8.0): herir(e, x * 0.8, (e.p - pos).normalized() * 9.0)
		"lenador": ult_t = 5.0 + ex
		"cazadora": ult_t = 6.0 + ex
		"farolero":
			ult_t = 8.0 + ex
			for e in cerca(pos, 11.0): _quema(e, x * 0.25, 4.0); herir(e, x * 0.7, (e.p - pos).normalized() * 9.0)
		"sombra":
			ult_t = 5.0 + ex; oculto = ult_t; rastro = pos
			for e in cerca(pos, 5.0): herir(e, x, Vector2.ZERO)
		"campanera": ult_t = 2.4
		_: ofi.definitiva(x, ex)
	ful = 0.0

func fulgor_eco() -> void:
	_en_eco = true; fulgor(); _en_eco = false

# ---------- Golpe cargado ----------
func poder_ini() -> void:
	if cli != null: cli.boton("poder"); return
	if pcd > 0.0 or acabado or carga >= 0.0 or esq > 0.0 or con == "cerca": return
	guardia = false
	carga = 0.0

func poder_fin() -> void:
	if cli != null: cli.boton("poder", false); return
	if carga < 0.0 or acabado: return
	var k := 0.6 + 0.9 * minf(1.0, carga)       # más carga, más fuerza
	carga = -1.0; fte = "poder"
	pcd = pmax
	cuenta("poderes")
	var ob := mas_cerca(pos, 9.0)
	var dir := (ob.p - pos).normalized() if ob != null else mira
	mira = dir
	var x := (22.0 + 3.0 * niv) * Items.mult(eq["arma"]) * m_dmg() * (1.0 + bono("dmg_arma")) * k
	cargado = true
	if tec.c != "":
		sac = maxf(sac, 0.1 + 0.1 * k)
		if Tecnicas.T[tec.c][2] != "arco": obs.golpea(pos, 4.2, x, dir, -0.1); obs.tala(pos + dir * 1.8, 1.7, dir)
		tec.lanza(x, dir); return
	hero.lanza_clip(Heroe.Golpes.PODER.get(cl, "poderoso1"), dir, 0.8, cl in ["cazadora", "ballestero"], 0.85)
	sac = maxf(sac, 0.15 + 0.15 * k)
	ef.poder.call_deferred(cl, dir)
	obs.golpea(pos, 4.2, x, dir, -0.1); obs.tala(pos + dir * 1.8, 1.7, dir)
	match cl:
		"vigia":
			sfx.play("tajo")
			fx(1, pos, 5.6, 0.35, Color("ffe0a0"), atan2(-dir.x, -dir.y), 0.8)
			for e in cerca(pos, 5.4):
				if (e.p - pos).normalized().dot(dir) > 0.1: _toque(e, x, dir * 7.0, "arma")
		"lenador":
			sfx.play("tajo"); sfx.play("pisoton")
			fx(0, pos, 4.4, 0.35, Color("c8f0a0"), 0.0, 0.7)
			var n := 0
			for e in cerca(pos, 4.2): _toque(e, x, (e.p - pos).normalized() * 9.0, "arma"); n += 1
			if n > 0: curar(minf(mhp * 0.05, 0.8 * n))
		"cazadora":
			sfx.play("disparo")
			for i in 7:
				proys.append({"f": fte, "p": pos, "v": dir.rotated((i - 3) * 0.14) * 21.0, "d": x * 0.55, "vida": 0.8, "bus": null, "pasa": 6, "hit": {}, "arco": true, "car": true})
			esq = 0.2; esq_dir = -dir; inv = maxf(inv, 0.35)
		"farolero":
			sfx.play("fulgor")
			proys.append({"f": fte, "p": pos, "v": dir * 13.0, "d": x * 1.1, "vida": 0.75, "bus": null, "pasa": 0, "hit": {}, "bola": 3.4 * (1.0 + bono("rad")), "fuego": x * 0.18, "g": 2.0, "fue": true, "ar": true})
		"sombra":
			sfx.play("esquiva")
			var ini := pos
			pos = world.push_out(pos + dir * 5.5, 0.4)
			inv = maxf(inv, 0.5)
			for i in 4: fx(0, ini.lerp(pos, i / 3.0), 1.4, 0.35, Color("b48cff"))
			for e in en.duplicate():
				if e.hp > 0.0 and Geometry2D.get_closest_point_to_segment(e.p, ini, pos).distance_to(e.p) < 1.6 + e.r:
					_toque(e, x * 0.9, Vector2.ZERO, "arma")
					_envenena(e, 8.0 + 1.5 * niv, 4.0)
		"campanera":
			sfx.play("campana"); sfx.play("pisoton")
			fx(0, pos, 5.2, 0.5, Color("ffe08a"))
			for e in cerca(pos, 4.9): _aturde(e, 1.6); _toque(e, x, (e.p - pos).normalized() * 14.0, "arma")
		_: ofi.cargado(x, dir)

# ---------- Estados y suelos ----------
const Mascotas := preload("res://scripts/mascotas.gd")
var masc: RefCounted
const Monturas := preload("res://scripts/monturas.gd")
var mon: RefCounted
const Consumo := preload("res://scripts/consumo.gd")
var con_b: RefCounted
const Noche := preload("res://scripts/noche.gd")
const Vivo := preload("res://scripts/vivo.gd")
const Bandas := preload("res://scripts/bandas.gd")
var noc: RefCounted
var ban
var viv
const Largo := preload("res://scripts/largo.gd")
const Males := preload("res://scripts/males.gd")
var mal
const Duo := preload("res://scripts/duo.gd")
var duo                    # cooperativo de dos
var duo_pj := {}
var duo_red = null
var gui                    # halo de guía
const Tecnicas := preload("res://scripts/tecnicas.gd")
var tec := Tecnicas.new(self)
const Temporada := preload("res://scripts/temporada.gd")
var tem
var reg = null             # manda la partida por la red
var cli = null             # solo la dibuja: la lleva otra persona
const Aventura := preload("res://scripts/aventura.gd")
var av                     # modo Aventura
var av_vuelta := false     # sala a la que se entró desde la Aventura
const Companero := preload("res://scripts/companero.gd")
const Aldea := preload("res://scripts/aldea.gd")
var comp                   # compañero a sueldo
var cons
var deseo := ""
var cl2 := ""              # segunda clase
var esp := ""              # "diario" o "duelo"
var dia_n := 0
var prest := {}            # personaje prestado del desafío
var nado := false            # en agua honda
var e_agua := 0.0
const Cielo := preload("res://scripts/cielo.gd")
var cie: Node3D
## Fuegos que suenan cerca: braseros, fogatas y suelo que arde
func lumbres() -> Array:
	var l := []
	if pel != null and pel.tipo in ["frio", "aire"]: for k in pel.celdas: l.append(pel.celdas[k]["p"])
	for s: Dictionary in suelos: if s["ef"] in ["fuego", "quema", "brasa"]: l.append(s["p"])
	return l
const Ruinas := preload("res://scripts/ruinas.gd")
const Refugio := preload("res://scripts/refugio.gd")
const Final := preload("res://scripts/final.gd")
const Historia := preload("res://scripts/historia.gd")
var rui: Node3D
const Minas := preload("res://scripts/minas.gd")
var piso := 1
var cap := -1              # capítulo en marcha
var cap_ok := false
var _cap_t := 0.0
const Talentos := preload("res://scripts/talentos.gd")
const Oficios := preload("res://scripts/oficios.gd")
var ofi := Oficios.new(self)
var hez = preload("res://scripts/hechizos.gd").new(self)
var maes := 0
var cuerno := 0.0         # artefactos con duración
var viento := 0.0
var roble := 0
var oculto_crit := false   # esta flecha siempre es crítica
var cargado := false       # el golpe en curso es el cargado
func _congela(e: E, x: float) -> void:
	if e.fri[0] >= 1.0: return
	e.fri = [e.fri[0] + x * (3.0 if e.moj > 0.0 else 1.0) * (0.35 if e.b.has("jefe") or e.b.has("menor") else 1.0) * Bestias.factor(e.id, "hielo"), 3.0]
	if e.moj > 0.0 and not e.b.has("jefe") and not e.b.has("menor"): e.fri[0] = 1.0
	e.lento = maxf(e.lento, 1.2)
	if e.fri[0] >= 1.0:
		if e.moj > 0.0: cuenta("combos")
		e.fri = [1.0, 2.2]; e.moj = 0.0
		_aturde(e, 2.2)
func _rompe(e: E, x: float) -> void:
	e.fri = [0.0, 0.0]; e.atu = 0.0
	cuenta("combos")
	sfx.play("estallido", 0.08); fx(0, e.p, 2.8, 0.35, Color("9fd8ff")); ef.estallido(e.p, 2.4, "hielo")
	numero.emit(Vector3(e.p.x, e.y + 2.0 * e.esc, e.p.y), "¡Rompe!", Color("9fd8ff"))
	for o in cerca(e.p, 2.5):
		if o != e: herir(o, x * 0.8, (o.p - e.p).normalized() * 6.0, "hielo"); _congela(o, 0.25)
	herir(e, x * 1.5, Vector2.ZERO, "hielo")
func _rayo(e: E, x: float) -> void:
	var moja: bool = e.moj > 0.0
	if moja: cuenta("combos"); numero.emit(Vector3(e.p.x, e.y + 2.0 * e.esc, e.p.y), "¡Descarga!", Color("fff27a"))
	var k := 0
	for o in cerca(e.p, 6.0 if moja else 3.5):
		if o != e and k < (6 if moja else 3):
			k += 1
			fx(0, o.p, 0.9, 0.25, Color("fff27a"), 0.0, 0.6)
			herir(o, x, Vector2.ZERO, "rayo")
			if moja: _aturde(o, 0.5)
func _aturde(e: E, s: float) -> void:
	if e.b.has("jefe") or e.b.has("menor"): s *= 0.3
	if e.est == 6 or e.est == 2: return
	e.atu = maxf(e.atu, s)
	if e.est >= 10: e.est = 0; e.g = 0.0
func _envenena(e: E, dps: float, s: float) -> void: e.ven = [maxf(e.ven[0], dps), maxf(e.ven[1], s)]
func _quema(e: E, dps: float, s: float) -> void:
	if e.moj > 0.0: e.moj = 0.0; return           # apaga el fuego y se seca
	e.que = [maxf(e.que[0], dps), maxf(e.que[1], s)]
	if e.ven[1] > 0.4 and e.hp > 0.0 and expl.size() < 10:      # veneno + fuego
		cuenta("combos")
		expl.append([e.p, 2.4, e.ven[0] * e.ven[1] * 1.6 + 8.0])
		e.ven = [0.0, 0.0]
		numero.emit(Vector3(e.p.x, e.y + 2.0 * e.esc, e.p.y), "¡Estalla!", Color("c8f070"))
func _sangra(e: E, dps: float, s: float) -> void: e.san = [maxf(e.san[0], dps), maxf(e.san[1], s)]

func _dot(e: E, x: float, col: Color, ti := "") -> void:
	if e.hp <= 0.0 or e.est == 6 and e.b.has("ataques"): return
	x = ret.filtra(e, x * Bestias.factor(e.id, ti), ti)
	if x <= 0.0: return
	_apunta({"fuego": "fuego", "veneno": "veneno"}.get(ti, "sangre"), minf(x, e.hp))
	e.hp -= x
	numero.emit(Vector3(e.p.x, e.y + 1.2 * e.esc, e.p.y), str(maxi(1, int(x))), col)
	if e.hp <= 0.0: _muere(e)

func _suelo(p: Vector2, r: float, seg: float, x: float, ef: String, col: Color) -> void:
	var n := _disco(2, col, r)
	n.position = Vector3(p.x, 0.08 + world.ras(p), p.y)
	add_child(n)
	if ef.begins_with("cepo"):
		var c := _mi(Art.archivo("x_a_projectile_adlet_trap"), Art.mat(Art.SH_BODY))
		c.scale = Vector3.ONE * 2.6 / n.scale; c.position.y = 0.72 / n.scale.y
		n.add_child(c)
	suelos.append({"p": p, "r": r, "t": seg, "d": x, "c": 0.0, "n": n, "ef": ef, "f": fte})

func _estalla(p: Vector2, r: float, x: float, arma := false, tipo_e := "") -> void:
	sfx.play("estallido", 0.08)
	fx(0, p, r * 1.15, 0.35, Color("ff9a50") if tipo_e == "" else {"hielo": Color("9fd8ff"), "veneno": Color("a8e070"), "luz": Color("ffe8b0")}[tipo_e], 0.0, 0.5)
	ef.estallido(p, r, tipo_e)
	obs.golpea(p, r, x)
	for e in cerca(p, r):
		if arma: _toque(e, x, (e.p - p).normalized() * 4.0, "arma")
		else: herir(e, x, (e.p - p).normalized() * 5.0, "fuego")

## Lo propio de la clase en cada paso
func _clase(d: float) -> void:
	pcd = maxf(0.0, pcd - d)
	oculto = maxf(0.0, oculto - d)
	mat_h.set_shader_parameter("velo", 1.0 if oculto > 0.0 else 0.0)
	if carga >= 0.0:
		carga += d / 0.8
		if carga > 2.0: poder_fin()
	hero.carga = carga
	for q: Dictionary in suelos:
		q["t"] -= d; q["c"] -= d
		if q.has("cura") and not acabado and q["p"].distance_to(pos) < q["r"]: hp = minf(mhp, hp + q["cura"] * d)
		if q["ef"] == "luz" and q["p"].distance_to(pos) < q["r"]: hp = minf(mhp, hp + mhp * 0.015 * d)
		if q["c"] <= 0.0:
			q["c"] = 0.5; fte = q["f"]
			for e in cerca(q["p"], q["r"]):
				if q["ef"].begins_with("flor"): e.lento = maxf(e.lento, 0.8)
				if q["ef"] == "luz": e.lento = maxf(e.lento, 0.8)
				if q["ef"].begins_with("zarza"):
					_sangra(e, q["d"] * 0.25, 1.5)
					if q["ef"] == "zarza_c" and not acabado: hp = minf(mhp, hp + 0.05)
				if q["ef"] == "humo": _envenena(e, q["d"] * 0.9, 2.0); e.lento = maxf(e.lento, 0.7)
				if q["ef"].begins_with("cepo"):
					e.rai = 1.8; q["t"] = 0.0
					sfx.play("golpe", 0.05)
					if q["ef"] == "cepo_e":
						expl.append([q["p"], 2.6, q["d"] * 0.7, fte])
						for o in cerca(q["p"], 2.6): o.mar = 4.0
				if q["ef"] == "quema": _quema(e, q["d"] * 0.4, 1.5)
				herir(e, q["d"], Vector2.ZERO, {"quema": "fuego", "humo": "veneno", "luz": "luz"}.get(q["ef"], "punta"))
				if q["t"] <= 0.0: break
		if q["t"] <= 0.0: q["n"].queue_free()
	suelos = suelos.filter(func(q): return q["t"] > 0.0)
	for q: Array in brotes:
		q[1] += d
		q[0].position.y = -1.6 * (1.0 - smoothstep(0.0, 0.14, q[1])) - 2.0 * smoothstep(q[2], q[2] + 0.35, q[1])
		if q[1] > q[2] + 0.4: q[0].queue_free()
	brotes = brotes.filter(func(q): return q[1] <= q[2] + 0.4)
	cargado = false
	tec.tick(d)
	fte = "torres"; ofi.paso(d)
	fte = "bolsa"
	var ll: bool = duo == null or duo.yo() == (0 if duo.en_pie(0) else 1)       # lo que es de la noche pasa una vez, no una por cada una
	if ll and con_b != null and not acabado: con_b.tick(d)
	fte = "arma"
	if not pegas.is_empty(): _pegas(d)
	fte = "mascota"
	if masc != null: masc.tick(d)
	fte = "montura"
	if mon != null: mon.tick(d)
	if ef != null: ef.tick(d, ll)
	fte = "entorno"
	if ll and noc != null and not acabado: noc.tick(d)
	if ll and ban != null and not acabado: ban.tick(d)
	if ll and tem != null and not acabado: tem.tick(d)
	if ll and viv != null and not acabado: viv.tick(d)
	if mal != null: mal.tick(d)
	if comp != null: comp.tick(d)
	if av != null: av.tick(d)
	if ll and cons != null and modo != "refugio": cons.tick(d)
	if ll and not demo and modo != "calma" and float(datos.get("largo", {}).get("desc", 0.0)) > 0.0:
		datos["largo"]["desc"] = float(datos["largo"]["desc"]) - d
		if datos["largo"]["desc"] <= 0.0: datos["largo"]["desc"] = 0.0; _bonos()
	var pe := expl
	expl = []
	for q: Array in pe.slice(0, 6): fte = q[3] if q.size() > 3 else "estalla"; _estalla(q[0], q[1], q[2])
	fte = "ulti"
	if ult_t <= 0.0: return
	ult_t -= d; ult_c -= d
	if ult_c > 0.0: return
	var x := (55.0 + 5.0 * niv) * m_dmg()
	match cl:
		"lenador":
			ult_c = 0.3
			if hero.clip != "torbellino2" or hero.cx > 2.0: hero.lanza_clip("torbellino2", mira, 0.55, false, 0.7)
			sfx.play("tajo", 0.1)
			fx(0, pos, 3.9, 0.28, Color("c8f0a0"), 0.0, 0.7)
			for e in cerca(pos, 3.7): _toque(e, x * 0.3, (e.p - pos).normalized() * 3.0, "arma")
		"cazadora":
			ult_c = 0.11
			var l := cerca(pos, 10.0)
			if l.is_empty(): return
			var o: E = l.pick_random()
			var p := o.p + Vector2(randf_range(-0.6, 0.6), randf_range(-0.6, 0.6))
			fx(0, p, 1.5, 0.3, Color("8fe6ff"))
			if ult_n % 3 == 0: sfx.play("disparo")
			ult_n += 1
			for e in cerca(p, 1.4): herir(e, x * 0.42, Vector2.ZERO)
		"farolero":
			ult_c = 0.55
			if ult_n < 3:
				ult_n += 1
				var r := 4.0 + 3.0 * ult_n
				sfx.play("estallido"); fx(0, pos, r, 0.6, Color("ff7a4a"))
				for e in cerca(pos, r): herir(e, x * 0.5, (e.p - pos).normalized() * 7.0)
		"campanera":
			ult_c = 0.8
			sfx.play("campana"); sac = 0.5
			fx(0, pos, 13.0, 0.8, Color("ffe08a"))
			for e in cerca(pos, 12.5): _aturde(e, 2.0); herir(e, x * 0.75, (e.p - pos).normalized() * 8.0)
		_: ofi.definitiva_paso(x)

## Daño del frío: no da invulnerabilidad ni mata del todo de golpe
func helada(x: float) -> void:
	if acabado: return
	if modo == "calma": x = minf(x, hp - 1.0)
	hp -= x
	numero.emit(hero.position + Vector3(0, 2.2, 0), "-%d" % maxi(1, int(x)), Color("9fd0ff"))
	if hp <= 0.0:
		hp = 0.0
		_acabar(false)

## Daño del suelo (pisotones, brasas, olas): saltando no te alcanza
func dano_suelo(x: float) -> void:
	if alto < 0.5: dano(x)

func dano(x: float, de: E = null) -> void:
	if inv <= 0.0 and oculto <= 0.0 and not acabado and x > 0.0:
		if roble > 0:
			roble -= 1; inv = maxf(inv, 0.5)
			sfx.play("golpe"); fx(0, pos, 1.8, 0.3, Color("c89a5a"))
			numero.emit(hero.position + Vector3(0, 2.2, 0), "Roble %d" % roble, Color("e0b070"))
			return
		if randf() < minf(0.4, bono("evita")):
			inv = maxf(inv, 0.4)
			numero.emit(hero.position + Vector3(0, 2.2, 0), "Esquivado", Color("cfd6e2"))
			return
	if guardia and inv <= 0.0 and oculto <= 0.0 and not acabado:
		if g_t < _par():                     # justo a tiempo: nada de daño y contragolpe
			inv = maxf(inv, 0.35); contra = 2.0
			agu = minf(100.0, agu + 22.0)
			cuenta("paradas")
			sfx.play("campana", 0.1); fx(0, pos, 2.6, 0.3, Color("fff2c0"), 0.0, 0.8)
			numero.emit(hero.position + Vector3(0, 2.3, 0), "¡Parada!", Color("fff2c0"))
			for e in cerca(pos, 2.6): _aturde(e, 1.3); e.kb += (e.p - pos).normalized() * 6.0
			if de != null: _aturde(de, 1.6)
			return
		_gasta((9.0 + x * 0.55) * (0.5 if cl == "guardian" else 1.0) * (1.0 - 0.1 * enc("armadura", "irrompible")))
		x *= 0.25
		sfx.play("golpe", 0.05)
		if agu <= 0.0:
			guardia = false; rota = 1.3
			numero.emit(hero.position + Vector3(0, 2.3, 0), "Guardia rota", Color("ff9a6a"))
	if inv > 0.0 or acabado or oculto > 0.0:
		return
	if mon != null and mon.va: mon.recibe(x * (1.0 - minf(0.7, red + bono("red")))); return
	if con_b != null and con_b.piel > 0.0: x *= 0.7
	if de == null: x *= 1.0 - 0.08 * enc("armadura", "aislante")
	x *= 1.0 - minf(0.7, red + bono("red") + (0.3 if ult_t > 0.0 and cl == "lenador" else 0.0))
	x *= tec.recibe()
	if tec.tenaz > 0.0 and de != null: herir(de, 20.0 + 4.0 * niv + x, (de.p - pos).normalized() * 8.0, "impacto")
	if mal != null: x *= (1.1 if mal.hay("maldita") else 1.0) * (0.6 if mal.hay("rana") else 1.0)
	if modo == "calma": x = clampf(x * 0.5, 0.0, hp - 1.0)
	cuenta("tocadas")
	hp -= x
	var qh: String = causa if de == null else de.titulo if de.b.has("jefe") or de.b.has("menor") else de.id
	dolor[qh] = float(dolor.get(qh, 0.0)) + x
	causa = ""
	hero.dolor = 0.0
	inv = 0.45; hfl = 1.0; sac = maxf(sac, 0.3)
	sfx.play("herida")
	sfx.grito(int(Data.pj(datos)["asp"]["voz"]))
	if Data.aj["vibra"] and OS.has_feature("mobile"): Input.vibrate_handheld(35)
	if Data.aj["vib_m"] and not Input.get_connected_joypads().is_empty(): Input.start_joy_vibration(Input.get_connected_joypads()[0], 0.35, 0.7, 0.16)
	numero.emit(hero.position + Vector3(0, 2.2, 0), "-%d" % int(x), Color("ff6b6b"))
	if mal != null and hp > 0.0: mal.toca(de)
	if hp <= 0.0:
		hp = 0.0
		_acabar(false)

# ---------- Criaturas ----------
func _aparecer(d: float) -> void:
	var toca := -1.0            # multiplicador del jefe que toca ahora
	if av != null: return
	if modo in ["ruina", "mina", "refugio", "final"]:
		if rui != null: rui.paso(d)
		return
	match modo:
		"noche", "sinfin":
			if jefe_i < 3 and t >= Data.JEFES[jefe_i][0]: toca = Data.JEFES[jefe_i][1]
			elif modo == "sinfin" and jefe_i >= 3 and t >= sf_jefe: toca = 5.0 * pow(1.35, jefe_i - 2); sf_jefe += 200.0
		"viaje":
			if jefe_i == 0 and t >= 130.0: toca = [0.8, 1.2, 1.7, 2.3, 3.0, 3.8][mini(etapa, 5)] * pow(1.18, maxi(0, etapa - 5))
		"jefes" when esp == "duelo":
			if asalto == 0 and t > 2.5:
				asalto = 1; toca = float(Largo.senor(dia_n)["x"])
			elif asalto == 1 and jefe != null and jefe.hp <= 0.0: asalto = 2; vencidos = maxi(1, vencidos); _acabar(true); return
		"jefes":
			if (jefe == null or jefe.hp <= 0.0) and (menor == null or menor.hp <= 0.0):
				asalto_c -= d
				if asalto_c <= 0.0:
					asalto_c = 4.0
					if asalto >= 6:
						cuenta("asaltos"); _acabar(true); return
					if asalto > 0: pend += 3
					asalto += 1
					if asalto in [3, 5, 6]: toca = {3: 1.2, 5: 2.4, 6: 4.2}[asalto]
					else: _menor(menor_i % 2)
	if toca > 0.0:
		crear_jefe(toca)
		if esp == "duelo": for a: String in Largo.senor(dia_n)["atr"]: ret.marca(jefe, a)
	if modo in ["noche", "sinfin"] and menor_i < Data.MENORES.size() and t >= Data.MENORES[menor_i]: _menor(menor_i % 2)
	if modo in ["noche", "sinfin"] and not media and t >= Data.DURACION / 2.0: _medianoche()
	_oleada(d)

## Mitad de la noche: un respiro, un cofre y vuelta a empezar más fuerte
var media := false
func _medianoche() -> void:
	media = true
	curar(mhp * 0.5); tis_cd = 0.0
	pend += 1
	_extra("cofre", pos + mira * 3.0)
	soltar_equipo(pos - mira * 3.0, true)
	sfx.play("campana")
	fx(0, pos, 9.0, 0.9, Color("ffd890"))
	for e in cerca(pos, 9.0): if not e.b.has("jefe"): e.kb = (e.p - pos).normalized() * 16.0
	suceso.emit("Medianoche", "Media vida, un cofre y una mejora. Queda la otra mitad")

func crear_jefe(toca: float) -> void:
		jefe_i += 1
		jefe = crear(z["jefe"], pos + Vector2.from_angle(randf() * TAU) * 15.0, toca)
		jefe.titulo = z["jefes"][mini(jefe_i, 3) - 1 if modo != "viaje" else mini(2, etapa / 2)]
		if osc >= 7: jefe.hp *= 1.4; jefe.mhp = jefe.hp
		if osc >= 10:
			jefe.b = jefe.b.duplicate()                  # Infierno: dos ataques que no le conocías
			var at := ["embiste", "pisoton", "anillo", "aliento", "lluvia", "hundir", "barrido", "haz"].filter(func(q): return not q in jefe.b["ataques"]); at.shuffle()
			jefe.b["ataques"] = jefe.b["ataques"] + at.slice(0, 2)
			var so := crear(z["jefe"], pos + Vector2.from_angle(randf() * TAU) * 15.0, toca * 0.45)
			so.b = so.b.duplicate(); so.b.erase("jefe"); so.b["menor"] = true
			so.titulo = "Sombra de " + jefe.titulo; so.esc *= 0.85; menor = so
		aviso.emit(jefe.titulo)
		sfx.play("jefe")
		sfx.voz(jefe.b["voz"], true)
		sfx.pista("m_jefe2" if jefe_i >= 3 or etapa > 3 or modo == "ruina" else "m_jefe")

func _menor(cual: int) -> void:
		var q: Array = Peligros.MENORES[zona][cual]
		menor_i += 1
		menor = crear(q[0], pos + Vector2.from_angle(randf() * TAU) * 14.0, 1.0)
		menor.b = menor.b.duplicate()
		menor.b.erase("salto"); menor.b.erase("tiro")
		menor.b["menor"] = true
		menor.b["ataques"] = q[3]
		menor.titulo = q[1]
		menor.r = float(menor.b["r"]) * q[2]
		menor.esc = q[2]
		menor.vel = 2.5
		menor.dmg = (13.0 if menor_i == 1 else 17.0) * (1.15 if osc >= 2 else 1.0) * (1.0 + tt() / 900.0) * (1.0 + 0.03 * Zonas.grado(zona))      # el primero, más suave
		menor.hp = [520.0, 1500.0][cual] * (1.0 + 0.25 * (menor_i - 1 - cual)) * (1.4 if osc >= 7 else 1.0) * (1.0 + 0.13 * Zonas.grado(zona)) * (1.0 + 0.055 * (Items.poder(eq) - 1.0))
		menor.mhp = menor.hp
		menor.xp = 25
		menor.est = 0; menor.t = 0.0; menor.cd = 2.0
		aviso.emit(q[1])
		sfx.voz(menor.b["voz"], true)

func _oleada(d: float) -> void:
	spawn -= d
	if spawn > 0.0 or en.size() >= TOPE - 10:
		return
	var mi := tt() / 60.0
	spawn = ret.ritmo() * maxf(0.16 if mi < 16.0 else 0.11, 1.3 - mi * 0.09) * (3.0 if modo == "jefes" else 1.6 if modo == "calma" else 1.0) * (1.8 if jefe != null and jefe.hp > 0.0 else 1.0)
	if noc != null: spawn *= noc.ritmo()
	var pesos: Dictionary = Zonas.OLEADAS[0][1]
	for o: Array in Zonas.OLEADAS:
		if mi >= o[0]:
			pesos = o[1]
	var n := 1 + int(mi / 3.0)
	if t > 60.0 and randf() < 0.05:
		n += 7
	var ang := randf() * TAU
	for i in n:
		var r := randf() * float(pesos.values().reduce(func(a, b): return a + b))
		for pap: String in pesos:
			r -= pesos[pap]
			if r <= 0.0:
				var id: String = z["esp"][pap].pick_random()
				if int(cnts.get(id, 0)) >= topes[id] - 2: id = z["esp"]["andar"][0]
				crear(id, pos + Vector2.from_angle(ang + randf_range(-0.5, 0.5)) * randf_range(15.0, 18.0), 1.0 + mi * 0.2 + mi * mi * 0.022)
				break

func crear(id: String, p: Vector2, mul: float) -> E:
	if not fichas.has(id): carga_especie(id, "andar")
	var b: Dictionary = fichas[id]
	var e := E.new()
	e.b = b
	cnts[id] = int(cnts.get(id, 0)) + 1
	if world.mapa != null: p = world.mapa.sitio(p)
	e.id = id; e.p = p; e.hp = b["hp"] * mul; e.vel = b["vel"] * randf_range(0.9, 1.1)
	e.dmg = b["dmg"] * (1.0 + tt() / 900.0); e.r = b["r"]; e.xp = b["xp"]; e.ph = randf() * TAU; e.cd = randf_range(1, 3)
	if not b.has("jefe") and b["papel"] != "mole" and tt() > 90.0 and randf() < (0.027 if osc >= 3 else 0.009) * (noc.veteranas() if noc != null else 1.0) * (2.0 if ret.amu == "avaro" else 1.0):   # veterana: grande y con cofre
		e.esc = 1.6; e.hp *= 7.0; e.r *= 1.5; e.dmg *= 1.4; e.xp *= 8
	if b.has("jefe"):
		e.esc = 1.0 + 0.12 * mini(4, jefe_i)
	if duo != null: e.hp *= 1.5          # dos pegan casi el doble
	if osc >= 1: e.hp *= 1.2
	if osc >= 2: e.dmg *= 1.15
	if osc >= 4: e.vel *= 1.1
	if con == "prisa": e.vel *= 1.2
	if con == "duras": e.hp *= 1.4
	e.hp *= 1.0 + 0.13 * Zonas.grado(zona)
	e.dmg *= 1.0 + 0.03 * Zonas.grado(zona)
	e.hp *= 1.0 + 0.055 * (Items.poder(eq) - 1.0)
	ret.nace(e)
	en.append(e)
	return e

func cerca(p: Vector2, r: float) -> Array[E]:
	var out: Array[E] = []
	var a := Vector2i(floori((p.x - r - 1.5) / 3.0), floori((p.y - r - 1.5) / 3.0))
	var b := Vector2i(floori((p.x + r + 1.5) / 3.0), floori((p.y + r + 1.5) / 3.0))
	for x in range(a.x, b.x + 1):
		for y in range(a.y, b.y + 1):
			var l = grid.get(Vector2i(x, y))
			if l != null:
				for e: E in l:
					if e.hp > 0.0 and e.p.distance_squared_to(p) < (r + e.r) * (r + e.r):
						out.append(e)
	return out

func mas_cerca(p: Vector2, r: float, no := {}) -> E:
	var m: E = null
	var md := r * r
	for e in en:
		var q := e.p.distance_squared_to(p)
		if q < md and e.hp > 0.0 and not no.has(e) and not e.b.has("eterna"):
			md = q; m = e
	return m

func _criaturas(d: float) -> void:
	var vn: float = noc.vel_en() if noc != null else 1.0
	var fase: int = duo.yo() if duo != null else 0
	if fase == 0: grid.clear()
	for e in (en if fase == 0 else []):
		var k := Vector2i(floori(e.p.x / 3.0), floori(e.p.y / 3.0))
		if grid.has(k): grid[k].append(e)
		else: grid[k] = [e]
	var i := 0
	for e in en:
		i += 1
		if e.hp <= 0.0 or duo != null and e.qui != fase:
			continue
		var b: Dictionary = e.b
		e.at = maxf(0.0, e.at - d * 3.5)
		e.mar = maxf(0.0, e.mar - d); e.moj = maxf(0.0, e.moj - d); e.rai = maxf(0.0, e.rai - d)
		if e.fri[1] > 0.0:
			e.fri[1] -= d
			if e.fri[1] <= 0.0: e.fri[0] = 0.0
		if e.ven[1] > 0.0 or e.que[1] > 0.0 or e.san[1] > 0.0:
			e.dot -= d
			e.ven[1] -= d; e.que[1] -= d; e.san[1] -= d
			if e.dot <= 0.0:
				e.dot = 0.5
				if e.que[1] > 0.0: _dot(e, e.que[0] * 0.5, Color("ff9a50"), "fuego")
				else: e.que[0] = 0.0
				if e.ven[1] > 0.0: _dot(e, e.ven[0] * 0.5, Color("a8f070"), "veneno")
				else: e.ven[0] = 0.0
				if e.san[1] > 0.0: _dot(e, e.san[0] * 0.5 * (1.8 if e.cam > 0.4 else 0.8), Color("ff6070"))
				else: e.san[0] = 0.0
				if e.hp <= 0.0: continue
		if e.atu > 0.0:              # aturdida: se tambalea en el sitio
			e.atu -= d
			e.fl = maxf(0.25, e.fl - d * 6.0); e.cam = 0.0; e.va = Vector2.ZERO; e.g = 20.0
			e.halo -= d; e.luc -= d
			e.lad = sin(t * 14.0 + e.ph) * 0.22
			e.p += e.kb * d
			e.kb = e.kb.lerp(Vector2.ZERO, minf(1, d * 7))
			continue
		if e.g >= 20.0: e.g = 0.0
		var a: Vector2 = (rastro + Vector2.from_angle(e.ph) * 3.0 if oculto > 0.0 else b["meta"] if b.has("meta") and e.p.distance_squared_to(pos) > 9.0 else pos) - e.p
		var dist := a.length()
		if e.lento > 0.0:
			e.lento -= d
		var enc_: bool = b.has("av") and b["av"]             # aún no te ha visto
		var dor: bool = enc_ or b.has("banda") and ban.dormida(e)
		if dist > 30.0 and av == null and not (b.has("jefe") or b.has("menor") or dor):
			e.p = pos + a.normalized().rotated(randf_range(-0.6, 0.6)) * 16.0
			if world.mapa != null: e.p = world.mapa.sitio(e.p)
			continue
		var dir := a / maxf(dist, 0.01)
		if world.mapa != null and dist > 2.0 and not b.has("vuela"): dir = world.mapa.guia(e.p, dir)
		if modo == "mina" and dist > 4.0 and rui != null and not b.has("vuela"): dir = rui.guia(e.p, dir)
		var v := dir * e.vel
		e.fl = maxf(0, e.fl - d * 6)
		e.cd -= d; e.halo -= d; e.luc -= d
		if enc_: v = av.calma(e, d)
		elif dor: v = ban.calma(e, d)
		elif b.has("jefe") or b.has("menor"):
			v = pel.jefe(e, d, dir, dist)
		elif e.est >= 10:           # ataque cuerpo a cuerpo: avisa, golpea, se recupera
			var pe: Array = Marcha.PESO[b["papel"]]
			e.t -= d
			v = Vector2.ZERO
			if e.est == 10:
				e.g = 1.0 - maxf(0.0, e.t) / pe[2]
				e.fl = maxf(e.fl, 0.45 * e.g)
				e.dir = e.dir.lerp(dir, d * 5.0).normalized()
				if e.t <= 0.0:
					e.est = 11; e.t = 0.15
					if e.n == 1:
						espor.append({"p": e.p + dir * 0.8, "v": dir * 6.0, "d": e.dmg, "vida": 3.0})
			elif e.est == 11:
				e.g = 2.0 - maxf(0.0, e.t) / 0.15
				if e.n == 0 and dist > e.r + 0.3: v = e.dir * 6.5
				if e.t <= 0.0:
					e.est = 12; e.t = pe[3]
					if b["papel"] == "mole":
						sfx.play("pisoton", 0.1); fx(0, e.p + e.dir * e.r, 2.2, 0.35, Color("d8b890"))
					if e.n == 0 and dist < e.r + pe[4] and e.dir.dot(dir) > 0.2: _alcanza(e, 1.15)
			else:
				e.g = 3.0 - maxf(0.0, e.t) / pe[3]
				if e.t <= 0.0: e.est = 0; e.g = 0.0
		elif b.has("tiro"):
			var ve: bool = world.mapa == null or dist > 11.0 or world.mapa.ve(e.p, pos)
			if dist < 6.5 and ve: v = -dir * e.vel * 0.6 if dist < 4.5 else Vector2.ZERO
			if e.cd <= 0.0 and dist < 11.0 and ve:
				e.cd = b["tiro"]; e.est = 10; e.n = 1; e.t = Marcha.PESO["tira"][2]; e.dir = dir
		elif b.has("salto"):
			e.t -= d
			if e.est == 0 and e.cd <= 0.0 and dist < 6.5 and dist > 2.0:
				e.est = 2; e.t = 0.45; e.fl = 0.6
			elif e.est == 2:            # se agacha y avisa
				v = Vector2.ZERO
				e.dir = dir
				e.g = 1.0 - maxf(0.0, e.t) / 0.45
				if e.t <= 0.0: e.est = 3; e.t = 0.42; e.at = 1.0
			elif e.est == 3:
				v = e.dir * 12.0
				e.g = 2.0 - maxf(0.0, e.t) / 0.42
				if e.t <= 0.0: e.est = 12; e.t = 0.4; e.cd = b["salto"] * randf_range(0.8, 1.3)
		elif b.has("bum"):
			if e.est == 0 and dist < 2.0:
				e.est = 1; e.t = 0.75
				e.marca = fx(3, e.p, 2.6, 0.75, Color("ff2f3c"))
			if e.est == 1:
				v = Vector2.ZERO
				e.t -= d; e.fl = 0.5 + 0.5 * sin(e.t * 40.0); e.g = 1.0 - maxf(0.0, e.t) / 0.75
				if e.t <= 0.0:
					sfx.play("estallido"); fx(0, e.p, 3.2, 0.4, Color("ff8a5a")); sac = maxf(sac, 0.25)
					if dist < 2.8: causa = "estallidos"; dano(e.dmg)
					e.hp = 0.0; e.fuera = true
					continue
		if b.has("banda") and not dor: v = ban.mueve(e, v, dir, dist, d)
		var gordo: bool = b.has("jefe") or b.has("menor")
		var pes: Array = Marcha.PESO["jefe" if gordo else b["papel"]]
		if not gordo:
			if e.est == 0 and not b.has("bum") and not dor:
				if dist < e.r + 0.4: v = -dir * 1.2
				elif dist < e.r + 0.8: v = Vector2.ZERO
				if dist < e.r + 0.85 and not acabado and oculto <= 0.0: e.est = 10; e.n = 0; e.t = pes[2] * (0.72 if osc >= 6 else 1.0); e.dir = dir
			if (i + par) % 4 == 0: _aparta(e)
			if not b.has("vuela") and (i + par) % 2 == 0: e.p = world.push_out(e.p, e.r * 0.8)
		else:
			e.g = _gesto_jefe(e)
			if world.mapa != null and not b.has("vuelo"): e.p = world.push_out(e.p, 0.9)
		# rumbo: gira a su ritmo y, mientras no mire al frente, avanza menos
		var face := e.dir if dor or gordo and (e.est == 2 or e.est == 5 and e.ult == "aliento") or not gordo and (e.est == 3 or e.est >= 10) else dir
		var meta := atan2(-face.x, -face.y)
		if b["lado"] and e.est == 0 and dist > e.r + 1.6: meta += PI / 2       # los cangrejos andan de costado
		var falta := angle_difference(e.rot, meta)
		var giro := clampf(falta * 9.0, -float(pes[1]), float(pes[1]))
		if not (e.est == 6 and e.ult == "pasada"): e.rot += giro * d
		if e.est == 0 and not b.has("vuela"): v *= clampf(cos(falta), 0.3, 1.0)
		if e.lento > 0.0: v *= 0.75 if b.has("jefe") else 0.45
		if not gordo: v *= vn * (1.45 if e.prisa > 0.0 else 1.0)
		e.prisa = maxf(0.0, e.prisa - d); e.prot = maxf(0.0, e.prot - d)
		if b.has("huye") and dist < 14.0: v = -dir.rotated(sin(t * 1.3) * 0.7) * e.vel * (0.5 if e.lento > 0.0 else 1.0); e.est = 0; e.g = 0.0
		if e.rai > 0.0 and e.est not in [2, 3]: v *= 0.4 if gordo else 0.0
		if (i + par) % 4 == 0: e.yt = 0.0 if b.has("vuela") else maxf(-0.6, world.y(e.p))
		e.y = move_toward(e.y, e.yt, d * 7.0)
		if e.yt < -0.3 and zona != "quemada":
			if e.moj < 1.0: e.moj = 3.0
			if not gordo: v *= 0.65
		if (i + par) % 12 == 0 and pel.hay_charco(e.p) and not b.has("vuela"): e.moj = 3.0
		var embiste: bool = e.est == 2 and gordo or not gordo and (e.est == 3 or e.est == 11)
		e.va = v if embiste else e.va.move_toward(v, float(pes[0]) * d)
		e.p += (e.va + e.kb) * d
		e.kb = e.kb.lerp(Vector2.ZERO, minf(1, d * 7))
		var sp := e.va.length()
		e.cam = move_toward(e.cam, minf(1.0, sp / (e.vel * 0.6)), d * 6.0)
		e.ph += float(b["paso"]) * d if b.has("vuela") else minf(16.0, sp * float(b["zan"]) / e.esc) * d
		e.lad = lerpf(e.lad, clampf(giro * (0.12 if b.has("vuela") else 0.035) * e.cam, -0.45, 0.45), minf(1.0, d * 6.0))
		if not dor and dist < e.r + (0.4 if gordo or e.est == 3 else 0.1) and e.est != 1 and e.est != 6 and not b.has("bum"):
			_alcanza(e, 1.0 if gordo or e.est == 3 else 0.7)       # chocar con ellas también duele
	if (duo == null or fase == 1) and en.any(func(x: E): return x.hp <= 0.0):
		en = en.filter(func(x: E): return x.hp > 0.0)

func _alcanza(e: E, k: float) -> void:
	if inv <= 0.0 and randf() < 0.15 * enc("armadura", "helada"): _congela(e, 0.8)
	if inv <= 0.0 and enc("armadura", "puas") > 0: fte = "armadura"; herir(e, 15.0 * enc("armadura", "puas") * m_dmg())
	if alto > 0.6 and not e.b.has("vuela"): return      # pasas por encima
	if e.b.has("meta") and e.p.distance_to(pos) > e.r + 2.0 or e.b.has("huye"): return
	var h0 := hp
	dano(e.dmg * k, e)
	if hp < h0: ret.hiere(e, h0 - hp)

## Se separa de las vecinas; la más pesada mueve a la ligera
func _aparta(e: E) -> void:
	var cx := floori(e.p.x / 3.0 - 0.5)
	var cy := floori(e.p.y / 3.0 - 0.5)
	var k := 0
	var re: float = e.r * (1.3 if e.b["papel"] == "mole" else 1.0)
	var mov := Vector2.ZERO
	for x in 2:
		for y in 2:
			var l = grid.get(Vector2i(cx + x, cy + y))
			if l == null: continue
			for o: E in l:
				if o == e or o.hp <= 0.0: continue
				var q := e.p - o.p
				var ro: float = o.r * (1.3 if o.b["papel"] == "mole" else 1.0)
				var m := re + ro
				var l2 := q.length_squared()
				if l2 < m * m and l2 > 0.0001:
					var ln := sqrt(l2)
					mov += q / ln * (m - ln) * ro / m
					k += 1
					if k >= 8: break
	e.p += mov.limit_length(0.4)

## Segundo gesto de cada cuerpo: salto, soplo, onda o tiro
func _especial(e: E) -> bool:
	if e.b.has("ataques"): return not e.ult in ["barrido", "embiste", ""]
	return e.b.has("salto") and e.est in [2, 3, 12] or e.b.has("tiro") and e.n == 1
func _gesto_jefe(e: E) -> float:
	match e.est:
		1: return clampf(1.0 - e.t / 0.8, 0.0, 1.0)
		2: return 1.6
		3: return clampf(1.0 - e.t / 0.95, 0.0, 1.0)
	var u := 1.0 - e.at
	return 0.0 if e.at <= 0.0 else 1.4 + u / 0.3 * 0.6 if u < 0.3 else 2.0 + (u - 0.3) / 0.7

func herir(e: E, x: float, kb := Vector2.ZERO, ti := "luz") -> void:
	if e.hp <= 0.0 or e.est == 6 and e.b.has("ataques"):
		return
	var crit := randf() < 0.08 + bono("crit") + (1.0 if oculto > 0.0 or oculto_crit else 0.0)
	if crit:
		x *= 2.0 + bono("critx")
		cuenta("criticos")
		if bono("cura_crit") > 0.0 and not acabado: hp = minf(mhp, hp + bono("cura_crit"))
	if bono("dmg_debil") > 0.0 and (e.atu > 0.0 or e.lento > 0.0 or e.que[1] > 0.0 or e.ven[1] > 0.0 or e.san[1] > 0.0 or e.rai > 0.0): x *= 1.0 + bono("dmg_debil")
	if e.mar > 0.0: x *= 1.25
	var fa := Bestias.factor(e.id, ti)
	var es: int = int(datos["cont"].get("m_" + e.id, 0))
	if es >= 100: x *= 1.1 if es >= 500 else 1.05
	x *= fa
	if e.b.has("banda"): x = ban.para(e, x, kb, ti)
	elif e.b.has("av") and e.b["av"]: x *= 2.0            # por sorpresa
	x = ret.filtra(e, x * randf_range(0.9, 1.1), ti)
	if x <= 0.0: e.fl = 0.4; return
	_apunta(fte if fte != "" else "entorno", minf(x, e.hp)); golpes += 1
	if crit: criticos += 1
	e.hp -= x
	e.fl = 1.0
	if ef != null and (crit or x > e.mhp * 0.12 or randf() < 0.35): ef.golpe(e, ti, crit)
	if not e.b.has("ataques"):
		e.kb += kb / (e.esc * (3.0 if e.b["papel"] == "duro" else 8.0 if e.b["papel"] == "mole" else 1.0))
	numero.emit(Vector3(e.p.x, e.y + 1.5 * e.esc + (2.5 if e.b.has("jefe") else 1.4 if e.b["papel"] == "mole" else 0.0), e.p.y), str(maxi(1, int(x))) + ("!" if fa > 1.0 else ""), Color("ffd36b") if crit else Color("ffb0e0") if fa > 1.0 else Color("8a95a8") if fa < 1.0 else Color.WHITE)
	sfx.play("golpe", 0.05)
	if e.hp <= 0.0:
		_muere(e)

func _muere(e: E) -> void:
	bajas += 1
	ret.cae(e)
	if av != null: av.cae(e)
	tec.baja()
	cuenta("bajas"); cuenta("bajas_" + cl); cuenta("m_" + e.id)
	if e.b["papel"] == "mole": cuenta("gigantes")
	if e.b.has("jefe"): cuenta("jefes")
	elif e.b.has("menor"): cuenta("menores")
	elif e.esc > 1.3: cuenta("veteranas")
	if bono("sangre") > 0.0 and not acabado: hp = minf(mhp, hp + bono("sangre"))
	if expl.size() < 12 and randf() < (1.0 if ult_t > 0.0 and cl == "farolero" else bono("explota")):
		expl.append([e.p, 2.3 * (1.0 + bono("rad")), (14.0 + 3.0 * niv) * m_dmg()])
	if voz_t <= 0.0 or e.b["papel"] == "mole":
		voz_t = randf_range(1.2, 2.6)
		sfx.voz(e.b["voz"])
	var sed := Items.enc_total(eq, "sed")
	if sed > 0 and not acabado: hp = minf(mhp, hp + 0.6 * sed)
	if not acabado and con_b != null and e.id != "muneco":        # esencias de alba: lo que se junta para encantar alto
		var ese := 3 if e.b.has("jefe") else 2 if e.b.has("ataques") else 1 if randf() < (0.12 if e.esc > 1.3 else 0.02 if e.b["papel"] == "mole" else 0.0008) * (1.0 + 0.1 * osc) else 0
		if ese > 0:
			Consumo.mat(datos)["esencia"] = int(Consumo.mat(datos).get("esencia", 0)) + ese; con_b.cogido["esencia"] = int(con_b.cogido.get("esencia", 0)) + ese
			numero.emit(Vector3(e.p.x, 2.2, e.p.y), "+%d esencia" % ese, Color("ffb8f0"))
	if not acabado and con_b != null and randf() < 0.02 * maxi(enc("arma", "saqueo"), enc("arco", "saqueo")):
		var ms: String = [Consumo.ZONA.get(zona, "gema"), "hierro", "hierba", "seta", "madera", "piedra"].pick_random()
		Consumo.mat(datos)[ms] = int(Consumo.mat(datos).get(ms, 0)) + 1; con_b.cogido[ms] = int(con_b.cogido.get(ms, 0)) + 1
		numero.emit(Vector3(e.p.x, 1.6, e.p.y), "+1 %s" % Consumo.MAT[ms][0], Color("ffe0a0"))
	ful = minf(1.0, ful + 0.012 * e.xp * (1.0 + bono("ulti")) * (0.0 if ult_t > 0.0 else 1.0) * (0.7 if ret.amu == "bronce" else 1.0))
	sfx.play("muerte", 0.06)
	if caidos.size() < 70:
		var lat := Vector2(cos(e.rot), -sin(e.rot))
		if e.kb.dot(lat) < 0.0 or e.kb == Vector2.ZERO and randf() < 0.5: lat = -lat
		if e.b["papel"] in ["mole", "jefe"]: lat = e.kb.normalized() if e.kb.length() > 0.1 else (e.p - pos).normalized()
		var grande: bool = e.b["papel"] in ["mole", "jefe"] or e.esc > 1.3
		caidos.append({"id": e.id, "p": e.p, "v": e.kb, "rot": e.rot, "esc": e.esc, "ph": e.ph, "t": 0.0, "dur": 0.75 if grande else 0.32, "eje": Vector3(lat.y, 0, -lat.x).normalized() if lat.length_squared() > 0.0001 else Vector3.RIGHT, "r": e.r, "vuela": e.b.has("vuela")})
		if reg != null: reg.apunta(["c", caidos[-1].duplicate()])
	fx(0, e.p, 1.1 * e.esc, 0.3, Color("ffa860"), 0.0, 0.3); ef.muerte(e)
	orbes.append([e.p, e.xp, 0.0])
	if orbes.size() > 390:
		orbes[randi() % 200][1] += orbes.pop_back()[1]
	if e.b.has("jefe"):
		vencidos += 1
		sfx.pista("m_noche" if zona == "bosque" else z["mus"])
	if e.b.has("jefe") or e.esc > 1.3:
		_extra("cofre", e.p)
		if e.b.has("ataques") or randf() < 0.4 * (1.0 + bono("suerte")): soltar_equipo(e.p + Vector2(1.2, 0.4), true)
		if e.b.has("jefe"):
			soltar_equipo(e.p + Vector2(-1.2, 0.4), true)
			datos["chispas"] = int(datos["chispas"]) + 2
		if e.b.has("jefe") or e.b.has("menor"):
			var un: Dictionary = Items.Arsenal.premio(e.id, roundi(Items.poder(eq) + 1.0 + 0.4 * osc), eq.get("arco") != null, 0.45 if e.b.has("jefe") else 0.12)
			if not un.is_empty(): soltar_equipo(e.p + Vector2(0, -1.4), true, un)
	elif drop_cd <= 0.0 and randf() < (0.05 if noc != null and noc.luna == "dorada" else 0.02) * (1.0 + bono("suerte")):
		drop_cd = (34.0 if noc != null and noc.luna == "dorada" else 60.0) / (1.0 + bono("suerte"))
		soltar_equipo(e.p, false)
	elif randf() < 0.006 * (1.0 + bono("suerte")):
		_extra("frasco", e.p)

func soltar_equipo(p: Vector2, buena: bool, fijo := {}) -> void:
	var it: Dictionary = fijo if not fijo.is_empty() else Items.azar(Items.poder(eq) * 0.9 + 0.35 * osc + minf(tt(), 1500.0) / 240.0 + 0.8 * (Zonas.MAPAS[zona][0] + 1.0 if Zonas.MAPAS.has(zona) else float(Zonas.ORDEN.find(zona))), Items.enc_total(eq, "suerte") + (2 if ret.amu == "ojo" else 0) + Dific.de(osc), buena, eq.get("arco") != null)
	var m := Art.mat(Art.SH_BODY)
	var n := _mi(Art.prop("rayo"), null)
	var tinte := Shader.new()
	tinte.code = "shader_type spatial;\nrender_mode unshaded;\nuniform vec3 c : source_color;\nvoid fragment(){ ALBEDO = c * 1.8; }"
	var mt := ShaderMaterial.new()
	mt.shader = tinte
	mt.set_shader_parameter("c", Items.color(it))
	n.material_override = mt
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if Items.malla(it) != "":
		var a := _mi(Art.archivo(Items.malla(it)), m)
		a.position = Vector3(0.45, 0.3, 0); a.rotation.z = 0.5
		n.add_child(a)
	n.position = Vector3(p.x, world.ras(p), p.y)
	add_child(n)
	extras.append([n, p, "equipo", it])

func _guardar_botin(it: Dictionary) -> void:
	cuenta("equipo")
	if int(it["r"]) == 3: cuenta("del_alba")
	if datos["mochila"].size() >= Items.TOPE:      # sin sitio: se funde lo más flojo
		var peor: Dictionary = it
		for x: Dictionary in datos["mochila"]:      # primero lo corriente; lo único, encantado o marcado solo si no hay otra cosa
			if x.get("fav", false): continue
			var ix := Auto.intocable(x); var ip := Auto.intocable(peor)
			if ip and not ix or ix == ip and Items.mult(x) < Items.mult(peor): peor = x
		var va := Items.fundir(peor)
		datos["cera"] = int(datos["cera"]) + va[0]; datos["chispas"] = int(datos["chispas"]) + va[1]
		if not is_same(peor, it):
			datos["mochila"].erase(peor)
			datos["mochila"].append(it)
	else:
		datos["mochila"].append(it)
	Data.save_store(datos)
	botin.emit(it)
	if au.activo("au_eq"):
		var q: Array = Auto.equipa(datos)
		if not q.is_empty(): equipar(); au.di("Equipada: " + ", ".join(q))

func _extra(tipo: String, p: Vector2) -> void:
	var n := _mi(Art.archivo("d_cofre_oro") if tipo == "cofre" else Art.prop(tipo), Art.mat(Art.SH_BODY))
	n.position = Vector3(p.x, world.ras(p), p.y)
	add_child(n)
	extras.append([n, p, tipo])

# ---------- Armas ----------
func _listo(id: String, d: float, cada: float) -> bool:
	if mal != null and mal.calla(id): return false
	cds[id] = float(cds.get(id, 0.3)) - d
	if cds[id] > 0.0:
		return false
	cds[id] = cada * m_cd()
	return true

func _armas(d: float) -> void:
	var ar := m_area()
	var dm := m_dmg()
	var n := lv("farol")
	fte = "arma"
	# 2.21: un toque suelto espera a que el brazo esté libre, y el brazo descansa aunque no pulses
	var mano: bool = av != null and av.manual and not au.activo("au_mej")
	var pi: bool = mano and (av.pide or av.toque > 0.0)
	var c_a: float = cds.get("farol", 0.0); var c_o: float = cds.get("arco", 0.0)
	if n > 0:
		var rad: float = (float(w["rad"]) + 0.14 * (n - 1)) * (1.0 if w.has("bola") else ar * (1.0 + bono("rad")))
		var ob := mas_cerca(pos, rad + 1.2)
		if mano:                          # Aventura: el golpe lo das tú
			if not pi: ob = null
			elif ob == null and carga < 0.0 and not guardia and _listo("farol", d, w["cd"] * tec.ritmo() * maxf(0.4, 1.0 - bono("cd_arma"))): _golpe(mira, rad, n)
		if ob != null and carga < 0.0 and not guardia and not (ult_t > 0.0 and cl == "lenador") and _listo("farol", d, w["cd"] * tec.ritmo() * maxf(0.4, 1.0 - bono("cd_arma"))):
			var dir := (ob.p - pos).normalized()
			mira = dir if mover.length() < 0.15 else mira
			_golpe(dir, rad, n)
			if randf() < minf(0.4, 0.09 * enc("arma", "eco")):
				get_tree().create_timer(0.16, false).timeout.connect(func(): if not acabado: fte = "arma"; _golpe(dir, rad, n))
	fte = "arco"
	if eq.get("arco") != null:          # solo la Cazadora
		var bw: Dictionary = Items.BASES[eq["arco"]["b"]]
		if carga < 0.0 and not guardia and mas_cerca(pos, 12.0) != null and (not mano or pi) and _listo("arco", d, bw["cd"] * tec.ritmo(true) * maxf(0.4, 1.0 - bono("cd_arco"))):
			_flechas(bw)
			if randf() < minf(0.4, 0.09 * enc("arco", "eco")):
				get_tree().create_timer(0.14, false).timeout.connect(func(): if not acabado: fte = "arco"; _flechas(bw))
	if av != null:
		av.toque = maxf(0.0, av.toque - d)
		if mano and (float(cds.get("arco", 0.0)) > c_o if eq.get("arco") != null and mas_cerca(pos, 12.0) != null else float(cds.get("farol", 0.0)) > c_a): av.toque = 0.0
	if cds.get("farol", 0.0) == c_a and c_a > 0.0: cds["farol"] = maxf(0.0, c_a - d)
	if cds.get("arco", 0.0) == c_o and c_o > 0.0: cds["arco"] = maxf(0.0, c_o - d)
	_armas_clase(d, ar, dm * {"cazadora": 1.0, "sombra": 0.8, "lenador": 0.5}.get(cl, 0.6))
	n = lv("ascuas")
	fte = "ascuas"
	if n > 0 and _listo("ascuas", d, 1.5):
		var ya := {}
		var com := lv("e_ascuas") > 0
		for i in 1 + (n + 1) / 2 + (2 if com else 0):
			var ob := mas_cerca(pos, 13.0, ya)
			if ob == null: break
			ya[ob] = 1
			proys.append({"f": fte, "p": pos, "v": (ob.p - pos).normalized().rotated(randf_range(-0.9, 0.9)) * 11.0, "d": (14.0 + 4.0 * n) * dm, "vida": 2.2, "bus": ob, "pasa": 0, "hit": {}, "fue": true, "ti": "fuego"})
			if com: proys[-1]["bola"] = 1.8 * ar
		if ya.size() > 0: sfx.play("disparo")
	n = lv("astas")
	fte = "astas"
	if n > 0 and _listo("astas", d, 1.7):
		sfx.play("disparo")
		var k := 1 + n / 2
		var cor := lv("e_astas") > 0
		var ob_a := mas_cerca(pos, 11.0)          # apunta a la más cercana; antes salían hacia donde andabas y casi nunca daban
		var di_a := (ob_a.p - pos).normalized() if ob_a != null else mira
		if cor: k = 14
		for i in k:
			proys.append({"f": fte, "p": pos, "v": di_a.rotated(TAU * i / k if cor else (i - (k - 1) / 2.0) * 0.16) * 17.0, "d": (11.0 + 3.6 * n) * dm, "vida": 0.9, "bus": null, "pasa": 2 + n, "hit": {}})
	n = lv("campana")
	fte = "campana"
	if n > 0 and _listo("campana", d, 4.2 - 0.25 * n):
		var rad := (4.0 + 0.35 * n) * ar
		sfx.play("campana")
		fx(0, pos, rad * 1.08, 0.55, Color("8fe6ff"))
		for e in cerca(pos, rad):
			herir(e, (14.0 + 7.0 * n) * dm, (e.p - pos).normalized() * 11.0)
			if lv("e_campana") > 0: _aturde(e, 0.9)
		if lv("e_campana") > 0:
			get_tree().create_timer(0.45, false).timeout.connect(func():
				if acabado: return
				fte = "campana"; sfx.play("campana"); fx(0, pos, rad * 1.5, 0.6, Color("8fe6ff"))
				for e in cerca(pos, rad * 1.4): herir(e, (14.0 + 7.0 * n) * dm, (e.p - pos).normalized() * 8.0))
	n = lv("halo")
	fte = "halo"
	halo.visible = n > 0
	if n > 0:
		var am := lv("e_halo") > 0
		var rad := (2.0 + 0.24 * n) * ar * (1.4 if am else 1.0)
		halo.position = Vector3(pos.x, 0.07 + maxf(-0.12, base_y), pos.y)
		halo.scale = Vector3(rad, 1, rad)
		for e in cerca(pos, rad):
			if e.halo <= 0.0:
				e.halo = 0.5 * m_cd()
				herir(e, (3.5 + 1.8 * n) * dm, (e.p - pos).normalized() * 1.2)
				if am and not acabado: hp = minf(mhp, hp + 0.08)
	n = lv("lucier")
	fte = "lucier"
	if n > 0:
		for q in _luc():
			for e in cerca(q, 0.45 * ar):
				if e.luc <= 0.0:
					e.luc = 0.4
					herir(e, (7.0 + 2.6 * n) * dm, (e.p - pos).normalized() * 4.0)

## Cadena de tres golpes; el tercero es el fuerte y cambia con el arma
func _golpe(dir: Vector2, rad: float, n: int) -> void:
	paso_c = paso_c % 3 + 1 if paso_t > 0.0 else 1
	paso_t = float(w["cd"]) + 0.9
	var fam: String = Items.fam(eq["arma"])
	var fin := paso_c == 3
	hero.cadena = paso_c
	var gol: Array = Heroe.Golpes.ARMA.get(eq["arma"]["b"], Heroe.Golpes.ARMA["espada"])[1]
	var tarda: float = hero.lanza_clip(tec.clip_remate(gol[2]) if fin else gol[paso_c - 1], dir, minf(0.62, float(w["cd"]) * m_cd() * maxf(0.4, 1.0 - bono("cd_arma")) * 0.92), false, 0.55 if av != null and av.manual else 0.0)       # a mano, el brazo ya sale a medio camino
	var x: float = (1.15 if cl == "lancera" and corre else 1.0) * w["dmg"] * Items.mult(eq["arma"]) * (1.0 + 0.3 * (n - 1)) * (1.0 + 0.1 * enc("arma", "filo")) * m_dmg() * (1.0 + bono("dmg_arma")) * (1.25 if fam == Clases.C[cl]["arma"] else 1.0)
	if fin: x *= 1.45
	if contra > 0.0:                        # contragolpe tras una parada
		contra = 0.0; x *= 2.6
		numero.emit(hero.position + Vector3(0, 2.4, 0), "¡Contragolpe!", Color("ffd36b")); sac = maxf(sac, 0.25)
	if lv("e_farol") > 0:
		fx(0, pos, 4.4, 0.35, Color("ffe6b0"))
		for e in cerca(pos, 4.2): herir(e, x * 0.45, Vector2.ZERO, "luz")
	# el daño llega con el filo, no al empezar a mover el brazo
	pegas.append([tarda, dir, rad, n, x, fin, fam])
	if tarda <= 0.0: _pegas(0.0)

const Efectos := preload("res://scripts/efectos.gd")
var ef: RefCounted
var pegas := []
func _pegas(d: float) -> void:
	for q: Array in pegas:
		q[0] -= d
		if q[0] <= 0.0 and not acabado: _pega(q[1], q[2], q[3], q[4], q[5], q[6])
	pegas = pegas.filter(func(q): return q[0] > 0.0)

func _pega(dir: Vector2, rad: float, n: int, x: float, fin: bool, fam: String) -> void:
	var son: String = Heroe.Golpes.SON.get(eq["arma"]["b"], "tajo")
	if w.has("bola"):
		sfx.play(son)
		for i in (3 if fin else 1):
			proys.append({"f": fte, "p": pos + dir * 0.6, "v": dir.rotated((i - 1) * 0.3 if fin else 0.0) * 14.0, "d": x * (0.6 if fin else 1.0), "vida": 0.75, "bus": null, "pasa": 0, "hit": {}, "bola": (float(w["bola"]) + 0.1 * (n - 1)) * m_area() * (1.0 + bono("rad")), "g": 1.0, "ar": true, "fue": true, "tp": ofi.tipo()})
		return
	sfx.play(son)
	var arco: float = w["arc"]
	if fin:
		rad *= 1.25
		match fam:
			"espada": arco = -0.4
			"mazo": arco = -2.0; sfx.play("pisoton", 0.1); sac = maxf(sac, 0.18)
			"daga": pos = world.push_out(pos + dir * 0.9, 0.4)
		arco = tec.arco_remate(arco)
		tec.tras_remate(dir, rad, n, x, fam)
	if arco < -1.0:
		fx(0, pos, rad * 1.1, 0.28, Color("ffe0a0") if fin else Color("ffc067"), 0.0, 0.4)
	else:
		fx(1, pos, rad, 0.26, Color("fff0c8") if fin else Color("ffc067"), atan2(-dir.x, -dir.y), 0.42)
	if w["kb"] > 10.0:
		fx(0, pos + dir * 1.4, rad * 0.8, 0.35, Color("ffe0a0")); sac = maxf(sac, 0.12)
	obs.golpea(pos, rad, x, dir, arco)
	for e in cerca(pos, rad):
		if (e.p - pos).normalized().dot(dir) > arco:
			_toque(e, tec.remata(e, x, (e.p - pos).normalized()) if fin else x, (e.p - pos).normalized() * w["kb"], "arma")
			if fin:
				match fam:
					"espada", "hacha": _sangra(e, 2.0 + 0.25 * niv, 3.0)
					"mazo": _aturde(e, 0.7)
					"daga": _envenena(e, 4.0 + 0.5 * niv, 3.0)

## Armas propias de cada clase
func _armas_clase(d: float, ar: float, dm: float) -> void:
	var n := lv("raices")
	fte = "raices"
	if n > 0 and _listo("raices", d, 3.2):
		var ev := lv("e_raices") > 0
		var ya := {}
		for i in 1 + n / 3 + (1 if ev else 0):
			var ob := mas_cerca(pos, 7.5, ya)
			if ob == null: break
			ya[ob] = 1
			var r := (1.4 if not ev else 2.3) * ar
			fx(0, ob.p, r * 1.15, 0.4, Color("a8d070"))
			_brota("raiz", ob.p, r)
			for e in cerca(ob.p, r):
				e.rai = maxf(e.rai, 0.6)
				if ev: _sangra(e, 5.0 + 0.5 * niv, 3.0)
				herir(e, (24.0 + 9.0 * n) * dm, Vector2.ZERO, "impacto")
		if ya.size() > 0: sfx.play("piedra", 0.1)
	n = lv("zarzas")
	fte = "zarzas"
	if n > 0 and _listo("zarzas", d, 4.4):
		var ev := lv("e_zarzas") > 0
		_suelo(pos, (1.9 + 0.16 * n) * ar, 4.6 if ev else 2.4, (5.5 + 2.6 * n) * dm, "zarza_c" if ev else "zarza", Color("7fc46a"))
		_brota("zarza", pos, (1.9 + 0.16 * n) * ar, 4.6 if ev else 2.4)
	n = lv("gemelo")
	fte = "gemelo"
	if n > 0 and _listo("gemelo", d, 1.7):
		var ya := {}
		for i in (3 if lv("e_gemelo") > 0 else 1) + n / 4:
			var ob := mas_cerca(pos, 7.0, ya)
			if ob == null: break
			ya[ob] = 1
			var di := (ob.p - pos).normalized()
			var p := ob.p - di * 1.1
			fx(0, p, 1.0, 0.3, Color("8a5ae0"))
			fx(1, p, 2.5 * ar, 0.28, Color("c8a0ff"), atan2(-di.x, -di.y), 0.8)
			for e in cerca(ob.p, 1.5 * ar): herir(e, (13.0 + 5.0 * n) * dm, di * 2.0, "corte")
		if ya.size() > 0: sfx.play("tajo", 0.1)
	n = lv("humo")
	fte = "humo"
	if n > 0:
		var ev := lv("e_humo") > 0
		if _listo("humo", d, 0.5 if ev else 3.6):
			_suelo(pos, (2.1 + 0.17 * n) * ar, 0.55 if ev else 3.0, (2.4 + 1.2 * n) * dm, "humo", Color("9a7ad0"))
	n = lv("temblor")
	fte = "temblor"
	if n > 0 and mas_cerca(pos, 5.5) != null and _listo("temblor", d, 2.5):
		var ob := mas_cerca(pos, 5.5)
		var di := (ob.p - pos).normalized()
		sfx.play("pisoton", 0.1); sac = maxf(sac, 0.12)
		var ds := [di, di.orthogonal(), -di, -di.orthogonal()] if lv("e_temblor") > 0 else [di]
		var da := {}
		for v: Vector2 in ds:
			for k in 4:
				var p := pos + v * (1.2 + k * 1.25)
				fx(0, p, 1.35 * ar, 0.3 + 0.06 * k, Color("e8c890"))
				if k % 2 == 1: _brota("roca", p, 0.8)
				for e in cerca(p, 1.15 * ar):
					if da.has(e): continue
					da[e] = 1
					_aturde(e, 0.55)
					herir(e, (22.0 + 11.0 * n) * dm, v * 3.0, "impacto")
	n = lv("resaca")
	fte = "resaca"
	if n > 0 and _listo("resaca", d, 3.6):
		var r := (4.4 + 0.3 * n) * ar
		var ev := lv("e_resaca") > 0
		sfx.play("campana", 0.1)
		fx(3, pos, r, 0.45, Color(0.85, 0.7, 0.35, 0.5))
		for e in cerca(pos, r):
			var q := pos - e.p
			herir(e, (16.0 + 8.0 * n) * dm, -q.normalized() * 14.0 if ev else q.limit_length(2.6) * 3.4, "impacto")
			if ev: _aturde(e, 0.9)
	n = lv("cepo")
	fte = "cepo"
	if n > 0 and _listo("cepo", d, maxf(1.0, 2.6 - 0.2 * n)):
		_suelo(pos, 0.95, 9.0, (38.0 + 17.0 * n) * dm, "cepo_e" if lv("e_cepo") > 0 else "cepo", Color("c8d8e8"))
	ofi.armas(d, ar, dm)
	hez.armas(d, ar, dm)
	n = lv("reguero")
	fte = "reguero"
	if n > 0 and pos.distance_to(regue) > 1.3 and alto <= 0.0:
		regue = pos
		_suelo(pos, (0.95 + 0.07 * n) * ar, 5.4 if lv("e_reguero") > 0 else 1.8, (2.2 + 1.3 * n) * dm, "quema", Color("ff7a3a"))

## Adorno que sale del suelo y se hunde
var brotes: Array = []
var tum := Basis.IDENTITY    # orientación de las flechas
func _brota(que: String, p: Vector2, r: float, dura := 0.7) -> void:
	if brotes.size() > 24: return
	var m: String = {"hielo": "x_a_projectile_icicle_spear", "raiz": "d_cueva2", "zarza": "d_helecho2", "roca": "d_roca3"}[que]
	if not FileAccess.file_exists("res://modelos/%s.malla.res.bin" % m): return
	for i in (3 if que == "zarza" else 1):
		var n := _mi(Art.archivo(m), Art.mat(Art.SH_BODY))
		var q := p + (Vector2.from_angle(TAU * i / 3.0 + randf()) * r * 0.55 if que == "zarza" else Vector2.ZERO)
		var a := n.mesh.get_aabb()
		n.scale = Vector3.ONE * clampf(r * 1.1 / maxf(a.size.x, a.size.z), 0.2, 1.6)
		n.rotation.y = randf() * TAU
		if que == "hielo": n.rotation.x = PI / 2
		n.position = Vector3(q.x, -2.0, q.y)
		add_child(n)
		brotes.append([n, 0.0, dura])

func _flechas(b: Dictionary) -> void:
	var ob := mas_cerca(pos, 12.0)
	if ob == null: return
	sfx.play("disparo")
	var dir := (ob.p - pos).normalized()
	if hero.clip == "" or hero.c_arco: hero.lanza_clip(Heroe.Golpes.ARCO[hero.tira if hero.tira != "" else "arco"][0], dir, 0.5, true, 0.95)
	var ter: String = tec.tercero()
	var k: int = (3 if ter == "andanada" else 0) + b["num"] + mini(4, enc("arco", "lluvia")) + int(bono("flechas"))
	for i in k:
		proys.append({"f": fte, "p": pos, "v": dir.rotated((i - (k - 1) / 2.0) * 0.17) * 19.0, "d": b["dmg"] * Items.mult(eq["arco"]) * (1.0 + 0.1 * enc("arco", "filo")) * (1.0 + 0.05 * niv) * m_dmg() * (1.0 + bono("dmg_arco")), "vida": 0.8, "bus": null, "pasa": b["pasa"] + int(bono("pasa")), "hit": {}, "arco": true})
	if ter in ["septica", "halcon"]:
		for i in range(proys.size() - k, proys.size()):
			var q: Dictionary = proys[i]
			if ter == "halcon": q["pasa"] = 99; q["d"] *= 1.5; q["g"] = 1.5
			else: q["tec"] = tec; q["tq"] = "septica"; q["tx"] = q["d"]

## Golpe de arma o flecha con los encantamientos de esa pieza
func _toque(e: E, x: float, kb: Vector2, ran: String) -> void:
	if cargado: fte = "poder"
	if e.esc > 1.3 or e.b.has("jefe"):
		x *= 1.0 + 0.2 * enc(ran, "caza")
	if e.b["papel"] in ["mole", "duro"]: x *= 1.0 + 0.15 * enc(ran, "azote")
	if enc(ran, "insectos") > 0 and Marcha.CUERPO.get(e.id, "") in ["arthropod", "crustacean"]: x *= 1.0 + 0.2 * enc(ran, "insectos"); e.lento = maxf(e.lento, 1.0)
	if e.hp > e.mhp * 0.5: x *= 1.0 + 0.08 * enc(ran, "brecha")
	if e.moj > 0.0: x *= 1.0 + 0.15 * enc(ran, "canal")
	if ran == "arma" and alto > 0.1: x *= 1.0 + 0.12 * enc(ran, "caida")
	kb *= 1.0 + 0.3 * enc(ran, "embate")
	var ti: String = "punta" if ran == "arco" else ofi.tipo() if Items.fam(eq["arma"]) == "baston" else Bestias.ARMA[Items.fam(eq["arma"])]
	if e.fri[0] >= 1.0 and (cargado or ti == "impacto"):
		_rompe(e, x)
	if randf() < 0.3 and enc(ran, "escarcha") > 0:
		_congela(e, 0.22 + 0.12 * enc(ran, "escarcha"))
	if cargado:                     # el cargado deja el estado de tu arma
		match "arco" if ran == "arco" else Items.fam(eq["arma"]):
			"espada", "hacha": _sangra(e, 6.0 + 0.8 * niv, 4.0)
			"daga": _envenena(e, 6.0 + 0.8 * niv, 4.0)
			"mazo": _aturde(e, 1.0)
			"baston":
				match ofi.tipo():
					"hielo": _congela(e, 0.7)
					"veneno": _envenena(e, 6.0 + 0.8 * niv, 4.0)
					"luz": e.mar = 4.0
					_: _quema(e, 6.0 + 0.8 * niv, 4.0)
			"arco": e.mar = 5.0
	if bono("veneno") > 0.0: _envenena(e, bono("veneno") * m_dmg(), 3.0)
	if bono("quema") > 0.0: _quema(e, bono("quema") * m_dmg(), 3.0)
	if randf() < bono("sangra"): _sangra(e, 3.0 + 0.4 * niv, 3.0)
	if randf() < bono("hiela"): _congela(e, 0.5)
	if bono("aturde") > 0.0 and randf() < bono("aturde"): _aturde(e, 0.8)
	herir(e, x, kb, ti)
	var f0 := fte
	if randf() < 0.03 * enc(ran, "canal"): e.moj = maxf(e.moj, 1.0); fte = "chispa"; _rayo(e, x * 0.5)
	if randf() < 0.08 * enc(ran, "chispa"): fte = "chispa"; _rayo(e, x * 0.6)
	fte = f0

# ---------- Artefactos ----------
func artefacto(i: int) -> void:
	if cli != null: cli.boton("art%d" % (i + 1)); return
	var it = eq.get("art%d" % (i + 1))
	if it == null or acd[i] > 0.0 or acabado or con == "manos": return
	cuenta("artefactos")
	acd[i] = amax[i]
	hero.alza = 0.0; fte = "arte"
	var x: float = Items.BASES[it["b"]]["dmg"] * Items.mult(it) * (1.0 + 0.06 * niv) * m_dmg()
	match it["b"]:
		"fuelle":
			sfx.play("esquiva")
			for k in 2: fx(0, pos, 7.5 - k * 2.0, 0.5, Color("d8f3ff"))
			for e in cerca(pos, 7.0): herir(e, x, (e.p - pos).normalized() * 24.0)
			espor.clear()
		"semilla":
			sfx.play("disparo")
			for k in 5:
				var p := pos + mira.rotated((k - 2) * 0.5) * randf_range(2.5, 4.5)
				var n := _mi(Art.archivo("x_b_terracotta_demolisher_bomb"), Art.mat(Art.SH_BODY))
				n.scale = Vector3.ONE * 0.75
				n.position = Vector3(p.x, world.ras(p), p.y)
				add_child(n)
				fx(3, p, 2.5, 0.8 + k * 0.08, Color("ffb050"))
				bombas.append({"n": n, "p": p, "t": 0.8 + k * 0.08, "d": x})
		"brasero":
			sfx.play("tisana")
			var n := _mi(Art.archivo("x_b_campfire_lit"), Art.mat(Art.SH_BODY))
			var f := _disco(2, Color("ff8a4a"), 3.4)
			n.position = Vector3(pos.x, 0, pos.y); f.position = Vector3(pos.x, 0.09, pos.y)
			add_child(n); add_child(f)
			zonas.append({"n": n, "f": f, "p": pos, "t": 6.0, "d": x, "c": 0.0})
		"espejo":
			sfx.play("campana")
			escudo = 3.0; escudo_d = x
			inv = maxf(inv, 3.0)
			if disco_e == null:
				disco_e = _disco(2, Color("8fe6ff"), 2.4)
				add_child(disco_e)
		"arena":
			sfx.play("campana")
			fx(0, pos, 16.0, 0.9, Color("ffe08a"))
			for e in en: e.lento = 5.0
			for q: Dictionary in espor: q["v"] *= 0.3
		"cuerno": sfx.play("fulgor"); cuerno = 8.0; fx(0, pos, 5.0, 0.6, Color("ffb050"))
		"viento": sfx.play("esquiva"); viento = 6.0; fx(0, pos, 3.0, 0.4, Color("d8f3ff"))
		"roble": sfx.play("golpe"); roble = 5; fx(0, pos, 2.4, 0.4, Color("c89a5a"))
		"alborada": sfx.play("tisana"); hp = minf(mhp, hp + mhp * 0.35); fx(0, pos, 4.0, 0.7, Color("fff2c0"))
		"escarchero":
			sfx.play("fulgor"); fx(0, pos, 7.5, 0.7, Color("9fd8ff"))
			for e in cerca(pos, 7.0): _congela(e, 1.6); herir(e, x, Vector2.ZERO, "hielo")
		"tormenta":
			sfx.play("campana")
			fx(3, pos, 9.0, 1.2, Color(0.3, 0.45, 0.7, 0.5))
			var l := cerca(pos, 9.0)
			for e in l: e.moj = 5.0; e.que = [0.0, 0.0]
			l.shuffle()
			for e in l.slice(0, 12): fx(0, e.p, 1.3, 0.35, Color("fff27a"), 0.0, 0.8); _aturde(e, 0.6); herir(e, x, Vector2.ZERO, "rayo")
		"tambor":
			for k in 4: get_tree().create_timer(0.4 * k, false).timeout.connect(func():
				if acabado: return
				fte = "arte"; sfx.play("pisoton", 0.1); fx(0, pos, 5.6, 0.35, Color("e8c890"))
				for e in cerca(pos, 5.2): _aturde(e, 0.7); herir(e, x, (e.p - pos).normalized() * 4.0, "impacto"))
		"raigambre":
			sfx.play("piedra"); fx(0, pos, 7.0, 0.6, Color("a8d070"))
			var ci := 0
			for e in cerca(pos, 6.6):
				e.rai = maxf(e.rai, 3.0); herir(e, x, Vector2.ZERO, "impacto")
				ci += 1
				if ci < 12: _brota("raiz", e.p, 1.2, 2.6)
		"cienaga":
			sfx.play("disparo")
			_suelo(pos + mira * 2.0, 3.6 * m_area(), 7.0, x, "humo", Color("8fd060"))
		"vela":
			hp = maxf(1.0, hp - mhp * 0.12)
			for k in 3: expl.append([pos + Vector2.from_angle(TAU * k / 3.0 + randf()) * 2.6, 3.4 * m_area(), x, fte])
		"colmena":
			sfx.play("disparo")
			for k in 16: proys.append({"f": fte, "p": pos, "v": Vector2.from_angle(TAU * k / 16.0) * 8.0, "d": x, "vida": 1.8, "bus": null, "pasa": 3, "hit": {}, "g": 1.0, "ti": "veneno"})
		"iman_a":
			sfx.play("campana"); fx(3, pos, 10.0, 0.8, Color(0.9, 0.5, 0.3, 0.4))
			for o: Array in orbes: o[2] = maxf(o[2], 1.0)
			for e in cerca(pos, 9.0): herir(e, x, (pos - e.p).limit_length(3.0) * 4.5, "impacto")
		"enjambre":
			sfx.play("fulgor")
			for k in 10:
				proys.append({"f": fte, "p": pos, "v": Vector2.from_angle(TAU * k / 10.0) * 9.0, "d": x, "vida": 2.6, "bus": mas_cerca(pos + Vector2.from_angle(TAU * k / 10.0) * 4.0, 13.0), "pasa": 0, "hit": {}})

func _artefactos(d: float) -> void:
	fte = "arte"
	drop_cd -= d
	voz_t -= d
	for i in 3: acd[i] = maxf(0.0, acd[i] - d)
	for b: Dictionary in bombas:
		b["t"] -= d
		b["n"].scale = Vector3.ONE * (1.0 + 0.25 * sin(b["t"] * 25.0))
		if b["t"] <= 0.0:
			sfx.play("estallido"); fx(0, b["p"], 3.0, 0.4, Color("ffa050")); sac = maxf(sac, 0.2)
			for e in cerca(b["p"], 2.5): herir(e, b["d"], (e.p - b["p"]).normalized() * 8.0)
			b["n"].queue_free()
	bombas = bombas.filter(func(b): return b["t"] > 0.0)
	for z: Dictionary in zonas:
		z["t"] -= d; z["c"] -= d
		if z["p"].distance_to(pos) < 3.4: hp = minf(mhp, hp + mhp * 0.035 * d)
		if z["c"] <= 0.0:
			z["c"] = 0.5
			for e in cerca(z["p"], 3.2): herir(e, z["d"])
		if z["t"] <= 0.0:
			z["n"].queue_free(); z["f"].queue_free()
	zonas = zonas.filter(func(z): return z["t"] > 0.0)
	if disco_e != null:
		escudo = maxf(0.0, escudo - d)
		disco_e.visible = escudo > 0.0
		disco_e.position = Vector3(pos.x, 0.5 + base_y, pos.y)
		if escudo > 0.0:
			for q: Dictionary in espor:
				if (q["p"] as Vector2).distance_to(pos) < 2.4:
					q["vida"] = 0.0
					proys.append({"f": fte, "p": q["p"], "v": -q["v"] * 2.0, "d": escudo_d, "vida": 1.5, "bus": mas_cerca(q["p"], 12.0), "pasa": 1, "hit": {}})

func _luc() -> Array:
	var out := []
	var n := lv("lucier")
	if n > 0:
		var k := 1 + n
		for i in k:
			out.append(pos + Vector2.from_angle(t * 2.6 + TAU * i / k) * (2.9 * m_area()))
			if lv("e_lucier") > 0: out.append(pos + Vector2.from_angle(-t * 1.9 + TAU * i / k) * (4.6 * m_area()))
	return out

func _proyectiles(d: float) -> void:
	for q: Dictionary in proys:
		q["vida"] -= d
		var ob: E = q["bus"]
		if ob != null:
			if ob.hp <= 0.0:
				ob = mas_cerca(q["p"], 8.0)
				q["bus"] = ob
			if ob != null:
				q["v"] = (q["v"] as Vector2).lerp((ob.p - q["p"]).normalized() * 13.0, minf(1, d * 9))
		q["p"] += q["v"] * d
		if q["vida"] > 0.0 and obs.toca(q["p"], q["d"]) and q["pasa"] <= 0: q["vida"] = 0.0
		for e in cerca(q["p"], 0.25):
			if not q["hit"].has(e):
				q["hit"][e] = 1
				if q.has("bola"):
					q["vida"] = 0.0
					break
				cargado = q.has("car"); fte = q["f"]
				if q.has("crit"): oculto_crit = true
				if q.has("hie"): _congela(e, q["hie"])
				if q.has("arco"): _toque(e, q["d"], (q["v"] as Vector2).normalized() * 3.0, "arco")
				else: herir(e, q["d"], (q["v"] as Vector2).normalized() * 3.0, q.get("ti", "luz"))
				cargado = false; oculto_crit = false
				q["pasa"] -= 1
				if q["pasa"] < 0:
					q["vida"] = 0.0
					break
	var apagan := []
	for q: Dictionary in proys:
		if q["vida"] <= 0.0 and q.has("bola"):
			fte = q["f"]
			_estalla(q["p"], q["bola"], q["d"], q.has("ar"), q["tp"] if q.get("tp", "") in ["hielo", "veneno", "luz"] else "")
			if q.has("acido"):
				for e in cerca(q["p"], q["bola"]): _envenena(e, q["acido"], 3.0)
			if q.has("fuego"): _suelo(q["p"], q["bola"] * 0.8, 3.5, q["fuego"], "quema", Color("ff7a4a"))
		elif q["vida"] <= 0.0 and (q.has("orbe") or q.has("tec")): apagan.append(q)
	proys = proys.filter(func(q): return q["vida"] > 0.0)
	for q: Dictionary in apagan:
		if q.has("tec"): q["tec"].impacta(q)
		else: hez.apaga(q)
	for q: Dictionary in espor:
		q["vida"] -= d
		q["p"] += q["v"] * d
		if world.mapa != null and not world.mapa.libre(q["p"]): q["vida"] = 0.0; continue          # los muros paran los disparos
		if (q["p"] as Vector2).distance_squared_to(pos) < 0.36 and esq <= 0.0 and alto < 0.9:
			if guardia and g_t < _par():
				proys.append({"f": fte, "p": pos, "v": -q["v"] * 2.2, "d": q["d"] * 3.0, "vida": 1.5, "bus": mas_cerca(pos, 12.0), "pasa": 1, "hit": {}}); proys[-1]["f"] = "armadura"
			causa = "disparos"; dano(q["d"])
			if q.get("frena", false): frenada = 1.2
			q["vida"] = 0.0
	if duo != null and duo.en_pie(1):
		for q: Dictionary in espor:
			if q["vida"] > 0.0 and (q["p"] as Vector2).distance_squared_to(duo.B["pos"]) < 0.36 and duo.B["esq"] <= 0.0 and duo.B["alto"] < 0.9:
				q["vida"] = 0.0; duo.con(1, func(): causa = "disparos"; dano(q["d"]))
	espor = espor.filter(func(q): return q["vida"] > 0.0)

func _recoger(d: float) -> void:
	var im := iman()
	for o: Array in orbes:
		var pp: Vector2 = pos if duo == null else duo.p(duo.cerca_de(o[0]))
		var dist: float = o[0].distance_to(pp)
		if dist < im or o[2] > 0.0:
			o[2] += d * 40.0
			o[0] = o[0].move_toward(pp, (4.0 + o[2]) * d)
			if dist < 0.5:
				if enc("armadura", "reparacion") > 0 and not acabado: hp = minf(mhp, hp + 0.1 * enc("armadura", "reparacion"))
				xp += int(float(o[1]) * (1.0 + bono("xp")) + (randf() if bono("xp") > 0.0 else 0.0))
				cuenta("ascuas")
				o[1] = 0
				sfx.play("ascua", 0.04)
	orbes = orbes.filter(func(o): return o[1] > 0)
	while xp >= xp_sig():
		xp -= xp_sig()
		niv += 1
		cuenta("niveles")
		if niv % 4 == 0: datos["chispas"] = int(datos["chispas"]) + 1
		pend += 1
		if duo != null: duo.B["pend"] += 1
	for x: Array in extras:
		x[0].rotation.y += d * 1.5
		x[0].position.y = world.ras(x[1]) + 0.15 + 0.12 * sin(t * 3.0)
		if x[1].distance_to(pos if duo == null else duo.p(duo.cerca_de(x[1]))) < 1.2:
			if x[2] == "frasco" and duo != null: for i in 2: if duo.en_pie(i): duo.con(i, func(): curar(mhp * 0.3))
			if x[2] == "frasco": curar(mhp * 0.3) if duo == null else null; cuenta("frascos")
			elif x[2] == "equipo": _guardar_botin(x[3])
			else:
				cuenta("cofres")
				pend += 2 if ret.amu == "avaro" else 1
				if duo != null: duo.B["pend"] += 1
				for o: Array in orbes: o[2] = 1.0
			sfx.play("nivel")
			x[0].queue_free()
			x[2] = ""
	extras = extras.filter(func(x): return x[2] != "")

# ---------- Mejoras ----------
func opciones(no := []) -> Array:
	var armas := niveles.keys().filter(func(k): return Data.MEJORAS[k].has("arma")).size()
	var l := []
	var evo := []
	for id: String in Data.MEJORAS:
		var m: Dictionary = Data.MEJORAS[id]
		if id == "brotes_a" and cl != "raizal": continue          # los brotes son de su golpe
		if m.has("sobra") or id in vetadas or id in no: continue
		if m.has("evo"):              # arma al máximo + su pasiva
			if Data.MEJORAS[m["evo"][0]].get("cl", cl) not in [cl, cl2]: continue
			if lv(id) == 0 and lv(m["evo"][0]) >= int(Data.MEJORAS[m["evo"][0]]["max"]) and lv(m["evo"][1]) > 0: evo.append(id)
			continue
		if m.has("cl") and m["cl"] != cl and m["cl"] != cl2 or m.has("para") and not cl in m["para"]: continue
		if m.has("gen") and _ya_propia(m): continue
		if lv(id) >= m["max"] or (m.has("arma") and lv(id) == 0 and armas >= ret.armas()):
			continue
		l.append(id)
		if m.has("arma") or m.has("cl"): l.append(id)    # armas y mejoras de clase salen el doble
	l.shuffle()
	evo.shuffle()
	var out := evo.slice(0, 1)
	for id: String in l:
		if out.size() >= 3: break
		if not out.has(id): out.append(id)
	if out.size() == 3 and not out.any(func(q): return Data.MEJORAS[q].has("arma") or Data.MEJORAS[q].has("cl") or Data.MEJORAS[q].has("evo")):
		for id: String in l:           # siempre una de ataque o de tu clase, si queda alguna
			if Data.MEJORAS[id].has("arma") or Data.MEJORAS[id].has("cl"): out[2] = id; break
	if out.size() < 3:                # ya no queda qué subir
		var so := Data.MEJORAS.keys().filter(func(k): return Data.MEJORAS[k].has("sobra") and lv(k) < int(Data.MEJORAS[k]["max"]))
		so.shuffle()
		out.append_array(so.slice(0, 3 - out.size()))
	if out.is_empty() and not no.is_empty(): return opciones()
	return out

## ¿Tu clase ya tiene una mejora propia de lo mismo?
func _ya_propia(m: Dictionary) -> bool:
	for id: String in Data.MEJORAS:
		var o: Dictionary = Data.MEJORAS[id]
		if o.get("cl", "") == cl and o.has("b") and (o["b"] as Dictionary).keys()[0] == (m["b"] as Dictionary).keys()[0]: return true
	return false

## Tira las tres cartas y saca otras (sin repetir si hay de sobra)
func baraja(viejas: Array) -> Array:
	if cli != null: cli.red.dice(["baraja"]); return viejas
	barajas -= 1
	return opciones(viejas)
## La mejora no vuelve a salir esta noche. Las que ya tienes se quedan en su nivel
func destierra(id: String) -> void:
	if cli != null: cli.red.dice(["destierra", id]); return
	destierros -= 1; vetadas.append(id)
func salta_mejora() -> void:
	if cli != null: cli.red.dice(["salta"]); return
	saltos -= 1; curar(mhp * 0.15); ful = minf(1.0, ful + 0.15)

func elegir(id: String) -> void:
	if cli != null: cli.red.dice(["elige", id]); return
	niveles[id] = mini(maxi(int(Data.MEJORAS[id]["max"]), lv(id) + 1), lv(id) + (2 if ret.amu == "llamas" and Data.MEJORAS[id].has("arma") else 1))
	if Data.MEJORAS[id].has("evo"):
		cuenta("evos")
		aviso.emit(Data.MEJORAS[id]["n"])
		sfx.play("fulgor")
	_bonos()

# ---------- Dibujo ----------
func _dibujar(d: float) -> void:
	var cnt := {}
	for id: String in mms: cnt[id] = 0
	var cl := {}
	for id: String in mms_l: cl[id] = 0
	var det := int(Data.aj["detalle"])
	var multitud := en.size() > 80
	for e in en:
		if acabado:
			e.cam = move_toward(e.cam, 0.0, d * 4.0)
			if e.b.has("vuela"): e.ph += float(e.b["paso"]) * d
		var mm: MultiMesh = mms[e.id]
		var c := cnt
		if mms_l.has(e.id) and (det == 0 or det == 1 and multitud and e.esc < 1.3 and e.p.distance_squared_to(pos) > r_det * r_det):
			mm = mms_l[e.id]
			c = cl
		var i: int = c[e.id]
		if i >= mm.instance_count: continue
		c[e.id] = i + 1
		var ba := Basis(Vector3.UP, e.rot)
		if absf(e.lad) > 0.02: ba *= Basis(Vector3.BACK, e.lad)
		if e.b.has("eco"): mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * 0.001), Vector3(e.p.x, -5.0, e.p.y))); continue
		if e.est == 6 and e.ult == "pasada": mm.set_instance_transform(i, Transform3D(ba.scaled(Vector3.ONE * e.esc), Vector3(e.p.x, 2.6, e.p.y))); mm.set_instance_custom_data(i, Color(e.ph, e.fl, 1.0, 0.0)); continue
		mm.set_instance_transform(i, Transform3D(ba.scaled(Vector3.ONE * e.esc), Vector3(e.p.x, (11.0 if e.b.has("vuelo") else -9.0) if e.est == 6 and e.b.has("ataques") else e.y, e.p.y)))
		mm.set_instance_custom_data(i, Color(e.ph, e.fl, e.cam, 0.0 if e.id == "muneco" else e.g + (10.0 if e.g > 0.0 and e.g < 10.0 and _especial(e) else 0.0)))
	if ban != null: ban.dibuja()
	# caen de lado, rebotan un poco y se hunden
	for q: Dictionary in caidos:
		q["t"] += d
		q["p"] += q["v"] * d
		q["v"] = (q["v"] as Vector2).lerp(Vector2.ZERO, minf(1.0, d * 6.0))
		var mm: MultiMesh = mms_l[q["id"]] if multitud and mms_l.has(q["id"]) else mms[q["id"]]
		var c: Dictionary = cl if multitud and mms_l.has(q["id"]) else cnt
		var i: int = c[q["id"]]
		if i >= mm.instance_count: continue
		c[q["id"]] = i + 1
		var u: float = q["t"] / q["dur"]
		var ca := u * u if u < 1.0 else 1.0 - 0.1 * absf(sin((u - 1.0) * PI * 1.6)) * exp(-(u - 1.0) * 2.5)
		var hun := smoothstep(q["dur"] + 0.45, q["dur"] + 1.0, q["t"])
		var y: float = q["r"] * 0.45 * ca - hun * (1.2 + q["r"]) * q["esc"] - (1.1 * minf(1.0, ca) if q["vuela"] else 0.0)
		mm.set_instance_transform(i, Transform3D((Basis(q["eje"], ca * 1.5) * Basis(Vector3.UP, q["rot"])).scaled(Vector3.ONE * q["esc"]), Vector3(q["p"].x, y + world.y(q["p"]), q["p"].y)))
		mm.set_instance_custom_data(i, Color(q["ph"], maxf(0.0, 0.8 - q["t"] * 4.0), 0.0, 0.0))
	caidos = caidos.filter(func(q): return q["t"] < q["dur"] + 1.0)
	var gasto := 0
	for id: String in mms:
		mms[id].visible_instance_count = cnt[id]
		gasto += int(cnt[id]) * int(tri.get(id, 0))
	r_det = clampf(r_det + (-0.12 if gasto > PRESU else 0.05 if gasto < PRESU * 0.8 else 0.0), 1.5, 16.0)
	cnts = cnt
	for id: String in mms_l:
		mms_l[id].visible_instance_count = cl[id]
		cnts[id] = int(cnt[id]) + int(cl[id])
	var n := mini(orbes.size(), 400)
	for i in n:
		var o: Array = orbes[i]
		var s := 0.8 + minf(1.4, sqrt(o[1]) * 0.18)
		mm_orbe.set_instance_transform(i, Transform3D(Basis(Vector3.UP, t * 2.0 + i).scaled(Vector3.ONE * s), Vector3(o[0].x, 0.08 * sin(t * 4.0 + i) + world.ras(o[0]), o[0].y)))
	mm_orbe.visible_instance_count = n
	n = 0
	var nf := 0
	var nq := 0
	var ntp := {}
	for q: Dictionary in proys:
		var ba := Basis(Vector3.UP, atan2(-q["v"].x, -q["v"].y))
		var po := Vector3(q["p"].x, 1.05 + maxf(0.0, world.y(q["p"])), q["p"].y)
		if q.has("arco"):                # flecha de verdad
			if nf < 90: mm_fle.set_instance_transform(nf, Transform3D((ba * tum).scaled(Vector3.ONE * 1.15), po)); nf += 1
		elif q.has("tp") and mm_tp.has(q["tp"]):
			var c: int = ntp.get(q["tp"], 0)
			if c < 60: mm_tp[q["tp"]].set_instance_transform(c, Transform3D(ba.scaled(Vector3.ONE * 1.5 * float(q.get("g", 0.8))), po + Vector3(0, 0.25, 0))); ntp[q["tp"]] = c + 1
		elif q.has("fue"):
			if nq < 60: mm_fue.set_instance_transform(nq, Transform3D((ba * tum).scaled(Vector3.ONE * 1.5 * float(q.get("g", 0.8))), po)); nq += 1
		elif n < 140:
			mm_proy.set_instance_transform(n, Transform3D(ba.scaled(Vector3.ONE * float(q.get("g", 1.7 if q["bus"] == null else 1.0))), po))
			n += 1
	mm_fle.visible_instance_count = nf
	for q: String in mm_tp: mm_tp[q].visible_instance_count = ntp.get(q, 0)
	mm_fue.visible_instance_count = nq
	nf = 0
	for e in en:
		if e.fri[0] >= 1.0 and nf < 60:
			var ca: AABB = mms[e.id].mesh.get_aabb()
			var ta := ca.size * e.esc * 1.06
			mm_hie.set_instance_transform(nf, Transform3D(Basis(Vector3.UP, e.rot) * Basis.from_scale(ta), Vector3(e.p.x, ta.y * 0.5 + e.y, e.p.y))); nf += 1
	mm_hie.visible_instance_count = nf
	for q: Vector2 in _luc() + (duo.luces if duo != null else []):
		mm_proy.set_instance_transform(n, Transform3D(Basis(Vector3.UP, t * 5.0).scaled(Vector3(1.3, 1.3, 0.8)), Vector3(q.x, 0.9 + base_y + 0.15 * sin(t * 6.0 + n), q.y)))
		n += 1
	mm_proy.visible_instance_count = n
	n = mini(espor.size(), 160)
	for i in n:
		mm_esp.set_instance_transform(i, Transform3D(Basis(), Vector3(espor[i]["p"].x, 0.8 + maxf(0.0, world.y(espor[i]["p"])), espor[i]["p"].y)))
	mm_esp.visible_instance_count = n
	for f: Array in fxs:
		f[2] += d
		f[1].set_shader_parameter("k", minf(1.0, f[2] / f[3]))
		if f[2] >= f[3]: f[0].queue_free()
	fxs = fxs.filter(func(f): return f[2] < f[3])
	if acabado:
		hero.final = -1 if hp <= 0.0 else 1
		hero.paso(d, 0.0, hero.yaw)
		if duo != null: duo.B["hero"].final = -1 if duo.B["hp"] <= 0.0 else 1; duo.B["hero"].paso(d, 0.0, duo.B["hero"].yaw)
	if acabado and hp <= 0.0:
		luz.light_energy = move_toward(luz.light_energy, 0.3, d * 2.0)
	sac = maxf(0, sac - d * 1.6)
	var vi := int(Data.aj["vista"])
	var o: Vector3 = [Vector3(0, 15.5, 11.5), Vector3(0, 20.5, 15.0), Vector3(0, 21.0, 4.0), Vector3(0, 14.5, 13.0), Vector3(0, 5.4, 7.6), Vector3(0, 3.0, 5.6)][vi]
	if vi == 3: giro_c = PI / 4.0
	elif vi < 4: giro_c = 0.0
	o = o.rotated(Vector3.UP, giro_c)
	if Data.aj["calma_luz"]: sac = minf(sac, 0.08)
	if not Data.aj["temblor"]: sac = 0.0
	fog_x = o.length() - 19.3 if vi < 4 else -5.0
	if pel == null or pel.fuerza <= 0.0:
		nieb = move_toward(nieb, noc.cerrada() if noc != null else 0.0, d * 0.3)
		env.fog_depth_begin = lerpf(19.0, 13.0, nieb) + fog_x
		env.fog_depth_end = lerpf(40.0, 29.0, nieb) + fog_x
	var ojo: Vector2 = pos if duo == null or duo.remoto else duo.medio()
	var foco := Vector3(ojo.x, 0.6 + base_y, ojo.y)
	if duo != null and not duo.remoto and vi < 4: o *= 1.0 + 0.035 * maxf(0.0, duo.p(0).distance_to(duo.p(1)) - 5.0)
	cam.position = cam.position.lerp(foco + o, minf(1, d * 9)) if cam.position.distance_to(foco + o) < 8.0 else foco + o
	cam.look_at(cam.position - o if vi < 4 else cam.position - o + (Vector3(0, 0.2, -2.6) if vi == 4 else Vector3(0, 0.95, -3.4)).rotated(Vector3.UP, giro_c))
	cam.fov = lerpf(cam.fov, 42.0 + float(Data.aj["fov"]) + (18.0 if vi == 5 else 0.0), minf(1.0, d * 8.0))
	cam.h_offset = randf_range(-1, 1) * sac * 0.4
	cam.v_offset = randf_range(-1, 1) * sac * 0.4
	if duo != null and cli == null: ojo = duo.medio()
	world.focus(Vector3(ojo.x, 0, ojo.y), cam.position)
	if gui != null: gui.tick(d)
	# La noche se cierra y al final amanece
	var x := t / dur if modo in ["noche", "calma"] else 1.0 if modo == "refugio" else minf(0.9, t / Data.DURACION) if modo == "sinfin" else 0.45
	var alba := smoothstep(0.93, 1.0, x)
	var noche := smoothstep(0.0, 0.5, x) * (1.0 - alba)
	if av != null: noche = av.negrura(); alba = (1.0 - noche) * 0.35
	sol.light_energy = lerpf(0.95, 0.4, noche) + alba * (0.7 if modo != "refugio" else 0.0)
	sol.light_color = Color(z["luz"]).lerp(Color("ffc59a"), maxf(alba, 0.35 * (1.0 - noche)))
	env.ambient_light_energy = lerpf(0.85, 0.5, noche) + alba * (0.4 if modo != "refugio" else 0.0)
	env.background_color = Color(z["cielo"]).lerp(Color("c98a6a"), alba)
	if noc != null:
		sol.light_energy *= noc.oscura(); env.ambient_light_energy *= noc.oscura()
		rojo = move_toward(rojo, 1.0 if noc.roja > 0.0 and not acabado else 0.0, d * 0.5)
		if rojo > 0.0:
			sol.light_color = sol.light_color.lerp(Color("ff5a48"), 0.8 * rojo)
			env.background_color = env.background_color.lerp(Color("3a0d12"), rojo)
	env.ambient_light_color = Color(z["amb"]).lerp(Color("b05a5a"), 0.6 * rojo)
	if nieb > 0.0: env.background_color = env.background_color.lerp(Color(z["amb"]) * 0.62, 0.7 * nieb)
	if pel == null or pel.fuerza <= 0.0: env.fog_light_color = env.background_color
	cie.paso(d)
