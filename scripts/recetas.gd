extends RefCounted
## 0.992: lo que se hace en el Refugio del Alba: 36 platos, 44 muebles y 20 armas y armaduras. (Sin class_name: llega por el actualizador.)

## Despensa: nombre, icono
const DESP := {
	"zanahoria": ["Zanahorias", "x_o_carrot_5"], "rabano": ["Rábanos", "x_o_radish_4"], "lechuga": ["Lechugas", "x_o_lettuce_lettuce_ready"], "tomate": ["Tomates", "x_o_tomato_4"], "maiz": ["Maíz", "x_o_corn_corn_5"],
	"trigo": ["Trigo", "x_o_wheat_yellow_wheat_9"], "nabo": ["Nabos", "x_o_turnip_turnip_5"], "calabaza": ["Calabazas", "x_o_pumpkin_6"], "lino": ["Lino", "x_o_flax_flax_5"],
	"payaso": ["Pez payaso", "x_p_payaso"], "pirana": ["Piraña", "x_p_pirana"], "lucio": ["Lucio helado", "x_p_lucio"], "marlin": ["Marlín", "x_p_marlin"],
	"carne": ["Carne", "x_a_hammer_burnt_drumstick"], "manzana": ["Manzanas", "x_o_fruit_apple"], "miel": ["Miel", "x_o_beehive_beehive"], "coco": ["Cocos", "x_o_fruit_coconut"]}

## Cultivo: fases del modelo, albas que tarda, cuánto da, albas vividas para tener la semilla
const HUERTO := {
	"zanahoria": [["carrot_0", "carrot_1", "carrot_3", "carrot_5"], 2, 3, 0], "rabano": [["radish_0", "radish_1", "radish_2", "radish_4"], 1, 2, 0], "lechuga": [["lettuce_lettuce_harvested", "lettuce_lettuce", "lettuce_lettuce_ready"], 2, 3, 0],
	"tomate": [["tomato_0", "tomato_1", "tomato_2", "tomato_4"], 3, 5, 2], "trigo": [["wheat_yellow_wheat_1", "wheat_yellow_wheat_4", "wheat_yellow_wheat_6", "wheat_yellow_wheat_9"], 2, 4, 3], "nabo": [["turnip_turnip_0", "turnip_turnip_2", "turnip_turnip_3", "turnip_turnip_5"], 2, 3, 4],
	"maiz": [["corn_corn_0", "corn_corn_2", "corn_corn_3", "corn_corn_5"], 3, 5, 6], "lino": [["flax_flax_0", "flax_flax_2", "flax_flax_3", "flax_flax_5"], 2, 3, 8], "calabaza": [["pumpkin_1", "pumpkin_3", "pumpkin_5", "pumpkin_6"], 4, 4, 10]}

## Peces: peso al salir, tamaño mínimo y máximo en cm
const PESCA := {"payaso": [46, 8, 18], "pirana": [30, 18, 40], "lucio": [17, 45, 110], "marlin": [7, 150, 380]}

