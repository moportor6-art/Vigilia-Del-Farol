class_name Items
extends RefCounted
## Equipo: bases, rarezas, encantamientos y cálculo de estadísticas

const RAREZA := ["Común", "Pulida", "Rúnica", "Del alba"]
const COLOR := [Color("cfd6e2"), Color("6fd08c"), Color("6aa8ff"), Color("ffb14a")]
const MULT := [1.0, 1.1, 1.22, 1.38]
const RANURAS := ["arma", "arco", "armadura", "art1", "art2", "art3"]
const TOPE := 40

const BASES := {
	"espada": {"n": "Espada", "t": "arma", "d": "Tajo medio y equilibrado.", "dmg": 16.0, "cd": 0.85, "rad": 2.7, "arc": 0.05, "kb": 6.0},
	"hacha": {"n": "Hacha", "t": "arma", "d": "Gira y golpea a todo tu alrededor.", "dmg": 15.0, "cd": 1.1, "rad": 2.6, "arc": -2.0, "kb": 5.0},
	"mazo": {"n": "Mazo", "t": "arma", "d": "Lento. Aplasta y lanza lejos.", "dmg": 36.0, "cd": 1.55, "rad": 3.0, "arc": 0.0, "kb": 15.0},
	"daga": {"n": "Daga", "t": "arma", "d": "Muy rápida y de poco alcance.", "dmg": 9.0, "cd": 0.42, "rad": 2.3, "arc": 0.25, "kb": 2.0},
	"baston": {"n": "Bastón de brasa", "t": "arma", "d": "Lanza brasas que estallan en grupo.", "dmg": 13.0, "cd": 1.1, "rad": 8.0, "arc": 0.0, "kb": 4.0, "bola": 2.0},
	"arco_corto": {"n": "Arco corto", "t": "arco", "d": "Una flecha tras otra.", "dmg": 8.0, "cd": 1.0, "num": 1, "pasa": 0},
	"arco_largo": {"n": "Arco largo", "t": "arco", "d": "Flecha pesada que atraviesa.", "dmg": 21.0, "cd": 1.9, "num": 1, "pasa": 4},
	"ballesta": {"n": "Arco triple", "t": "arco", "d": "Tres flechas en abanico.", "dmg": 8.0, "cd": 1.5, "num": 3, "pasa": 0},
	"sable": {"n": "Sable", "t": "arma", "fam": "espada", "d": "Corto y veloz, con más críticos.", "dmg": 14.0, "cd": 0.7, "rad": 2.6, "arc": 0.1, "kb": 4.0, "ras": {"crit": 0.06}, "m": ["x_a_sword_sabre_bronze_1h", "x_a_sword_sabre_steel_1h", "x_a_sword_sabre_cobalt_1h", "x_a_sword_sabre_orichalcum_1h"]},
	"katana": {"n": "Katana", "t": "arma", "fam": "espada", "d": "Un corte limpio: los críticos pegan más.", "dmg": 17.0, "cd": 0.8, "rad": 2.9, "arc": 0.2, "kb": 4.0, "ras": {"crit": 0.04, "critx": 0.3}, "m": ["x_a_sword_katana_bronze_2h", "x_a_sword_katana_steel_2h", "x_a_sword_katana_cobalt_2h", "x_a_sword_katana_orichalcum_2h"]},
	"espadon": {"n": "Espadón", "t": "arma", "fam": "espada", "d": "Enorme y lento. Barre medio círculo.", "dmg": 30.0, "cd": 1.4, "rad": 3.4, "arc": -0.35, "kb": 10.0, "ras": {}, "m": ["x_a_sword_zweihander_bronze_2h", "x_a_sword_zweihander_steel_2h", "x_a_sword_zweihander_cobalt_2h", "x_a_sword_zweihander_orichalcum_2h"]},
	"sierra": {"n": "Sierra", "t": "arma", "fam": "espada", "d": "Dientes que abren heridas.", "dmg": 13.0, "cd": 0.8, "rad": 2.5, "arc": 0.05, "kb": 4.0, "ras": {"sangra": 0.3}, "m": ["x_a_sword_sawblade_bronze_2h", "x_a_sword_sawblade_steel_2h", "x_a_sword_sawblade_cobalt_2h", "x_a_sword_sawblade_orichalcum_2h"]},
	"alabarda": {"n": "Alabarda", "t": "arma", "fam": "hacha", "d": "Gira como el hacha y llega más lejos.", "dmg": 17.0, "cd": 1.35, "rad": 3.4, "arc": -2.0, "kb": 6.0, "ras": {}, "m": ["x_a_axe_poleaxe_bronze_2h", "x_a_axe_poleaxe_steel_2h", "x_a_axe_poleaxe_cobalt_2h", "x_a_axe_poleaxe_orichalcum_2h"]},
	"maza": {"n": "Maza de púas", "t": "arma", "fam": "mazo", "d": "Más ligera que el mazo. Hace sangrar.", "dmg": 24.0, "cd": 1.15, "rad": 2.7, "arc": 0.0, "kb": 10.0, "ras": {"sangra": 0.2}, "m": ["x_a_hammer_spikedmace_bronze_2h", "x_a_hammer_spikedmace_steel_2h", "x_a_hammer_spikedmace_cobalt_2h", "x_a_hammer_spikedmace_orichalcum_2h"]},
	"lanza": {"n": "Lanza", "t": "arma", "fam": "daga", "d": "Alcance largo y estrecho.", "dmg": 19.0, "cd": 0.85, "rad": 4.2, "arc": 0.72, "kb": 5.0, "ras": {"dmg_debil": 0.1}, "m": ["x_a_spear_hoja_bronze", "x_a_spear_hoja_steel", "x_a_spear_ala_cobalt", "x_a_spear_ala_orichalcum"]},
	"cetro": {"n": "Cetro", "t": "arma", "fam": "baston", "d": "Lanza luz y cada baja te cura un poco.", "dmg": 11.0, "cd": 1.0, "rad": 8.0, "arc": 0.0, "kb": 3.0, "bola": 1.7, "ras": {"sangre": 0.12}, "m": ["x_a_sceptre_ornate_wood", "x_a_sceptre_ornate_bamboo", "x_a_sceptre_ornate_frostwood", "x_a_sceptre_ornate_eldwood"]},
	"arco_guerra": {"n": "Arco de guerra", "t": "arco", "d": "Una flecha fuerte cada poco.", "dmg": 14.0, "cd": 1.25, "num": 1, "pasa": 1, "m": ["x_a_bow_warbow_wood", "x_a_bow_warbow_bamboo", "x_a_bow_warbow_frostwood", "x_a_bow_warbow_eldwood"]},
	"arco_compuesto": {"n": "Arco compuesto", "t": "arco", "d": "Dos flechas rápidas.", "dmg": 7.0, "cd": 1.05, "num": 2, "pasa": 0, "m": ["x_a_bow_composite_wood", "x_a_bow_composite_bamboo", "x_a_bow_composite_frostwood", "x_a_bow_composite_eldwood"]},
	"arco_ornado": {"n": "Arco ornado", "t": "arco", "d": "Rápido, con más críticos.", "dmg": 7.0, "cd": 0.75, "num": 1, "pasa": 0, "ras": {"crit": 0.08}, "m": ["x_a_bow_ornate_wood", "x_a_bow_ornate_bamboo", "x_a_bow_ornate_frostwood", "x_a_bow_ornate_eldwood"]},
	"capa": {"n": "Capa de senda", "t": "armadura", "d": "Ligera: 8 % más de velocidad.", "hp": 12.0, "red": 0.04, "vel": 0.08},
	"cota": {"n": "Cota de vigía", "t": "armadura", "d": "Pesada: mucha vida y defensa.", "hp": 38.0, "red": 0.13},
	"tunica": {"n": "Túnica de cera", "t": "armadura", "d": "Artefactos un 20 % antes.", "hp": 16.0, "red": 0.05, "art": 0.2},
	"fuelle": {"n": "Fuelle", "t": "art", "d": "Un soplo aparta todo lo cercano.", "cdr": 12.0, "dmg": 12.0},
	"semilla": {"n": "Semillas bomba", "t": "art", "d": "Cinco semillas que estallan.", "cdr": 11.0, "dmg": 46.0},
	"brasero": {"n": "Brasero", "t": "art", "d": "Fuego que te cura y quema 6 s.", "cdr": 24.0, "dmg": 12.0},
	"espejo": {"n": "Espejo de agua", "t": "art", "d": "3 s sin daño. Devuelve esporas.", "cdr": 22.0, "dmg": 30.0},
	"arena": {"n": "Reloj de arena", "t": "art", "d": "Frena a todas las criaturas 5 s.", "cdr": 25.0, "dmg": 0.0},
	"enjambre": {"n": "Enjambre", "t": "art", "d": "Diez chispas buscan enemigos.", "cdr": 15.0, "dmg": 20.0},
	"cuerno": {"n": "Cuerno de guerra", "t": "art", "d": "8 s golpeando un 40 % más fuerte.", "cdr": 26.0, "dmg": 0.0, "m": ["x_o_furniture_jug_clay_M"]},
	"escarchero": {"n": "Orbe de escarcha", "t": "art", "d": "Congela todo lo cercano.", "cdr": 24.0, "dmg": 20.0, "m": ["x_o_crystal_glow_ice_crystal_2"]},
	"tormenta": {"n": "Nube de tormenta", "t": "art", "d": "Moja la zona y caen doce rayos.", "cdr": 22.0, "dmg": 34.0, "m": ["x_o_cave_ceiling_orb_1"]},
	"tambor": {"n": "Tambor de piel", "t": "art", "d": "Cuatro redobles que aturden.", "cdr": 20.0, "dmg": 16.0, "m": ["x_o_furniture_barrel"]},
	"raigambre": {"n": "Raigambre", "t": "art", "d": "Raíces que sujetan 3 s y hieren.", "cdr": 17.0, "dmg": 30.0, "m": ["x_o_cave_ceiling_root_2"]},
	"cienaga": {"n": "Frasco de ciénaga", "t": "art", "d": "Un charco de veneno durante 7 s.", "cdr": 19.0, "dmg": 13.0, "m": ["x_o_potion_potion_empty"]},
	"roble": {"n": "Escudo de roble", "t": "art", "d": "Para los próximos cinco golpes.", "cdr": 26.0, "dmg": 0.0, "m": ["x_a_shield_wood_0"]},
	"viento": {"n": "Botas de viento", "t": "art", "d": "6 s corriendo un 50 % más, sin gastar aguante.", "cdr": 18.0, "dmg": 0.0, "m": ["x_o_flowers_snow_crocus_1"]},
	"vela": {"n": "Hueso negro", "t": "art", "d": "Pagas un 12 % de vida: tres estallidos enormes.", "cdr": 14.0, "dmg": 70.0, "m": ["x_o_bone_bone_4"]},
	"colmena": {"n": "Colmena", "t": "art", "d": "Dieciséis abejas salen en todas direcciones.", "cdr": 15.0, "dmg": 17.0, "m": ["x_o_beehive_beehive"]},
	"alborada": {"n": "Campanilla del alba", "t": "art", "d": "Cura un 35 % de la vida.", "cdr": 45.0, "dmg": 0.0, "m": ["x_o_flowers_moonbell"]},
	"iman_a": {"n": "Imán de ceniza", "t": "art", "d": "Atrae las ascuas y a las criaturas, y las golpea.", "cdr": 21.0, "dmg": 26.0, "m": ["x_o_mineral_gem_ruby_1"]},
}

