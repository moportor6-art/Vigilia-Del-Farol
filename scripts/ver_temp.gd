extends Control
## Pantalla de la temporada: camino de premios, encargos y estela
const Tem := preload("res://scripts/temporada.gd")
var hud
var datos: Dictionary
func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pinta()
func pinta(aviso := "") -> void:
	for x: Node in get_children(): x.queue_free()
	Tem.revisa(datos)
	var t: Dictionary = Tem.de(datos); var q: Array = Tem.cual(int(t["n"])); var co := Color(q[7]); var tr: int = Tem.tramo(t)
	var v := VBoxContainer.new(); add_child(v)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); v.offset_left = 50; v.offset_right = -50; v.offset_top = 20; v.offset_bottom = -16; v.add_theme_constant_override("separation", 10)
	var h := HBoxContainer.new(); v.add_child(h); h.add_theme_constant_override("separation", 12)
	var tt: Label = hud._txt(q[0], 44, co, true); tt.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(tt)
	var re: Button = hud._bot("Recoger premios", func():
		var l: Array = Tem.recoge(datos); Data.save_store(datos); hud.main.sfx.play("nivel"); pinta("Recogido: " + ", ".join(l)), 250, 22)
	re.disabled = int(t["c"]) >= tr; h.add_child(re)
	if not re.disabled: hud.encendido(re)
	h.add_child(hud._bot("Volver", hud.ver_hoy, 150, 22))
	v.add_child(hud._txt("%s Todo el mes: %s. %s." % [q[1], q[5], "Acaba hoy" if Tem.quedan() == 1 else "Quedan %d días" % Tem.quedan()], 20, Color("b9c3d6")))
	# camino
	var sc := ScrollContainer.new(); sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.custom_minimum_size.y = 196; v.add_child(sc)
	var c := Control.new(); c.custom_minimum_size = Vector2(Tem.TRAMOS * 150 + 20, 180); sc.add_child(c); c.mouse_filter = Control.MOUSE_FILTER_PASS
	c.draw.connect(func():
		var p: float = float(t["p"]) / Tem.PASO
		c.draw_rect(Rect2(10, 40, Tem.TRAMOS * 150, 8), Color("2a3242")); c.draw_rect(Rect2(10, 40, minf(p, Tem.TRAMOS) * 150, 8), co)
		for i in range(1, Tem.TRAMOS + 1):
			var x := 10.0 + i * 150 - 75; var pr: Array = Tem.premio(int(t["n"]), i); var ya: bool = i <= int(t["c"]); var hay: bool = i <= tr
			c.draw_rect(Rect2(x - 66, 62, 132, 112), Color("222a38") if not hay else Color("3a4458") if ya else Color(co, 0.35))
			c.draw_circle(Vector2(x + 75, 44), 15, co if hay else Color("3a4458")); c.draw_string(hud.f_txt, Vector2(x + 60, 50), str(i), HORIZONTAL_ALIGNMENT_CENTER, 30, 17, Color("141821") if hay else Hud.PAPEL)
			c.draw_multiline_string(hud.f_txt, Vector2(x - 58, 86), pr[0], HORIZONTAL_ALIGNMENT_CENTER, 116, 17, 3, Hud.PAPEL if not ya else Color("8a95a8"))
			if ya: c.draw_string(hud.f_txt, Vector2(x - 58, 164), "Recogido", HORIZONTAL_ALIGNMENT_CENTER, 116, 16, Color("8df08a")))
	(func(): await get_tree().process_frame; if is_instance_valid(sc): sc.scroll_horizontal = maxi(0, tr * 150 - 300)).call_deferred()
	v.add_child(hud._txt("%d de %d puntos. Cada noche da los suyos y cada encargo, 100." % [t["p"], Tem.TRAMOS * Tem.PASO] if aviso == "" else aviso, 20, Hud.PAPEL if aviso == "" else Color("8df08a")))
	var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 30); g.add_theme_constant_override("v_separation", 6); g.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(g)
	for m: Dictionary in t["mis"]:
		var l := Control.new(); l.custom_minimum_size = Vector2(0, 44); l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; g.add_child(l)
		var n: int = clampi(int(datos["cont"].get(m["k"], 0)) - int(m["ini"]), 0, int(m["meta"])) if not m["ok"] else int(m["meta"])
		l.draw.connect(func():
			l.draw_string(hud.f_txt, Vector2(0, 22), Logros.texto(m), HORIZONTAL_ALIGNMENT_LEFT, l.size.x - 130, 19, Hud.PAPEL if not m["ok"] else Color("8df08a"))
			l.draw_string(hud.f_txt, Vector2(l.size.x - 130, 22), "Hecho" if m["ok"] else "%d / %d" % [n, m["meta"]], HORIZONTAL_ALIGNMENT_RIGHT, 130, 18, Color("8df08a") if m["ok"] else Color("b9c3d6"))
			l.draw_rect(Rect2(0, 30, l.size.x, 6), Color("2a3242")); l.draw_rect(Rect2(0, 30, l.size.x * n / maxf(1.0, m["meta"]), 6), co))
	var e := HBoxContainer.new(); e.add_theme_constant_override("separation", 10); v.add_child(e)
	var hay := [""] + (t["ests"] as Array)
	var et: Label = hud._txt("Estela", 21); et.size_flags_vertical = Control.SIZE_SHRINK_CENTER; e.add_child(et)
	if hay.size() == 1: e.add_child(hud._txt("La de este mes llega en el tramo 6.", 20, Color("b9c3d6")))
	else:
		var i := hay.find(t["est"]); var no: String = "Ninguna"
		for x: Array in Tem.T: if x[2] == t["est"]: no = x[3]; break
		e.add_child(hud._bot("%s (%d de %d)" % [no, maxi(0, i), hay.size() - 1], func(): t["est"] = hay[(i + 1) % hay.size()]; Data.save_store(datos); pinta(), 330, 20))
