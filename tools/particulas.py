"""Convierte el shader de partículas de Veloren (GPL 3.0) a Godot. Uso: particulas.py particle-vert.glsl"""
import re, sys
s = open(sys.argv[1]).read()
s = re.sub(r'//[^\n]*', '', s).replace('srgb_to_linear(', '(')
num = dict(re.findall(r'const int ([A-Z_]+) = (\d+);', s))
cu = s[s.index('switch(inst_mode)'):]
casos = re.findall(r'case ([A-Z_]+):(.*?)break;', cu, re.S)
VAR = ['momentum', 'spiral_radius', 'ice_color', 'blue_color', 'size', 'red_color', 'purp_color', 'raise', 'lower', 'brown_color']
FUERA = ('uint', 'start_pos', 'tick_loop', 'alt_at', 'loop_inst_time', 'quadratic', 'inst_start_wind', 'tick.', 'inst_time')
fun = lambda n: re.search(r'\n(?:vec3|mat4|float) ' + n + r'\(.*?\n\}', s, re.S).group(0)
out = []; malos = []; usados = []
def args(t):
    n = 0; a = ['']
    for ch in t:
        if ch in '([': n += 1
        if ch in ')]': n -= 1
        if ch == ',' and n == 0: a.append(''); continue
        a[-1] += ch
    return [x.strip() for x in a]
def flota(t):      # Godot no convierte enteros solos
    return re.sub(r'(?<![\w.\[])(\d+)(?![\w.\]])', r'\1.0', t)
for n, c in casos:
    if any(f in c for f in FUERA): malos.append(n); continue
    i = c.index('Attr('); d = 0
    for j in range(i+4, len(c)):
        d += c[j] == '('; d -= c[j] == ')'
        if d == 0: break
    a = args(c[i+5:j]); pre = c[:c.rindex('attr', 0, i)].strip()
    if len(a) != 4: malos.append(n); continue
    pre = '\n'.join(re.sub(r'^\s*float (' + '|'.join(VAR) + r')\b', r'\1', l) for l in pre.split('\n'))
    t = f'{pre}\noffs = {a[0]}; esc = {a[1]}; col = {a[2]}; rot = {a[3]};'
    t = flota(t)
    out.append((int(num[n]), n, re.sub(r'\n\s*\n', '\n', t))); usados.append(n)
MAC = {'lifetime': ([], 'lt'), 'percent': ([], 'pc'), 'linear_motion': (['a','b'], '((@a) + (@b) * lt)'), 'grav_vel': (['a'], 'vec3(0.0, 0.0, -(@a) * lt)'), 'linear_scale': (['a'], '(lt * (@a))'), 'exp_scale': (['a'], '(1.0 / (1.0 - lt * (@a)))'),
 'slow_end': (['a'], '((1.0 + (@a)) * pc / (pc + (@a)))'), 'slow_start': (['a'], '(1.0 - (1.0 + (@a)) * (1.0 - pc) / ((1.0 - pc) + (@a)))'), 'start_end': (['a','b'], 'mix(@a, @b, pc)'), 'blown_by_wind': (['a','b'], '(vec3(0.6, 0.3, 0.0) * lt * pow(pc, @a) * (@b))'), 'identity': ([], 'mat4(1.0)')}
def expande(t):
    while True:
        m = re.search(r'\b(' + '|'.join(MAC) + r')\(', t)
        if not m: return t
        d = 0
        for j in range(m.end()-1, len(t)):
            d += t[j] == '('; d -= t[j] == ')'
            if d == 0: break
        pa, cu = MAC[m.group(1)]; ar = args(t[m.end():j]) if pa else []
        for n_, v in zip(pa, ar): cu = cu.replace('@' + n_, v)
        t = t[:m.start()] + cu + t[j+1:]
