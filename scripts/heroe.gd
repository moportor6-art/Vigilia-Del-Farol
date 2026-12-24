extends Node3D
## Héroe articulado: cadera, torso, cabeza, espalda, dos manos y dos pies, cada uno con su movimiento.
## El arco no se lleva encima: aparece en la mano al disparar. (Sin class_name: llega por el actualizador.)

const U := 0.066
var n := {}                # piezas
var arma: MeshInstance3D
var arco: MeshInstance3D
var farol: Node3D
var ph := 0.0              # fase del paso
var corre := 0.0           # 0 quieto, 1 corriendo (suavizado)
var t := 0.0
var yaw := 0.0
var giro := 0.0            # inclinación al girar
var golpe := 1.0           # 0 a 1; 1 = sin golpe
var g_aim := 0.0
var reves := false          # el segundo golpe vuelve por el otro lado
var entero := false        # arma que da la vuelta completa
var tiro := 1.0
var t_aim := 0.0
var rueda := 0.0           # voltereta, 1 a 0
var pend := Vector2.ZERO   # péndulo del farol
var pend_v := Vector2.ZERO
var bebe := 1.0            # gestos, de 0 a 1
var alza := 1.0
var dolor := 1.0
var final := 0              # -1 cae, 1 celebra
var fin_t := 0.0
var fam := "espada"
var aire := 0.0             # salto, capa y guardia
var sube := 0.0
var planea := false
var nada := false          # agua honda
var escala := false        # sube un escalón
var nt := 0.0
var nk := 0.0
var ek := 0.0
var guardia := false
var rota := false
var montada := false
var cub := 0.0
var cadena := 1
var carga := -1.0          # golpe cargado, 0 a 1
var pose := 0               # pose de victoria
var frasco: MeshInstance3D
var con_escudo := false
var esc_r := 0
var escudo: MeshInstance3D  # solo el Guardián
var hace := ""              # gesto en bucle: baila, sienta, acaricia, laud...
var ha := ""
var ha_w := 0.0
var ha_t := 0.0
var rota_t := 0.0
var toca: MeshInstance3D
var ala: MeshInstance3D      # planeador
var ala_k := 0.0
const Golpes := preload("res://scripts/golpes.gd")
var base := ""              # arma que lleva (clave de Golpes.ARMA)
var tira := ""              # "arco" o "ballesta": lo lleva siempre en la mano
var postura := "pose_sword1"
var clip := ""              # golpe de Veloren en marcha
var cx := 0.0               # 0 a 3
var ct := [0.15, 0.1, 0.2]  # segundos de cada fase
var c_aim := 0.0
var c_arco := false
var c_w := 0.0
var c_dir := 0.0            # rumbo del golpe en el mundo
var poder_c := ""
var brilla := Color("fff0c8")
var est: MeshInstance3D     # estela del filo
var est_p := []
var plano := 1.0
var aj_arma := Transform3D()
var aj_arco := Transform3D()
var cap := 0.0
var cap_v := 0.0

func _nudo(id: String, padre: Node3D, p: Vector3) -> Node3D:
	var x := Node3D.new()
	x.position = p
	padre.add_child(x)
	n[id] = x
	return x

func _init() -> void:
	var r := _nudo("raiz", self, Vector3.ZERO)
	var c := _nudo("cadera", r, Vector3(0, 3 * U, 0))
	var to := _nudo("torso", c, Vector3(0, 3 * U, 0))
	_nudo("cabeza", to, Vector3(0, 9 * U, 0))
	_nudo("espalda", to, Vector3(0, 9.25 * U, 3.1 * U))
	_nudo("faldon", n["espalda"], Vector3(0, -5.6 * U, 0))
	_nudo("manoi", to, Vector3(-7 * U, 2.5 * U, 0))
	_nudo("manod", to, Vector3(7 * U, 2.5 * U, 0))
	_nudo("piei", r, Vector3(-3.4 * U, 2 * U, -0.5 * U))
	_nudo("pied", r, Vector3(3.4 * U, 2 * U, -0.5 * U))
	farol = _nudo("farol", n["manoi"], Vector3(0, -0.04, 0))

func _malla(padre: Node3D, m: Mesh, mt: Material) -> MeshInstance3D:
	var i := MeshInstance3D.new()
	i.mesh = m
	i.material_override = mt
	i.layers = 2              # su propia luz: el farol del suelo quemaría la ropa clara
	padre.add_child(i)
	return i

