extends SceneTree
# Memoria tras varias partidas seguidas: si crece sin parar, hay fuga
var m; var f := 0; var k := 0
func _process(_d):
	f += 1
	if f == 3: m = load("res://scenes/juego.tscn").instantiate(); root.add_child(m); m.datos["creado"] = true
	if f > 10 and f % 40 == 0:
		if k % 2 == 0: m.datos["zona"] = ["bosque", "bosque", "bosque", "bosque", "dunas", "selva", "bosque", "bosque"][k / 2 % 8]; m.datos["zonas"] = {"bosque": 3, "marjal": 3, "dunas": 3, "cumbre": 3, "galerias": 3, "costa": 3, "selva": 3, "quemada": 3, "cielo": 3, "fondo": 3}; m.jugar()
		else: m.menu()
		k += 1
	if f > 10 and f % 40 == 39: print("MEM ", k, " ", OS.get_static_memory_usage() / 1048576, " MB; objetos ", Performance.get_monitor(Performance.OBJECT_COUNT), " nodos ", Performance.get_monitor(Performance.OBJECT_NODE_COUNT), " huerfanos ", Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), " rec ", Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))
	if k > 14: quit()
	return false