## Platos: nombre, ingredientes (despensa o materiales) y lo que dan en la siguiente noche
const PLATOS := {
	"sopa": ["Sopa de huerta", {"zanahoria": 1, "nabo": 1}, {"hp": 25.0}], "ensalada": ["Ensalada verde", {"lechuga": 2}, {"vel": 0.04}], "rabanos": ["Rábanos encurtidos", {"rabano": 2}, {"cd_arma": 0.04}],
	"asado": ["Asado de campo", {"carne": 2}, {"dmg_arma": 0.08}], "estofado": ["Estofado espeso", {"carne": 1, "zanahoria": 1, "nabo": 1}, {"hp": 20.0, "dmg_arma": 0.06}], "pan": ["Pan de ceniza", {"trigo": 2}, {"red": 0.03}],
	"tostada": ["Tostada con miel", {"trigo": 1, "miel": 1}, {"xp": 0.08}], "empanada": ["Empanada de carne", {"trigo": 1, "carne": 1}, {"hp": 20.0, "red": 0.02}], "pisto": ["Pisto", {"tomate": 2, "calabaza": 1}, {"hp": 45.0}],
	"tomates": ["Tomates asados", {"tomate": 2}, {"quema": 2.0}], "mazorca": ["Mazorca a la brasa", {"maiz": 2}, {"explota": 0.05}], "tortas": ["Tortas de maíz", {"maiz": 1, "trigo": 1}, {"vel": 0.03, "hp": 15.0}],
	"crema": ["Crema de calabaza", {"calabaza": 1, "zanahoria": 1}, {"sangre": 0.05}], "pastel_c": ["Pastel de calabaza", {"calabaza": 1, "trigo": 1, "miel": 1}, {"xp": 0.1, "hp": 20.0}], "manzana_a": ["Manzana asada", {"manzana": 1, "miel": 1}, {"sangre": 0.06}],
	"compota": ["Compota", {"manzana": 2}, {"hp": 20.0, "vel": 0.02}], "tarta": ["Tarta de manzana", {"manzana": 2, "trigo": 1}, {"xp": 0.12}], "hidromiel": ["Hidromiel", {"miel": 2}, {"furia": 0.3}],
	"setas_s": ["Salteado de setas", {"seta": 4, "rabano": 1}, {"veneno": 2.0}], "sopa_s": ["Sopa de setas", {"seta": 3, "nabo": 1}, {"veneno": 1.5, "hp": 15.0}], "infusion": ["Infusión de hierbas", {"hierba": 5}, {"poder_cd": 0.06}],
	"fritura": ["Fritura menuda", {"payaso": 2}, {"crit": 0.04}], "brocheta": ["Brocheta de mar", {"payaso": 1, "tomate": 1}, {"crit": 0.03, "vel": 0.02}], "pirana_f": ["Piraña frita", {"pirana": 1}, {"sangra": 0.08}],
	"caldo_p": ["Caldo de piraña", {"pirana": 1, "nabo": 1}, {"sangra": 0.06, "hp": 15.0}], "lucio_h": ["Lucio en su hielo", {"lucio": 1}, {"hiela": 0.06}], "lucio_c": ["Lucio con calabaza", {"lucio": 1, "calabaza": 1}, {"hiela": 0.06, "hp": 30.0}],
	"marlin_p": ["Marlín a la plancha", {"marlin": 1}, {"dmg_arma": 0.15}], "guiso_m": ["Guiso marinero", {"marlin": 1, "tomate": 1, "nabo": 1}, {"dmg_arma": 0.12, "hp": 40.0}], "coco_d": ["Dulce de coco", {"coco": 1, "miel": 1}, {"ulti": 0.1}],
	"arroz": ["Trigo con coco", {"coco": 1, "trigo": 2}, {"red": 0.04}], "chile": ["Picante de la Quemada", {"tomate": 2, "savia": 2}, {"quema": 3.0, "dmg_arma": 0.05}], "festin": ["Festín del alba", {"carne": 2, "calabaza": 1, "trigo": 2, "manzana": 1}, {"hp": 50.0, "dmg_arma": 0.12, "xp": 0.08}],
	"racion": ["Ración de vigía", {"carne": 1, "trigo": 1, "miel": 1}, {"red": 0.04, "hp": 25.0}], "arquero": ["Merienda de arquera", {"manzana": 1, "maiz": 1}, {"dmg_arco": 0.12}], "sabio": ["Caldo del sabio", {"lino": 1, "hierba": 3}, {"poder_cd": 0.1, "ulti": 0.06}]}

