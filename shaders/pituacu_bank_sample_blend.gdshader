shader_type canvas_item;

void fragment() {
	vec2 region_uv = (UV * vec2(textureSize(TEXTURE, 0)) - vec2(25.0, 340.0)) / vec2(2120.0, 215.0);
	vec2 edge_distance = min(region_uv, vec2(1.0) - region_uv);
	float edge = smoothstep(0.0, 0.20, edge_distance.x) * smoothstep(0.0, 0.28, edge_distance.y);
	COLOR.a *= edge;
}