## a = aspecto del personaje (ver Pjs)
func vestir(a: Dictionary, m_arma: Mesh, m_arco: Mesh, mt: Material) -> void:
	for id: String in n:
		for h in n[id].get_children():
			if h is MeshInstance3D: h.queue_free()
	var ro: Dictionary = a["ropa"]
	var ti: Dictionary = a["tintes"]
	var k := "%d%d" % [a["cab"], a["cuerpo"]]
	var pon := func(donde: String, id: String, tinte := "", tapa := AABB()) -> MeshInstance3D:
		return _malla(n[donde], Art.pieza(id, a, tinte, tapa), mt) if FileAccess.file_exists("res://modelos/q_%s.malla.res.bin" % id) else null
	pon.call("cabeza", "cab_" + k)
	pon.call("cabeza", "ojo_" + str(a["ojo"]))
	var tapa := AABB()
	if ro["sombrero"] != "":
		var so: MeshInstance3D = pon.call("cabeza", "sombrero_" + ro["sombrero"], ti.get("sombrero", ""))
		var p: Array = Piezas.SOMBRERO_POS[ro["sombrero"]].get(k, [0, 0, 0])
		so.position = Vector3(p[0], p[1], p[2])
		var q: Array = Piezas.HUECO.get(ro["sombrero"], [])
		if not q.is_empty(): tapa = AABB(Vector3(q[0], q[1], q[2]) + so.position, Vector3(q[3], q[4], q[5])).grow(0.02)
	if a["pelo_f"] != "": pon.call("cabeza", "pelo_" + a["pelo_f"], "", tapa)
	if a["barba"] != "": pon.call("cabeza", "barba_" + a["barba"])
	if a["acc"] != "": pon.call("cabeza", "acc_" + a["acc"])
	pon.call("torso", "pecho_" + ro["pecho"], ti.get("pecho", ""))
	pon.call("cadera", "pantalon_" + ro["pantalon"], ti.get("pantalon", ""))
	if ro["cinturon"] != "": pon.call("cadera", "cinturon_" + ro["cinturon"], ti.get("cinturon", ""))
	for l: Array in [["i", "manoi", "piei"], ["d", "manod", "pied"]]:
		pon.call(l[1], "guantes_%s_%s" % [ro["guantes"], l[0]], ti.get("guantes", ""))
		pon.call(l[2], "botas_%s_%s" % [ro["botas"], l[0]], ti.get("botas", ""))
		if ro["hombreras"] != "": pon.call("torso", "hombreras_%s_%s" % [ro["hombreras"], l[0]], ti.get("hombreras", ""))
	if ro["espalda"] != "":
		pon.call("espalda", "espalda_%s_a" % ro["espalda"], ti.get("espalda", ""))
		pon.call("faldon", "espalda_%s_b" % ro["espalda"], ti.get("espalda", ""))
	pose = int(a.get("pose", 0))
	var fv: String = a.get("farol", "mio")
	if fv == "": fv = "mio"
	var f := _malla(farol, Art.farol(a["llama"]) if fv == "mio" else Art.archivo("x_f_" + fv), mt)
	ala = _malla(n["raiz"], Art.archivo("x_v_" + (a["ala"] if a.get("ala", "") != "" else "basic_red")), mt)
	ala.visible = false
	f.scale = Vector3.ONE * 0.6
	f.position = Vector3(0, -0.72, 0.24)     # cuelga del asa
	arma = _malla(n["manod"], m_arma, mt)
	aj_arma = Golpes.ajuste(base, m_arma, Golpes.TAMANO[int(Data.aj["t_arma"])])
	var alt := m_arco.get_aabb().size.y
	aj_arco = Transform3D(Basis().scaled(Vector3.ONE * maxf(1.0, 1.4 / alt) * (1.0 + 0.5 * (Golpes.TAMANO[int(Data.aj["t_arma"])] - 1.0))), Vector3.ZERO)
	arma.rotation.x = -0.75
	arma.position = Vector3(0, -0.06, -0.06)
	frasco = _malla(n["manoi"], Art.prop("frasco"), mt)
	frasco.scale = Vector3.ONE * 0.55
	frasco.position = Vector3(0, -0.05, -0.08)
	frasco.visible = false
	escudo = null
	if con_escudo and tira == "" and Golpes.una_mano(postura):
		escudo = _malla(n["manoi"], Art.archivo("x_a_shield_wood_%d" % esc_r), mt)
	toca = null; ha = ""; ha_w = 0.0
	# a dos manos el farol cuelga del cinto
	var suelta: bool = Golpes.una_mano(postura) and tira == "" and escudo == null
	if farol.get_parent() != (n["manoi"] if suelta else n["cadera"]):
		farol.get_parent().remove_child(farol)
		(n["manoi"] if suelta else n["cadera"]).add_child(farol)
	farol.position = Vector3(0, -0.04, 0) if suelta else Vector3(-6.2 * U, 1.0 * U, 1.0 * U)
	f.scale = Vector3.ONE * (0.6 if suelta else 0.45); f.position = Vector3(0, -0.72, 0.24) * (1.0 if suelta else 0.75)
	if fv != "mio": f.scale = Vector3.ONE * (1.0 if suelta else 0.8); f.position = Vector3.ZERO
	arco = _malla(n["manoi"], m_arco, mt)
	arco.position.y = -m_arco.get_aabb().get_center().y     # se agarra por el centro
	arco.visible = false

## Golpe de Veloren: devuelve los segundos que tarda en llegar
func lanza_clip(c: String, dir: Vector2, tope: float, con_arco := false, desde := 0.0) -> float:
	if not Golpes.hay(c): return 0.0
	clip = c; cx = desde; est_p.clear(); c_arco = con_arco
	ct = Golpes.tiempos(c)
	ct[0] = clampf(ct[0], 0.08, 0.16); ct[1] = clampf(ct[1] * 1.3, 0.1, 0.32); ct[2] = clampf(ct[2], 0.12, 0.4)
	var k := minf(1.0, tope / (ct[0] + ct[1] + ct[2]))
	for i in 3: ct[i] *= k
	c_dir = atan2(-dir.x, -dir.y)
	return ct[0] * (1.0 - desde) + ct[1] * 0.35