cad = '\n'.join(('if' if k == 0 else 'else if') + f' (modo == {i}) {{ // {n}\n{t}\n}}' for k, (i, n, t) in enumerate(out))
sh = '''shader_type spatial;
render_mode unshaded, skip_vertex_transform, shadows_disabled;
uniform float reloj = 0.0;
uniform vec3 luz = vec3(0.75);
varying vec4 vc;
varying flat float brilla;
const float earth_gravity = 9.807;
const float inst_nada = 0.0;
float azar(float a, float b) { return fract(sin(dot(vec2(a, b), vec2(12.9898, 78.233))) * 43758.5453) * 2.0 - 1.0; }
''' + '\n'.join(flota(fun(n)) for n in ('on_floor', 'spin_in_axis', 'align_to_axis', 'perp_axis1', 'perp_axis2', 'spiral_motion')) + '''
void vertex() {
	float ent = INSTANCE_CUSTOM.w;
	float lt = reloj - INSTANCE_CUSTOM.x;
	float inst_lifespan = INSTANCE_CUSTOM.y;
	int modo = int(INSTANCE_CUSTOM.z + 0.5);
	float pc = lt / max(inst_lifespan, 0.001);
	vec3 ori = MODEL_MATRIX[3].xyz;
	vec3 di = MODEL_MATRIX[0].xyz;
	vec3 inst_dir = vec3(di.x, -di.z, di.y);
	vec3 offs = vec3(0.0); vec3 esc = vec3(0.0); vec4 col = vec4(1.0); mat4 rot = mat4(1.0);
	float f_reflect = 1.0;
	vec2 vel = vec2(0.0);
	float ''' + ' = 0.0; float '.join(VAR) + ''' = 0.0;
	if (lt >= 0.0 && pc < 1.0) {
		''' + ' '.join(f'float rand{i} = azar(ent, {i+1}.37);' for i in range(10)) + '\n' + cad + '''
	}
	esc *= pow(max(col.a, 0.0), 0.25);
	vec3 p = VERTEX;
	p = (rot * vec4(p * max(esc, vec3(0.0)) / 11.0, 1.0)).xyz + offs;
	vec3 nn = (rot * vec4(NORMAL, 0.0)).xyz;
	vec3 w = ori + vec3(p.x, p.z, -p.y);
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
	float som = 0.72 + 0.28 * nn.z;
	brilla = 1.0 - f_reflect;
	vc = vec4(mix(col.rgb * luz * som, col.rgb * (0.85 + 0.15 * nn.z), brilla), col.a);
}
void fragment() {
	// los brillos de Veloren van en HDR: se comprimen para que no quemen
	vec3 c = vc.rgb;
	float m = max(c.r, max(c.g, c.b));
	ALBEDO = brilla > 0.5 ? pow(c / max(m, 1.0), vec3(1.75)) : c / max(m, 1.0);
}
'''
sh = sh.replace('vec3 perp_axis =', 'perp_axis =').replace('vec2 vel = vec2(0.0);', 'vec2 vel = vec2(0.0); vec3 perp_axis = vec3(0.0);')
sh = re.sub(r'vec2 vel = vec2\(rand4', 'vel = vec2(rand4', sh).replace('normalize(vec2(rand0, rand1)) * 0.1, 0.6', 'normalize(vec2(rand0, rand1)) * 0.1, 0.6')
sh = sh.replace('PI_', 'PI')
def m4(m):
    a = args(m.group(1)); return 'mat4(' + ', '.join('vec4(' + ', '.join(a[i:i+4]) + ')' for i in range(0, 16, 4)) + ');'
sh = re.sub(r'mat4\((\n.*?)\);', m4, sh, flags=re.S)
sh = expande(sh)
open('scripts/particulas_sh.gd', 'w').write('extends RefCounted\n## Generado por tools/particulas.py a partir de particle-vert.glsl de Veloren (GPL 3.0)\nconst M := {' + ', '.join(f'"{n}": {i}' for i, n, _ in out) + '}\nconst SH := """\n' + sh.replace('\\', '\\\\') + '"""\n')
print(len(usados), 'clases; fuera', malos)
