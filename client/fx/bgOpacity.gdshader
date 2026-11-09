shader_type canvas_item;
uniform sampler2D target_texture;
uniform float weight: hint_range(0, 1);

void fragment() {
    // Opción A: usar UV normalizado corregido por el tamaño de la textura
    vec2 corrected_uv = UV;
    
    // Si target_texture tiene proporción distinta, calcular corrección
    // Ejemplo para mantener la textura destino sin estirar:
    vec2 tex_size = vec2(textureSize(target_texture, 0));
    float target_aspect = tex_size.x / tex_size.y;
    
    // Esto depende de la relación de aspecto de tu sprite
    // Puedes ajustar según necesites "contain" o "cover"
    
    vec4 color_a = texture(TEXTURE, UV);
    vec4 color_b = texture(target_texture, corrected_uv);
    
    COLOR = mix(color_a, color_b, weight);
}