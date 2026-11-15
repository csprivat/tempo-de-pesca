shader_type canvas_item;

uniform float lower_clip_strength = 0.0;
uniform float water_clock = 0.0;
uniform float effect_strength : hint_range(0.0, 1.0) = 1.0;
uniform float amplitude_pixels : hint_range(0.0, 4.0) = 2.2;
uniform float shimmer_strength : hint_range(0.0, 0.1) = 0.025;
uniform bool panorama_base = false;
uniform float swell_period = 6.0;

varying vec4 vertex_tint;

void vertex() {
	vertex_tint = COLOR;
}

// Overlay only the ocean portion of the existing 1080px panorama.
// A narrow feather around the horizon avoids a hard horizontal cut.
void fragment() {
	float ocean_mask = smoothstep(650.0 / 1080.0, 690.0 / 1080.0, UV.y);
	float lower_mask = 1.0 - lower_clip_strength * smoothstep(930.0 / 1080.0, 950.0 / 1080.0, UV.y);
	// Reference world dimensions keep masks and wave amplitudes unchanged
	// when the approved panorama is imported at a different pixel resolution.
	vec2 dimensions = vec2(3840.0, 1080.0);
	vec2 p = UV * dimensions;
	// Keep the horizon and sky still; movement grows gently toward the viewer.
	// The visible band behind Arthur is mostly Y=690..900, not the bottom
	// of the panorama. Reach useful amplitude there, keeping the horizon fixed.
	float depth = smoothstep(690.0, 790.0, p.y);
	float edge = smoothstep(0.0, 8.0, p.x)
		* (1.0 - smoothstep(dimensions.x - 8.0, dimensions.x, p.x));
	float mask = depth * edge * effect_strength;
	float broad = sin(p.y * 0.055 + p.x * 0.008 - water_clock * TAU / swell_period);
	float detail = sin(p.y * 0.12 - p.x * 0.014 + water_clock * 1.05);
	vec2 offset = vec2(broad * 0.75 + detail * 0.25, detail * 0.18)
		* amplitude_pixels * mask;
	vec2 sample_uv = clamp(UV + offset / dimensions,
		TEXTURE_PIXEL_SIZE * 0.5, vec2(1.0) - TEXTURE_PIXEL_SIZE * 0.5);
	vec4 original = texture(TEXTURE, UV);
	vec4 water = texture(TEXTURE, sample_uv);
	// Modulate only the existing painted moon highlights. Do not paint a new
	// reflection or light the dark ocean uniformly. Center follows texture UVs
	// so the reflection remains attached to the artwork during parallax.
	float reflection_width = 110.0 + max(p.y - 690.0, 0.0) * 0.6;
	float moon_band = exp(-pow((p.x - 1124.0) / reflection_width, 2.0));
	float highlights = smoothstep(0.04, 0.30, dot(water.rgb, vec3(0.2126, 0.7152, 0.0722)));
	float shimmer = sin(p.y * 0.11 - water_clock + sin(p.x * 0.02) * 0.5);
	water.rgb *= 1.0 + shimmer * shimmer_strength * moon_band * highlights * mask;
	COLOR = vec4(water.rgb, original.a * (panorama_base ? 1.0 : ocean_mask) * lower_mask) * vertex_tint;
}
