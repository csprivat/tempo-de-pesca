shader_type canvas_item;
render_mode unshaded;

uniform float gain = 1.0;
uniform float contrast = 1.0;
uniform float saturation = 1.0;
uniform float shadow_lift = 0.0;

void fragment() {
	vec4 painted = COLOR;
	float luminance = dot(painted.rgb, vec3(0.2126, 0.7152, 0.0722));
	vec3 graded = mix(vec3(luminance), painted.rgb, saturation) * gain;
	graded = (graded - 0.42) * contrast + 0.42;
	graded += shadow_lift * (1.0 - smoothstep(0.0, 0.55, luminance));
	COLOR = vec4(clamp(graded, 0.0, 1.0), painted.a);
}