## por = para qué tipos sirve
const ENC := {
	"filo": {"n": "Filo", "d": "+10 % de daño", "por": ["arma", "arco"]},
	"sed": {"n": "Sed", "d": "Cada baja cura 0,6", "por": ["arma", "armadura"]},
	"chispa": {"n": "Chispa", "d": "+8 % de saltar a 3 cercanos", "por": ["arma", "arco"]},
	"escarcha": {"n": "Escarcha", "d": "30 % de helar al golpear; cada nivel hiela más fuerte", "por": ["arma", "arco"]},
	"eco": {"n": "Eco", "d": "+9 % de repetir el golpe", "por": ["arma", "arco"]},
	"caza": {"n": "Caza mayor", "d": "+20 % a jefes y veteranas", "por": ["arma", "arco"]},
	"lluvia": {"n": "Lluvia", "d": "Una flecha más", "por": ["arco"]},
	"guardia": {"n": "Guardia", "d": "4 % menos de daño", "por": ["armadura"]},
	"puas": {"n": "Púas", "d": "Quien te toca recibe 15", "por": ["armadura"]},
	"raudo": {"n": "Raudo", "d": "Esquiva un 12 % antes", "por": ["armadura"]},
	"sangria": {"n": "Sangría", "d": "+8 % de hacer sangrar", "por": ["arma", "arco"], "b": {"sangra": 0.08}},
	"ponzona": {"n": "Ponzoña", "d": "Tus golpes envenenan", "por": ["arma", "arco"], "b": {"veneno": 1.6}},
	"ascua": {"n": "Ascua", "d": "Tus golpes queman", "por": ["arma", "arco"], "b": {"quema": 1.8}},
	"trueno": {"n": "Trueno", "d": "+5 % de aturdir", "por": ["arma", "arco"], "b": {"aturde": 0.05}},
	"ojo": {"n": "Ojo fino", "d": "+4 % de críticos", "por": ["arma", "arco"], "b": {"crit": 0.04}},
	"verdugo": {"n": "Verdugo", "d": "Críticos un 18 % más fuertes", "por": ["arma", "arco"], "b": {"critx": 0.18}},
	"presteza": {"n": "Presteza", "d": "Atacas un 5 % antes", "por": ["arma"], "b": {"cd_arma": 0.05}},
	"punta": {"n": "Punta larga", "d": "Atraviesa una criatura más", "por": ["arco"], "b": {"pasa": 1.0}},
	"vigor": {"n": "Vigor", "d": "+12 de vida", "por": ["armadura"], "b": {"hp": 12.0}},
	"velo": {"n": "Velo", "d": "4 % de evitar un golpe", "por": ["armadura"], "b": {"evita": 0.04}},
	"sabio": {"n": "Sabiduría", "d": "+5 % de experiencia", "por": ["armadura"], "b": {"xp": 0.05}},
	"m_furia": {"n": "Maldición: Furia", "d": "+14 % de daño, −5 % de defensa", "por": ["arma"], "mal": true, "b": {"dmg_arma": 0.14, "red": -0.05}},
	"m_cristal": {"n": "Maldición: Cristal", "d": "+9 % de críticos, −14 de vida", "por": ["arma", "armadura"], "mal": true, "b": {"crit": 0.09, "hp": -14.0}},
	"m_plomo": {"n": "Maldición: Plomo", "d": "+6 % de defensa, −4 % de velocidad", "por": ["armadura"], "mal": true, "b": {"red": 0.06, "vel": -0.04}},
	"azote": {"n": "Azote", "d": "+15 % a moles y duras", "por": ["arma", "arco"]},
	"insectos": {"n": "Matabichos", "d": "+20 % a insectos y crustáceos, y los frena", "por": ["arma", "arco"]},
	"embate": {"n": "Retroceso", "d": "Empujas un 30 % más", "por": ["arma", "arco"]},
	"barrido": {"n": "Barrido", "d": "+5 % de área", "por": ["arma"], "b": {"rad": 0.05}},
	"saqueo": {"n": "Saqueo", "d": "+2 % de que una baja suelte un material", "por": ["arma", "arco"]},
	"caida": {"n": "Densidad", "d": "+12 % de daño en el aire", "por": ["arma"]},
	"brecha": {"n": "Brecha", "d": "+8 % a quien tiene más de media vida", "por": ["arma", "arco"]},
	"canal": {"n": "Canalización", "d": "+15 % a mojadas y 3 % de que caiga un rayo", "por": ["arma", "arco"]},
	"carga": {"n": "Carga rápida", "d": "Disparas un 5 % antes", "por": ["arco"], "b": {"cd_arco": 0.05}},
	"aislante": {"n": "Aislante", "d": "8 % menos de daño de suelo, trampas y proyectiles", "por": ["armadura"]},
	"helada": {"n": "Paso helado", "d": "15 % de helar a quien te toca", "por": ["armadura"]},
	"pluma": {"n": "Caída de pluma", "d": "Planear cansa un 12 % menos", "por": ["armadura"]},
	"respira": {"n": "Respiración", "d": "Frío y falta de aire un 12 % más lentos", "por": ["armadura"]},
	"zancada": {"n": "Zancada de agua", "d": "El agua te frena un 18 % menos", "por": ["armadura"]},
	"irrompible": {"n": "Irrompible", "d": "Cubrirte cansa un 10 % menos", "por": ["armadura"]},
	"reparacion": {"n": "Reparación", "d": "Cada ascua de experiencia cura 0,1", "por": ["armadura"]},
	"alma": {"n": "Velocidad del alma", "d": "+2 % de velocidad", "por": ["armadura"], "b": {"vel": 0.02}},
	"sigilo": {"n": "Paso firme", "d": "Te mueves un 20 % más rápido cubriéndote", "por": ["armadura"]},
	"m_olvido": {"n": "Maldición: Olvido", "d": "+12 % de experiencia, −3 % de velocidad", "por": ["armadura"], "mal": true, "b": {"xp": 0.12, "vel": -0.03}},
	"suerte": {"n": "Suerte", "d": "Mejor botín", "por": ["armadura"]},
}

