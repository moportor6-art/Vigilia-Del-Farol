class_name Equipo
extends Control
## Pantalla de equipo: puesto a la izquierda, mochila en el centro y detalle con comparación a la derecha

var hud: Hud
var datos: Dictionary
var volver: Callable
var sel := {}
var sel_ran := ""      # ranura si lo elegido está puesto
var destino := "art1"

const Reto := preload("res://scripts/reto.gd")
var amus := false
const Auto := preload("res://scripts/auto.gd")
var nota := ""
const Encantos := preload("res://scripts/encantos.gd")
const NOM := {"arma": "Arma", "arco": "Arco", "armadura": "Armadura", "art1": "Artefacto 1", "art2": "Artefacto 2", "art3": "Artefacto 3"}

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pintar()

func _tarjeta(it, titulo: String, elegido: bool, fn: Callable, tam := Vector2(94, 110)) -> Button:
	var b := Button.new()
	b.custom_minimum_size = tam
	b.pressed.connect(func(): hud.main.sfx.play("boton"); fn.call())
	var st := Hud.Marco.caja("casilla_on" if elegido else "casilla", Items.color(it) if it != null else Color("5a6880"))
	for k: String in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(k, st)
	b.draw.connect(func():
		var s := b.size
		if it == null:
			b.draw_string(hud.f_txt, Vector2(0, s.y / 2 + 6), "Vacía", HORIZONTAL_ALIGNMENT_CENTER, s.x, 17, Color("8a95a8"))
		else:
			var gr: bool = titulo != ""
			var l := 62.0 if gr else 56.0
			hud.icono_obj(b, it, Rect2((s.x - l) / 2, 10, l, l))
			if it.get("fav", false): b.draw_colored_polygon(PackedVector2Array([Vector2(s.x - 24, 8), Vector2(s.x - 10, 8), Vector2(s.x - 10, 26), Vector2(s.x - 17, 20), Vector2(s.x - 24, 26)]), Hud.LLAMA)
			b.draw_string_outline(hud.f_txt, Vector2(10, 27), str(int(it["p"])), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 5, Color("10131c")); b.draw_string(hud.f_txt, Vector2(10, 27), str(int(it["p"])), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("f1e3c6"))
			var no := Items.nombre(it); var ta := 16 if gr else 14
			while ta > 11 and hud.f_txt.get_string_size(no, HORIZONTAL_ALIGNMENT_LEFT, -1, ta).x > (s.x - 16) * (1.0 if gr else 1.75): ta -= 1
			if gr: b.draw_string(hud.f_txt, Vector2(8, s.y - 28), no, HORIZONTAL_ALIGNMENT_CENTER, s.x - 16, ta, Items.color(it).lightened(0.35))
			else: b.draw_multiline_string(hud.f_txt, Vector2(6, 82), no, HORIZONTAL_ALIGNMENT_CENTER, s.x - 12, ta, 2, Color("f1e3c6"))
		if titulo != "": b.draw_string(hud.f_txt, Vector2(8, s.y - 11), titulo, HORIZONTAL_ALIGNMENT_CENTER, s.x - 16, 13, Color("8a95a8")))
	return b

