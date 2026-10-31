shader_type canvas_item;

uniform float lower_clip_strength = 0.0;

// Overlay only the ocean portion of the existing 1080px panorama.
// A narrow feather around the horizon avoids a hard horizontal cut.
void fragment() {
	float ocean_mask = smoothstep(650.0 / 1080.0, 690.0 / 1080.0, UV.y);
	float lower_mask = 1.0 - lower_clip_strength * smoothstep(930.0 / 1080.0, 950.0 / 1080.0, UV.y);
	COLOR.a *= ocean_mask * lower_mask;
}