static func tipo(it: Dictionary) -> String: return BASES[it["b"]]["t"]
static func mult(it: Dictionary) -> float: return MULT[int(it["r"])] * (1.0 + 0.07 * (int(it["p"]) - 1))
const Arsenal := preload("res://scripts/arsenal.gd")
static func nombre(it: Dictionary) -> String: return Arsenal.UNICOS[it["u"]]["n"] if it.has("u") else BASES[it["b"]]["n"]
## Familia: decide el gesto, el tercer golpe y el estado del cargado
static func fam(it: Dictionary) -> String: return BASES[it["b"]].get("fam", it["b"])
static func color(it: Dictionary) -> Color: return Color("ff6f9c") if it.has("u") else COLOR[int(it["r"])]
static func rareza(it: Dictionary) -> String: return "Único" if it.has("u") else RAREZA[int(it["r"])]
static func nivel_enc(it: Dictionary, id: String) -> int: return int(it["e"].get(id, 0))
static func coste_enc(n: int) -> int: return n + 1

## Formas de Veloren por arma: cada objeto toma una según su número y el material sube con la rareza y el poder
const FORMA := {
	"espada": ["sword_longsword_%s_1h", "sword_ornate_%s_1h"], "sable": ["sword_sabre_%s_1h"], "katana": ["sword_katana_%s_2h"], "sierra": ["sword_sawblade_%s_1h"],
	"espadon": ["sword_zweihander_%s_2h", "sword_greatsword_%s_2h", "sword_longsword_%s_2h", "sword_ornate_%s_2h"],
	"hacha": ["axe_axe_%s_2h", "axe_battleaxe_%s_2h", "axe_jagged_%s_2h", "axe_labrys_%s_2h", "axe_ornate_%s_2h"], "alabarda": ["axe_poleaxe_%s_2h", "axe_greataxe_%s_2h"],
	"mazo": ["hammer_hammer_%s_2h", "hammer_greathammer_%s_2h", "hammer_maul_%s_2h", "hammer_ornate_%s_2h", "hammer_warhammer_%s_2h", "hammer_greatmace_%s_2h"],
	"maza": ["hammer_spikedmace_%s_1h", "hammer_hammer_%s_1h", "hammer_ornate_%s_1h", "hammer_warhammer_%s_1h"],
	"baston": ["staff_brand_%s", "staff_grandstaff_%s", "staff_longpole_%s", "staff_ornate_%s", "staff_rod_%s", "staff_staff_%s"], "lanza": ["spear_hoja_%s", "spear_ala_%s", "spear_gancho_%s"],
	"cetro": ["sceptre_ornate_%s", "sceptre_arbor_%s", "sceptre_cane_%s", "sceptre_crook_%s", "sceptre_crozier_%s", "sceptre_grandsceptre_%s", "sceptre_sceptre_%s"],
	"arco_corto": ["bow_shortbow_%s", "bow_bow_%s"], "arco_largo": ["bow_longbow_%s"], "arco_guerra": ["bow_warbow_%s", "bow_greatbow_%s"], "arco_compuesto": ["bow_composite_%s"], "arco_ornado": ["bow_ornate_%s"]}
