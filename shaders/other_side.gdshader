shader_type canvas_item;
// The other side of the black hole (scripts/world/spacetime_view.gd): out of the dark, a golden mandala,
// mirrored like a kaleidoscope, of fine fiery filaments and rings of petals interlocking like the
// flower of life, zooming on and on into the light at its centre. At the end it bursts: sparks
// streaming out past you and a horizon of light opening across the middle, until all is white.

uniform float show = 0.0;
uniform float zoom = 0.0;      // how far in (log units of radius): grows as you go
uniform float spin = 0.0;
uniform float burst = 0.0;     // 0..1, the sparks and the horizon of light
uniform float white = 0.0;
uniform float aspect = 1.7778;
uniform float time = 0.0;

const float N = 8.0;           // the mirror's sectors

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

// ridged: thin bright lines where the noise crosses its middle, like filaments
float ridge(vec2 p) {
	float v = 0.0;
	float a = 0.55;
	for (int i = 0; i < 4; i++) {
		float n = 1.0 - abs(noise(p) * 2.0 - 1.0);
		v += a * n * n * n;
		p = p * vec2(2.1, 1.9) + vec2(11.0, 7.0);
		a *= 0.55;
	}
	return v;
}

// The flower of life: rings of circles round the centre, each circle big enough to cross its
// neighbours, so their rims weave petals between them. Alive: every ring turns its own way and back,
// its circles breathe, and the rings slide from beads in line to the flower's half-step and back.
// Each circle is a dome of light, lit from the mandala's centre and shaded on its far side, so they
// stand out of it. At log-radius u (in rings), angle w (in steps round), time t, rim width rw.
// Returns (rim, dome light, dome shade, how many overlap).
vec4 flower(float u, float w, float t, float rw) {
	float rim = 0.0;
	float lit = 0.0;
	float shade = 0.0;
	float over = 0.0;
	float ring0 = floor(u);
	for (int i = -1; i <= 1; i++) {
		float rx = ring0 + float(i);
		float odd = mod(rx, 2.0) < 1.0 ? 1.0 : -1.0;
		float turn = odd * t * 0.18 + sin(t * 0.45 + rx * 0.7) * 0.35;
		float shift = odd < 0.0 ? 0.5 * (0.5 + 0.5 * sin(t * 0.35 + rx * 0.5)) : 0.0;
		float rr = 0.6 + 0.16 * sin(t * 0.8 + rx * 1.3);
		float qy = (w - turn) * 1.25;
		float base = floor(qy - shift);
		for (int j = -1; j <= 1; j++) {
			vec2 c = vec2(rx + 0.5, base + float(j) + shift + 0.5);
			vec2 dv = vec2(u, qy) - c;
			float d = length(dv);
			float h = sqrt(max(0.0, 1.0 - d * d / (rr * rr)));
			float facing = dv.x / max(d, 0.001) * -1.0;   // towards the centre (smaller u)
			float inside = 1.0 - smoothstep(rr - 0.03, rr + 0.01, d);
			lit += inside * (0.2 + 0.8 * h) * (0.55 + 0.45 * facing * (1.0 - h));
			shade += inside * (1.0 - h) * max(0.0, -facing);
			rim += exp(-pow((d - rr) / rw, 2.0)) * (0.55 + 0.45 * max(0.0, facing));
			over += inside;
		}
	}
	return vec4(rim, lit, shade, over);
}

vec3 fire(float b) {
	vec3 col = mix(vec3(0.38, 0.1, 0.02), vec3(0.95, 0.5, 0.12), smoothstep(0.1, 0.6, b));
	col = mix(col, vec3(1.0, 0.82, 0.42), smoothstep(0.55, 1.0, b));
	return mix(col, vec3(1.0, 0.97, 0.88), smoothstep(1.0, 1.35, b));
}

