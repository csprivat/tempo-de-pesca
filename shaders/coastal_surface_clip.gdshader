shader_type canvas_item;

uniform float lower_clip_strength = 0.0;

void fragment() {
	float lower_mask = 1.0 - lower_clip_strength * smoothstep(930.0 / 1080.0, 950.0 / 1080.0, UV.y);
	COLOR.a *= lower_mask;
}