const METAL := ["bronze", "iron", "steel", "cobalt", "bloodsteel", "orichalcum"]
const MADERA := ["wood", "bamboo", "hardwood", "ironwood", "frostwood", "eldwood"]
## 0 a 5: también se ve en la forja y en la mochila
static func material(it: Dictionary) -> int: return mini(5, int(it["r"]) + (1 if float(it["p"]) >= 10.0 else 0) + (1 if float(it["p"]) >= 22.0 else 0))
static func malla(it: Dictionary) -> String:
	if it.has("u"): return Arsenal.UNICOS[it["u"]]["m"]
	if FORMA.has(it["b"]) and it.has("id") and (int(it["r"]) > 0 or float(it["p"]) >= 3.0 or not FileAccess.file_exists("res://modelos/%s0.malla.res.bin" % it["b"])):
		var l: Array = FORMA[it["b"]]
		var f: String = l[int(it["id"]) % l.size()]
		return "x_a_" + f % (MADERA if f.begins_with("s") and not f.begins_with("sword") and not f.begins_with("spear") or f.begins_with("bow") else METAL)[material(it)]
	if BASES[it["b"]].has("m"):
		var l: Array = BASES[it["b"]]["m"]
		return l[mini(int(it["r"]), l.size() - 1)]
	for r in range(int(it["r"]), -1, -1):
		if FileAccess.file_exists("res://modelos/%s%d.malla.res.bin" % [it["b"], r]):
			return "%s%d" % [it["b"], r]
	return ""