## Hueco de la casa -> {mueble: [nombre, malla, lo que pide]}
const MUEBLES := {
	"cama": {"m_saco": ["Jergón", "x_o_furniture_bed_savannah", {"hierba": 6}], "m_bosque": ["Cama de bosque", "x_o_furniture_bed_wood_woodland", {"madera": 12}], "m_costa": ["Cama de costa", "x_o_furniture_bed_coastal", {"madera": 10, "perla": 2}], "m_risco": ["Cama de risco", "x_o_furniture_bed_cliff", {"piedra": 12, "gema": 1}], "m_duna": ["Cama de duna", "x_o_furniture_bed_desert", {"madera": 8, "cobre": 4}]},
	"mesa": {"t_redonda": ["Mesa redonda", "x_o_furniture_diningtable_wood_woodland_round", {"madera": 6}], "t_cuadra": ["Mesa cuadrada", "x_o_furniture_diningtable_wood_woodland_square", {"madera": 6}], "t_costa": ["Mesa de costa", "x_o_furniture_table_coastal_large", {"madera": 8, "perla": 1}], "t_dunas": ["Mesa baja", "x_o_furniture_table_arabic_large", {"madera": 6, "cobre": 2}]},
	"silla": {"s_madera": ["Silla", "x_o_furniture_chair_wood_woodland", {"madera": 3}], "s_madera2": ["Silla de respaldo", "x_o_furniture_chair_wood_woodland2", {"madera": 4}], "s_cojin": ["Cojín", "x_o_furniture_cushion_arabic", {"hierba": 4}], "s_diván": ["Diván", "x_o_furniture_canape_arabic", {"madera": 6, "hierba": 6}]},
	"armario": {"a_copa": ["Alacena", "x_o_furniture_cupboard_arabic", {"madera": 8}], "a_mesa": ["Alacena de barro", "x_o_furniture_cupboard_mesa", {"madera": 6, "piedra": 4}], "a_cajon": ["Cajonera", "x_o_furniture_drawer_wood_woodland_S_0", {"madera": 6}], "a_cajon2": ["Cajonera pintada", "x_o_furniture_drawer_wood_woodland_S_1", {"madera": 6, "hierba": 2}], "a_percha": ["Perchero", "x_o_furniture_coatrack_wood_woodland", {"madera": 3}]},
	"libros": {"l_uno": ["Estantería", "x_o_furniture_bookshelf_middle_0", {"madera": 8}], "l_dos": ["Estantería llena", "x_o_furniture_bookshelf_middle_1", {"madera": 9}], "l_tres": ["Estantería con frascos", "x_o_furniture_bookshelf_middle_2", {"madera": 9, "seta": 2}], "l_arco": ["Librería de arco", "x_o_furniture_bookshelf_arabic", {"madera": 12, "cobre": 2}]},
	"luz": {"f_calle": ["Farola", "x_o_furniture_street_lamp_0", {"hierro": 4, "savia": 1}], "f_estrella": ["Estrella colgante", "x_o_furniture_moravian_star_orange", {"gema": 1, "savia": 2}], "f_nieve": ["Copo de luz", "x_o_furniture_snowflake_light", {"escarcha": 3}], "f_vela": ["Vela", "x_o_wizard_candle", {"savia": 1}]},
	"planta": {"p_uno": ["Jardinera", "x_o_furniture_planter_0", {"piedra": 4, "hierba": 2}], "p_dos": ["Jardinera de flores", "x_o_furniture_planter_2", {"piedra": 4, "hierba": 3}], "p_tres": ["Jardinera alta", "x_o_furniture_planter_4", {"piedra": 5, "hierba": 3}], "p_maceta": ["Maceta", "x_o_furniture_flowerpot_wood_woodland_S", {"madera": 2, "hierba": 1}], "p_cactus": ["Cactus", "x_o_cacti_barrel_cactus", {"cobre": 1}]},
	"trofeo": {"q_oso": ["Cabeza de oso", "x_o_furniture_trophyframe_wood_bear", {"madera": 4, "gema": 1}], "q_ciervo": ["Cabeza de ciervo", "x_o_furniture_trophyframe_wood_deer", {"madera": 4, "gema": 1}], "q_asta": ["Astas de Hirdrasil", "x_o_furniture_hirdrasil_antler", {"gema": 3}], "q_timon": ["Timón", "x_o_furniture_helm_wood", {"madera": 6, "perla": 1}], "q_espejo": ["Espejo", "x_o_furniture_mirror_wood_M", {"madera": 3, "gema": 1}]},
	"cofre": {"c_cofre": ["Cofre", "x_o_chests_chest", {"madera": 6, "hierro": 2}], "c_caja": ["Caja", "x_o_furniture_crate_0", {"madera": 4}], "c_barril": ["Barril", "x_o_furniture_barrel", {"madera": 4, "hierro": 1}], "c_cesta": ["Cesta", "x_o_furniture_basket_woven_L", {"hierba": 5}]},
	"rincon": {"r_fuente": ["Fuente", "x_o_furniture_fountain_arabic", {"piedra": 14, "gema": 2}], "r_hogar": ["Chimenea", "x_o_furniture_hearth", {"piedra": 10, "savia": 2}], "r_horno": ["Horno", "x_o_furniture_oven_arabic", {"piedra": 10}], "r_estatua": ["Estatua de barro", "x_o_furniture_terracotta_statue_0", {"piedra": 8, "cobre": 3}]}}

## Forja de Bruno: base -> lo que pide. Sale con el poder que llevas y rareza al azar
const ARMAS := {"espada": {"hierro": 6, "madera": 2}, "sable": {"hierro": 6, "cobre": 2}, "sierra": {"hierro": 7, "savia": 2}, "katana": {"hierro": 8, "gema": 1}, "espadon": {"hierro": 11, "madera": 3}, "hacha": {"hierro": 6, "madera": 5}, "alabarda": {"hierro": 8, "madera": 6},
	"mazo": {"piedra": 10, "madera": 5}, "maza": {"piedra": 6, "hierro": 5}, "daga": {"hierro": 4, "madera": 1}, "lanza": {"madera": 8, "hierro": 3}, "baston": {"madera": 7, "savia": 4}, "cetro": {"madera": 5, "lirio": 4},
	"arco_corto": {"madera": 6, "hierba": 4}, "arco_largo": {"madera": 9, "hierba": 5}, "arco_guerra": {"madera": 10, "hierro": 4}, "arco_compuesto": {"madera": 8, "cobalto": 3}, "arco_ornado": {"madera": 8, "gema": 2}, "ballesta": {"madera": 8, "hierro": 6}, "capa": {"hierba": 10, "madera": 2}, "cota": {"hierro": 12}, "tunica": {"hierba": 8, "escarcha": 3}}

static func total() -> int:
	var n := PLATOS.size() + ARMAS.size() + preload("res://scripts/consumo.gd").CONS.size()
	for k: String in MUEBLES: n += MUEBLES[k].size()
	return n
