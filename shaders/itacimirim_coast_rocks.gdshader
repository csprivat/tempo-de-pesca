shader_type canvas_item;

// Hide only the distant left/central rock strip marked for removal.
// The original transparent coastline, right rocks and foreground stay intact.
void fragment() {
	vec2 p = UV / TEXTURE_PIXEL_SIZE;
	float strip = smoothstep(924.0, 928.0, p.x)
		* (1.0 - smoothstep(2268.0, 2272.0, p.x))
		* smoothstep(704.0, 708.0, p.y)
		* (1.0 - smoothstep(788.0, 792.0, p.y));
	COLOR.a *= 1.0 - strip;
}
