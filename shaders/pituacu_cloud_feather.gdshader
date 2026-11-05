shader_type canvas_item;
uniform vec2 region_start = vec2(0.0);
uniform vec2 region_extent = vec2(1.0);

void fragment() {
	vec2 local_uv = (UV - region_start) / region_extent;
	float feather = smoothstep(0.0, 0.18, local_uv.x) * smoothstep(0.0, 0.18, 1.0 - local_uv.x);
	COLOR.a *= feather;
}
