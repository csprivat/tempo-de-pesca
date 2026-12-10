shader_type canvas_item;

uniform sampler2D foliage_mask : filter_linear, repeat_disable;
uniform float wind_clock = 0.0;
uniform float breeze = 0.0;
uniform vec2 amplitude_pixels = vec2(14.0, 5.0);

void fragment() {
	vec4 original = COLOR;
	float mask = smoothstep(0.04, 0.35, texture(foliage_mask, UV).r);
	float slow_wave = sin(wind_clock * 0.38 + UV.x * 3.1 + UV.y * 2.7) * 0.55
		+ sin(wind_clock * 0.22 + UV.x * 7.3) * 0.25 + breeze * 0.20;
	float vertical_wave = sin(wind_clock * 0.29 + UV.x * 4.2 + UV.y * 3.0) * 0.55;
	float fade_in = smoothstep(0.0, 2.5, wind_clock);
	vec2 offset = vec2(slow_wave, vertical_wave) * amplitude_pixels * TEXTURE_PIXEL_SIZE * mask * fade_in;
	vec2 sample_uv = clamp(UV - offset, vec2(0.0), vec2(1.0));
	// A second mask check prevents sampling through a protected branch boundary.
	float safe_mask = min(mask, smoothstep(0.04, 0.35, texture(foliage_mask, sample_uv).r));
	COLOR = mix(original, texture(TEXTURE, sample_uv), safe_mask);
}