static var _ico := {}     # se guardan: si no, se liberan antes de dibujarse
static func dibujo(m: String) -> Texture2D:
	if not _ico.has(m): _ico[m] = load("res://iconos/%s.png" % m)
	return _ico[m]
static func dibujo_de(b: String) -> Texture2D:
	var k := "a_" + b
	if not _ico.has(k): _ico[k] = load("res://iconos/%s.png" % k) if ResourceLoader.exists("res://iconos/%s.png" % k) else null
	return _ico[k]
static func icono(it: Dictionary) -> Texture2D:
	if BASES[it["b"]]["t"] in ["art", "armadura"] and not it.has("u"):      # 2.23: dibujo propio, dice lo que hace
		var a := dibujo_de(it["b"])
		if a != null: return a
	var m := malla(it)
	if m == "": return null
	if not _ico.has(m): _ico[m] = load("res://iconos/%s.png" % m)
	return _ico[m]

static func crear(b: String, r: int, p: int) -> Dictionary:
	var l := []
	for id: String in ENC:
		if BASES[b]["t"] in ENC[id]["por"]: l.append(id)
	l.shuffle()
	var it := {"b": b, "r": r, "p": clampi(p, 1, 40), "e": {}, "of": l.slice(0, r + 1 if r > 0 else 1), "id": randi()}
	if BASES[b]["t"] != "art" and r >= 1 and randf() < 0.55 or BASES[b]["t"] == "art" and r >= 2 and randf() < 0.4: it["s"] = Arsenal.CONJ.keys().pick_random()
	return it

