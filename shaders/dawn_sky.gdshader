shader_type canvas_item;
// The dawn's sky for scripts/world/dawn_view.gd (chapter 11, Alba): night blue turning to a pale morning,
// warm gold low down, the sun's glow, long watercolour streaks of cloud catching the light, the paper's
// grain over it all. `dawn` 0 night .. 1 morning (past 1, the sun out and everything golden).

uniform float dawn = 0.0;
uniform vec2 sun = vec2(0.5, 0.9);    // the sun's centre (UV)
uniform float sun_r = 0.08;           // its radius, in screen heights
uniform float aspect = 1.7778;
uniform float drift = 0.0;            // the clouds drift and sink as the light climbs
uniform float horizon = 0.8;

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
	float d = clamp(dawn, 0.0, 1.0);
	float over = clamp(dawn - 1.0, 0.0, 1.0);
	// the sky from the top to the horizon
	vec3 night_top = vec3(0.12, 0.16, 0.31);
	vec3 night_low = vec3(0.42, 0.35, 0.56);
	vec3 morn_top = vec3(0.62, 0.76, 0.90);
	vec3 morn_low = vec3(1.0, 0.85, 0.62);
	float h = smoothstep(0.0, horizon, uv.y);
	vec3 top = mix(night_top, morn_top, smoothstep(0.1, 0.9, d));
	vec3 low = mix(night_low, morn_low, smoothstep(0.0, 0.7, d));
	vec3 col = mix(top, low, pow(h, 1.6));
	// a band of rose between, before the gold
	col = mix(col, vec3(0.93, 0.62, 0.66), 0.35 * exp(-pow((h - 0.78) / 0.16, 2.0)) * sin(3.14159 * clamp(d * 1.2, 0.0, 1.0)));
	// the sun's glow
	vec2 q = (uv - sun) * vec2(aspect, 1.0);
	float r = length(q);
	float glow = exp(-r / (0.12 + 0.25 * d)) * (0.25 + 0.75 * d);
	col = mix(col, vec3(1.0, 0.9, 0.62), clamp(glow, 0.0, 1.0) * 0.85);
	// long streaks of cloud, lit from below as the sun comes
	vec2 cp = vec2(uv.x * aspect * 1.2 + drift * 0.15, uv.y * 7.0 + drift);
	float c = fbm(cp * vec2(0.8, 1.0));
	float streak = smoothstep(0.5, 0.75, c) * smoothstep(0.05, 0.5, uv.y) * (1.0 - smoothstep(horizon - 0.05, horizon + 0.05, uv.y));
	vec3 cloud = mix(vec3(0.3, 0.3, 0.5), vec3(1.0, 0.78, 0.7), smoothstep(0.0, 0.8, d));
	cloud = mix(cloud, vec3(1.0, 0.93, 0.78), glow);
	col = mix(col, cloud, streak * 0.55);
	// the stars, going out
	float star = step(0.9965, hash(floor(uv * vec2(aspect, 1.0) * 220.0))) * (1.0 - smoothstep(0.1, 0.55, d)) * (1.0 - h);
	col += vec3(star) * 0.8;
	// the sun's disk, soft at its edge, under the horizon until it rises
	float disk = 1.0 - smoothstep(sun_r * 0.92, sun_r, r);
	disk *= 1.0 - smoothstep(horizon - 0.002, horizon + 0.01, uv.y) * (1.0 - over);
	col = mix(col, vec3(1.0, 0.96, 0.84), disk);
	// past the morning: everything turns gold
	col = mix(col, vec3(1.0, 0.93, 0.74), over * 0.6);
	// the paper
	float grain = noise(uv * vec2(aspect, 1.0) * 420.0) * 0.5 + noise(uv * 900.0) * 0.5;
	col *= 0.96 + 0.06 * grain;
	COLOR = vec4(col, 1.0);
}
