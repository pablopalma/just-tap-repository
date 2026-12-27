shader_type canvas_item;
// The loop's paper for scripts/world/loop_view.gd (chapter 3, Tallo): the game's paper with red pigment
// turning round the ring, tighter and darker with every loop. `open` lets the pigment go: it loosens
// outwards and warms to rose and gold.

uniform float aspect = 1.7778;
uniform vec2 centre = vec2(0.5, 0.52);
uniform float radius = 0.28;    // the ring's, in screen heights
uniform float turn = 0.0;       // how far the pigment has gone round (radians)
uniform float heat = 0.4;       // 0..1
uniform float open = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 5; i++) {
		v += a * noise(p);
		p = p * 2.03 + vec2(17.0, 9.0);
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec2 p = vec2((UV.x - centre.x) * aspect, UV.y - centre.y);
	float r = length(p);
	vec3 col = mix(vec3(0.922, 0.902, 0.871), vec3(0.975, 0.95, 0.9), open);
	// the pigment is dragged round: the nearer the ring, the more it is wound
	float wind = turn + 1.6 * (1.0 - open) * exp(-abs(r - radius) * 3.0) + r * 2.5;
	float c = cos(wind);
	float s = sin(wind);
	vec2 q = mat2(vec2(c, s), vec2(-s, c)) * p;
	float f = fbm(q * 3.2 + vec2(5.0));
	float g = fbm(q * 7.0 + f * 2.0);
	float band = exp(-pow((r - radius) / mix(0.2 + 0.16 * heat, 0.7, open), 2.0));
	float wash = smoothstep(0.32, 0.72, f * 0.7 + g * 0.3) * band;
	float rim = smoothstep(0.44, 0.48, f) - smoothstep(0.48, 0.58, f);   // where the wash dried
	vec3 red = mix(vec3(0.79, 0.35, 0.31), vec3(0.55, 0.16, 0.17), heat * g);
	red = mix(red, mix(vec3(0.93, 0.66, 0.6), vec3(0.95, 0.8, 0.55), g), open);
	col = mix(col, red, wash * mix(0.35 + 0.4 * heat, 0.45, open));
	col = mix(col, red * 0.85, rim * band * 0.16 * (1.0 - open));
	// the paper's grain and its warm vignette
	float grain = noise(UV * vec2(aspect, 1.0) * 420.0) * 0.5 + noise(UV * 900.0) * 0.5;
	col *= 0.965 + 0.055 * grain;
	col = mix(col, vec3(0.43, 0.3, 0.27), smoothstep(0.45, 1.05, r) * 0.3 * (1.0 - 0.7 * open));
	COLOR = vec4(col, 1.0);
}
