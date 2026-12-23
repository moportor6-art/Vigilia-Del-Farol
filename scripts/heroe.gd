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
var guardia := false
var rota := false
var montada := false
var cub := 0.0
var cadena := 1
var carga := -1.0          # golpe cargado, 0 a 1
var pose := 0               # pose de victoria
var frasco: MeshInstance3D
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
	var f := _malla(farol, Art.farol(a["llama"]), mt)
	f.scale = Vector3.ONE * 0.6
	f.position = Vector3(0, -0.72, 0.24)     # cuelga del asa
	arma = _malla(n["manod"], m_arma, mt)
	arma.rotation.x = -0.75
	arma.position = Vector3(0, -0.06, -0.06)
	frasco = _malla(n["manoi"], Art.prop("frasco"), mt)
	frasco.scale = Vector3.ONE * 0.55
	frasco.position = Vector3(0, -0.05, -0.08)
	frasco.visible = false
	arco = _malla(n["manoi"], m_arco, mt)
	arco.position.y = -m_arco.get_aabb().get_center().y     # se agarra por el centro
	arco.visible = false

func atacar(dir: Vector2, vuelta: bool) -> void:
	golpe = 0.0
	entero = vuelta
	reves = cadena == 2 and not vuelta
	g_aim = wrapf(atan2(-dir.x, -dir.y) - yaw, -PI, PI)

func disparar(dir: Vector2) -> void:
	tiro = 0.0
	t_aim = wrapf(atan2(-dir.x, -dir.y) - yaw, -PI, PI)

## d: segundos, vel: velocidad en metros por segundo, rumbo: ángulo al que mira
func paso(d: float, vel: float, rumbo: float) -> void:
	t += d
	var antes := yaw
	yaw = lerp_angle(yaw, rumbo, 1.0 - exp(-d * 13.0))
	rotation.y = yaw
	var vg := wrapf(yaw - antes, -PI, PI) / maxf(d, 0.001)
	giro = lerpf(giro, clampf(vg * 0.035, -0.28, 0.28) * corre, 1.0 - exp(-d * 9.0))
	corre = lerpf(corre, clampf(vel / 4.0, 0.0, 1.0), 1.0 - exp(-d * 11.0))
	if vel > 0.3 and rueda <= 0.0: ph = wrapf(ph + vel * d * 2.9, 0.0, TAU)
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
	if rota: cabeza.z += sin(t * 11.0) * 0.25; tor.z += sin(t * 9.0) * 0.12; tor.x += 0.2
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
		var br := absf(sin(fin_t * 5.0)) if pose in [0, 3] else 0.0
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
			3:      # baile
				ca.rotation.y += fin_t * 6.0 * e; mi = mi.lerp(Vector3(-0.6, 8.0 * U, 0), e); md = md.lerp(Vector3(0.6, 8.0 * U, 0), e)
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
	n["torso"].rotation = tor
	n["cabeza"].rotation = cabeza
	n["manoi"].position = mi; n["manoi"].rotation = ri
	n["manod"].position = md; n["manod"].rotation = rd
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
