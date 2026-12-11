shader_type canvas_item;

uniform float strength = 0.02; // 纵向模糊强度（UV单位）
uniform float percent : hint_range(0.0, 1.0) = 0.0; // 闪白强度

void fragment() {

    // ====== 纵向 blur ======
    vec4 sum = vec4(0.0);

    sum += texture(TEXTURE, UV + vec2(0.0, -4.0 * strength));
    sum += texture(TEXTURE, UV + vec2(0.0, -3.0 * strength));
    sum += texture(TEXTURE, UV + vec2(0.0, -2.0 * strength));
    sum += texture(TEXTURE, UV + vec2(0.0, -1.0 * strength));
    sum += texture(TEXTURE, UV);
    sum += texture(TEXTURE, UV + vec2(0.0,  1.0 * strength));
    sum += texture(TEXTURE, UV + vec2(0.0,  2.0 * strength));
    sum += texture(TEXTURE, UV + vec2(0.0,  3.0 * strength));
    sum += texture(TEXTURE, UV + vec2(0.0,  4.0 * strength));

    vec4 blurred = sum / 9.0;

    // ====== 闪白 ======
    vec4 white_color = vec4(1.0, 1.0, 1.0, blurred.a);
    COLOR = mix(blurred, white_color, percent);
}