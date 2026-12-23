extends SceneTree
# Foto de una pantalla. EXPR = código a ejecutar con m (main) y h (hud); SAL = png
var m; var f := 0
func _process(_d):
	f += 1
	if f == 3: m = load("res://scenes/juego.tscn").instantiate(); root.add_child(m); m.datos["creado"] = true
	if f == 9:
		var s := GDScript.new(); s.source_code = "extends RefCounted\nfunc x(m, h):\n\t" + OS.get_environment("EXPR").replace(";;", "\n\t"); s.reload(); s.new().x(m, m.hud)
	if f == 9 + int(OS.get_environment("ESPERA") if OS.get_environment("ESPERA") != "" else "8"): root.get_texture().get_image().save_png(OS.get_environment("SAL")); quit()
	return false