func atacar(dir: Vector2, vuelta: bool) -> void:
	golpe = 0.0
	entero = vuelta
	reves = cadena == 2 and not vuelta
	g_aim = wrapf(atan2(-dir.x, -dir.y) - yaw, -PI, PI)

## Gesto de una vez: recoger, lanzar
func gesto(c: String, segundos: float) -> void:
	if clip != "" and not clip in Golpes.GESTO: return
	clip = c; cx = 0.0; est_p.clear(); c_arco = false
	for i in 3: ct[i] = segundos / 3.0
	c_dir = yaw

func disparar(dir: Vector2) -> void:
	tiro = 0.0
	t_aim = wrapf(atan2(-dir.x, -dir.y) - yaw, -PI, PI)

## d: segundos, vel: velocidad en metros por segundo, rumbo: ángulo al que mira
var u_vel := 0.0
var u_rum := 0.0
func paso(d: float, vel: float, rumbo: float) -> void:
	u_vel = vel; u_rum = rumbo
	t += d
	if clip != "":
		cx += d / maxf(0.01, ct[mini(2, int(cx))])
		if cx >= 3.0: clip = ""
	var antes := yaw
	yaw = lerp_angle(yaw, rumbo, 1.0 - exp(-d * 13.0))
	rotation.y = yaw
	var vg := wrapf(yaw - antes, -PI, PI) / maxf(d, 0.001)
	giro = lerpf(giro, clampf(vg * 0.035, -0.28, 0.28) * corre, 1.0 - exp(-d * 9.0))
	corre = lerpf(corre, clampf(vel / 4.0, 0.0, 1.0), 1.0 - exp(-d * 11.0))
	if vel > 0.3 and rueda <= 0.0: ph = wrapf(ph + vel * d * (2.0 if Golpes.hay("corre") else 2.9), 0.0, TAU)
	var k := corre
	var s := sin(ph)
	var c := cos(ph)
	var resp := sin(t * 2.1) * (1.0 - k)
	# pies: avanzan levantados y vuelven pegados al suelo
	for q: Array in [["piei", 0.0, -1.0], ["pied", PI, 1.0]]:
		var a := ph + float(q[1])
		var pie: Node3D = n[q[0]]
		pie.position = Vector3((3.4 - 0.6 * k) * U * float(q[2]), 2 * U + maxf(0.0, sin(a)) * 0.2 * k, -0.5 * U + cos(a) * 0.3 * k)
		pie.rotation = Vector3((-0.55 * cos(a) - 0.1 + 0.35 * maxf(0.0, -cos(a))) * k, 0, 0)
	# cuerpo: sube entre pasos, se inclina hacia delante y en las curvas
	var ca: Node3D = n["cadera"]
	ca.position = Vector3(s * 0.02 * k, 3 * U + (s * s * 0.075 - 0.02) * k + resp * 0.008, 0)
	ca.rotation = Vector3(-0.13 * k, c * 0.16 * k, giro + s * 0.04 * k)
	var tor := Vector3(-0.1 * k + resp * 0.012, -c * 0.34 * k, 0)
	var cabeza := Vector3(0.17 * k - resp * 0.015, c * 0.18 * k, -giro * 0.6)
	# manos: contrarias a los pies
	var mi := Vector3(-7 * U, 2.5 * U + (0.05 + 0.03 * absf(c)) * k + resp * 0.012, -c * -0.2 * k - 0.03)
	var md := Vector3(7 * U, 2.5 * U + (0.05 + 0.03 * absf(c)) * k + resp * 0.012, -c * 0.16 * k - 0.03)
	var ri := Vector3(-c * -0.5 * k, 0, 0)
	var rd := Vector3(c * 0.35 * k + 0.25 * k, 0, 0)
	# postura según el arma: hacha y mazo al hombro, daga baja y adelantada
	if fam in ["hacha", "mazo"]:
		md += Vector3(-0.03, 2.2 * U, -0.1); rd.x = 1.35 + rd.x * 0.25; rd.z = -0.35
	elif fam == "baston":
		md += Vector3(0.04, 1.8 * U, -0.16); rd.x = 0.72 + rd.x * 0.2
	elif fam == "daga":
		md += Vector3(-0.05, 0.6 * U, -0.14); rd.x -= 0.55; tor.x -= 0.07
	# tajo: barre alrededor del cuerpo y arrastra al torso
	if golpe < 1.0:
		golpe = minf(1.0, golpe + d / (0.42 if entero else 0.34))
		var e := 1.0 - pow(1.0 - minf(1.0, golpe / 0.6), 3.0)
		var w := 1.0 - smoothstep(0.6, 1.0, golpe)
		var ap := clampf(g_aim, -1.7, 1.7)
		var barrido := lerpf(-1.0, TAU - 1.0, e) if entero else lerpf(1.35, -1.25, e) if reves else lerpf(-1.6 if cadena == 3 else -1.25, 1.7 if cadena == 3 else 1.35, e)
		tor.y = lerpf(tor.y, ap + (barrido if entero else barrido * 0.45), w)
		cabeza.y = lerpf(cabeza.y, -barrido * 0.3 if not entero else 0.0, w)
		var br := 0.0 if entero else barrido * 0.75
		if fam == "mazo":            # de arriba abajo
			var q := smoothstep(0.25, 0.6, golpe)
			tor.y = lerpf(tor.y, ap, w)
			tor.x = lerpf(tor.x, lerpf(0.25, -0.5, q), w)
			md = md.lerp(Vector3(0.1, lerpf(12.0, 1.5, q) * U, lerpf(0.0, -0.6, q)), w)
			mi = mi.lerp(Vector3(-0.1, lerpf(11.0, 1.0, q) * U, lerpf(-0.05, -0.5, q)), w * 0.9)
			rd = rd.lerp(Vector3(lerpf(1.3, -1.2, q), 0, 0), w)
		elif fam == "baston":        # apunta y lanza
			var q := sin(minf(1.0, golpe / 0.7) * PI)
			tor.y = lerpf(tor.y, ap, w)
			tor.x -= 0.15 * q
			md = md.lerp(Vector3(0.22, (6.0 + 3.0 * q) * U, -0.3 - 0.3 * q), w)
			rd = rd.lerp(Vector3(0.72 - 0.9 * q, 0, 0), w)
		elif fam == "daga":          # estocada
			var q := sin(minf(1.0, golpe / 0.7) * PI)
			tor.y = lerpf(tor.y, ap + 0.5 * q, w)
			tor.x -= 0.22 * q
			md = md.lerp(Vector3(0.16, 4.5 * U, -0.25 - 0.55 * q), w)
			rd = rd.lerp(Vector3(-0.85, 0.0, 0), w)
		else:
			md = md.lerp(Vector3(-sin(br) * 0.56, 4.2 * U, -cos(br) * 0.56), w)
			rd = rd.lerp(Vector3(-0.75, br, 0), w)
			tor.x -= 0.12 * w * sin(golpe * PI)
	# disparo: el arco aparece en la mano izquierda, apunta y se guarda
	if tiro < 1.0:
		tiro = minf(1.0, tiro + d / 0.42)
		var w := smoothstep(0.0, 0.12, tiro) * (1.0 - smoothstep(0.72, 1.0, tiro))
		var ap := clampf(t_aim, -2.1, 2.1)
		if golpe >= 1.0: tor.y = lerpf(tor.y, ap * 0.5, w)
		var br := ap - tor.y
		mi = mi.lerp(Vector3(-sin(br) * 0.52 - 0.08, 5.5 * U, -cos(br) * 0.52), w)
		ri = ri.lerp(Vector3(0, br, 0), w)
		if golpe >= 1.0: md = md.lerp(Vector3(0.18, 5.5 * U, -0.2 + 0.22 * smoothstep(0.1, 0.3, tiro)), w * 0.8)
	arco.visible = tiro < 0.86
	arco.scale = Vector3.ONE * maxf(0.01, smoothstep(0.0, 0.08, tiro) * (1.0 - smoothstep(0.74, 0.86, tiro)))
	# guardia: arma cruzada delante; si se rompe, se tambalea
	cub = move_toward(cub, 1.0 if guardia else 0.0, d * 9.0)
	if cub > 0.0 and golpe >= 1.0:
		md = md.lerp(Vector3(0.24, 7.5 * U, -0.5), cub)
		rd = rd.lerp(Vector3(0.75, 0.0, 1.1), cub)
		mi = mi.lerp(Vector3(-0.3, 6.5 * U, -0.44), cub)
		tor.x -= 0.1 * cub; tor.y = lerpf(tor.y, 0.25, cub); cabeza.x += 0.1 * cub
		ca.position.y -= 0.05 * cub
	if rota and not Golpes.hay("aturdido"): cabeza.z += sin(t * 11.0) * 0.25; tor.z += sin(t * 9.0) * 0.12; tor.x += 0.2
	# a lomos: piernas abiertas y quietas, manos a las riendas
	if montada:
		for q: Array in [["piei", -1.0], ["pied", 1.0]]:
			n[q[0]].position = Vector3(5.2 * U * float(q[1]), 1.2 * U, -1.4 * U); n[q[0]].rotation = Vector3(0.25, 0, 0.35 * float(q[1]))
		ca.position.y = 2.6 * U; ca.rotation.x = -0.06; tor.y *= 0.4
		if golpe >= 1.0 and tiro >= 1.0: md = Vector3(0.14, 3.4 * U, -0.36); mi = Vector3(-0.14, 3.4 * U, -0.36); rd = Vector3(0.9, 0, 0)
	# en el aire: encoge al subir, estira al caer; con la capa abierta, brazos en alto
	if aire > 0.02:
		var w := smoothstep(0.0, 0.3, aire)
		for q: String in ["piei", "pied"]:
			var m := 1.0 if q == "piei" else -1.0
			n[q].position = n[q].position.lerp(Vector3(n[q].position.x, 2.0 * U + (0.16 if sube > 0.0 else 0.05), -0.12 * m), w)
			n[q].rotation.x = lerpf(n[q].rotation.x, -0.5 if sube < 0.0 else 0.3 * m, w)
		if planea:
			mi = mi.lerp(Vector3(-0.5, 16.0 * U, 0.12), w); md = md.lerp(Vector3(0.5, 16.0 * U, 0.12), w)
			tor.x -= 0.35 * w; cabeza.x += 0.3 * w
			for q: String in ["piei", "pied"]: n[q].position.z += 0.22 * w
			cap_v += 60.0 * d
		elif golpe >= 1.0:
			mi = mi.lerp(Vector3(-0.6, 7.0 * U, 0), w * 0.8); md = md.lerp(Vector3(0.58, 6.5 * U, 0), w * 0.6)
	if carga >= 0.0 and golpe >= 1.0:       # recoge fuerza: arma atrás y cuerpo bajo
		var w := smoothstep(0.0, 0.3, carga)
		tor.y = lerpf(tor.y, -0.7, w); cabeza.y = lerpf(cabeza.y, 0.6, w); tor.x -= 0.14 * w
		ca.position.y -= 0.05 * w
		md = md.lerp(Vector3(0.5, 4.0 * U, 0.28) + Vector3(randf(), randf(), randf()) * 0.02 * minf(1.0, carga), w)
		rd = rd.lerp(Vector3(1.4, 0, -0.5), w)
	# tisana: el frasco sube a la boca y la cabeza se echa atrás
	frasco.visible = bebe < 1.0
	farol.visible = not frasco.visible
	if bebe < 1.0:
		bebe = minf(1.0, bebe + d / 0.75)
		var w := smoothstep(0.0, 0.25, bebe) * (1.0 - smoothstep(0.78, 1.0, bebe))
		mi = mi.lerp(Vector3(-0.1, 10.0 * U, -0.42), w)
		ri = ri.lerp(Vector3(1.5, 0, 0), w)
		cabeza.x = lerpf(cabeza.x, 0.38, w)
		tor.x += 0.1 * w
	# artefacto o fulgor: levanta el farol
	if alza < 1.0:
		alza = minf(1.0, alza + d / 0.6)
		var w := smoothstep(0.0, 0.2, alza) * (1.0 - smoothstep(0.6, 1.0, alza))
		mi = mi.lerp(Vector3(-0.36, 15.0 * U, -0.22), w)
		cabeza.x = lerpf(cabeza.x, 0.25, w)
		tor.x += 0.12 * w
	# golpe recibido: se encoge
	if dolor < 1.0:
		dolor = minf(1.0, dolor + d / 0.32)
		var w := sin(sqrt(dolor) * PI)
		tor.x += 0.32 * w
		cabeza.x -= 0.45 * w
		ca.position.y -= 0.05 * w
		mi += Vector3(0.1, 0.1, -0.12) * w
	# final: celebra saltando o cae de rodillas y luego al suelo
	var caida := 0.0
	if final != 0: fin_t += d
	if final > 0:
		var br := absf(sin(fin_t * 5.0)) if pose == 0 else 0.0
		ca.position.y += br * 0.2
		for q: String in ["piei", "pied"]: n[q].position.y += br * 0.2
		mi = mi.lerp(Vector3(-0.42, (13.0 + 2.0 * br) * U, -0.1), smoothstep(0.0, 0.3, fin_t))
		md = md.lerp(Vector3(0.42, (13.0 + 2.0 * br) * U, -0.1), smoothstep(0.0, 0.3, fin_t))
		rd = rd.lerp(Vector3(0.5, 0, 0), smoothstep(0.0, 0.3, fin_t))
		cabeza.x += 0.2
		var e := smoothstep(0.0, 0.4, fin_t)
		match pose:
			1:      # alza el farol, firme
				mi = mi.lerp(Vector3(-0.3, 17.0 * U, -0.1), e); md = md.lerp(Vector3(7 * U, 2.5 * U, -0.05), e); rd = rd.lerp(Vector3(-0.5, 0, 0), e)
			2:      # reverencia
				var q := e * (0.5 + 0.5 * sin(fin_t * 2.0))
				tor.x = lerpf(tor.x, -0.8 * q, e); cabeza.x = -0.3 * q
				mi = mi.lerp(Vector3(-0.62, 5.0 * U, 0.1), e); md = md.lerp(Vector3(0.05, 4.0 * U, -0.36), e)
	elif final < 0:
		var ro := smoothstep(0.0, 0.35, fin_t)
		caida = pow(clampf((fin_t - 0.45) / 0.45, 0.0, 1.0), 2.0)
		ca.position.y -= 0.12 * ro
		tor.x -= 0.35 * ro * (1.0 - caida)
		cabeza.x -= 0.5 * ro * (1.0 - caida)
		for q: String in ["piei", "pied"]:
			n[q].rotation.x = -1.3 * ro
			n[q].position.z += 0.12 * ro
		mi = mi.lerp(Vector3(-0.52, 3.0 * U, -0.15), ro)
		md = md.lerp(Vector3(0.52, 3.0 * U, -0.15), ro)
		rd = rd.lerp(Vector3(-0.8, -0.6, 0), ro)
	hace = {3: "baila", 4: "sienta", 5: "laud", 6: "flauta", 7: "tambor", 8: "habla"}.get(pose, "") if final > 0 else "" if final < 0 or k > 0.1 or clip != "" else hace
	n["torso"].rotation = tor
	n["cabeza"].rotation = cabeza
	n["cabeza"].position = Vector3(0, 9 * U, 0)
	n["torso"].position = Vector3(0, 3 * U, 0)
	n["manoi"].position = mi; n["manoi"].rotation = ri
	n["manod"].position = md; n["manod"].rotation = rd
	if escudo != null: escudo.transform = Transform3D(Basis().scaled(Vector3.ONE * U / 0.05 * 1.15), Vector3(-1.6 * U, 0.5 * U, -0.5 * U))
	arma.transform = Transform3D(Basis(Vector3.RIGHT, -0.75), Vector3(0, -0.06, -0.06))
	_veloren(d, k, c, resp)
	# en reposo la hoja enseña la cara a la cámara; al golpear vuelve a cortar de filo
	plano = move_toward(plano, 0.0 if clip != "" or carga >= 0.0 or guardia else 1.0, d * 7.0)
	var pl := plano * (1.15 if base in Golpes.HOJA else 0.0)
	arma.transform = arma.transform * Transform3D(Basis(Vector3.UP, pl), Vector3.ZERO) * aj_arma
	if arco.visible: arco.transform = arco.transform * aj_arco
	_estela(d)
	# planeador: se abre sobre las manos
	ala_k = move_toward(ala_k, 1.0 if planea else 0.0, d * 5.0)
	ala.visible = ala_k > 0.01
	if ala.visible: ala.transform = Transform3D(Basis(Vector3.RIGHT, -0.16) * Basis(Vector3(0, 0, 1), giro * 0.8) * Basis().scaled(Vector3(ala_k, 1.0, ala_k) * 0.82), Vector3(0, 1.5, 0.05))
	# capa y farol: siguen con retraso
	cap_v += ((0.5 * k + 0.08 * absf(s) * k + 0.03 * resp) - cap) * 90.0 * d - cap_v * 9.0 * d
	cap += cap_v * d
	n["espalda"].rotation = Vector3(-clampf(cap, -0.05, 0.9 if not planea else 2.2) * (0.6 if not planea else 1.0) - 0.05, 0, giro * 0.5)
	n["faldon"].rotation = Vector3(-clampf(cap + cap_v * 0.06, -0.05, 1.0) * 0.8 - 0.04, 0, 0)
	var meta := Vector2(0.35 * k + 0.12 * c * k, clampf(vg * 0.05, -0.5, 0.5))
	pend_v += (meta - pend) * 70.0 * d - pend_v * 5.0 * d
	pend = (pend + pend_v * d).limit_length(0.9)
	farol.global_basis = Basis(Vector3.UP, yaw) * Basis.from_euler(Vector3(-pend.x, 0, pend.y)) * Basis().scaled(scale)
	# voltereta: gira sobre el centro del cuerpo, encogido
	var r: Node3D = n["raiz"]
	if rueda > 0.0:
		var u := 1.0 - rueda
		var a := -TAU * smoothstep(0.0, 1.0, u)
		var enc := sin(PI * u)
		var cen := Vector3(0, 0.62, 0)
		r.basis = Basis(Vector3.RIGHT, a)
		r.position = cen - r.basis * cen + Vector3(0, enc * 0.22, 0)
		ca.position.y -= enc * 0.06
		n["cabeza"].rotation.x = -0.7 * enc
		for q: String in ["piei", "pied"]:
			n[q].position += Vector3(0, 0.2, -0.22) * enc
			n[q].rotation.x = 0.8 * enc
		for q: String in ["manoi", "manod"]: n[q].position = n[q].position.lerp(Vector3(signf(n[q].position.x) * 0.3, 1.5 * U, -0.36), enc)
	else:
		r.transform = Transform3D(Basis(Vector3.RIGHT, -1.5 * caida), Vector3(0, 0.2 * caida, 0.5 * caida))

