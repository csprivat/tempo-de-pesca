shader_type canvas_item;

// Shared daylight depth treatment. Materials only control local softness,
// luminance-preserving saturation reduction, shadow recovery, and exposure.
uniform float blur_intensity : hint_range(0.0, 2.0, 0.05) = 0.0;
uniform float saturation : hint_range(0.0, 1.0, 0.01) = 1.0;
uniform float shadow_gamma : hint_range(0.5, 1.0, 0.01) = 1.0;
uniform float exposure : hint_range(0.8, 1.2, 0.01) = 1.0;

void fragment() {
	vec2 minimum_uv = TEXTURE_PIXEL_SIZE * 0.5;
	vec2 maximum_uv = vec2(1.0) - minimum_uv;
	vec4 center = texture(TEXTURE, clamp(UV, minimum_uv, maximum_uv));
	vec3 rgb = center.rgb;

	if (blur_intensity > 0.0) {
		vec2 step_uv = TEXTURE_PIXEL_SIZE * blur_intensity;
		vec3 premultiplied_rgb = center.rgb * center.a * 0.5;
		float accumulated_alpha = center.a * 0.5;
		for (int axis = 0; axis < 2; axis++) {
			vec2 offset = axis == 0 ? vec2(step_uv.x, 0.0) : vec2(0.0, step_uv.y);
			vec4 positive_sample = texture(TEXTURE, clamp(UV + offset, minimum_uv, maximum_uv));
			vec4 negative_sample = texture(TEXTURE, clamp(UV - offset, minimum_uv, maximum_uv));
			premultiplied_rgb += (positive_sample.rgb * positive_sample.a + negative_sample.rgb * negative_sample.a) * 0.125;
			accumulated_alpha += (positive_sample.a + negative_sample.a) * 0.125;
		}
		// Alpha-aware RGB reconstruction prevents transparent neighbours from darkening edges.
		rgb = premultiplied_rgb / max(accumulated_alpha, 0.0001);
	}

	float luminance = dot(rgb, vec3(0.2126, 0.7152, 0.0722));
	rgb = mix(vec3(luminance), rgb, saturation);
	rgb = pow(max(rgb, vec3(0.0)), vec3(shadow_gamma));
	rgb *= exposure;
	// Keep the source alpha unchanged; only RGB receives the depth treatment.
	COLOR = vec4(clamp(rgb, 0.0, 1.0), center.a);
}