void fragment() {
	vec2 p = (UV - 0.5) * vec2(aspect, 1.0);
	float r = length(p) + 1e-4;
	float a = atan(p.y, p.x) + spin;
	float sector = TAU / N;
	float v = abs(mod(a, sector) - sector * 0.5) / (sector * 0.5);   // 0 in the middle of a sector .. 1 its edge
	float lr = log(r);
	// in log-radius the rings repeat, so the zoom goes on with no seam
	float u = (lr - zoom) * 1.6;
	float t = time;
	// the fire behind: fine filaments, mirrored, flowing out from the centre and twisting a little
	float fil = ridge(vec2(v * 26.0 + u * 0.25 * sin(t * 0.3), u * 2.2 - t * 0.5));
	float fine = ridge(vec2(v * 70.0 + 3.0, u * 5.0 - t * 1.1));
	vec3 col = fire(fil * 0.6 + fine * 0.3) * 0.85;
	// the flower over it: glassy domes of gold, lit from the centre, their rims bright
	vec4 f = flower(u, a / (TAU / (N * 2.0)), t, 0.03);
	vec3 dome = vec3(1.0, 0.78, 0.4) * (0.35 + 0.95 * f.y);
	col = mix(col, dome, clamp(f.y, 0.0, 1.0) * 0.3);
	col *= 1.0 - 0.7 * clamp(f.z, 0.0, 1.0);
	col += vec3(1.0, 0.9, 0.62) * min(f.x, 1.5) * 0.55;
	col += vec3(1.0, 0.95, 0.8) * smoothstep(1.5, 3.0, f.w) * 0.22;
	// a nearer flower, bigger and faster, soft and faint, sweeping past the edges: depth
	float u2 = (lr - zoom * 1.7) * 0.8 + 0.3;
	vec4 near = flower(u2, -a / (TAU / N), t * 0.7, 0.09);
	float edge = smoothstep(0.25, 0.8, r);
	col += vec3(1.0, 0.8, 0.5) * min(near.x, 1.2) * 0.22 * edge;
	col *= 1.0 - 0.25 * clamp(near.z, 0.0, 1.0) * edge;
	// depth: far in (towards the centre) everything dissolves into a haze of light; near, deeper colour
	col *= 0.38 + 0.85 * exp(-r * 1.5);
	col = mix(vec3(dot(col, vec3(0.3, 0.55, 0.15))), col, 1.3);   // the fire's own colour, deep
	col = mix(col, vec3(1.0, 0.92, 0.74), exp(-r * 3.2) * 0.55);
	float core = exp(-r * 14.0) * 1.4 + exp(-r * 4.0) * 0.35;
	col += vec3(1.0, 0.92, 0.7) * core * (0.9 + 0.1 * sin(t * 3.0));
	// rays of light out through it
	float rays = pow(0.5 + 0.5 * cos(a * N * 2.0), 18.0) * exp(-r * 1.2) * 0.35;
	col += vec3(1.0, 0.88, 0.6) * rays;
	// the burst: sparks streaming out fast, a horizon of light opening across the middle
	if (burst > 0.0) {
		float ang = atan(p.y, p.x) / TAU * 260.0;
		float lane = floor(ang);
		float sp = hash(vec2(lane, 3.0));
		float along = lr * 0.8 - time * (1.2 + 1.5 * sp) + sp * 7.0;
		float run = fract(along);
		float thin = 1.0 - smoothstep(0.0, 0.18, abs(fract(ang) - 0.5));
		float spark = smoothstep(0.75, 1.0, run) * thin * step(0.6, hash(vec2(lane, floor(along))));
		spark *= smoothstep(0.02, 0.2, r);
		col += vec3(1.0, 0.85, 0.5) * spark * burst * 1.4;
		float band = exp(-abs(p.y) / (0.01 + 0.22 * burst * burst)) * smoothstep(0.0, 0.6, burst);
		col = mix(col, vec3(1.0, 0.96, 0.86), clamp(band, 0.0, 1.0));
	}
	col = mix(col, vec3(1.0, 0.985, 0.95), white);
	COLOR = vec4(col, show);
}