## Postura y golpes de Veloren por encima del paso
func _veloren(d: float, k: float, c: float, resp: float) -> void:
	# gestos que mandan sobre la postura
	var libre := 1.0
	if final != 0 or planea: libre = 0.0
	elif carga >= 0.0: libre = 0.0
	elif bebe < 1.0 or alza < 1.0: libre = 0.0
	elif guardia or cub > 0.0: libre = 1.0 - cub
	elif montada and clip == "": libre = 0.0
	c_w = move_toward(c_w, libre, d * 9.0)
	var to: Node3D = n["torso"]
	var ca: Node3D = n["cadera"]
	# carrera de Veloren: cadera, pies, torso y cabeza; las manos, solo si van libres
	if k > 0.01 and not montada and rueda <= 0.0 and final == 0 and Golpes.hay("corre"):
		var p := Golpes.pose("corre", ph / TAU * 3.0)
		var w := k * (1.0 - smoothstep(0.0, 0.25, aire))
		var inc := Transform3D(Basis(Vector3(0, 0, 1), giro * 0.7), Vector3.ZERO)
		_mezcla(ca, inc * p[2], w)
		_mezcla(n["piei"], p[5], w); _mezcla(n["pied"], p[6], w)
		_mezcla(to, ca.transform.affine_inverse() * inc * p[0], w * c_w)
		_mezcla(n["cabeza"], p[0].affine_inverse() * p[1], w * c_w)
		_mezcla(n["manoi"], p[0].affine_inverse() * p[3], w * c_w)
	if aire > 0.02 and not montada and Golpes.hay("cae") and final == 0:
		var q := "planea" if planea else "sube" if sube > 0.0 else "cae"
		_gesto(Golpes.pose(q, Golpes.vuelta(q, t)), smoothstep(0.0, 0.3, aire) * (1.0 if clip == "" else 0.0), planea)
	elif montada and Golpes.hay("monta"):
		var q := "monta_c" if k > 0.3 else "monta"
		_gesto(Golpes.pose(q, Golpes.vuelta(q, t)), 1.0 if clip == "" else 0.0, false)
	nk = move_toward(nk, 1.0 if nada and final == 0 else 0.0, d * 5.0); ek = move_toward(ek, 1.0 if escala and final == 0 and nk <= 0.0 else 0.0, d * 9.0)
	if nk > 0.0 or ek > 0.0:
		var q := "nada" if nk > 0.0 else "trepa"
		if Golpes.hay(q): nt += d * (0.45 + 0.9 * k); _gesto(Golpes.pose(q, Golpes.vuelta(q, nt)), maxf(nk, ek) * (1.0 if clip == "" else 0.3), true)
	if rota and Golpes.hay("aturdido"):
		rota_t = minf(3.0, rota_t + d * 3.0 / 1.3)
		_gesto(Golpes.pose("aturdido", rota_t), smoothstep(0.0, 0.2, rota_t), false)
	else: rota_t = 0.0
	# gestos en bucle: bailar, sentarse, acariciar, tocar
	if hace != "" and hace != ha and ha_w <= 0.0: ha = hace; ha_t = 0.0; _instrumento()
	ha_w = move_toward(ha_w, 1.0 if hace != "" and hace == ha else 0.0, d * 5.0)
	if ha_w > 0.0:
		ha_t += d
		var p := Golpes.pose(ha, Golpes.vuelta(ha, ha_t))
		_gesto(p, ha_w, true)
		arma.visible = tira == "" and not ha in ["laud", "flauta", "tambor", "baila", "sienta", "duerme"]
		if toca != null:
			toca.visible = ha_w > 0.5
			toca.transform = p[0].affine_inverse() * p[7] * Transform3D(Basis().scaled(Vector3.ONE * U / 0.05), Golpes.TOCA[ha][1] * U)
		return
	elif toca != null: toca.queue_free(); toca = null
	elif tira == "": arma.visible = true
	if c_w > 0.001 and Golpes.hay(postura):
		var p := Golpes.pose(postura if tira == "" else "pose_bow2")
		var inv := p[0].affine_inverse()
		var bam := Vector3(0, 0.02 * absf(c) * k + resp * 0.012, 0)
		_mezcla(n["manod"], Transform3D(Basis(), bam) * inv * p[4], c_w)
		if tira != "" or not Golpes.una_mano(postura): _mezcla(n["manoi"], Transform3D(Basis(), bam) * inv * p[3], c_w)
		if tira == "": _mezcla(arma, (inv * p[4]).affine_inverse() * inv * p[7], c_w)
		else: _mezcla(arco, (inv * p[3]).affine_inverse() * inv * p[7] * _centro_arco(), c_w)
	if tira != "":
		arco.visible = bebe >= 1.0 and final == 0
		arco.scale = Vector3.ONE
		arma.visible = clip != "" and not c_arco
	if clip == "" and carga >= 0.0 and Golpes.hay(poder_c):      # cargar = quedarse en la preparación del golpe
		var q := Golpes.pose(poder_c, 0.95 * smoothstep(0.0, 0.35, carga))
		_cuerpo(q, 0.0, smoothstep(0.0, 0.12, carga), k, tira != "", not Golpes.una_mano(poder_c))
	elif clip == "" and cub > 0.0 and escudo != null:      # el escudo por delante y la maza lista atrás
		_escudo_al_frente(cub)
		n["manod"].position = n["manod"].position.lerp(Vector3(0.5, 5.0 * U, 0.12), cub)
	elif clip == "" and cub > 0.0 and tira == "" and Golpes.GUARDIA.has(postura):
		var g: String = Golpes.GUARDIA[postura]
		_cuerpo(Golpes.pose(g, 1.0), 0.0, cub, k, false, not Golpes.una_mano(g))
	if clip == "": return
	# entra rápido, se va al recoger; el cuerpo apunta al enemigo
	var w := smoothstep(0.0, 0.55, cx) * (1.0 - smoothstep(2.35, 3.0, cx))
	var p := Golpes.pose(clip, cx)
	c_aim = wrapf(c_dir - yaw, -PI, PI)
	if clip in Golpes.GESTO: _gesto(p, w, true); return
	_cuerpo(p, c_aim, w, k, c_arco, not Golpes.una_mano(clip))
	if escudo != null and clip == "muralla1": _escudo_al_frente(w)

