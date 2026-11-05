shader_type canvas_item;

void fragment() {
	float h = smoothstep(0.1, 0.95, UV.y);
	COLOR = vec4(mix(vec3(0.11, 0.53, 0.91), vec3(0.57, 0.79, 0.91), h), 1.0);
}
