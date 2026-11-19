shader_type canvas_item;

uniform float exposure_stops : hint_range(-1.0, 0.0) = -0.36;
uniform float saturation : hint_range(0.0, 1.0) = 0.84;
uniform vec3 shadow_tint : source_color = vec3(0.74, 0.85, 1.04);
uniform float shadow_tint_strength : hint_range(0.0, 1.0) = 0.34;

void fragment() {
	// COLOR already includes the atlas sample and vertex modulation. Use only
	// this pixel: no neighbour taps, alpha multiplication, outline or UV warp.
	vec4 painted = COLOR;
	float luminance = dot(painted.rgb, vec3(0.2126, 0.7152, 0.0722));
	vec3 graded = mix(vec3(luminance), painted.rgb, saturation);
	float shadows = 1.0 - smoothstep(0.12, 0.72, luminance);
	graded *= mix(vec3(1.0), shadow_tint, shadows * shadow_tint_strength);
	COLOR = vec4(graded * exp2(exposure_stops), painted.a);
}
