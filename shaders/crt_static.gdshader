shader_type spatial;
render_mode unshaded, cull_disabled;

uniform float brightness : hint_range(0.2, 3.0) = 0.62;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	vec2 uv = UV;
	float t = TIME;
	float grain = hash21(floor(uv * vec2(420.0, 260.0)) + floor(t * 24.0));
	float clump = hash21(floor(uv * vec2(44.0, 28.0)) + floor(t * 9.0));
	float scan = 0.80 + 0.20 * sin(uv.y * 700.0);
	float roll = fract(uv.y + t * 0.13);
	float band = smoothstep(0.965, 1.0, roll) * 0.32;
	float tear = smoothstep(0.003, 0.0, abs(fract(uv.y * 1.0 + t * 0.37) - 0.5));
	vec3 col = mix(vec3(0.008, 0.016, 0.024), vec3(0.30, 0.43, 0.56), grain * 0.74 + clump * 0.30);
	col *= scan * (0.92 + band);
	col += vec3(0.16, 0.24, 0.32) * tear * 0.16;
	float vig = smoothstep(0.80, 0.22, length((uv - 0.5) * vec2(1.0, 1.15)));
	col *= mix(0.56, 1.0, vig);
	ALBEDO = col * brightness * 1.05;
}
