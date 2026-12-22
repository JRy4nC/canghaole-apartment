shader_type spatial;
render_mode unshaded, cull_back;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.23);
	return fract(p.x * p.y);
}

void fragment() {
	vec2 uv = UV;
	float t = TIME;
	vec3 col = mix(vec3(0.003, 0.008, 0.014), vec3(0.026, 0.052, 0.078), uv.y);
	col += vec3(0.03, 0.045, 0.055) * smoothstep(0.65, 0.0, abs(uv.x - 0.52));
	float skyline = step(0.42, hash21(vec2(floor(uv.x * 12.0), 7.0))) * (0.10 + 0.08 * hash21(vec2(floor(uv.x * 12.0), 2.0)));
	float building = smoothstep(0.54, 0.56, uv.y) * smoothstep(0.10, 0.17, uv.y) * skyline;
	col = mix(col, vec3(0.0015, 0.003, 0.004), building * 0.9);
	for (int i = 0; i < 3; i++) {
		float fi = float(i);
		float cols = 26.0 + fi * 17.0;
		float id = floor(uv.x * cols);
		float speed = 0.16 + hash21(vec2(id, fi + 2.0)) * 0.22;
		float yy = fract(uv.y * (1.0 + fi * 0.4) + t * speed + hash21(vec2(id, fi)));
		float streak = smoothstep(0.90, 1.0, yy) * smoothstep(0.0, 0.04, yy);
		float lane = smoothstep(0.45, 0.5, fract(uv.x * cols)) * smoothstep(0.55, 0.5, fract(uv.x * cols));
		col += vec3(0.10, 0.16, 0.19) * streak * lane * (0.35 + fi * 0.2);
	}
	vec2 g = uv * vec2(44.0, 90.0);
	float drop = step(0.986, hash21(floor(g) + 11.0));
	float drop_glow = drop * smoothstep(0.7, 0.0, length(fract(g) - 0.5));
	col += vec3(0.09, 0.13, 0.15) * drop_glow * 0.55;
	float smear = smoothstep(0.85, 0.0, abs(fract(uv.x * 7.0 + 0.2) - 0.5));
	col += vec3(0.012, 0.02, 0.024) * smear;
	ALBEDO = col;
	EMISSION = col * 1.15;
}
