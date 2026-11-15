shader_type canvas_item;

uniform float water_clock = 0.0;
uniform float effect_strength : hint_range(0.0, 1.0) = 1.0;
uniform float amplitude_pixels : hint_range(0.0, 4.0) = 1.8;
uniform float shimmer_strength : hint_range(0.0, 0.05) = 0.015;

varying vec4 vertex_tint;

void vertex() {
	vertex_tint = COLOR;
}

void fragment() {
	vec2 p = UV / TEXTURE_PIXEL_SIZE;
	vec2 dimensions = 1.0 / TEXTURE_PIXEL_SIZE;
	// The far plate includes forest and sky. Its shore ends above Y=710;
	// preserve those painted features and only bend the lake behind the actors.
	float depth = smoothstep(710.0, 835.0, p.y);
	float edge = smoothstep(0.0, 8.0, p.x)
		* (1.0 - smoothstep(dimensions.x - 8.0, dimensions.x, p.x))
		* (1.0 - smoothstep(dimensions.y - 12.0, dimensions.y, p.y));
	float mask = depth * edge * effect_strength;
	float broad = sin(p.y * 0.065 + p.x * 0.009 - water_clock * 0.75);
	float detail = sin(p.y * 0.145 - p.x * 0.017 + water_clock * 1.05);
	vec2 offset = vec2(broad * 0.75 + detail * 0.25, detail * 0.16)
		* amplitude_pixels * mask;
	vec2 sample_uv = clamp(UV + offset * TEXTURE_PIXEL_SIZE,
		TEXTURE_PIXEL_SIZE * 0.5, vec2(1.0) - TEXTURE_PIXEL_SIZE * 0.5);
	vec4 original = texture(TEXTURE, UV);
	vec4 water = texture(TEXTURE, sample_uv);
	// Pituaçu is a daylight scene: gently modulate existing painted highlights,
	// without introducing a moon, white foam or artificial pools of light.
	float highlights = smoothstep(0.28, 0.70, dot(water.rgb, vec3(0.2126, 0.7152, 0.0722)));
	float shimmer = sin(p.y * 0.18 + p.x * 0.008 - water_clock * 0.8);
	water.rgb *= 1.0 + shimmer * shimmer_strength * highlights * mask;
	COLOR = vec4(water.rgb, original.a) * vertex_tint;
}
