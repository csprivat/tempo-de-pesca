shader_type canvas_item;
render_mode unshaded;

uniform sampler2D ocean_mask : filter_linear, repeat_disable;
uniform float ocean_cycle = 0.0;
uniform float wave_strength : hint_range(0.0, 0.18) = 0.115;
uniform float foam_strength : hint_range(0.0, 0.30) = 0.22;

float cell_value(vec2 cell) {
	vec2 key = fract(cell * vec2(0.1031, 0.11369));
	key += dot(key, key.yx + vec2(19.19, 31.32));
	return fract(key.x * key.y);
}

float surface_noise(vec2 position) {
	vec2 cell = floor(position);
	vec2 blend = fract(position);
	blend = blend * blend * (3.0 - 2.0 * blend);
	return mix(
		mix(cell_value(cell), cell_value(cell + vec2(1.0, 0.0)), blend.x),
		mix(cell_value(cell + vec2(0.0, 1.0)), cell_value(cell + vec2(1.0)), blend.x),
		blend.y
	);
}

void fragment() {
	float water = texture(ocean_mask, UV).r;
	if (water > 0.0) {
		// A warped wave field breaks up the parallel lines on the printed map.
		vec2 p = UV * vec2(TEXTURE_PIXEL_SIZE.y / TEXTURE_PIXEL_SIZE.x, 1.0);
		float time_angle = TAU * ocean_cycle;
		vec2 drift = vec2(cos(time_angle), sin(time_angle));
		vec2 warp = vec2(surface_noise(p * 5.2 + drift), surface_noise(p * 6.1 - drift + vec2(4.0, 7.0)));
		vec2 surface = p + (warp - 0.5) * 0.155;
		float swell = sin(TAU * dot(surface, vec2(3.1, 4.7)) - 8.0 * time_angle);
		float crossing = sin(TAU * dot(surface, vec2(-5.6, 2.2)) - 5.0 * time_angle);
		float height = 0.66 * swell + 0.34 * crossing;
		float light = smoothstep(-0.24, 0.89, height) - 0.46;
		COLOR.rgb *= 1.0 + light * water * wave_strength;

		// Fine foam follows the moving crest and thins into irregular fragments.
		vec2 along = vec2(dot(surface, vec2(0.83, -0.55)), dot(surface, vec2(0.55, 0.83)));
		float grains = surface_noise(along * vec2(23.0, 35.0) + drift * 1.7);
		float filaments = 1.0 - smoothstep(0.025, 0.095, abs(grains - 0.54));
		float broken_crest = smoothstep(0.56, 0.89, height) * filaments;
		float foam = broken_crest * smoothstep(0.35, 0.97, water);
		COLOR.rgb = mix(COLOR.rgb, vec3(0.70, 0.84, 0.80), foam * foam_strength);
	}
}
