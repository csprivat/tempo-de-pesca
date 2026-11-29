shader_type canvas_item;

uniform float wind_clock = 0.0;
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

float leaf_cluster(vec2 point, vec2 center, vec2 radius) {
	return 1.0 - smoothstep(0.52, 1.0, length((point - center) / radius));
}

void fragment() {
	// Coordinates in the mirrored 972 × 941 crop used by ForegroundLeft.
	vec2 point = vec2(1.0 - UV.x, UV.y) / TEXTURE_PIXEL_SIZE;
	vec2 sample_uv = UV;
	if (point.y < 385.0) {
		float leaves = leaf_cluster(point, vec2(57.0, 25.0), vec2(75.0, 44.0));
		leaves = max(leaves, leaf_cluster(point, vec2(62.0, 92.0), vec2(41.0, 52.0)));
		leaves = max(leaves, leaf_cluster(point, vec2(28.0, 135.0), vec2(36.0, 25.0)));
		leaves = max(leaves, leaf_cluster(point, vec2(105.0, 133.0), vec2(32.0, 27.0)));
		leaves = max(leaves, leaf_cluster(point, vec2(305.0, 17.0), vec2(48.0, 34.0)));
		leaves = max(leaves, leaf_cluster(point, vec2(692.0, 34.0), vec2(57.0, 36.0)));
		leaves = max(leaves, leaf_cluster(point, vec2(675.0, 112.0), vec2(29.0, 23.0)));
		leaves = max(leaves, leaf_cluster(point, vec2(821.0, 73.0), vec2(65.0, 35.0)));
		leaves = max(leaves, leaf_cluster(point, vec2(855.0, 107.0), vec2(24.0, 25.0)));
		leaves = max(leaves, leaf_cluster(point, vec2(875.0, 187.0), vec2(84.0, 43.0)));
		leaves = max(leaves, leaf_cluster(point, vec2(683.0, 205.0), vec2(61.0, 48.0)));
		leaves = max(leaves, leaf_cluster(point, vec2(464.0, 236.0), vec2(30.0, 24.0)));
		leaves = max(leaves, leaf_cluster(point, vec2(396.0, 273.0), vec2(29.0, 28.0)));
		leaves = max(leaves, leaf_cluster(point, vec2(464.0, 290.0), vec2(29.0, 25.0)));
		leaves = max(leaves, leaf_cluster(point, vec2(466.0, 335.0), vec2(43.0, 39.0)));
		float phase = wind_clock * 1.12 - point.x * 0.007 + point.y * 0.004;
		float sway = sin(phase) * 0.75 + sin(wind_clock * 0.57 - point.x * 0.004) * 0.25;
		float lift = sin(phase - 0.72) * 0.72 + sin(wind_clock * 0.63 + point.y * 0.012) * 0.28;
		vec2 movement = vec2(3.4 * sway, -1.7 * lift);
		sample_uv += movement * leaves * smoothstep(0.0, 2.0, wind_clock) * TEXTURE_PIXEL_SIZE;
		vec2 half_texel = TEXTURE_PIXEL_SIZE * 0.5;
		sample_uv = clamp(sample_uv, vec2(700.0 * TEXTURE_PIXEL_SIZE.x, 0.0) + half_texel, vec2(1.0) - half_texel);
	}
	COLOR = texture(TEXTURE, sample_uv) * tint;
}
