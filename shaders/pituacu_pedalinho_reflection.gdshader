shader_type canvas_item;
render_mode unshaded;

uniform float water_clock = 0.0;
uniform float waterline_uv = 0.94;

void fragment() {
	// flip_v keeps the hull at the top of the reflection. Displacement grows
	// away from that contact so the reflection stays attached to the boat.
	float depth = waterline_uv - UV.y;
	float fade = smoothstep(0.0, 0.035, depth) * (1.0 - smoothstep(0.30, 0.92, depth));
	float wave = sin(depth * 33.0 - water_clock * 1.9 + UV.x * 4.0);
	float offset = wave * 0.024 * smoothstep(0.0, 0.35, depth);
	vec4 source = texture(TEXTURE, vec2(UV.x + offset, UV.y));
	vec3 tint = mix(source.rgb, vec3(0.34, 0.62, 0.74), 0.30);
	COLOR = vec4(tint, source.a * fade * 0.46 * (0.82 + 0.18 * wave));
}