func pintar() -> void:
	for c in get_children(): c.queue_free()
	var h := HBoxContainer.new()
	add_child(h)
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	h.offset_left = 40; h.offset_right = -40; h.offset_top = 22; h.offset_bottom = -22
	h.add_theme_constant_override("separation", 30)
	# Puesto
	var iz := VBoxContainer.new()
	iz.add_theme_constant_override("separation", 10)
	h.add_child(iz)
	iz.add_child(hud._txt("Equipo", 52, Hud.LLAMA, true))
	iz.add_child(hud._txt("Poder %.1f" % Items.poder(datos["equipo"]), 24))
	iz.add_child(hud._txt("Chispas %d    Cera %d" % [datos["chispas"], datos["cera"]], 20, Color("b9c3d6")))
	var gr := GridContainer.new()
	gr.columns = 2
	gr.add_theme_constant_override("h_separation", 10); gr.add_theme_constant_override("v_separation", 10)
	iz.add_child(gr)
	for k: String in ["arma", "art1", "arco", "art2", "armadura", "art3"]:
		if k == "arco" and not Clases.C[Data.pj(datos)["clase"]].has("arco"):
			var no := hud._txt("Tu clase\nno lleva arco", 16, Color("6b7484"))
			no.custom_minimum_size = Vector2(136, 112)
			no.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			no.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			gr.add_child(no)
			continue
		var it = datos["equipo"].get(k)
		gr.add_child(_tarjeta(it, NOM[k], sel_ran == k, func():
			sel_ran = k
			if k.begins_with("art") and k != "armadura": destino = k
			sel = it if it != null else {}
			pintar(), Vector2(136, 112)))
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	iz.add_child(sp)
	var am: String = Data.pj(datos).get("amu", "")
	var ba: Button = hud._bot("Amuleto: " + (Reto.AMU[am][0] if am != "" else "ninguno" if not Reto.mias(datos).is_empty() else "aún no tienes"), func(): amus = not amus; sel = {}; sel_ran = ""; pintar(), 282, 17)
	ba.custom_minimum_size.y = 46
	ba.disabled = Reto.mias(datos).is_empty()
	if am != "": hud.encendido(ba)
	iz.add_child(ba)
	var bt: Button = hud._bot("Técnicas de arma", func(): hud.ver_tecnicas(volver), 282, 20); bt.custom_minimum_size.y = 46; iz.add_child(bt)
	iz.add_child(hud._bot("Volver", volver, 282))
	# Mochila
	var ce := VBoxContainer.new()
	ce.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(ce)
	var mo: Array = datos["mochila"]
	ce.add_child(hud._txt("Mochila %d/%d" % [mo.size(), Items.TOPE], 26))
	var ab := HBoxContainer.new()
	ab.add_theme_constant_override("separation", 8)
	ce.add_child(ab)
	var be: Button = hud._bot("Equipar lo mejor", func():
		var q: Array = Auto.equipa(datos)
		nota = "Ya llevas lo mejor para tu clase." if q.is_empty() else "Puesto: " + ", ".join(q)
		sel = {}; sel_ran = ""
		_hecho(), 170, 17)
	ab.add_child(be)
	var so: Array = Auto.sobra(datos)
	var ce_t := 0
	for it: Dictionary in so: ce_t += Items.fundir(it)[0]
	var bf: Button = hud._bot("Fundir sobras (%d)" % so.size(), func(): pass, 190, 17)
	bf.disabled = so.is_empty()
	bf.pressed.connect(func():
		if not bf.text.begins_with("¿"): bf.text = "¿%d por %d de cera? Sí" % [so.size(), ce_t]; return
		var va: Array = Auto.funde(datos, so)
		nota = "Fundidas %d piezas: %d de cera%s" % [so.size(), va[0], " y %d chispas" % va[1] if va[1] > 0 else ""]
		sel = {}; sel_ran = ""
		_hecho())
	ab.add_child(bf)
	for b: Button in [be, bf]: b.custom_minimum_size.y = 46
	var ln: Label = hud._txt(nota if nota != "" else "No funde lo único, del Alba, encantado o marcado, ni lo que mejora a otro personaje.", 16, Color("8df08a") if nota != "" else Color("8a95a8"))
	ln.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ce.add_child(ln)
	nota = ""
	if mo.is_empty():
		var v := hud._txt("Las veteranas, los jefes y algún enemigo suelto dejan equipo. Recógelo y aparecerá aquí.", 21, Color("b9c3d6"))
		v.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ce.add_child(v)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	ce.add_child(sc)
	var gm := HFlowContainer.new()
	gm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gm.add_theme_constant_override("h_separation", 8); gm.add_theme_constant_override("v_separation", 8)
	sc.add_child(gm)
	var orden := mo.duplicate()
	orden.sort_custom(func(a, b): return Items.mult(a) > Items.mult(b))
	for it: Dictionary in orden:
		gm.add_child(_tarjeta(it, "", sel_ran == "" and is_same(sel, it), func():
			sel = it; sel_ran = ""
			pintar()))
	# Detalle
	var de := VBoxContainer.new()
	de.custom_minimum_size.x = 390
	de.add_theme_constant_override("separation", 7)
	h.add_child(de)
	if amus and sel.is_empty(): _amuletos(de); return
	if sel.is_empty():
		var v := hud._txt("Toca un objeto para verlo, compararlo y encantarlo.", 22, Color("b9c3d6"))
		v.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.custom_minimum_size.x = 390
		de.add_child(v)
		return
	_detalle(de)