static func azar(poder: float, suerte := 0, buena := false, arcos := true) -> Dictionary:
	var x := randf() - 0.05 * suerte - (0.35 if buena else 0.0)
	var r := 3 if x < 0.03 else 2 if x < 0.15 else 1 if x < 0.45 else 0
	return crear(BASES.keys().filter(func(k): return arcos or BASES[k]["t"] != "arco").pick_random(), r, roundi(poder + randf_range(-0.6, 1.8)))

static func inicial() -> Dictionary:
	return {"arma": crear("espada", 0, 1), "arco": crear("arco_corto", 0, 1), "armadura": crear("capa", 0, 1), "art1": crear("fuelle", 0, 1), "art2": null, "art3": null}

static func poder(eq: Dictionary) -> float:
	var s := 0.0
	var n := 0
	for k: String in RANURAS:
		if eq.get(k) != null:
			s += float(eq[k]["p"]); n += 1
	return s / maxi(1, n)

static func enc_total(eq: Dictionary, id: String) -> int:
	var s := 0
	for k: String in ["arma", "arco", "armadura"]:
		if eq.get(k) != null: s += nivel_enc(eq[k], id)
	return s

## Fundir: cera y las chispas gastadas
static func fundir(it: Dictionary) -> Array:
	var ch := 0
	for id: String in it["e"]:
		for i in int(it["e"][id]) - (int(it["fo"].get(id, 0)) if it.get("fo") is Dictionary else 0): ch += coste_enc(i)
	return [8 * (int(it["r"]) + 1) + 3 * int(it["p"]), ch]

