"""Marcos propios (dibujados aquí) e iconos de habilidad de Veloren (GPL 3.0). Uso: interfaz.py CARPETA_element"""
import sys, os
from PIL import Image, ImageDraw
E = sys.argv[1]; O = 'iconos'
def h(c, a=255): return tuple(int(c[i:i+2], 16) for i in (0, 2, 4)) + (a,)
def marco(n, arriba, abajo, borde, luz, esq, a=255, hundido=False):
    t = 16; im = Image.new('RGBA', (t, t)); p = im.load()
    for y in range(t):
        for x in range(t):
            d = min(x, y, t-1-x, t-1-y); cx = min(x, t-1-x); cy = min(y, t-1-y)
            if cx + cy < 2: continue                      # esquina comida
            k = y / (t-1); f = tuple(round(h(arriba)[i]*(1-k) + h(abajo)[i]*k) for i in range(3)) + (a,)
            c = f
            if d == 0 or cx + cy == 2: c = h('0a0d14')
            elif d == 1 or cx + cy == 3: c = h(borde)
            elif d == 2 and y == 2 and not hundido: c = h(luz)
            elif d == 2 and y == t-3: c = h('0a0d14', 110)
            if esq and cx == 2 and cy == 2: c = h(esq)
            p[x, y] = c
    im.resize((t*3, t*3), Image.NEAREST).save(f'{O}/ui_{n}.png')
marco('normal', '2f394b', '222a38', '56657f', '44526b', '8fa0bd')
marco('hover', '3d4a62', '2c374a', 'c08a45', '586a89', 'ffb454')
marco('pressed', '1a202c', '232b39', '56657f', '1a202c', None, hundido=True)
marco('disabled', '1b202a', '1b202a', '2c3442', '1b202a', None)
marco('on', 'b86f26', '8e5118', 'ffb454', 'dc9445', 'fff0c8')
marco('panel', '161b26', '10141d', '7a5a30', '2a3040', 'ffb454', 225)
marco('casilla', '4a4a4a', '333333', 'f4f4f4', '6a6a6a', 'ffffff')
marco('casilla_on', '7a7a7a', '585858', 'ffffff', 'ffffff', 'ffffff')
im = Image.new('RGBA', (16, 16)); p = im.load()              # foco: solo borde
for y in range(16):
    for x in range(16):
        cx, cy = min(x, 15-x), min(y, 15-y)
        if cx + cy >= 2 and (min(cx, cy) < 2 or cx + cy <= 3): p[x, y] = h('ffb454')
im.resize((48, 48), Image.NEAREST).save(f'{O}/ui_focus.png')

