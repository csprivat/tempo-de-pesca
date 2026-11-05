shader_type canvas_item;
render_mode unshaded;

void fragment() {
	vec4 source = texture(TEXTURE, UV);
	// The bottom of the original sprite becomes the top of its reflection.
	float fade = smoothstep(0.15, 0.76, UV.y);
	COLOR = vec4(source.rgb * vec3(0.65, 0.77, 0.70), source.a * fade * 0.19) * COLOR;
}