## Un amuleto cambia las reglas de la noche. Se pone antes de salir
func _amuletos(de: VBoxContainer) -> void:
	var pj: Dictionary = Data.pj(datos)
	var en: bool = hud.g != null and hud.g.modo != "refugio"
	de.add_child(hud._txt("Amuletos %d/%d" % [Reto.mias(datos).size(), Reto.AMU.size()], 34, Hud.LLAMA, true))
	var l: Label = hud._txt("Uno por personaje. Los sueltan las bestias legendarias y, a veces, el tercer jefe." + (" El cambio vale para la próxima noche." if en else ""), 17, Color("b9c3d6"))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = 380
	de.add_child(l)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	de.add_child(sc)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 6)
	sc.add_child(v)
	for k: String in Reto.AMU:
		if not k in Reto.mias(datos): continue
		var q: Array = Reto.AMU[k]
		var b: Button = hud._bot("", func(): pj["amu"] = "" if pj.get("amu", "") == k else k; _hecho(), 372, 17)
		b.custom_minimum_size = Vector2(372, 74)
		var tx: Texture2D = Items.dibujo(q[2])
		b.draw.connect(func():
			if tx != null: b.draw_texture_rect(tx, Rect2(12, 13, 48, 48), false)
			b.draw_string(hud.f_txt, Vector2(72, 27), q[0], HORIZONTAL_ALIGNMENT_LEFT, 290, 20, Hud.LLAMA)
			b.draw_multiline_string(hud.f_txt, Vector2(72, 46), q[1], HORIZONTAL_ALIGNMENT_LEFT, 290, 15, 2, Color("f1e3c6")))
		if pj.get("amu", "") == k: hud.encendido(b)
		v.add_child(b)

func _ranura() -> String:
	var t := Items.tipo(sel)
	return destino if t == "art" else t

