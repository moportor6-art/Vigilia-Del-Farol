extends RefCounted
## Generado por tools/particulas.py a partir de particle-vert.glsl de Veloren (GPL 3.0)
const M := {"SMOKE": 0, "BLACK_SMOKE": 37, "CAMPFIRE": 1, "FIRE_BOWL": 18, "GUN_POWDER_SPARK": 2, "SHRAPNEL": 3, "BIG_SHRAPNEL": 27, "FIREWORK_BLUE": 4, "FIREWORK_GREEN": 5, "FIREWORK_PURPLE": 6, "FIREWORK_RED": 7, "FIREWORK_WHITE": 8, "FIREWORK_YELLOW": 9, "LEAF": 10, "FIREFLY": 11, "BEE": 12, "GROUND_SHOCKWAVE": 13, "ENERGY_HEALING": 14, "ENERGY_NATURE": 15, "FLAMETHROWER": 16, "EXPLOSION": 20, "ICE": 21, "FIRE_SHOCKWAVE": 17, "FIRE_LOW_SHOCKWAVE": 73, "CULTIST_FLAME": 23, "STATIC_SMOKE": 24, "BLOOD": 25, "ENRAGED": 26, "LASER": 28, "BUBBLES": 29, "WATER": 30, "ICE_SPIKES": 31, "DRIP": 32, "TORNADO": 33, "DEATH": 34, "ENERGY_BUFFING": 35, "WEB_STRAND": 36, "STEAM": 39, "BARRELORGAN": 40, "GIGA_SNOW": 42, "CYCLOPS_CHARGE": 43, "INK": 46, "ICE_WHIRLWIND": 47, "FIERY_BURST": 48, "FIERY_BURST_VORTEX": 49, "FIERY_BURST_ASH": 51, "PHOENIX_CLOUD": 53, "ENERGY_PHOENIX": 55, "CLAY_SHRAPNEL": 58, "AIRFLOW": 59, "SPORE": 60, "FLAME_TORNADO": 62, "POISON": 63, "WATER_FOAM": 64, "ENGINE_JET": 65, "FIRE_GIGAS_ASH": 67, "FIRE_GIGAS_WHIRLWIND": 68, "FIRE_GIGAS_OVERHEAT": 69, "FIRE_GIGAS_EXPLOSION": 70, "FIRE_PILLAR_INDICATOR": 71, "FIRE_PILLAR": 72, "PIPE_SMOKE": 74, "TRAIN_SMOKE": 75, "BUBBLE": 76, "BUBBLE_AMBIENT": 83, "ELEPHANT_VACUUM": 77, "ELECTRIC_SPARKS": 78, "FLAMETHROWER_BLUE": 79, "FLAME_CLOAK_ORBIT": 80, "DUST": 81, "CAVE_DUST": 82}
const SH := """
shader_type spatial;
render_mode unshaded, skip_vertex_transform, shadows_disabled;
uniform float reloj = 0.0;
uniform vec3 luz = vec3(0.75);
varying vec4 vc;
varying flat float brilla;
const float earth_gravity = 9.807;
const float inst_nada = 0.0;
float azar(float a, float b) { return fract(sin(dot(vec2(a, b), vec2(12.9898, 78.233))) * 43758.5453) * 2.0 - 1.0; }

vec3 on_floor(float z, float bounce, vec3 pos) {
    if (pos.z < z) {
        return vec3(pos.xy, z + abs(sin(z - pos.z)) * bounce / (1.0 + z - pos.z));
    } else {
        return pos;
    }
}

mat4 spin_in_axis(vec3 axis, float angle)
{
    axis = normalize(axis);
    float s = sin(angle);
    float c = cos(angle);
    float oc = 1.0 - c;

    return mat4(vec4(oc * axis.x * axis.x + c, oc * axis.x * axis.y - axis.z * s, oc * axis.z * axis.x + axis.y * s, 0.0), vec4(oc * axis.x * axis.y + axis.z * s, oc * axis.y * axis.y + c, oc * axis.y * axis.z - axis.x * s, 0.0), vec4(oc * axis.z * axis.x - axis.y * s, oc * axis.y * axis.z + axis.x * s, oc * axis.z * axis.z + c, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
}

mat4 align_to_axis(vec3 axis)
{
    axis = normalize(axis);
    float r_xy = sqrt(axis.x * axis.x + axis.y * axis.y);
    float c;
    float s;
    if (r_xy < 0.001) {
        s = 0.0;
        c = 1.0;
    } else {
        s = axis.y / r_xy;
        c = axis.x / r_xy;
    }

    return mat4(vec4(axis.x, -s, -axis.z * c, 0.0), vec4(axis.y, c, -axis.z * s, 0.0), vec4(axis.z, 0.0, r_xy, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
}

vec3 perp_axis1(vec3 axis) {
    return normalize(vec3(axis.y + axis.z, -axis.x + axis.z, -axis.x - axis.y));
}

vec3 perp_axis2(vec3 axis1, vec3 axis2) {
    return normalize(vec3(axis1.y * axis2.z - axis1.z * axis2.y, axis1.z * axis2.x - axis1.x * axis2.z, axis1.x * axis2.y - axis1.y * axis2.x));
}

vec3 spiral_motion(vec3 line, float radius, float time_function, float frequency, float offset) {
    vec3 axis2 = perp_axis1(line);
    vec3 axis3 = perp_axis2(line, axis2);

    return line * time_function + vec3(
        radius * cos(frequency * time_function - offset) * axis2.x + radius * sin(frequency * time_function - offset) * axis3.x,
        radius * cos(frequency * time_function - offset) * axis2.y + radius * sin(frequency * time_function - offset) * axis3.y,
        radius * cos(frequency * time_function - offset) * axis2.z + radius * sin(frequency * time_function - offset) * axis3.z);
}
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
	vec2 vel = vec2(0.0); vec3 perp_axis = vec3(0.0);
	float momentum = 0.0; float spiral_radius = 0.0; float ice_color = 0.0; float blue_color = 0.0; float size = 0.0; float red_color = 0.0; float purp_color = 0.0; float raise = 0.0; float lower = 0.0; float brown_color = 0.0;
	if (lt >= 0.0 && pc < 1.0) {
		float rand0 = azar(ent, 1.37); float rand1 = azar(ent, 2.37); float rand2 = azar(ent, 3.37); float rand3 = azar(ent, 4.37); float rand4 = azar(ent, 5.37); float rand5 = azar(ent, 6.37); float rand6 = azar(ent, 7.37); float rand7 = azar(ent, 8.37); float rand8 = azar(ent, 9.37); float rand9 = azar(ent, 10.37);
if (modo == 0) { // SMOKE

offs = ((vec3(0.0)) + (vec3(rand2 * 0.1, rand3 * 0.1, 1.0 + rand4 * 0.1)) * lt) + (vec3(0.6, 0.3, 0.0) * lt * pow(pc, 1.0) * (0.25)); esc = vec3((lt * (0.5))); col = vec4(vec3(0.8, 0.8, 1.0) * 0.125 * (3.8 + rand0), mix(1.0, 0.0, pc)); rot = spin_in_axis(vec3(rand6, rand7, rand8), rand9 * 3.0 + lt * 2.5);
}
else if (modo == 37) { // BLACK_SMOKE

offs = ((vec3(0.0)) + (vec3(rand2 * 0.02, rand3 * 0.02, 1.0 + rand4 * 0.1)) * lt) + (vec3(0.6, 0.3, 0.0) * lt * pow(pc, 7.0) * (0.5)); esc = vec3((lt * (0.5))); col = vec4(vec3(0.8, 0.8, 1.0) * 0.125 * (1.8 + rand0), mix(1.0, 0.0, pc)); rot = spin_in_axis(vec3(rand6, rand7, rand8), rand9 * 3.0 + lt * 0.5);
}
else if (modo == 1) { // CAMPFIRE
f_reflect = 0.0;
offs = ((vec3(0.0)) + (vec3(rand2 * 0.1, rand3 * 0.1, 1.25 + rand4 * 0.2)) * lt) + vec3(sin(vec2(1.3, 1.7) * lt * 10.0) * 0.05, 0.0); esc = vec3(1.0 - (1.0 - (1.0 + (0.5)) * (1.0 - pc) / ((1.0 - pc) + (0.5)))) * pow(pc, 0.25) * 1.5; col = vec4(10.0, 3.0 + rand5 * 0.3 - 0.8 * pc, 0.4, 1.0) * mix(1.5, 0.1, pc); rot = spin_in_axis(vec3(rand6, rand7, rand8), rand9 * 3.0);
}
else if (modo == 18) { // FIRE_BOWL
f_reflect = 0.0;
offs = ((vec3(normalize(vec2(rand0, rand1)) * 0.1, 0.6)) + (vec3(rand2 * 0.2, rand3 * 0.5, 0.8 + rand4 * 0.5)) * lt); esc = vec3(0.2); col = vec4(2.0, 1.5 + rand5 * 0.5, 0.0, mix(1.0, 0.0, pc)); rot = spin_in_axis(vec3(rand6, rand7, rand8), rand9 * 3.0);
}
else if (modo == 2) { // GUN_POWDER_SPARK

offs = ((normalize(vec3(rand0, rand1, rand3)) * 0.3) + (normalize(vec3(rand4, rand5, rand6)) * 4.0 + vec3(0.0, 0.0, -(earth_gravity) * lt)) * lt); esc = vec3(1.0); col = vec4(3.5, 3.0 + rand7, 0.0, 1.0); rot = spin_in_axis(vec3(1.0,0.0,0.0),0.0);
}
else if (modo == 3) { // SHRAPNEL
vel = vec2(rand4, rand5) * 2.0;
momentum = 1.0 - 1.0 / (1.0 + lt * 1.0);
offs = vec3(
                    vel * momentum,
                    on_floor(-0.4, 0.25, ((vec3(0.0)) + (vec3(vec2(0.0), 4.0 + rand6) + vec3(0.0, 0.0, -(earth_gravity) * lt)) * lt)).z
                ); esc = vec3(1.5 + rand1 * 0.25) * (1.0 - (1.0 - (1.0 + (0.025)) * (1.0 - pc) / ((1.0 - pc) + (0.025)))); col = vec4(mix(vec3(0.1, 0.1, 0.15), vec3(0.15, 0.1, 0.05), abs(rand2)), 1.0); rot = spin_in_axis(vec3(vel.yx * vec2(-1.0, 1.0),0.0), momentum * 1.5 * (10.0 + rand5 * 5.0));
}
else if (modo == 27) { // BIG_SHRAPNEL
brown_color = 0.05 + 0.1 * rand1;
offs = ((vec3(0.0)) + (normalize(vec3(rand4, rand5, rand6)) * 15.0 + vec3(0.0, 0.0, -(earth_gravity) * lt)) * lt); esc = vec3(5.0 * (1.0 - pc)); col = vec4(vec3(brown_color, brown_color / 2.0, 0.0), 1.0); rot = spin_in_axis(vec3(1.0,0.0,0.0),0.0);
}
else if (modo == 4) { // FIREWORK_BLUE
f_reflect = 0.0; 
            momentum = 1.0 - 1.0 / (1.0 + lt * 2.5);
offs = normalize(vec3(rand1, rand2, rand3)) * (50.0 + rand0 * 5.0) * momentum + vec3(0.0, 0.0, -(earth_gravity) * lt); esc = vec3(4.0) * ((1.0 + (0.2)) * pc / (pc + (0.2))); col = vec4(mix(vec3(0.2, 0.2, 1.0), vec3(0.0, 0.3, 0.2), pc) * (15.0 + sin(lt * 8.0 + rand5 * 30.0) * 12.0), 1.0); rot = spin_in_axis(vec3(1.0,1.0,1.0),pc * rand1 * 30.0);
}
else if (modo == 5) { // FIREWORK_GREEN
f_reflect = 0.0; 
            momentum = 1.0 - 1.0 / (1.0 + lt * 2.5);
offs = normalize(vec3(rand1, rand2, rand3)) * (50.0 + rand0 * 5.0) * momentum + vec3(0.0, 0.0, -(earth_gravity) * lt); esc = vec3(4.0) * ((1.0 + (0.2)) * pc / (pc + (0.2))); col = vec4(mix(vec3(0.2, 1.0, 0.2), vec3(0.4, 0.3, 0.0), pc) * (15.0 + sin(lt * 8.0 + rand5 * 30.0) * 12.0), 1.0); rot = spin_in_axis(vec3(1.0,1.0,1.0),pc * rand1 * 30.0);
}
else if (modo == 6) { // FIREWORK_PURPLE
f_reflect = 0.0; 
            momentum = 1.0 - 1.0 / (1.0 + lt * 2.5);
offs = normalize(vec3(rand1, rand2, rand3)) * (50.0 + rand0 * 5.0) * momentum + vec3(0.0, 0.0, -(earth_gravity) * lt); esc = vec3(4.0) * ((1.0 + (0.2)) * pc / (pc + (0.2))); col = vec4(mix(vec3(0.5, 0.2, 1.0), vec3(0.2, 0.0, 0.1), pc) * (15.0 + sin(lt * 8.0 + rand5 * 30.0) * 12.0), 1.0); rot = spin_in_axis(vec3(1.0,1.0,1.0),pc * rand1 * 30.0);
}
else if (modo == 7) { // FIREWORK_RED
f_reflect = 0.0; 
            momentum = 1.0 - 1.0 / (1.0 + lt * 2.5);
offs = normalize(vec3(rand1, rand2, rand3)) * (50.0 + rand0 * 5.0) * momentum + vec3(0.0, 0.0, -(earth_gravity) * lt); esc = vec3(4.0) * ((1.0 + (0.2)) * pc / (pc + (0.2))); col = vec4(mix(vec3(1.0, 0.2, 0.2), vec3(0.4, 0.25, 0.0), pc) * (15.0 + sin(lt * 8.0 + rand5 * 30.0) * 12.0), 1.0); rot = spin_in_axis(vec3(1.0,1.0,1.0),pc * rand1 * 30.0);
}
else if (modo == 8) { // FIREWORK_WHITE
f_reflect = 0.0; 
            momentum = 1.0 - 1.0 / (1.0 + lt * 2.5);
offs = normalize(vec3(rand1, rand2, rand3)) * (50.0 + rand0 * 5.0) * momentum + vec3(0.0, 0.0, -(earth_gravity) * lt); esc = vec3(4.0) * ((1.0 + (0.2)) * pc / (pc + (0.2))); col = vec4(mix(vec3(0.7), vec3(0.1, 0.15, 0.2), pc) * (15.0 + sin(lt * 8.0 + rand5 * 30.0) * 12.0), 1.0); rot = spin_in_axis(vec3(1.0,1.0,1.0),pc * rand1 * 30.0);
}
else if (modo == 9) { // FIREWORK_YELLOW
f_reflect = 0.0; 
            momentum = 1.0 - 1.0 / (1.0 + lt * 2.5);
offs = normalize(vec3(rand1, rand2, rand3)) * (50.0 + rand0 * 5.0) * momentum + vec3(0.0, 0.0, -(earth_gravity) * lt); esc = vec3(4.0) * ((1.0 + (0.2)) * pc / (pc + (0.2))); col = vec4(mix(vec3(1.0, 0.8, 0.0), vec3(0.3, 0.1, 0.1), pc) * (15.0 + sin(lt * 8.0 + rand5 * 30.0) * 12.0), 1.0); rot = spin_in_axis(vec3(1.0,1.0,1.0),pc * rand1 * 30.0);
}
else if (modo == 10) { // LEAF

offs = ((vec3(0.0)) + (vec3(0.0, 0.0, -2.0)) * lt)
                    + vec3(sin(lt), sin(lt + 0.7), sin(lt * 0.5)) * 2.0
                    + (vec3(0.6, 0.3, 0.0) * lt * pow(pc, 1.0) * (1.0)); esc = vec3(4.0); col = vec4(vec3(0.2 + rand7 * 0.2, 0.2 + (0.25 + rand6 * 0.5) * 0.3, 0.0) * (0.75 + rand1 * 0.5), 1.0); rot = spin_in_axis(vec3(rand6, rand7, rand8), rand9 * 3.0 + lt * 5.0);
}
else if (modo == 11) { // FIREFLY
raise = pow(sin(3.1416 * lt / inst_lifespan), 0.2);
offs = vec3(0.0, 0.0, raise * 5.0) + vec3(
                    sin(lt * 1.0 + rand0) + sin(lt * 7.0 + rand3) * 0.3,
                    sin(lt * 3.0 + rand1) + sin(lt * 8.0 + rand4) * 0.3,
                    sin(lt * 2.0 + rand2) + sin(lt * 9.0 + rand5) * 0.3
                ); esc = vec3(raise); col = vec4(vec3(10.3, 9.0, 1.5), 1.0); rot = spin_in_axis(vec3(rand6, rand7, rand8), rand9 * 3.0 + lt * 5.0);
}
else if (modo == 12) { // BEE
lower = pow(sin(3.1416 * lt / inst_lifespan), 0.2);
offs = vec3(0.0, 0.0, lower * -0.5) + vec3(
                    sin(lt * 2.0 + rand0) + sin(lt * 9.0 + rand3) * 0.3,
                    sin(lt * 3.0 + rand1) + sin(lt * 10.0 + rand4) * 0.3,
                    sin(lt * 4.0 + rand2) + sin(lt * 11.0 + rand5) * 0.3
                ) * 0.5; esc = vec3(lower); col = vec4(vec3(1.0, 0.7, 0.0), 1.0); rot = spin_in_axis(vec3(rand6, rand7, rand8), rand9 * 3.0 + lt * 5.0);
}
else if (modo == 13) { // GROUND_SHOCKWAVE

offs = vec3(0.0); esc = vec3(11.0, 11.0, (33.0 * rand0 * sin(2.0 * lt * 3.14 * 2.0))) / 3.0; col = vec4(vec3(0.32 + (rand0 * 0.04), 0.22 + (rand1 * 0.03), 0.05 + (rand2 * 0.01)), 1.0); rot = spin_in_axis(vec3(1.0,0.0,0.0),0.0);
}
else if (modo == 14) { // ENERGY_HEALING
f_reflect = 0.0;
spiral_radius = mix(1.0 - pow(abs(rand5), 5.0), 1.0, pc) * length(inst_dir);
offs = spiral_motion(vec3(0.0, 0.0, rand3 + 1.0), spiral_radius, lt, abs(rand0), rand1 * 2.0 * PI) + vec3(0.0, 0.0, rand2); esc = vec3(6.0 * abs(rand4) * (1.0 - (1.0 - (1.0 + (2.0)) * (1.0 - pc) / ((1.0 - pc) + (2.0)))) * pow(spiral_radius / length(inst_dir), 0.5)); col = vec4(vec3(0.0, 1.7, 0.7) * 3.0, 1.0); rot = spin_in_axis(vec3(rand6, rand7, rand8), rand9 * 3.0);
}
else if (modo == 15) { // ENERGY_NATURE
f_reflect = 0.0;
            spiral_radius = mix(1.0 - pow(abs(rand5), 5.0), 1.0, pc) * length(inst_dir);
offs = spiral_motion(vec3(0.0, 0.0, rand3 + 1.0), spiral_radius, lt, abs(rand0), rand1 * 2.0 * PI) + vec3(0.0, 0.0, rand2); esc = vec3(6.0 * abs(rand4) * (1.0 - (1.0 - (1.0 + (2.0)) * (1.0 - pc) / ((1.0 - pc) + (2.0)))) * pow(spiral_radius / length(inst_dir), 0.5)); col = vec4(vec3(0.0, 1.7, 1.3), 1.0); rot = spin_in_axis(vec3(rand6, rand7, rand8), rand9 * 3.0);
}
else if (modo == 16) { // FLAMETHROWER
f_reflect = 0.0;
offs = (inst_dir * ((1.0 + (1.5)) * pc / (pc + (1.5)))) + vec3(rand0, rand1, rand2) * (pc + 2.0) * 0.1 + (vec3(0.6, 0.3, 0.0) * lt * pow(pc, 1.0) * (0.1)) * 2.5; esc = vec3((2.5 * (1.0 - (1.0 - (1.0 + (0.2)) * (1.0 - pc) / ((1.0 - pc) + (0.2)))))); col = vec4(6.0, 3.0 + rand5 * 0.6 - 0.8 * pc, 0.4, 1.0) * mix(1.0, 0.0, pc); rot = spin_in_axis(vec3(rand6, rand7, rand8), pc * 10.0 + 3.0 * rand9);
}
else if (modo == 20) { // EXPLOSION
f_reflect = 0.0;
offs = inst_dir * ((rand0+1.0)/2.0 + 0.4) * ((1.0 + (0.25)) * pc / (pc + (0.25))) + 0.3 * vec3(0.0, 0.0, -(earth_gravity) * lt); esc = vec3((3.0 * (1.0 - (1.0 - (1.0 + (0.1)) * (1.0 - pc) / ((1.0 - pc) + (0.1)))))); col = vec4(6.0, 3.0 + rand5 * 0.3 - 0.8 * pc, 0.4, 1.0) * mix(3.0, 0.0, pc); rot = spin_in_axis(vec3(rand6, rand7, rand8), pc * 10.0 + 3.0 * rand9);
}
else if (modo == 21) { // ICE
f_reflect = 0.0; 
ice_color = 1.9 + rand5 * 0.3;
offs = inst_dir * ((rand0+1.0)/2.0 + 0.4) * ((1.0 + (2.0)) * pc / (pc + (2.0))) + 0.3 * vec3(0.0, 0.0, -(earth_gravity) * lt); esc = vec3((5.0 * (1.0 - (1.0 - (1.0 + (.1)) * (1.0 - pc) / ((1.0 - pc) + (.1)))))); col = vec4(0.8 * ice_color, 0.9 * ice_color, ice_color, 1.0); rot = spin_in_axis(vec3(rand6, rand7, rand8), pc * 5.0 + 3.0 * rand9);
}
else if (modo == 17) { // FIRE_SHOCKWAVE
f_reflect = 0.0;
offs = vec3(rand0, rand1, lt * 10.0 + rand2); esc = vec3((5.0 * (1.0 - (1.0 - (1.0 + (0.5)) * (1.0 - pc) / ((1.0 - pc) + (0.5)))))); col = vec4(6.0, 3.0 + rand5 * 0.6 - 0.8 * pc, 0.4, 1.0); rot = spin_in_axis(vec3(rand3, rand4, rand5), rand6);
}
else if (modo == 73) { // FIRE_LOW_SHOCKWAVE
f_reflect = 0.0;
offs = ((vec3(0.0)) + (normalize(vec3(rand4, rand5, rand6)) * 15.0 + vec3(0.0, 0.0, -(earth_gravity) * lt)) * lt); esc = vec3(5.0 * (1.0 - pc)); col = vec4(6.0, 3.0 + rand5 * 0.6 - 0.8 * pc, 0.4, 1.0); rot = spin_in_axis(vec3(rand3, rand4, rand5), rand6);
}
else if (modo == 23) { // CULTIST_FLAME
f_reflect = 0.0; 
purp_color = 0.1 + 0.2 * rand3;
offs = (inst_dir * ((1.0 + (1.5)) * pc / (pc + (1.5)))) + vec3(rand0, rand1, rand2) * (pc + 2.0) * 0.1; esc = vec3((3.5 * (1.0 - (1.0 - (1.0 + (0.2)) * (1.0 - pc) / ((1.0 - pc) + (0.2)))))); col = vec4(purp_color, 0.0, purp_color, 1.0); rot = spin_in_axis(vec3(rand6, rand7, rand8), pc * 10.0 + 3.0 * rand9);
}
else if (modo == 24) { // STATIC_SMOKE

offs = vec3(0.0); esc = vec3((0.5 * (1.0 - (1.0 - (1.0 + (0.8)) * (1.0 - pc) / ((1.0 - pc) + (0.8)))))); col = vec4(1.0); rot = spin_in_axis(vec3(rand6, rand7, rand8), rand9);
}
else if (modo == 25) { // BLOOD

offs = ((vec3(0.0)) + (normalize(vec3(rand4, rand5, rand6)) * 5.0 + vec3(0.0, 0.0, -(earth_gravity) * lt)) * lt); esc = vec3((2.0 * (1.0 - (1.0 - (1.0 + (0.8)) * (1.0 - pc) / ((1.0 - pc) + (0.8)))))); col = vec4(1.0, 0.0, 0.0, 1.0); rot = spin_in_axis(vec3(1.0,0.0,0.0),0.0);
}
else if (modo == 26) { // ENRAGED
f_reflect = 0.0;
red_color = 1.2 + 0.3 * rand3;
offs = (inst_dir * ((1.0 + (1.5)) * pc / (pc + (1.5)))) + vec3(rand0, rand1, rand2) * (pc + 2.0) * 0.1; esc = vec3((3.5 * (1.0 - (1.0 - (1.0 + (0.2)) * (1.0 - pc) / ((1.0 - pc) + (0.2)))))); col = vec4(red_color, 0.0, 0.0, 1.0); rot = spin_in_axis(vec3(rand6, rand7, rand8), pc * 10.0 + 3.0 * rand9);
}
else if (modo == 28) { // LASER
f_reflect = 0.0;
            perp_axis = normalize(cross(inst_dir, vec3(0.0, 0.0, 1.0)));
offs = inst_dir * pc; esc = vec3(1.0, 1.0, 50.0); col = vec4(vec3(2.0, 0.0, 0.0), 1.0); rot = spin_in_axis(perp_axis, asin(inst_dir.z / length(inst_dir)) + PI / 2.0);
}
else if (modo == 29) { // BUBBLES
f_reflect = 0.0; 
blue_color = 1.5 + 0.2 * rand3 + 1.5 * max(floor(rand4 + 0.3), 0.0);
size = 8.0 * (1.0 - (1.0 - (1.0 + (0.1)) * (1.0 - pc) / ((1.0 - pc) + (0.1)))) * ((1.0 + (0.15)) * pc / (pc + (0.15)));
offs = (inst_dir * ((1.0 + (1.5)) * pc / (pc + (1.5)))) + vec3(rand0, rand1, rand2) * (pc + 2.0) * 0.1; esc = vec3(size); col = vec4(0.5 * blue_color, 0.75 * blue_color, blue_color, 1.0); rot = spin_in_axis(vec3(rand6, rand7, rand8), pc * 10.0 + 3.0 * rand9);
}
else if (modo == 30) { // WATER
f_reflect = 0.0; 
            blue_color = 1.25 + 0.2 * rand3 + 1.75 * max(floor(rand4 + 0.15), 0.0);
            size = 8.0 * (1.0 - (1.0 - (1.0 + (0.1)) * (1.0 - pc) / ((1.0 - pc) + (0.1)))) * ((1.0 + (0.15)) * pc / (pc + (0.15)));
offs = (inst_dir * ((1.0 + (0.2)) * pc / (pc + (0.2)))) + vec3(rand0, rand1, rand2) * 0.5; esc = vec3(size); col = vec4(0.5 * blue_color, 0.9 * blue_color, blue_color, 1.0); rot = spin_in_axis(vec3(rand6, rand7, rand8), pc * 5.0 + 3.0 * rand9);
}
else if (modo == 31) { // ICE_SPIKES
f_reflect = 0.0; 
            ice_color = 1.7 + rand5 * 0.2;
offs = vec3(0.0); esc = vec3(11.0, 11.0, 11.0 * length(inst_dir) * 2.0 * (0.5 - abs(0.5 - ((1.0 + (0.5)) * pc / (pc + (0.5)))))) / 3.0; col = vec4(0.8 * ice_color, 0.9 * ice_color, ice_color, 1.0); rot = spin_in_axis(vec3(1.0,0.0,0.0),0.0);
}
else if (modo == 32) { // DRIP

offs = ((vec3(0.0)) + (normalize(vec3(rand4, rand5, rand6))  + vec3(0.0, 0.0, -(earth_gravity) * lt)) * lt); esc = vec3((2.0 * (1.0 - (1.0 - (1.0 + (0.2)) * (1.0 - pc) / ((1.0 - pc) + (0.2)))))); col = vec4(1.0, 1.0, 0.0, 1.0); rot = spin_in_axis(vec3(1.0,0.0,0.0),0.0);
}
else if (modo == 33) { // TORNADO
f_reflect = 0.0;
offs = spiral_motion(vec3(0.0, 0.0, 5.0), abs(rand0) + abs(rand1) * pc * 3.0, pc, 15.0 * abs(rand2), rand3); esc = vec3((2.5 * (1.0 - (1.0 - (1.0 + (0.05)) * (1.0 - pc) / ((1.0 - pc) + (0.05)))))); col = vec4(vec3(1.2 + 0.5 * pc), 1.0); rot = spin_in_axis(vec3(rand6, rand7, rand8), pc * 10.0 + 3.0 * rand9);
}
else if (modo == 34) { // DEATH
f_reflect = 0.0;
offs = ((vec3(0.0)) + (vec3(rand2 * 0.02, rand3 * 0.02, 2.0 + rand4 * 0.6)) * lt); esc = vec3((1.2 * (1.0 - (1.0 - (1.0 + (.1)) * (1.0 - pc) / ((1.0 - pc) + (.1)))))); col = vec4(vec3(1.2 + 0.5 * pc), 1.0); rot = spin_in_axis(vec3(rand6, rand7, rand8), pc * 10.0 + 3.0 * rand9);
}
else if (modo == 35) { // ENERGY_BUFFING
f_reflect = 0.0;
            spiral_radius = mix(1.0 - pow(abs(rand5), 5.0), 1.0, pc) * length(inst_dir);
offs = spiral_motion(vec3(0.0, 0.0, rand3 + 1.0), spiral_radius, lt, abs(rand0), rand1 * 2.0 * PI) + vec3(0.0, 0.0, rand2); esc = vec3(6.0 * abs(rand4) * (1.0 - (1.0 - (1.0 + (2.0)) * (1.0 - pc) / ((1.0 - pc) + (2.0)))) * pow(spiral_radius / length(inst_dir), 0.5)); col = vec4(vec3(1.4), 1.0); rot = spin_in_axis(vec3(rand6, rand7, rand8), rand9 * 3.0);
}
else if (modo == 36) { // WEB_STRAND
f_reflect = 0.0;
            perp_axis = normalize(cross(inst_dir, vec3(0.0, 0.0, 1.0)));
offs = inst_dir * pc; esc = vec3(1.0, 1.0, 50.0); col = vec4(vec3(2.0), 1.0); rot = spin_in_axis(perp_axis, asin(inst_dir.z / length(inst_dir)) + PI / 2.0);
}
else if (modo == 39) { // STEAM
f_reflect = 0.0; 
            float steam_size = 8.0 * (1.0 - (1.0 - (1.0 + (0.1)) * (1.0 - pc) / ((1.0 - pc) + (0.1)))) * ((1.0 + (0.15)) * pc / (pc + (0.15)));
offs = (inst_dir * ((1.0 + (1.5)) * pc / (pc + (1.5)))) + vec3(rand0, rand1, rand2) * (pc + 2.0) * 0.1; esc = vec3(steam_size); col = vec4(vec3(0.7, 2.7, 1.3), 1.0); rot = spin_in_axis(vec3(rand6, rand7, rand8), pc * 10.0 + 3.0 * rand9);
}
else if (modo == 40) { // BARRELORGAN

offs = ((vec3(rand0 * 0.25, rand1 * 0.25, 1.7 + rand5)) + (vec3(rand2 * 0.1, rand3 * 0.1, 1.0 + rand4 * 0.5)) * lt); esc = vec3((1.0 / (1.0 - lt * (-0.2)))) * rand0; col = vec4(vec3(0.7, 2.7, 1.3), 1.0); rot = spin_in_axis(vec3(1.0,0.0,0.0),0.0);
}
else if (modo == 42) { // GIGA_SNOW
f_reflect = 0.0;
offs = (inst_dir * ((1.0 + (1.5)) * pc / (pc + (1.5)))) + vec3(rand0, rand1, rand2) * (pc + 2.0) * 0.1; esc = vec3((3.5 * (1.0 - (1.0 - (1.0 + (0.2)) * (1.0 - pc) / ((1.0 - pc) + (0.2)))))); col = vec4(vec3(2.0, 2.0, 2.0), 1.0); rot = spin_in_axis(vec3(rand6, rand7, rand8), pc * 10.0 + 3.0 * rand9);
}
else if (modo == 43) { // CYCLOPS_CHARGE
f_reflect = 0.0;
            float burn_size = 8.0 * (1.0 - (1.0 - (1.0 + (0.1)) * (1.0 - pc) / ((1.0 - pc) + (0.1)))) * ((1.0 + (0.15)) * pc / (pc + (0.15)));
offs = (inst_dir * ((1.0 + (1.5)) * pc / (pc + (1.5)))) + vec3(rand0, rand1, rand2) * (pc + 2.0) * 0.1; esc = vec3(burn_size); col = vec4(vec3(6.9, 0.0, 0.0), 1.0); rot = spin_in_axis(vec3(rand6, rand7, rand8), pc * 10.0 + 3.0 * rand9);
}
else if (modo == 46) { // INK
f_reflect = 0.0; 
            float black_color = 0.3 + 0.2 * rand3 + 0.3 * max(floor(rand4 + 0.3), 0.0);
            float ink_size = 8.0 * (1.0 - (1.0 - (1.0 + (0.1)) * (1.0 - pc) / ((1.0 - pc) + (0.1)))) * ((1.0 + (0.15)) * pc / (pc + (0.15)));
offs = (inst_dir * ((1.0 + (1.5)) * pc / (pc + (1.5)))) + vec3(rand0, rand1, rand2) * (pc + 2.0) * 0.1; esc = vec3(ink_size); col = vec4(0.5 * black_color, 0.75 * black_color, black_color, 1.0); rot = spin_in_axis(vec3(rand6, rand7, rand8), pc * 10.0 + 3.0 * rand9);
}
else if (modo == 47) { // ICE_WHIRLWIND
f_reflect = 0.0;
offs = spiral_motion(vec3(0.0, 0.0, 3.0), abs(rand0) * 3.0 + pc * 20.5, pc, -8.0 + (rand0 * 3.0), rand1 * 360.); esc = vec3((-2.5 * (1.0 - (1.0 - (1.0 + (0.05)) * (1.0 - pc) / ((1.0 - pc) + (0.05)))))); col = vec4(vec3(1.3, 1.8, 2.0), 1.0); rot = spin_in_axis(vec3(rand6, rand7, rand8), pc * 10.0 + 3.0 * rand9);
}
else if (modo == 48) { // FIERY_BURST
f_reflect = 0.0;
            float fiery_radius = mix(1.0 - pow(abs(rand5), 5.0), 1.0, pc) * length(inst_dir);
            float fiery_color1 = (7.0 + 1.0 * pc) * min(1.0, pc * 4.0) * 1.5;
            float fiery_color2 = (4.0 - 2.0 * pc + 1.3 * rand5 * ((1.0 + (0.0)) * pc / (pc + (0.0)))) * min(1.0, pc * 4.0) * 1.3;
            float fiery_color3 = 1.0 + 0.3 * pc;
offs = spiral_motion(
                    vec3(
                        0.0,
                        0.0,
                        (rand3 + 1.0)
                        * max(
                            ((pc * 8.0) * (1.0 - step(0.2, pc))),
                            ((2.0 * (1.0 - pc)) * (step(0.2, pc)))
                        )
                    ),
                    fiery_radius,
                    lt,
                    max(0.1, step(0.6, pc)) * 3.0 * abs(rand0),
                    rand1 * 2.0 * PI) + vec3(0.0, 0.0, rand2); esc = vec3(6.0 * abs(rand4) * (1.0 - (1.0 - (1.0 + (2.0)) * (1.0 - pc) / ((1.0 - pc) + (2.0)))) * pow(fiery_radius / length(inst_dir), 0.5)); col = vec4(fiery_color1, fiery_color2, fiery_color3, ((1.0 + (0.4)) * pc / (pc + (0.4)))); rot = spin_in_axis(vec3(rand6, rand7, rand8), rand9 * 3.0);
}
else if (modo == 49) { // FIERY_BURST_VORTEX
f_reflect = 0.0;
            float fiery_vortex_color1 = (min(1.0, pc * 2.0) * (5.0 + 1.0 * pc + 1.0 * ((1.0 + (0.0)) * pc / (pc + (0.0)))) * 1.5);
            float fiery_vortex_color2 = (min(1.0, pc * 2.0) * (4.0 - 2.4 * pc + 1.3 * rand5 * ((1.0 + (0.0)) * pc / (pc + (0.0)))) * 1.3);
            float fiery_vortex_color3 = 0.0;
offs = spiral_motion(
                    vec3(
                        0.0,
                        0.0,
                        (0.0 + 0.5 * rand4 ) + 4.0
                            * max(
                                ((pc * 8.0) * (1.0 - step(0.2, pc))), 
                                ((2.0 * (1.0 - pc)) * (step(0.2, pc)))
                            )
                    ),
                    abs(rand0) + 0.5 * 10.0 * pc,
                    pc,
                    10.0 * abs(rand2),
                    rand3); esc = vec3((2.5 * (1.0 - (1.0 - (1.0 + (0.05)) * (1.0 - pc) / ((1.0 - pc) + (0.05)))))); col = vec4(fiery_vortex_color1, fiery_vortex_color2, fiery_vortex_color3, mix(0.5, 1.5, pc) * abs(rand2)); rot = spin_in_axis(vec3(rand6, rand7, rand8), pc * 10.0 + 3.0 * rand9);
}
else if (modo == 51) { // FIERY_BURST_ASH
f_reflect = 0.0;
            float fiery_ash_rand_rad = inst_dir.x;
            float fiery_ash_radius = floor(inst_dir.y);
            float fiery_ash_edge = inst_dir.y - fiery_ash_radius;
            float fiery_ash_height = inst_dir.z;
            float fiery_ash_color1 = (2.0 + 1.0 * pc * ((1.0 + (0.0)) * pc / (pc + (0.0))))
                            * (max(
                                1.0,
                                8.0 * step(fiery_ash_edge, pc) * (1.4 - pc))
                            );
            float fiery_ash_color2 = (2.0 - 1.0 * pc + 0.3 * abs(rand5) * ((1.0 + (0.5)) * pc / (pc + (0.5))))
                            * (max(
                                1.0,
                                6.5 * step(fiery_ash_edge, pc) * (1.4 - pc))
                            );
            float fiery_ash_color3 = 1.5;
offs = spiral_motion(
                    vec3(
                        0.0,
                        0.0,
                        fiery_ash_height
                    ),
                    abs(rand0 / 2.0 + 1.0)
                        * max(1.0, ((pc * fiery_ash_radius * 0.8) * (1.0 - step(0.2, pc)))) 
                        * max(1.0, (fiery_ash_radius * 0.2 * (1.0 - pc) * (step(0.2, pc)))),
                    pc,
                    6.0 * abs(rand2),
                    rand3 * 5.0
                )
                + vec3((rand6 + rand5) * fiery_ash_rand_rad, (rand8 + rand3) * fiery_ash_rand_rad, abs(rand0)); esc = vec3((2.5 * (1.0 - (1.0 - (1.0 + (0.0)) * (1.0 - pc) / ((1.0 - pc) + (0.0)))))); col = vec4(fiery_ash_color1, fiery_ash_color2, fiery_ash_color3, abs(rand2) * ((1.0 + (0.3)) * pc / (pc + (0.3)))); rot = spin_in_axis(vec3(rand6, rand7, rand8), pc * 10.0 + 3.0 * rand9);
}
else if (modo == 53) { // PHOENIX_CLOUD
float PC_spin =  floor(inst_dir.x);
            float refl = floor(inst_dir.y);
            float PC_size = floor(inst_dir.z);
            f_reflect = refl * 0.1;
            float PC_rand_color_factor = rand0 * 0.05;
            float PC_R = inst_dir.x - PC_spin;
                PC_R += PC_R * PC_rand_color_factor * step(0.05, PC_R) * -abs(PC_rand_color_factor * 2.0)
                    + PC_R * (1.0 - step(0.05, PC_R)) * max(abs(PC_rand_color_factor), 0.02) * 5.0;
            float PC_G = inst_dir.y - refl;
                PC_G += PC_G * PC_rand_color_factor * step(0.05, PC_G) * -abs(PC_rand_color_factor * 2.0)
                    + PC_G * (1.0 - step(0.05, PC_G)) * max(abs(PC_rand_color_factor), 0.02) * 5.0;
            float PC_B = inst_dir.z - PC_size;
                PC_B += PC_B * PC_rand_color_factor * step(0.05, PC_B) * -abs(PC_rand_color_factor * 2.0)
                    + PC_B * (1.0 - step(0.05, PC_B)) * max(abs(PC_rand_color_factor), 0.02) * 5.0;
offs = ((vec3(0.0, 0.0, 0.0)) + (vec3(rand4, rand5, rand6 * 2.5)) * lt); esc = vec3(8.0 * min(pc * 3.0, 1.0) * min((1.0 - pc) * 2.0, 1.0)); col = vec4(
                    PC_R,
                    PC_G,
                    PC_B,
                    PC_size * 1.2) * 10.0; rot = spin_in_axis(vec3(rand6 + rand5, rand7 + rand9, rand8 + rand2), pc * PC_spin);
}
else if (modo == 55) { // ENERGY_PHOENIX
f_reflect = 0.0;
            float fiery_r = (2.0 + 1.0 * pc * ((1.0 + (0.0)) * pc / (pc + (0.0))))
                            * 6.0 * (1.4 - pc);
            float fiery_g = (2.0 - 1.0 * pc + 0.3 * abs(rand5) * ((1.0 + (0.5)) * pc / (pc + (0.5))))
                            * 4.5 * (1.4 - pc);
            float fiery_b = 1.5;
            spiral_radius = length(inst_dir);
offs = spiral_motion(vec3(0.0, 0.0, 0.01), spiral_radius + abs(rand1), lt / 0.5, abs(rand0), rand1 * 2.0 * PI) + vec3(0.0, 0.0, rand2); esc = vec3(6.0 * abs(rand4) * (1.0 - (1.0 - (1.0 + (2.0)) * (1.0 - pc) / ((1.0 - pc) + (2.0))))); col = vec4(vec3(fiery_r, fiery_g, fiery_b), 1.0); rot = spin_in_axis(vec3(rand6, rand7, rand8), rand9 * 3.0);
}
else if (modo == 58) { // CLAY_SHRAPNEL
float clay_color = 0.025 + 0.02 * rand1;
offs = ((vec3(0.0)) + (normalize(vec3(rand4, rand5, rand6)) * 15.0 + vec3(0.0, 0.0, -(earth_gravity) * lt)) * lt); esc = vec3(5.0 * (1.0 - pc)); col = vec4(vec3(clay_color * 3.0, clay_color * 2.0, clay_color), 1.0); rot = spin_in_axis(vec3(1.0,0.0,0.0),0.0);
}
else if (modo == 59) { // AIRFLOW
perp_axis = normalize(cross(inst_dir, vec3(1.0, 0.0, 0.0)));
offs = inst_dir * 0.2 * length(inst_dir) * pc + inst_dir * pc * 0.08; esc = vec3(
                    0.3 * length(inst_dir),
                    0.3 * length(inst_dir),
                    3.0 * length(inst_dir) * pc * (1.0 - pc)
                ); col = vec4(1.1, 1.1, 1.1, 0.3); rot = spin_in_axis(perp_axis, asin(inst_dir.z / length(inst_dir)) + PI / 2.0);
}
else if (modo == 60) { // SPORE
f_reflect = 1.0;
offs = ((vec3(0.0)) + (vec3(0.0, 0.0, -1.1)) * lt) + vec3(sin((lt + rand9 * 0.1) * 0.5) * 3.0, sin((lt + rand8 * 0.1) * 0.5) * 3.0, sin(lt * 0.5) * 1.5); esc = vec3(0.4 + 0.4 * abs(sin(lt))); col = vec4(vec3(0.8, 6.0 + rand6 * 1.75, 7.5 + (1.75 + rand5 * 0.5)), 1.0); rot = spin_in_axis(vec3(rand1, rand2, rand3), rand4 * 1.5 + lt);
}
else if (modo == 62) { // FLAME_TORNADO
f_reflect = 0.0;
offs = spiral_motion(vec3(0.0, 0.0, 3.0), abs(rand0) * 3.0 + pc * 70.0, pc, -8.0 + (rand0 * 3.0), rand1 * 360.); esc = vec3((-2.5 * (1.0 - (1.0 - (1.0 + (0.05)) * (1.0 - pc) / ((1.0 - pc) + (0.05)))))); col = vec4(6.0, 3.0 + rand5 * 0.3 - 0.8 * pc, 0.4, 1.0); rot = spin_in_axis(vec3(rand6, rand7, rand8), pc * 10.0 + 3.0 * rand9);
}
else if (modo == 63) { // POISON
f_reflect = 0.0; 
            float poison_color = 1.9 + rand5 * 0.3;
offs = (inst_dir * ((1.0 + (1.5)) * pc / (pc + (1.5)))) + vec3(rand0, rand1, rand2) * (pc + 2.0) * 0.1; esc = vec3((3.5 * (1.0 - (1.0 - (1.0 + (0.2)) * (1.0 - pc) / ((1.0 - pc) + (0.2)))))); col = vec4(0.3 * poison_color , 0.7 * poison_color , 0.37 * poison_color , 1.0); rot = spin_in_axis(vec3(rand6, rand7, rand8), pc * 10.0 + 3.0 * rand9);
}
else if (modo == 64) { // WATER_FOAM
f_reflect = 0.1;
offs = vec3(inst_dir.xyz * pc - vec3(0.0, 0.0, pow(lt, 2.0) * earth_gravity)); esc = vec3((1.0 * (1.0 - (1.0 - (1.0 + (0.2)) * (1.0 - pc) / ((1.0 - pc) + (0.2)))))); col = vec4(0.5, 0.75, 1.0, 1.0); rot = spin_in_axis(vec3(rand6, rand7, rand8), pc * 10.0 + 3.0 * rand9);
}
else if (modo == 65) { // ENGINE_JET
f_reflect = 0.0;
offs = ((vec3(0.0)) + (vec3(rand6 - 0.5, rand7 - 0.5, 3.0 + rand8 * 0.8)) * lt) + (vec3(0.6, 0.3, 0.0) * lt * pow(pc, 1.0) * (0.25)); esc = vec3((2.5 * (1.0 - (1.0 - (1.0 + (0.05)) * (1.0 - pc) / ((1.0 - pc) + (0.05)))))) + pc; col = mix(
                    mix(vec4(15.0, 8.0, 4.0, 1.0), vec4(12.0, 4.0, 0.0, 1.0), pc),
                    vec4(0.1, 0.1, 0.1, 1.0),
                    pow(pc, 0.05)
                ); rot = spin_in_axis(vec3(rand6, rand7, rand8), pc * 3.0 + 3.0 * rand9);
}
else if (modo == 67) { // FIRE_GIGAS_ASH

offs = ((vec3(0.0)) + (vec3(0.0, 0.0, -2.0)) * lt) + vec3(sin(lt), sin(lt + 0.7), sin(lt * 0.5)) * 2.0; esc = vec3(4.0); col = vec4(vec3(0.1 + rand1 * 0.1, 0.1 + rand1 * 0.1, 0.1 + rand1 * 0.1), 1.0); rot = spin_in_axis(vec3(rand6, rand7, rand8), rand9 * 3.0 + lt * 5.0);
}
else if (modo == 68) { // FIRE_GIGAS_WHIRLWIND
f_reflect = 0.0;
offs = spiral_motion(vec3(0.0, 0.0, -2.0), abs(rand0) * 3.0 + pc * 11.0, pc, 4.0 - (rand0 * 3.0), rand1 * 360.0); esc = vec3((-2.5 * (1.0 - (1.0 - (1.0 + (0.05)) * (1.0 - pc) / ((1.0 - pc) + (0.05)))))); col = vec4(mix(vec3(10.0, 6.0, 3.0), vec3(1.0, 0.2, 0.2), pc), 1.0); rot = spin_in_axis(vec3(rand6, rand7, rand8), pc * 10.0 + 3.0 * rand9);
}
else if (modo == 69) { // FIRE_GIGAS_OVERHEAT
f_reflect = 0.0;
offs = (inst_dir * ((1.0 + (0.2)) * pc / (pc + (0.2)))) + vec3(rand0, rand1, rand2) * (pc + 2.0) * 0.1; esc = vec3(((6.5 + 3.5 * rand0) * (1.0 - min((1.0 - (1.0 + (0.2)) * (1.0 - pc) / ((1.0 - pc) + (0.2))), 0.5)))); col = vec4(mix(vec3(4.0, 2.0, 0.4), vec3(2.0, 1.0, 0.2), pc), 1.0); rot = spin_in_axis(vec3(rand6, rand7, rand8), pc * 10.0 + 3.0 * rand9);
}
else if (modo == 70) { // FIRE_GIGAS_EXPLOSION
f_reflect = 0.0;
offs = inst_dir * ((1.0 + (0.05)) * pc / (pc + (0.05))); esc = vec3(((3.0 + 3.0 * rand0) * (1.0 - (1.0 - (1.0 + (0.1)) * (1.0 - pc) / ((1.0 - pc) + (0.1)))))); col = vec4(5.0, 3.0 + rand5 * 0.3 - 0.8 * pc, 0.4, 1.0); rot = spin_in_axis(vec3(rand6, rand7, rand8), pc * 5.0 + 3.0 * rand9);
}
else if (modo == 71) { // FIRE_PILLAR_INDICATOR
f_reflect = 0.0;
offs = spiral_motion(vec3(0.0, 0.0, 0.1), (length(inst_dir) + 0.8) * sqrt(pc), pc, mix(6.0, 2.0 + 0.2 * rand0, pc), 2.0 * PI * rand1); esc = vec3((2.5 * (1.0 - (1.0 - (1.0 + (0.02)) * (1.0 - pc) / ((1.0 - pc) + (0.02)))))); col = vec4(mix(vec3(3.0, 1.3, 0.8), vec3(2.0 + 0.1 * rand2, 0.8 + 0.1 * rand3, 0.3 + 0.1 * rand4), pc), 0.8); rot = spin_in_axis(vec3(rand5, rand6, rand7), pc * 8.0 + 3.0 * rand8);
}
else if (modo == 72) { // FIRE_PILLAR
f_reflect = 0.0;
offs = (1.3 * (1.0 - pow(rand0, 2.0)) * inst_dir * pc) + vec3(rand0, rand1, rand2) * (pc + 2.0) * 0.1; esc = vec3(((5.0 + 3.0 * pow(rand0, 2.0)) * (1.0 - min((1.0 - (1.0 + (0.05)) * (1.0 - pc) / ((1.0 - pc) + (0.05))), 0.8)))); col = vec4(mix(vec3(5.0, 2.0 + 1.0 * rand2, 0.4), vec3(4.0, 1.2, 0.4), pow(pc, 3.0)), 0.7); rot = spin_in_axis(vec3(rand6, rand7, rand8), pc * 10.0 + 3.0 * rand9);
}
else if (modo == 74) { // PIPE_SMOKE

offs = ((vec3(0.0)) + (vec3(rand2 * 0.1, rand3 * 0.1, 1.0 + rand4 * 0.1)) * lt) + (vec3(0.6, 0.3, 0.0) * lt * pow(pc, 2.0) * (0.1)); esc = vec3(1.0 - (1.0 - (1.0 + (0.01)) * (1.0 - pc) / ((1.0 - pc) + (0.01)))) * 0.5; col = vec4(vec3(0.8, 0.8, 1.0) * 0.125 * (3.8 + rand0), mix(1.0, 0.0, pc)); rot = spin_in_axis(vec3(rand6, rand7, rand8), rand9 * 3.0 + lt * 0.5);
}
else if (modo == 75) { // TRAIN_SMOKE

offs = vec3(rand2 * 4.0, rand3 * 4.0, 15.0 + rand4 * 3.0) * pow(lt, 0.5) + (vec3(0.6, 0.3, 0.0) * lt * pow(pc, 1.0) * (1.0)); esc = vec3(mix(15.0, 20.0, lt)); col = vec4(vec3(0.8, 0.8, 1.0) * 0.125 * (1.8 + rand0), mix(1.0, 0.0, pc)); rot = spin_in_axis(vec3(rand6, rand7, rand8), rand9 * 3.0 + lt * 0.5);
}
else if (modo == 76) { // BUBBLE
f_reflect = 1.0;
offs = ((vec3(0.0)) + (vec3(sin(lt * vec2(rand2 * 5.0, rand3 * 3.0)) * 0.5, 1.0 + rand4 * 0.1)) * lt); esc = vec3(1.0 - (1.0 - (1.0 + (0.1)) * (1.0 - pc) / ((1.0 - pc) + (0.1)))) * 1.5 * (1.0 + sin(lt * 20.0) * 0.3 + rand2 * 0.3); col = vec4(mix(vec3(0.4, 0.7, 0.8), vec3(0.2, 0.75, 1.0), abs(rand3)), 1.0); rot = spin_in_axis(vec3(rand6, rand7, rand8), pc * 5.0 + 3.0 * rand9);
}
else if (modo == 83) { // BUBBLE_AMBIENT
f_reflect = 1.0;
offs = vec3(sin(lt * vec2(1.5, 3.0)) * 0.5, 30.0) * (pc - 1.0); esc = vec3(1.0 - (1.0 - (1.0 + (0.01)) * (1.0 - pc) / ((1.0 - pc) + (0.01)))) * 1.5 * (1.0 + sin(lt * 20.0) * 0.3 + rand2 * 0.3); col = vec4(mix(vec3(0.4, 0.7, 0.8), vec3(0.2, 0.75, 1.0), abs(rand3)), 1.0); rot = spin_in_axis(vec3(rand6, rand7, rand8), pc * 40.0 + 3.0 * rand9);
}
else if (modo == 77) { // ELEPHANT_VACUUM
float vacuum_particle_size = 4.0 * (1.0 - (1.0 - (1.0 + (0.1)) * (1.0 - pc) / ((1.0 - pc) + (0.1)))) * ((1.0 + (0.15)) * pc / (pc + (0.15)));
offs = (inst_dir * ((1.0 + (1.5)) * pc / (pc + (1.5)))) + vec3(rand0, rand1, rand2) * (pc + 2.0) * 0.1; esc = vec3(vacuum_particle_size); col = vec4(0.4, 0.4, 0.4, 0.1); rot = spin_in_axis(vec3(rand6, rand7, rand8), pc * 10.0 + 3.0 * rand9);
}
else if (modo == 78) { // ELECTRIC_SPARKS
float len = length(inst_dir) * 5.0 * pc * (rand8 + 0.5);
            float electric_arc_color = rand1 * 2.0 + 8.0;
            float electric_arc_width = rand4 * 0.1 + 0.15;
offs = inst_dir / 2.0 * pc + vec3(rand5, rand6, rand7) * 0.1; esc = vec3(len, electric_arc_width, electric_arc_width); col = vec4(electric_arc_color + rand2, electric_arc_color / 3.0, electric_arc_color + rand3, 1.0); rot = align_to_axis(inst_dir);
}
else if (modo == 79) { // FLAMETHROWER_BLUE
f_reflect = 0.0;
offs = (inst_dir * ((1.0 + (1.5)) * pc / (pc + (1.5)))) + vec3(rand0, rand1, rand2) * (pc + 2.0) * 0.1 + (vec3(0.6, 0.3, 0.0) * lt * pow(pc, 1.0) * (0.1)) * 2.5; esc = vec3((2.5 * (1.0 - (1.0 - (1.0 + (0.2)) * (1.0 - pc) / ((1.0 - pc) + (0.2)))))); col = vec4(0.4, 3.0 + rand5 * 0.6 - 0.8 * pc, 6.0, 1.0) * mix(1.0, 0.0, pc); rot = spin_in_axis(vec3(rand6, rand7, rand8), pc * 10.0 + 3.0 * rand9);
}
else if (modo == 80) { // FLAME_CLOAK_ORBIT
f_reflect = 0.0;
offs = spiral_motion(
                    vec3(0.0, 0.0, 2.5 + rand3 * 0.4),
                    0.35 * abs(rand0 + 0.5),
                    pc,
                    10.0 * sign(rand2),
                    rand1 * 2.0 * PI
                ) + vec3(0.0, 0.0, rand4 * 0.2); esc = vec3(1.8 * (1.0 - (1.0 - (1.0 + (0.15)) * (1.0 - pc) / ((1.0 - pc) + (0.15)))) * ((1.0 + (0.15)) * pc / (pc + (0.15)))); col = vec4(5.0 + rand5 * 0.5, 2.5 - 1.5 * pc, 0.3, 0.65); rot = spin_in_axis(vec3(rand6, rand7, rand8), pc * 6.0 + rand9 * 2.0);
}
else if (modo == 81) { // DUST
vel = vec2(rand4, rand5);
            momentum = 1.0 - 1.0 / (1.0 + lt * 1.0);
offs = vec3(
                    vel * 0.2 + vel * momentum,
                    on_floor(0.1, 0.25, ((vec3(0.0)) + (vec3(vec2(0.0), 3.0 + rand6) + vec3(0.0, 0.0, -(earth_gravity) * lt)) * lt)).z
                ); esc = vec3(1.0 - (1.0 - (1.0 + (0.05)) * (1.0 - pc) / ((1.0 - pc) + (0.05)))) * 1.5; col = vec4(min((inst_dir) * (1.0 + rand2 * 0.35), vec3(1.0)), 1.0); rot = spin_in_axis(vec3(1.0,0.0,1.0), pc * 3.0 + rand5 * 25.0);
}
else if (modo == 82) { // CAVE_DUST
vel = vec2(rand4, rand5);
            momentum = 1.0 - 1.0 / (1.0 + lt * 1.0);
offs = ((vec3(0.0)) + (vec3(0.0, 0.0, -1.0)) * lt)
                    + vec3(sin(lt), sin(lt + 0.7), sin(lt * 0.5)) * 0.5; esc = vec3(1.0 - (1.0 - (1.0 + (0.05)) * (1.0 - pc) / ((1.0 - pc) + (0.05)))); col = vec4(0.6, 0.65, 0.75, 1.0); rot = spin_in_axis(vec3(1.0,1.0,1.0), lt * 2.0);
}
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
"""
