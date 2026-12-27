shader_type canvas_item;
// Fruto's air for scripts/world/braid_view.gd (chapter 6): green washes sinking as the branches grow,
// light coming down through leaves, and round spots of sun. `open` fills it with warm light.

uniform float aspect = 1.7778;
uniform float travel = 0.0;   // screen heights grown
uniform float time = 0.0;
uniform float open = 0.0;
uniform float dim = 0.0;      // how much of the dark is left (Flor's shoot, just out of it)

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
	vec2 p = vec2(UV.x * aspect, UV.y);
	vec3 col = mix(vec3(0.9, 0.915, 0.83), vec3(0.76, 0.84, 0.74), smoothstep(0.0, 1.0, UV.y));
	col = mix(col, vec3(0.98, 0.95, 0.85), open * 0.8);
	// washes of leaf in two planes, the near one quicker, leaving the middle clear for the branches
	float side = smoothstep(0.12, 0.75, abs(UV.x - 0.5) * 1.7);
	for (int i = 0; i < 2; i++) {
		float fi = float(i);
		vec2 q = vec2(p.x, p.y - travel * (0.25 + 0.3 * fi)) * (1.7 + 0.7 * fi) + vec2(fi * 9.0, time * 0.01);
		float f = fbm(q + fbm(q * 1.7) * 0.6);
		float edge = 0.5 - 0.02 * fi;
		float wash = smoothstep(edge, edge + 0.12, f);
		float rim = smoothstep(edge, edge + 0.02, f) - smoothstep(edge + 0.02, edge + 0.07, f);
		vec3 g = mix(vec3(0.55, 0.7, 0.55), vec3(0.4, 0.58, 0.45), fi);
		g = mix(g, vec3(0.93, 0.82, 0.55), open * 0.7);
		col = mix(col, g, wash * (0.12 + 0.55 * side) * (0.55 + 0.2 * fi) * (1.0 - 0.45 * open));
		col = mix(col, g * 0.8, rim * 0.12 * (1.0 - open));
	}
	// the sun through the leaves: slanting shafts, and round spots that swell and fade
	float sl = p.x * 0.9 + p.y * 0.45;
	float shaft = smoothstep(0.5, 0.85, noise(vec2(sl * 3.2 + time * 0.03, time * 0.05)));
	col += vec3(1.0, 0.93, 0.7) * shaft * (1.0 - UV.y) * (0.13 + 0.12 * open);
	vec2 g = vec2(p.x, p.y - travel * 0.4) * 5.0;
	vec2 id = floor(g);
	vec2 c = fract(g) - 0.5 - (vec2(hash(id), hash(id + 7.0)) - 0.5) * 0.5;
	float r = 0.1 + 0.14 * hash(id + 3.0);
	float on = smoothstep(0.55, 1.0, 0.5 + 0.5 * sin(time * (0.3 + hash(id + 5.0) * 0.5) + hash(id) * 40.0));
	col += vec3(1.0, 0.94, 0.72) * smoothstep(r, r - 0.05, length(c)) * on * 0.12;
	// out of the dark: deep green, the light coming in from above and a few lights left in the air
	vec3 deep = col * col * vec3(0.1, 0.2, 0.17) + vec3(0.02, 0.045, 0.05);
	deep += vec3(0.3, 0.42, 0.3) * pow(1.0 - UV.y, 2.5) * (1.0 - dim) * 0.8;
	deep += vec3(0.75, 0.85, 0.55) * smoothstep(r * 0.4, 0.0, length(c)) * on * 0.5;
	col = mix(col, deep, smoothstep(0.0, 0.85, dim));
	float grain = noise(UV * vec2(aspect, 1.0) * 420.0) * 0.5 + noise(UV * 900.0) * 0.5;
	col *= 0.965 + 0.055 * grain;
	COLOR = vec4(col, 1.0);
}
