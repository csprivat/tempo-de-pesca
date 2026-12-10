shader_type canvas_item;

uniform sampler2D shore_left : source_color, filter_linear, repeat_disable;
uniform sampler2D shore_center : source_color, filter_linear, repeat_disable;
uniform sampler2D shore_right : source_color, filter_linear, repeat_disable;

vec4 panel(sampler2D source, vec2 point, vec2 origin, vec2 extent) {
	vec2 uv = (point - origin) / extent;
	if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) return vec4(0.0);
	vec4 c = texture(source, uv);
	c.rgb *= c.a;
	return c;
}

void fragment() {
	vec2 p = UV * vec2(3840.0, 1080.0);
	vec4 l = panel(shore_left, p, vec2(0.0, 382.0), vec2(1408.0, 354.8));
	vec4 c = panel(shore_center, p, vec2(1216.0, 479.2), vec2(1408.0, 266.1));
	vec4 r = panel(shore_right, p, vec2(2432.0, 398.8), vec2(1408.0, 354.8));
	vec4 vegetation = p.x < 1408.0 ? mix(l, c, smoothstep(1216.0, 1408.0, p.x)) : c;
	if (p.x >= 2432.0) vegetation = mix(c, r, smoothstep(2432.0, 2624.0, p.x));
	vec4 water = texture(TEXTURE, UV);
	water.a *= step(700.0, p.y);
	vec4 result;
	result.a = vegetation.a + water.a * (1.0 - vegetation.a);
	result.rgb = (vegetation.rgb + water.rgb * water.a * (1.0 - vegetation.a)) / max(result.a, 0.0001);
	COLOR = result;
}
