shader_type canvas_item;

// Cool moonlight remains subdued while visible against the night water.
uniform float intensity : hint_range(0.0, 0.4) = 0.324;
uniform sampler2D light_noise : repeat_enable, filter_linear;

void fragment() {
	float depth = UV.y;
	float surface_fade = smoothstep(0.0, 0.06, depth);
	float depth_fade = mix(0.08, 1.0, 1.0 - smoothstep(0.12, 0.90, depth));
	depth_fade *= 1.0 - smoothstep(0.94, 1.0, depth);
	float edge_fade = smoothstep(0.0, 0.025, UV.x) * (1.0 - smoothstep(0.975, 1.0, UV.x));
	float slanted_x = UV.x - depth * 0.10;
	vec2 ray_uv = vec2(slanted_x * 2.8 - TIME * 0.008, depth * 0.18 + TIME * 0.003);
	float ray_noise = texture(light_noise, ray_uv).r;
	float detail = texture(light_noise, ray_uv * vec2(1.65, 1.4) + vec2(0.37, TIME * 0.004)).r;
	float rays = smoothstep(0.31, 0.75, ray_noise * 0.72 + detail * 0.28);
	vec2 patch_uv = vec2(slanted_x * 2.0 + TIME * 0.006, depth * 0.8 - TIME * 0.004);
	float patches = smoothstep(0.28, 0.78, texture(light_noise, patch_uv + vec2(0.21, 0.44)).r);
	float moon_focus = 0.58 + 0.42 * exp(-pow((slanted_x - 0.30) / 0.23, 2.0));
	float light_amount = (0.68 * rays + 0.32 * patches) * moon_focus * depth_fade * surface_fade * edge_fade;
	COLOR *= vec4(0.70, 0.83, 0.96, intensity * light_amount);
}
