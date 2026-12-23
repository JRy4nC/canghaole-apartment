shader_type spatial;
render_mode unshaded, cull_disabled;

uniform vec3 top_color : source_color = vec3(0.010, 0.020, 0.040);
uniform vec3 bottom_color : source_color = vec3(0.030, 0.055, 0.085);
uniform vec3 glow_color : source_color = vec3(0.28, 0.40, 0.52);
uniform float rain_speed = 0.55;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.23);
	return fract(p.x * p.y);
}

void fragment() {
	vec2 uv = UV;
	float t = TIME;
	vec3 col = mix(top_color, bottom_color, uv.y);
	// distant buildings silhouette + scattered warm windows
	float cell = floor(uv.x * 11.0);
	float skyline = step(0.35, hash21(vec2(cell, 3.0))) * (0.10 + 0.16 * hash21(vec2(cell, 7.0)));
	float bldg = smoothstep(0.52, 0.56, uv.y) * smoothstep(0.04, 0.12, uv.y) * skyline;
	col = mix(col, vec3(0.002, 0.004, 0.006), bldg * 0.92);
	for (int i = 0; i < 2; i++) {
		float fi = float(i);
		vec2 g = uv * vec2(16.0 + fi * 9.0, 11.0 + fi * 5.0);
		vec2 id = floor(g);
		vec2 f = fract(g);
		float h = hash21(id + fi * 17.0);
		float lit = step(0.93, h) * smoothstep(0.55, 0.62, uv.y) * (1.0 - smoothstep(0.40, 0.46, uv.y));
		float win = lit * step(0.3, f.x) * step(f.x, 0.7) * step(0.3, f.y) * step(f.y, 0.7);
		col += vec3(0.55, 0.36, 0.16) * win * 0.8;
	}
	// rain streaks
	for (int i = 0; i < 3; i++) {
		float fi = float(i);
		float cols = 22.0 + fi * 13.0;
		float id = floor(uv.x * cols);
		float speed = rain_speed * (0.55 + hash21(vec2(id, fi + 2.0)) * 0.85);
		float yy = fract(uv.y * (1.0 + fi * 0.35) + t * speed + hash21(vec2(id, fi)));
		float streak = smoothstep(0.86, 1.0, yy) * smoothstep(0.0, 0.05, yy);
		float lane = smoothstep(0.44, 0.5, fract(uv.x * cols)) * smoothstep(0.56, 0.5, fract(uv.x * cols));
		col += glow_color * streak * lane * (0.38 + fi * 0.22);
	}
	// droplets clinging to the glass
	vec2 dg = uv * vec2(34.0, 58.0);
	vec2 did = floor(dg);
	vec2 df = fract(dg) - 0.5;
	float drop = step(0.955, hash21(did + 11.0));
	float dd = length(df * vec2(1.0, 0.78));
	float drop_glow = drop * smoothstep(0.26, 0.0, dd);
	col += glow_color * drop_glow * 0.55;
	// condensation haze at bottom
	float haze = smoothstep(0.35, 0.0, uv.y);
	col += vec3(0.05, 0.07, 0.09) * haze * 0.55;
	ALBEDO = col;
}
