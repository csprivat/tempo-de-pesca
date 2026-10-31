shader_type canvas_item;

varying vec2 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	// Overlap the bank rather than exposing the rectangular texture boundary.
	float x = world_position.x;
	float edge = 1050.0 + sin(x * 0.014) * 8.0
		+ sin(x * 0.039 + 1.4) * 4.0 + sin(x * 0.091) * 2.0;
	COLOR.a *= smoothstep(edge - 16.0, edge + 24.0, world_position.y);
}
