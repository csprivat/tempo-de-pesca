shader_type canvas_item;

// The previous water tile remains underneath this overlapping edge.
void fragment() {
	COLOR.a *= smoothstep(0.0, 0.06, UV.x);
}
