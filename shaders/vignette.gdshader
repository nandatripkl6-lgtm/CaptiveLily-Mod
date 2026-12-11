shader_type canvas_item;

uniform float alpha = 0.2;          // 整体透明度
uniform float inner_radius = 0.8;   // vignette 内圈半径
uniform float outer_radius = 1.2;   // vignette 外圈半径

// 新增：红色强度，0=全黑边，1=红边，0.5=黑和红之间
uniform float red_intensity : hint_range(0.0, 1.0) = 0.0;

void fragment() {
    // 计算当前像素到中心的半径
    float x = abs(UV.r - 0.5) * 2.0;
    float y = abs(UV.g - 0.5) * 2.0;
    float r = sqrt(x * x + y * y);

    // 原来的 vignette 强度 q
    float denom = max(1.0 - inner_radius, 1e-6);
    float q = 1.0 - (1.0 - (r / max(outer_radius, 1e-6))) / denom;
    q = clamp(q, 0.0, 1.0);

    // 外圈边缘强度（rim = 0~1）
    float r_norm = r / max(outer_radius, 1e-6);
    float rim = smoothstep(0.85, 1.0, r_norm);

    // 颜色：根据 red_intensity 混合黑色和红色
    vec3 red_tint = vec3(1.0, 0.1, 0.1);
    vec3 col = mix(vec3(0.0), red_tint, rim * red_intensity);

    // 输出颜色，透明度由 q * alpha 控制
    COLOR = vec4(col, q * alpha);
}
