shader_type canvas_item;

uniform float surface_y = 1080.0;
uniform vec3 water_tint : source_color = vec3(0.19, 0.56, 0.57);
uniform float strength : hint_range(0.0, 1.0) = 0.5;
uniform float opacity_loss : hint_range(0.0, 1.0) = 0.0;

varying float world_y;

void vertex() {
	world_y = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).y;
}

void fragment() {
	float depth = world_y - surface_y;
	float entry = smoothstep(0.0, 20.0, depth);
	float attenuation = entry * mix(0.56, 1.0, smoothstep(0.0, 360.0, depth));
	vec4 painted = COLOR;
	float luma = dot(painted.rgb, vec3(0.2126, 0.7152, 0.0722));
	// Keep the shading inside the original silhouette, including atlas frames.
	vec3 filtered = water_tint * (0.72 + luma * 0.55);
	COLOR = vec4(mix(painted.rgb, filtered, attenuation * strength),
		painted.a * (1.0 - attenuation * opacity_loss));
}