## Filas para comparar: [nombre, valor, texto, más es mejor]
static func filas(it: Dictionary) -> Array:
	var b: Dictionary = BASES[it["b"]]
	var m := mult(it)
	match b["t"]:
		"arma":
			var g: float = b["dmg"] * m
			return [["Daño por golpe", g, "%.0f" % g, true], ["Golpes por segundo", 1.0 / b["cd"], "%.1f" % (1.0 / b["cd"]), true], ["Alcance", b["rad"], "%.1f m" % b["rad"], true]]
		"arco":
			var g: float = b["dmg"] * m
			return [["Daño por flecha", g, "%.0f" % g, true], ["Flechas", b["num"], str(b["num"]), true], ["Tiros por segundo", 1.0 / b["cd"], "%.1f" % (1.0 / b["cd"]), true], ["Atraviesa", b["pasa"], str(b["pasa"]), true]]
		"armadura":
			return [["Vida", b["hp"] * m, "+%.0f" % (b["hp"] * m), true], ["Defensa", red(it), "%.0f %%" % (red(it) * 100), true]]
	return [["Fuerza", m, "×%.2f" % m, true], ["Recarga", b["cdr"], "%.0f s" % b["cdr"], false]]

static func red(it: Dictionary) -> float:
	return minf(0.35, float(BASES[it["b"]]["red"]) * (1.0 + 0.25 * int(it["r"])) * (1.0 + 0.02 * (int(it["p"]) - 1)))
