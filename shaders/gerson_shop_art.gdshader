shader_type canvas_item;
render_mode unshaded;

uniform float gain = 1.0;
uniform float contrast = 1.0;
uniform float saturation = 1.0;
uniform float shadow_lift = 0.0;
uniform float idle_seconds = 0.0;

varying vec4 tint;

// Each landmark stores x, upper lid y and lower lid y in the original artwork.
const vec3 LEFT_EYE[7] = {
	vec3(484, 253, 253), vec3(500, 244, 254), vec3(513, 239, 256),
	vec3(529, 237, 257), vec3(541, 239, 256), vec3(553, 245, 255),
	vec3(560, 254, 254)
};
const vec3 RIGHT_EYE[7] = {
	vec3(625, 252, 252), vec3(635, 241, 252), vec3(647, 235, 253),
	vec3(661, 234, 253), vec3(677, 237, 251), vec3(688, 242, 249),
	vec3(693, 248, 248)
};

void vertex() {
	tint = COLOR;
}

float blink_at(float elapsed) {
	return smoothstep(0.0, 0.088, elapsed) * (1.0 - smoothstep(0.115, 0.26, elapsed));
}

float blink_lid(vec2 pixel, float amount, bool left_eye) {
	vec3 first = left_eye ? LEFT_EYE[0] : RIGHT_EYE[0];
	vec3 last = left_eye ? LEFT_EYE[6] : RIGHT_EYE[6];
	if (pixel.x <= first.x || pixel.x >= last.x) {
		return pixel.y;
	}
	vec2 lids = first.yz;
	for (int i = 1; i < 7; i++) {
		vec3 next = left_eye ? LEFT_EYE[i] : RIGHT_EYE[i];
		if (pixel.x <= next.x) {
			lids = mix(first.yz, next.yz, (pixel.x - first.x) / (next.x - first.x));
			break;
		}
		first = next;
	}
	float opening = lids.y - lids.x;
	float seam = lids.y - 0.10 * opening;
	vec2 closed = mix(lids, vec2(seam), amount * 0.98);
	if (pixel.y < closed.x) {
		float weight = smoothstep(lids.x - 15.0, closed.x, pixel.y);
		return pixel.y - (closed.x - lids.x) * weight;
	}
	if (pixel.y > closed.y) {
		float weight = 1.0 - smoothstep(closed.y, lids.y + 12.0, pixel.y);
		return pixel.y + (lids.y - closed.y) * weight;
	}
	return lids.x + opening * (pixel.y - closed.x) / max(closed.y - closed.x, 0.01);
}

vec2 gerson_idle_uv(vec2 uv, vec2 texel_size) {
	vec2 pixel = uv / texel_size - 0.5;
	// Fade to the original pose before the wrists so the hands stay on the counter.
	if (pixel.y >= 985.0) {
		return uv;
	}
	float cycle = TAU * idle_seconds / 8.0;
	float breath = 0.5 - 0.5 * cos(2.0 * cycle);
	float sway = sin(cycle);
	float stationary = 1.0 - smoothstep(500.0, 985.0, pixel.y);
	float breath_weight = stationary * mix(0.68, 1.0, smoothstep(350.0, 620.0, pixel.y));
	float head = 1.0 - smoothstep(435.0, 680.0, pixel.y);
	float shoulders = smoothstep(390.0, 565.0, pixel.y) * (1.0 - smoothstep(680.0, 985.0, pixel.y));
	float angle = 0.009 * sway * head;
	pixel += vec2(
		angle * (pixel.y - 575.0) - 2.6 * sway * head - 0.011 * (pixel.x - 597.0) * breath * shoulders,
		-angle * (pixel.x - 597.0) + 7.4 * breath * breath_weight
	);
	if (pixel.y >= 218.0 && pixel.y <= 274.0) {
		bool left_eye = pixel.x < 590.0;
		float lag = left_eye ? 0.0 : 0.009;
		float blink = max(blink_at(idle_seconds - 1.70 - lag), blink_at(idle_seconds - 5.26 - lag));
		if (blink > 0.0) {
			pixel.y = blink_lid(pixel, blink, left_eye);
		}
	}
	return (pixel + 0.5) * texel_size;
}

void fragment() {
	vec4 painted = COLOR;
	if (idle_seconds > 0.0) {
		painted = texture(TEXTURE, gerson_idle_uv(UV, TEXTURE_PIXEL_SIZE)) * tint;
	}
	float luminance = dot(painted.rgb, vec3(0.2126, 0.7152, 0.0722));
	vec3 graded = mix(vec3(luminance), painted.rgb, saturation) * gain;
	graded = (graded - 0.42) * contrast + 0.42;
	graded += shadow_lift * (1.0 - smoothstep(0.0, 0.55, luminance));
	COLOR = vec4(clamp(graded, 0.0, 1.0), painted.a);
}
