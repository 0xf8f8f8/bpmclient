shader_type canvas_item;
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;
uniform float blur_radius : hint_range(0.0, 48.0) = 20.0;
uniform int quality : hint_range(4, 32) = 14;
uniform int direction : hint_range(0, 1) = 0;
uniform float gradient_start : hint_range(0.0, 1.0) = 0.0;
uniform float gradient_end : hint_range(0.0, 1.0) = 0.6;
uniform bool invert_gradient = true; 
uniform vec4 tint_color : source_color = vec4(1.0, 1.0, 1.0, 0.12);
uniform float tint_gradient_boost : hint_range(0.0, 1.0) = 0.25; 
float dither(vec2 uv) {
    return (fract(sin(dot(uv, vec2(12.9898, 7.233))) * 43758.5453) - 0.5) * (1.0 / 255.0);
}
void fragment() {
    float gradient_pos = (direction == 0) ? UV.y : UV.x;
    float t = smoothstep(gradient_start, gradient_end, gradient_pos);
    if (invert_gradient) {
        t = 1.0 - t;
    }
    float radius = t * blur_radius;
    vec2 pixel_size = SCREEN_PIXEL_SIZE;

    vec4 color = texture(screen_texture, SCREEN_UV);
    float total_weight = 1.0;
    for (int i = 0; i < quality; i++) {
        float angle = (float(i) / float(quality)) * TAU + dither(UV) * TAU;
        vec2 dir = vec2(cos(angle), sin(angle));
        vec2 offset_full = dir * radius * pixel_size;
        vec2 offset_half = dir * radius * 0.5 * pixel_size;
        color += texture(screen_texture, SCREEN_UV + offset_full);
        color += texture(screen_texture, SCREEN_UV + offset_half);
        total_weight += 2.0;
    }
    color /= total_weight;
    float tint_amount = tint_color.a + t * tint_gradient_boost;
    color.rgb = mix(color.rgb, tint_color.rgb, clamp(tint_amount, 0.0, 1.0));
    COLOR = color;
}