func _detalle(col_d: VBoxContainer) -> void:
	# los datos se desplazan; los botones quedan siempre a la vista
	var sd := ScrollContainer.new()
	sd.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sd.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col_d.add_child(sd)
	var de := VBoxContainer.new()
	de.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	de.add_theme_constant_override("separation", 7)
	sd.add_child(de)
	var c: Color = Items.color(sel)
	de.add_child(hud._txt(Items.nombre(sel), 40, c, true))
	de.add_child(hud._txt("%s, poder %d" % [Items.rareza(sel), int(sel["p"])], 21, c))
	var ds := hud._txt(Items.Arsenal.UNICOS[sel["u"]]["d"] if sel.has("u") else Items.BASES[sel["b"]]["d"], 21)
	ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ds.custom_minimum_size.x = 370
	de.add_child(ds)
	var pu = datos["equipo"].get(_ranura())
	var otras := {}
	if sel_ran == "" and pu != null:
		for f: Array in Items.filas(pu): otras[f[0]] = f
	for f: Array in Items.filas(sel):
		var t := "%s: %s" % [f[0], f[2]]
		var col := Hud.PAPEL
		if otras.has(f[0]) and absf(f[1] - otras[f[0]][1]) > 0.001:
			var mejor: bool = (f[1] > otras[f[0]][1]) == f[3]
			col = Color("8df08a") if mejor else Color("ff8f8f")
			t += "  (%s, puesto %s)" % ["mejor" if mejor else "peor", otras[f[0]][2]]
		de.add_child(hud._txt(t, 21, col))
	if sel.has("s"):
		var cj: Dictionary = Items.Arsenal.CONJ[sel["s"]]
		var pu2 := int(Items.Arsenal.cuenta(datos["equipo"]).get(sel["s"], 0))
		de.add_child(hud._txt("Conjunto %s (%d puestas)" % [cj["n"], pu2], 21, Hud.LLAMA))
		for k: int in [2, 3, 5]: de.add_child(hud._txt("%d: %s" % [k, Items.Arsenal.texto(cj[k])], 17, Color("8df08a") if pu2 >= k else Color("8a95a8")))
	if Items.tipo(sel) != "art":
		de.add_child(hud._txt("Encantamientos", 24, Hud.LLAMA))
		var otros: Array = Encantos.puestos(sel).filter(func(x): return not x in sel["of"])
		if not otros.is_empty(): de.add_child(hud._txt("De la mesa: " + ", ".join(otros.map(func(x): return "%s %d" % [Items.ENC[x]["n"], int(sel["e"][x])])), 18, Color("c9a8ff")))
		for id: String in sel["of"]:
			var n := Items.nivel_enc(sel, id)
			var tr := Encantos.traba(sel, id)
			var cu := Items.coste_enc(n)
			var fila := HBoxContainer.new()
			var l := hud._txt("%s %d\n%s" % [Items.ENC[id]["n"], n, tr if tr != "" else Items.ENC[id]["d"] + ("" if n >= 3 else ". Éxito %d %%" % Encantos.base_ex(sel, id))], 19)
			l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART      # si no, un texto largo saca los botones de la pantalla
			l.custom_minimum_size.x = 240
			fila.add_child(l)
			var b := hud._bot("Máximo" if n >= 5 else "En la mesa" if n >= 3 else "%d chispa%s" % [cu, "" if cu == 1 else "s"], func():
				datos["chispas"] = int(datos["chispas"]) - cu
				if not sel.get("fs") is Dictionary: sel["fs"] = {}
				if randi() % 100 < Encantos.base_ex(sel, id): sel["e"][id] = n + 1; sel["fs"].erase(id); hud.main.sfx.play("nivel")
				else: sel["fs"][id] = Encantos.fallos(sel, id) + 1; hud.main.sfx.play("bloqueo")
				_hecho(), 130, 19)
			b.custom_minimum_size.y = 48
			b.disabled = n >= 3 or int(datos["chispas"]) < cu or Encantos.traba(sel, id) != ""
			fila.add_child(b)
			de.add_child(fila)
	de = col_d
	if sel_ran == "":
		var donde: String = "" if Items.tipo(sel) != "art" else " en %s" % NOM[destino].to_lower()
		de.add_child(hud._bot("Equipar" + donde, func():
			var r := _ranura()
			var viejo = datos["equipo"].get(r)
			datos["mochila"].erase(sel)
			if viejo != null: datos["mochila"].append(viejo)
			datos["equipo"][r] = sel
			sel_ran = r
			_hecho(), 390))
		var fi := HBoxContainer.new()
		de.add_child(fi)
		fi.add_child(hud._bot("Quitar la marca" if sel.get("fav", false) else "No fundir", func():
			sel["fav"] = not sel.get("fav", false)
			_hecho(), 390 if sel.get("fav", false) else 138, 19))
		var va := Items.fundir(sel)
		if not sel.get("fav", false): fi.add_child(hud._bot("Fundir: %d de cera%s" % [va[0], ", %d chispas" % va[1] if va[1] > 0 else ""], func():
			Logros.suma(datos, "fundidas")
			datos["mochila"].erase(sel)
			datos["cera"] = int(datos["cera"]) + va[0]
			datos["chispas"] = int(datos["chispas"]) + va[1]
			sel = {}
			_hecho(), 246, 18))

func _hecho() -> void:
	Data.save_store(datos)
	if hud.g != null and not hud.g.demo: hud.g.equipar()
	pintar()
