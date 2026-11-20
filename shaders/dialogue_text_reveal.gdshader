shader_type canvas_item;
render_mode unshaded;

uniform sampler2D text_buffer : hint_screen_texture, repeat_disable, filter_linear;
uniform float blur_radius = 0.0;

void fragment() {
	vec2 step_uv = SCREEN_PIXEL_SIZE * blur_radius;
	vec4 glyphs = texture(text_buffer, SCREEN_UV) * 0.25;
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			if (x != 0 || y != 0) {
				float weight = (x == 0 || y == 0) ? 0.125 : 0.0625;
				glyphs += texture(text_buffer, SCREEN_UV + vec2(float(x), float(y)) * step_uv) * weight;
			}
		}
	}
	if (glyphs.a > 0.0001) {
		glyphs.rgb /= glyphs.a;
	}
	COLOR *= glyphs;
}
