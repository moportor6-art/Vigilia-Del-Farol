extends Control
## Taller: mejoras permanentes, consumibles, forja y herramientas
const Consumo := preload("res://scripts/consumo.gd")
var hud
var d: Dictionary
var tab := "mej"

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pintar()

func _guarda() -> void: Data.save_store(d); pintar()

func pintar() -> void:
	for c in get_children(): c.queue_free()
	var v := VBoxContainer.new()
	add_child(v)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 50; v.offset_right = -50; v.offset_top = 14; v.offset_bottom = -16
	v.add_theme_constant_override("separation", 10)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	v.add_child(h)
	for q: Array in [["mej", "Mejoras"], ["fab", "Fabricar"], ["for", "Forja"], ["enc", "Encantar"], ["her", "Herramientas"]]:
		var b: Button = hud._bot(q[1], func(): tab = q[0]; pintar(), 170, 21)
		if tab == q[0]: hud.encendido(b)
		h.add_child(b)
	var s := Control.new(); s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(s)
	h.add_child(hud._bot("Volver", hud.ver_menu, 160))
	if tab != "mej":
		var f := HFlowContainer.new()
		f.add_theme_constant_override("h_separation", 14)
		v.add_child(f)
		for m: String in Consumo.MAT:
			f.add_child(_ficha(Consumo.MAT[m][1], str(int(Consumo.mat(d).get(m, 0))), Consumo.MAT[m][0]))
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var l := VBoxContainer.new()
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.add_theme_constant_override("separation", 8)
	sc.add_child(l)
	call("_" + tab, l)

func _tex(m: String) -> Texture2D:
	return load("res://iconos/%s.png" % m) if ResourceLoader.exists("res://iconos/%s.png" % m) else null

func _ficha(m: String, n: String, t: String) -> Control:
	var h := HBoxContainer.new()
	var r := TextureRect.new()
	r.texture = _tex(m)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.custom_minimum_size = Vector2(40, 40)
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	h.add_child(r)
	h.add_child(hud._txt("%s\n%s" % [n, t], 16))
	return h

func _fila(l: Control, m: String, t: String, sub: String, bot: String, puede: bool, fn: Callable) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	l.add_child(h)
	if m != "":
		var r := TextureRect.new()
		r.texture = _tex(m)
		r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		r.custom_minimum_size = Vector2(58, 58)
		h.add_child(r)
	var c := VBoxContainer.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(c)
	c.add_child(hud._txt(t, 23, Hud.LLAMA))
	c.add_child(hud._txt(sub, 18, Color("b9c3d6")))
	var b: Button = hud._bot(bot, fn, 230, 21)
	b.disabled = not puede
	h.add_child(b)

func _mej(l: Control) -> void:
	l.add_child(hud._txt("Cera: %d. Lo que mejoras aquí se queda para siempre." % d["cera"], 22))
	for id: String in Data.TALLER:
		var m: Dictionary = Data.TALLER[id]
		var n := int(d["taller"].get(id, 0))
		var c := Data.coste(id, n)
		_fila(l, "", "%s  %d/%d" % [m["n"], n, m["max"]], m["d"] + " por nivel", "Al máximo" if n >= m["max"] else "Mejorar: %d" % c, n < m["max"] and int(d["cera"]) >= c, func():
			d["cera"] = int(d["cera"]) - c
			d["taller"][id] = n + 1
			_guarda())

func _fab(l: Control) -> void:
	l.add_child(hud._txt("Recoge materiales de noche: pasa junto a ellos. En la partida, el botón de la bolsa usa lo elegido.", 20, Color("b9c3d6")))
	for c: String in Consumo.CONS:
		var q: Array = Consumo.CONS[c]
		var n := int(Consumo.bolsa(d).get(c, 0))
		_fila(l, q[2], "%s  (%d de %d)" % [q[0], n, Consumo.TOPE], "%s  Pide %s" % [q[1], Consumo.pide(q[3])], "Hacer 1", n < Consumo.TOPE and Consumo.puede(d, q[3]), func():
			Consumo.paga(d, q[3])
			Consumo.bolsa(d)[c] = n + 1
			Logros.suma(d, "fabricados")
			_guarda())

func _for(l: Control) -> void:
	var tope := 0
	for k: String in Items.RANURAS:
		if d["equipo"].get(k) != null: tope = maxi(tope, int(d["equipo"][k]["p"]))
	l.add_child(hud._txt("Sube el poder de lo que llevas puesto, o cambia sus encantamientos posibles.", 20, Color("b9c3d6")))
	for k: String in Items.RANURAS:
		var it = d["equipo"].get(k)
		if it == null: continue
		var c := Consumo.coste_poder(it)
		_fila(l, "a_" + it["b"] if Items.dibujo_de(it["b"]) != null and not it.has("u") else Items.malla(it) if _tex(Items.malla(it)) != null else "", "%s, poder %d" % [Items.nombre(it), int(it["p"])], "Pide %s" % Consumo.pide(c), "Forjar: poder %d" % (int(it["p"]) + 1), int(it["p"]) < 40 and Consumo.puede(d, c), func():
			Consumo.paga(d, c)
			it["p"] = int(it["p"]) + 1
			Logros.suma(d, "forjados")
			_guarda())
		if Items.tipo(it) != "art":
			var c2 := {"gema": 2 + int(it["r"]), "seta": 3}
			_fila(l, "", "   Cambiar encantamientos de %s" % Items.nombre(it).to_lower(), "Devuelve las chispas gastadas. Pide %s" % Consumo.pide(c2), "Cambiar", Consumo.puede(d, c2), func():
				Consumo.paga(d, c2)
				d["chispas"] = int(d["chispas"]) + Items.fundir(it)[1]
				it["e"] = {}; it.erase("fo"); it.erase("fs")
				it["of"] = Items.crear(it["b"], int(it["r"]), 1)["of"]
				_guarda())

const Encantos := preload("res://scripts/encantos.gd")
func _enc(l: Control) -> void: Encantos.pinta(l, hud, d, _hecho_enc)
func _hecho_enc(hecho := 0) -> void:
	if hecho > 0: hud.main.sfx.play("nivel" if hecho == 1 else "bloqueo"); hud.main.game.equipar(); _guarda()
	else: pintar()

func _her(l: Control) -> void:
	l.add_child(hud._txt("Cada nivel recoge más rápido y da más material.", 20, Color("b9c3d6")))
	var ic := {"hacha": "x_a_axe_axe_iron_1h", "pico": "x_a_tool_pickaxe_stone", "hoz": "x_a_tool_hoe_green"}
	for h: String in Consumo.HERR:
		var n := Consumo.herr(d, h)
		var c := Consumo.coste_herr(n)
		_fila(l, ic[h], "%s  nivel %d de 6" % [Consumo.HERR[h][0], n], "Sirve para %s.  Pide %s" % [", ".join(Consumo.HERR[h][1].map(func(x): return Consumo.MAT[x][0].to_lower())), Consumo.pide(c)], "Al máximo" if n >= 6 else "Mejorar", n < 6 and Consumo.puede(d, c), func():
			Consumo.paga(d, c)
			d["herr"][h] = n + 1
			_guarda())
