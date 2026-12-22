shader_type spatial;
render_mode cull_back, diffuse_burley;

uniform vec3 base_color : source_color = vec3(0.60, 0.58, 0.54);
uniform vec3 line_color : source_color = vec3(0.38, 0.36, 0.33);
uniform vec2 offset = vec2(0.0, 0.0);
uniform float cell = 1.0;
uniform float line_width = 0.010;

void fragment() {
	vec2 p = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz.xz + offset;
	vec2 f = abs(fract(p / cell + 0.5) - 0.5) * cell;
	float d = min(f.x, f.y);
	float aa = max(fwidth(d), 0.0005);
	float m = 1.0 - smoothstep(line_width, line_width + aa, d);
	ALBEDO = mix(base_color, line_color, m * 0.70);
	ROUGHNESS = 0.94;
	SPECULAR = 0.25;
}
