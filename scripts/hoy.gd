extends Control
## 1.8: lo que cambia cada día. Desafío, señor del día, rango de la semana y descanso
const Largo := preload("res://scripts/largo.gd")
const Tem := preload("res://scripts/temporada.gd")
const Dific := preload("res://scripts/dificultad.gd")
var hud
var datos: Dictionary

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var v := VBoxContainer.new(); add_child(v)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 60; v.offset_right = -60; v.offset_top = 20; v.offset_bottom = -20
	v.add_theme_constant_override("separation", 14)
	var h := HBoxContainer.new(); v.add_child(h)
	var t: Label = hud._txt("Hoy en la vigilia", 44, Hud.LLAMA, true); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(t); h.add_theme_constant_override("separation", 12)
	var te: Dictionary = Tem.de(datos); var bt: Button = hud._bot("%s, tramo %d" % [Tem.cual()[0], Tem.tramo(te)], hud.ver_temp, 360, 23); h.add_child(bt)
	if int(te["c"]) < Tem.tramo(te): hud.encendido(bt)
	h.add_child(hud._bot("Volver", hud.ver_mapa, 170))
	var f := HBoxContainer.new(); f.add_theme_constant_override("separation", 26); f.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(f)
	var q: Dictionary = Largo.desafio(); var s: Dictionary = Largo.senor()
	var di: Dictionary = Largo.de(datos)["dia"]
	var hoy: bool = int(di.get("n", -1)) == Logros.hoy()
	var T: Dictionary = preload("res://scripts/noche.gd").TIEMPOS
	_carta(f, "Desafío del día", q["zona"], ["%s con equipo prestado" % Clases.C[q["cl"]]["n"], "%s, oscuridad %d, %s" % [Zonas.Z[q["zona"]]["n"], q["osc"], T[q["tiempo"]][0].to_lower()], "12 minutos y un jefe. Todos juegan la misma noche", "Hoy: %d puntos" % int(di["p"]) if hoy and int(di["p"]) > 0 else "Primera vez: 220 de cera y 3 chispas", "Mejor marca: %d" % int(Largo.de(datos).get("mejor_d", 0))], "diario")
	_carta(f, "Señor del día", s["zona"], [Zonas.Z[s["zona"]]["jefes"][0], preload("res://scripts/reto.gd").ATR[s["atr"][0]][0] + ": " + preload("res://scripts/reto.gd").ATR[s["atr"][0]][1].to_lower(), "Uno contra uno, con tu equipo y 14 mejoras", "Hoy: %d puntos de rango" % int(di["s"]) if hoy and int(di["s"]) > 0 else "Cuanto antes caiga, más puntos", ""], "duelo")
	var r: int = Largo.rango(datos); var p: int = Largo.pts_sem(datos)
	var c := Control.new(); c.custom_minimum_size.y = 96; v.add_child(c)
	c.draw.connect(func():
		var w := c.size.x
		c.draw_rect(Rect2(0, 0, w, 92), Color("222a38"))
		c.draw_circle(Vector2(50, 46), 26, Color(Largo.RANGOS[r][2]))
		c.draw_circle(Vector2(50, 46), 19, Color("141821"))
		c.draw_string(hud.f_txt, Vector2(96, 36), "Rango: %s" % Largo.RANGOS[r][0], HORIZONTAL_ALIGNMENT_LEFT, 400, 24, Color(Largo.RANGOS[r][2]))
		var sig: String = "%d puntos esta semana. %s con %d" % [p, Largo.RANGOS[Largo.rango_de(p) + 1][0], Largo.RANGOS[Largo.rango_de(p) + 1][1]] if Largo.rango_de(p) < 5 else "%d puntos esta semana" % p
		c.draw_string(hud.f_txt, Vector2(96, 66), sig, HORIZONTAL_ALIGNMENT_LEFT, w * 0.5, 19, Hud.PAPEL)
		c.draw_string(hud.f_txt, Vector2(w * 0.5, 36), "Aura en tus pies y +%d %% de cera" % (4 * r) if r > 0 else "Con rango llevas un aura y más cera", HORIZONTAL_ALIGNMENT_RIGHT, w * 0.5 - 20, 19, Color("b9c3d6"))
		var de_: float = Largo.de(datos)["desc"]
		c.draw_string(hud.f_txt, Vector2(w * 0.5, 66), "Descansada: +50 %% de experiencia durante %d min" % ceili(de_ / 60.0) if de_ > 0.0 else "Sin descanso guardado. Se llena mientras no juegas", HORIZONTAL_ALIGNMENT_RIGHT, w * 0.5 - 20, 19, Color("8df08a") if de_ > 0.0 else Color("b9c3d6")))

func _carta(f: Control, t: String, z: String, l: Array, k: String) -> void:
	var v := VBoxContainer.new(); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.add_theme_constant_override("separation", 6); f.add_child(v)
	v.add_child(hud._txt(t, 30, Hud.LLAMA, true))
	var i := TextureRect.new(); i.texture = load("res://iconos/z_%s.jpg" % z); i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	i.custom_minimum_size = Vector2(0, 150); i.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(i)
	for x: String in l: if x != "": hud._parrafo(v, x, 20, Hud.PAPEL)
	var b: Button = hud._bot("Jugar", hud._seguro.bind(hud.main.jugar_dia.bind(k)), 300, 26); v.add_child(b)
	if k == "diario": hud.encendido(b); b.grab_focus.call_deferred()
