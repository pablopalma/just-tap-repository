shader_type canvas_item;
// The tide's world for scripts/world/tide_view.gd (chapter 7, Bosque): a pale blue sky, washes of cloud,
// and the sand under the sea (the water itself is drawn over it, so the ebb can show the sand).

uniform float aspect = 1.7778;
uniform float drift = 0.0;
uniform float horizon = 0.38;
uniform float sand = 0.74;   // where the sand begins, from the top
uniform float light = 0.0;   // 0 the grey-blue of sadness .. 1 a little brighter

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
	vec3 top = mix(vec3(0.62, 0.7, 0.8), vec3(0.74, 0.82, 0.9), light);
	vec3 low = mix(vec3(0.82, 0.86, 0.9), vec3(0.93, 0.93, 0.9), light);
	vec3 col = mix(top, low, smoothstep(0.0, horizon, uv.y));
	// washes of cloud, drifting
	float c = fbm(vec2(uv.x * aspect * 1.4 + drift * 0.05, uv.y * 5.0));
	col = mix(col, vec3(0.9, 0.92, 0.95), smoothstep(0.55, 0.8, c) * (1.0 - smoothstep(horizon - 0.1, horizon, uv.y)) * 0.6);
	// the sand under the sea, ribbed by the water
	if (uv.y > sand - 0.05) {
		float s = smoothstep(sand - 0.05, sand + 0.02, uv.y + (fbm(vec2(uv.x * aspect * 3.0, 1.0)) - 0.5) * 0.04);
		float ribs = 0.5 + 0.5 * sin((uv.x * aspect * 40.0 + fbm(uv * vec2(aspect, 1.0) * 6.0) * 6.0));
		vec3 sandc = mix(vec3(0.74, 0.72, 0.68), vec3(0.84, 0.8, 0.72), light) * (0.92 + 0.08 * ribs);
		sandc *= 0.9 + 0.15 * fbm(uv * vec2(aspect, 1.0) * 14.0);
		col = mix(col, sandc, s);
	}
	float grain = noise(uv * vec2(aspect, 1.0) * 420.0) * 0.5 + noise(uv * 900.0) * 0.5;
	col *= 0.96 + 0.06 * grain;
	COLOR = vec4(col, 1.0);
}
