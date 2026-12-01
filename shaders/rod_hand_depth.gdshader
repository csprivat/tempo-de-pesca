shader_type canvas_item;

uniform float grip_u;
uniform bool in_front;

void fragment() {
	// Both layers use the full texture so filtering stays continuous at the grip.
	if ((UV.x >= grip_u) != in_front) {
		discard;
	}
}