func _escudo_al_frente(w: float) -> void:
	_mezcla(n["manoi"], Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(-0.1, 5.0 * U, -0.52)), w)

func _instrumento() -> void:
	if toca != null: toca.queue_free(); toca = null
	if Golpes.TOCA.has(ha): toca = _malla(n["torso"], Art.archivo(Golpes.TOCA[ha][0]), arma.material_override)

## Cuerpo entero sin tocar el arma
func _gesto(p: Array[Transform3D], w: float, manos: bool) -> void:
	if w <= 0.0: return
	var inv := p[0].affine_inverse()
	for q: Array in [["cadera", 2], ["piei", 5], ["pied", 6]]: _mezcla(n[q[0]], p[q[1]], w * (1.0 - corre if clip != "" else 1.0))
	_mezcla(n["torso"], n["cadera"].transform.affine_inverse() * p[0], w)
	_mezcla(n["cabeza"], inv * p[1], w)
	if manos: _mezcla(n["manoi"], inv * p[3], w); _mezcla(n["manod"], inv * p[4], w)

func _cuerpo(p: Array[Transform3D], aim: float, w: float, k: float, con_arco: bool, dos: bool) -> void:
	var gi := Transform3D(Basis(Vector3.UP, aim), Vector3.ZERO)
	var inv := p[0].affine_inverse()
	var ca: Node3D = n["cadera"]
	if not montada:
		for q: Array in [["cadera", 2], ["piei", 5], ["pied", 6]]:      # parada, todo el cuerpo; andando, solo de cintura para arriba
			_mezcla(n[q[0]], gi * p[q[1]], w * (1.0 - k) * (1.0 - smoothstep(0.0, 0.3, aire)))
	_mezcla(n["torso"], ca.transform.affine_inverse() * gi * p[0], w)
	_mezcla(n["cabeza"], inv * p[1], w)
	_mezcla(n["manod"], inv * p[4], w)
	if dos: _mezcla(n["manoi"], inv * p[3], w)
	if con_arco: _mezcla(arco, (inv * p[3]).affine_inverse() * inv * p[7] * _centro_arco(), w)
	else: _mezcla(arma, (inv * p[4]).affine_inverse() * inv * p[7], w)

