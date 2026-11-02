shader_type canvas_item;

uniform sampler2D light_noise : repeat_enable, filter_linear;

// World-sized coordinates keep the light and suspended matter stable as the camera moves.
float hash21(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
    vec2 p = UV * vec2(3840.0, 540.0);
    float depth = UV.y;
    float fade = smoothstep(0.0, 0.035, depth) * (1.0 - smoothstep(0.68, 1.0, depth));

    // Diffuse daylight through clouds: irregular light falls from above.
    vec2 ray_uv = vec2(UV.x * 2.8 - TIME * 0.008, depth * 0.18 + TIME * 0.003);
    float broad = texture(light_noise, ray_uv).r;
    float detail = texture(light_noise, ray_uv * vec2(1.65, 1.4) + vec2(0.37, TIME * 0.004)).r;
    float beams = smoothstep(0.31, 0.75, broad * 0.72 + detail * 0.28);
    vec2 patch_uv = vec2(UV.x * 2.0 + TIME * 0.006, depth * 0.8 - TIME * 0.004);
    float patches = smoothstep(0.28, 0.78, texture(light_noise, patch_uv + vec2(0.21, 0.44)).r);
    float light = (0.02 + beams * 0.12 + patches * 0.05) * fade;

    vec2 drift = p + vec2(TIME * 2.0, -TIME * 0.8);
    vec2 cell = floor(drift / vec2(76.0, 54.0));
    vec2 local = fract(drift / vec2(76.0, 54.0));
    vec2 center = vec2(hash21(cell), hash21(cell + 19.7)) * 0.7 + 0.15;
    float fleck = (1.0 - smoothstep(0.015, 0.035, length(local - center))) * step(0.64, hash21(cell + 4.2));
    float particles = fleck * fade * 0.13;

    COLOR = vec4(vec3(0.91, 0.96, 0.78), light + particles);
}