S = 'skills/'; B = 'de_buffs/'; T = S + 'skilltree/'
M = {
 'farol': S+'sword/crescent_slash', 'ascuas': S+'staff/fire_breath', 'halo': S+'skill_fire_aoe', 'campana': S+'hammer/thunderclap', 'lucier': B+'debuff_heatstroke_0', 'astas': S+'sword/heavy_pillar_thrust',
 'aceite': T+'physical_damage', 'mecha': T+'utility_duration', 'cristal': T+'magic_radius', 'botas': T+'utility_speed', 'abrigo': T+'health_plus', 'iman': T+'energy_plus', 'raicilla': B+'buff_potion_0',
 'filo_alba': S+'sword/agile_double_slash', 'ronda': S+'sword/cleaving_crescent_slash', 'juramento': S+'sword/defensive_stalwart_sword', 'llama_fiel': S+'staff/pyroclasm', 'estela': S+'staff/fire_dash', 'centinela': S+'sword/defensive_counter',
 'corteza': S+'hammer/tenacity', 'savia': S+'axe/bloodfeast', 'hacha_honda': S+'axe/cleave', 'furia': S+'axe/berserk', 'astillas': S+'axe/fracture', 'raigon': S+'axe/defiance',
 'carcaj': S+'bow/fusillade', 'punta': S+'bow/heavy_nock', 'viento': B+'buff_stormchaser', 'ojo': B+'buff_eagleeye', 'abrojos': S+'bow/thorn_stake', 'tensa': 'weapons/bow',
 'pavesa': B+'debuff_burning_0', 'polvora': T+'debuff_explosion', 'boca_ancha': T+'debuff_radius', 'aceite_negro': S+'staff/napalm_strike', 'soplo': T+'magic_speed', 'brasa_viva': S+'axe/adrenaline_rush',
 'ponzona': B+'debuff_poisoned_0', 'garganta': S+'sword/crippling_deep_rend', 'niebla': S+'sword/agile_feint', 'mil_cortes': S+'sword/agile_hundred_cuts', 'rapina': S+'lifesteal', 'acecho': S+'axe/savage_sense',
 'eco_grave': S+'hammer/tremor', 'badajo': S+'hammer/solid_smash', 'resonancia': T+'physical_knockback', 'bronce': S+'hammer/rampart', 'vibrato': S+'hammer/breach', 'procesion': S+'hammer/iron_tempest',
 'raices': B+'debuff_rooted_0', 'zarzas': B+'debuff_ensnared_0', 'gemelo': S+'sword/agile_dancing_edge', 'humo': B+'debuff_cursed_0', 'temblor': S+'hammer/seismic_shock', 'resaca': S+'axe/riptide', 'cepo': S+'bow/septic_shot', 'reguero': S+'bow/burning_broadhead',
 'destilado': S+'heal_bomb', 'emplasto': S+'heal_0', 'vapor': T+'heal_radius', 'autopsia': B+'debuff_offbalance_0', 'abono': T+'heal_damage', 'corteza2': B+'buff_resilience', 'polen': S+'heal_aoe', 'raigal': T+'heal_duration',
 'remache': 'weapons/swordshield', 'rodela': B+'buff_invincibility_0', 'peso_m': S+'hammer/wide_wallop', 'gong': S+'hammer/earthshaker', 'aguanieve': B+'debuff_chilled', 'ventisca': S+'bow/freezing_broadhead', 'filo_h': B+'debuff_frozen_0', 'calma_h': B+'buff_frigid',
 'asta_l': S+'sword/basic_thrust', 'galope': T+'physical_speed', 'punteria': B+'buff_imminentcritical', 'impulso_l': S+'sword/heavy_skewer', 'engrase': T+'physical_projectile_speed', 'virote': S+'bow/jolt_arrow', 'haz_v': S+'bow/barrage', 'mira_b': B+'buff_heartseeker',
 'frascos': B+'debuff_potionsickness_0', 'brotes_a': S+'bow/poison_broadhead', 'puas_e': S+'sword/defensive_riposte', 'carambanos': S+'bow/freeze_arrow', 'jabalinas': S+'sword/cleaving_skewer', 'petardos': S+'bow/ignite_arrow',
 'meteoro': S+'staff_m2', 'llamarada': S+'skill_flamethrower', 'g_crit': B+'buff_eagleeye', 'g_critx': B+'debuff_bleed_0', 'g_sangre': S+'lifesteal', 'g_evita': T+'skill_dodge', 'g_piel': B+'buff_resilience', 'g_poder': T+'physical_speed', 'g_ulti': S+'staff/pyroclasm',   # el resto, en iconos_propios.py
 's_fuerza': T+'physical_amount', 's_vida': T+'physical_heal', 's_prisa': T+'physical_cost', 's_piel': S+'hammer/rampart',
 'esquiva': T+'skill_dodge', 'guardia': 'weapons/swordshield', 'tisana': B+'buff_potion_0',
 'pod_vigia': S+'sword/basic_mighty_strike', 'pod_lenador': S+'axe/maelstrom', 'pod_cazadora': S+'bow/barrage', 'pod_farolero': S+'staff/staff_m2', 'pod_sombra': S+'sword/crippling_eviscerate', 'pod_campanera': S+'hammer/earthshaker', 'pod_boticaria': S+'heal_bomb', 'pod_raizal': B+'debuff_rooted_0', 'pod_guardian': S+'axe/bulkhead', 'pod_escarcha': B+'debuff_frozen_0', 'pod_lancera': S+'sword/heavy_skewer', 'pod_ballestero': S+'bow/heavy_nock',
 'ult_vigia': B+'debuff_heatstroke_0', 'ult_lenador': S+'axe/berserk', 'ult_cazadora': S+'bow/death_volley', 'ult_farolero': S+'staff/pyroclasm', 'ult_sombra': B+'debuff_cursed_0', 'ult_campanera': S+'hammer/thunderclap', 'ult_boticaria': S+'heal_aoe', 'ult_raizal': S+'sceptre_protection', 'ult_guardian': S+'hammer/tenacity', 'ult_escarcha': B+'debuff_chilled', 'ult_lancera': S+'axe/adrenaline_rush', 'ult_ballestero': S+'bow/fusillade',
}
idx = {}
for r, _, fs in os.walk(E):
    for f in fs:
        if f.endswith('.png'): idx.setdefault(f[:-4], []).append(os.path.join(r, f))
falta = []
for k, v in M.items():
    b = os.path.basename(v); l = idx.get(b, [])
    q = [x for x in l if x.endswith(v + '.png')] or [x for x in l if '/' + v.split('/')[-2] in x] or l
    if not q: falta.append((k, v)); continue
    im = Image.open(q[0]).convert('RGBA'); e = max(1, round(120 / max(im.size)))
    im = im.resize((im.width * e, im.height * e), Image.NEAREST)
    lado = max(im.size); c = Image.new('RGBA', (lado, lado)); c.paste(im, ((lado-im.width)//2, (lado-im.height)//2))
    m = Image.new('L', (lado, lado), 0); ImageDraw.Draw(m).rounded_rectangle((0, 0, lado-1, lado-1), lado//8, fill=255)
    c.putalpha(Image.composite(c.getchannel('A'), m, m)); c.save(f'{O}/h_{k}.png')
print(len(M) - len(falta), 'iconos; faltan', falta)
