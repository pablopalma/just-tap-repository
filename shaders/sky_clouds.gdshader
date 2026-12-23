shader_type canvas_item;
// Cielo's sky for scripts/world/sky_view.gd (chapter 8): a clear blue, washes of watercolour cloud in
// three planes drifting by as the light goes, and the paper's grain. `open` parts the clouds and
// brightens it all at the chapter's end.

uniform float aspect = 1.7778;
uniform float travel = 0.0;     // how far the light has gone (screen heights)
uniform float open = 0.0;
uniform float time = 0.0;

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
	vec2 uv = UV;
	vec2 p = vec2(uv.x * aspect, uv.y);
	vec3 top = mix(vec3(0.3, 0.5, 0.75), vec3(0.45, 0.66, 0.88), open);
	vec3 low = mix(vec3(0.78, 0.86, 0.93), vec3(0.95, 0.96, 0.95), open);
	vec3 col = mix(top, low, smoothstep(0.0, 1.0, uv.y));
	// three planes of cloud, the far ones slow and pale, the near ones quick and whiter
	for (int i = 0; i < 3; i++) {
		float fi = float(i);
		float speed = 0.15 + 0.45 * fi;
		vec2 q = vec2(p.x + travel * speed + time * 0.01 * (fi + 1.0), p.y * (1.6 - 0.3 * fi)) * (1.4 - 0.3 * fi) + vec2(fi * 13.0, fi * 5.0);
		float c = fbm(q * 2.0);
		float edge = 0.56 + 0.05 * fi + 0.25 * open;
		float cloud = smoothstep(edge, edge + 0.14, c);
		// soft watercolour: a darker wet rim, paler inside
		float rim = smoothstep(edge, edge + 0.03, c) - smoothstep(edge + 0.03, edge + 0.1, c);
		vec3 cc = mix(vec3(0.86, 0.9, 0.95), vec3(0.98, 0.98, 0.98), fi / 2.0);
		col = mix(col, cc, cloud * (0.55 + 0.15 * fi));
		col = mix(col, vec3(0.62, 0.72, 0.84), rim * 0.25);
	}
	// the open sky's light
	col += vec3(1.0, 0.95, 0.82) * open * 0.12 * (1.0 - uv.y);
	float grain = noise(uv * vec2(aspect, 1.0) * 420.0) * 0.5 + noise(uv * 900.0) * 0.5;
	col *= 0.96 + 0.06 * grain;
	COLOR = vec4(col, 1.0);
}
