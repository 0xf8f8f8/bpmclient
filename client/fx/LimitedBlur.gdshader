shader_type canvas_item;

uniform float blur_amount : hint_range(0.0, 10.0); 
uniform float mix_amount : hint_range(0.0, 1.0);
uniform vec4 color_over : source_color;
uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear;

void fragment() {
    vec3 screen = texture(SCREEN_TEXTURE, SCREEN_UV).rgb;
    COLOR.rgb = mix(screen, color_over.rgb, mix_amount * color_over.a);
    COLOR.a = 1.0;
}