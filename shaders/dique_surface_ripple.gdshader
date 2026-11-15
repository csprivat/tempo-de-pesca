shader_type canvas_item;

uniform float water_clock = 0.0;
uniform float ripple_strength : hint_range(0.0, 1.0) = 1.0;
uniform float amplitude_pixels : hint_range(0.0, 4.0) = 1.6;
uniform float edge_blend : hint_range(0.0, 0.1) = 0.0;

varying vec2 world_position;
varying vec4 vertex_tint;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	vertex_tint = COLOR;
}

void fragment() {
	// Confine distortion to the upper water, leaving the bank contact and
	// deep painted bed still. No screen reading: fish, line and boat stay sharp.
	float surface_mask = smoothstep(542.0, 565.0, world_position.y)
		* (1.0 - smoothstep(660.0, 810.0, world_position.y));
	vec2 pixel = UV / TEXTURE_PIXEL_SIZE;
	vec2 dimensions = 1.0 / TEXTURE_PIXEL_SIZE;
	float border_mask = smoothstep(0.0, 8.0, pixel.x)
		* (1.0 - smoothstep(dimensions.x - 8.0, dimensions.x, pixel.x));
	float broad = sin(world_position.x * 0.018 + world_position.y * 0.045 - water_clock * 0.85);
	float detail = sin(world_position.x * 0.037 - world_position.y * 0.065 + water_clock * 1.25);
	vec2 movement = vec2(broad * 0.75 + detail * 0.25, detail * 0.22);
	vec2 offset = movement * amplitude_pixels * ripple_strength * surface_mask * border_mask;
	vec2 sample_uv = clamp(UV + offset * TEXTURE_PIXEL_SIZE,
		TEXTURE_PIXEL_SIZE * 0.5, vec2(1.0) - TEXTURE_PIXEL_SIZE * 0.5);
	vec4 original = texture(TEXTURE, UV);
	vec4 water = texture(TEXTURE, sample_uv);
	float seam = 1.0;
	if (edge_blend > 0.0) {
		seam = smoothstep(0.0, edge_blend, UV.x);
	}
	COLOR = vec4(water.rgb, original.a * seam) * vertex_tint;
}
