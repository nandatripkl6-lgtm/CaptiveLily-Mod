shader_type canvas_item;

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;

uniform float grayscale_amount : hint_range(0.0, 1.0) = 0.0;
uniform float blur_strength : hint_range(0.0, 10.0) = 0.0;
uniform float flash_strength : hint_range(0.0, 1.0) = 0.0;

void fragment() {
    vec2 uv = SCREEN_UV;
    vec2 px = SCREEN_PIXEL_SIZE * blur_strength;

    vec4 color = vec4(0.0);

    // 简单 9 点模糊
    color += texture(SCREEN_TEXTURE, uv + vec2(-px.x, -px.y));
    color += texture(SCREEN_TEXTURE, uv + vec2( 0.0,  -px.y));
    color += texture(SCREEN_TEXTURE, uv + vec2( px.x, -px.y));

    color += texture(SCREEN_TEXTURE, uv + vec2(-px.x,  0.0));
    color += texture(SCREEN_TEXTURE, uv);
    color += texture(SCREEN_TEXTURE, uv + vec2( px.x,  0.0));

    color += texture(SCREEN_TEXTURE, uv + vec2(-px.x,  px.y));
    color += texture(SCREEN_TEXTURE, uv + vec2( 0.0,   px.y));
    color += texture(SCREEN_TEXTURE, uv + vec2( px.x,  px.y));

    color /= 9.0;

    // 黑白
    float gray = dot(color.rgb, vec3(0.299, 0.587, 0.114));
    color.rgb = mix(color.rgb, vec3(gray), grayscale_amount);

    // 白闪
    float flash_alpha = flash_strength * 0.5;
	color.rgb = mix(color.rgb, vec3(1.0), flash_alpha);

    COLOR = color;
}