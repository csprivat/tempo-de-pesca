shader_type canvas_item;

uniform float phase = 0.0;
uniform float amplitude = 8.0;
uniform float plant_height = 650.0;

void vertex() {
	// UVs refer to the full atlas; use local vertex height so the base is fixed.
	float tip = clamp(-VERTEX.y / plant_height, 0.0, 1.0);
	VERTEX.x += (sin(TIME * 0.75 + phase) + 0.3 * sin(TIME * 1.13 + phase)) * amplitude * tip;
}
