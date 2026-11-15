shader_type canvas_item;

// Geometry displacement only: UVs and alpha are preserved.
// Leaf bottom is its attachment at local y=0. The tree backing is never deformed.
uniform float leaf_height = 500.0;
uniform vec2 wind_offset = vec2(0.0);

void vertex() {
	float tip_weight = clamp(-VERTEX.y / max(leaf_height, 1.0), 0.0, 1.0);
	VERTEX += wind_offset * tip_weight;
}