## Cinta de luz que sigue el filo mientras dura el golpe
func _estela(d: float) -> void:
	if est == null:
		est = MeshInstance3D.new(); est.mesh = ImmediateMesh.new(); est.top_level = true
		est.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.vertex_color_use_as_albedo = true; m.cull_mode = BaseMaterial3D.CULL_DISABLED
		est.material_override = m
		add_child(est)
	for q: Array in est_p: q[2] -= d
	est_p = est_p.filter(func(q): return q[2] > 0.0)
	if clip != "" and not c_arco and cx > 0.75 and cx < 2.05 and is_inside_tree():
		var a: AABB = arma.mesh.get_aabb()
		var g: Transform3D = global_transform * n["raiz"].transform * n["cadera"].transform * n["torso"].transform * n["manod"].transform * arma.transform
		var pu := g * Vector3(0, a.end.y, 0); var me := g * Vector3(0, a.end.y * 0.35, 0)
		if not est_p.is_empty():           # puntos intermedios en arco: la cinta sale curva aunque vaya a pocos FPS
			var o: Vector3 = global_transform * Vector3(0, 0.6, 0)
			var u: Array = est_p[-1]
			for i in [0.25, 0.5, 0.75]:
				var l := []
				for q: Array in [[u[0], pu], [u[1], me]]:
					var v0: Vector3 = q[0] - o; var v1: Vector3 = q[1] - o
					l.append(o + v0.lerp(v1, i).normalized() * lerpf(v0.length(), v1.length(), i))
				est_p.append([l[0], l[1], lerpf(u[2], 0.14, i)])
		est_p.append([pu, me, 0.14])
	var im: ImmediateMesh = est.mesh
	im.clear_surfaces()
	if est_p.size() < 2: return
	est.global_transform = Transform3D.IDENTITY
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in est_p.size():
		var al: float = est_p[i][2] / 0.14 * (float(i) / est_p.size())
		im.surface_set_color(Color(brilla, 0.6 * al)); im.surface_add_vertex(est_p[i][0])
		im.surface_set_color(Color(brilla, 0.0)); im.surface_add_vertex(est_p[i][1])
	im.surface_end()

func _centro_arco() -> Transform3D: return Transform3D(Basis(), Vector3(0, -arco.mesh.get_aabb().get_center().y, 0))
func _mezcla(x: Node3D, a: Transform3D, w: float) -> void:
	x.transform = Transform3D(Basis(x.transform.basis.get_rotation_quaternion().slerp(a.basis.get_rotation_quaternion(), w)), x.transform.origin.lerp(a.origin, w))
