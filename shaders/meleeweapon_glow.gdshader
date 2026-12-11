shader_type canvas_item;

uniform vec4 override_color : source_color = vec4(1.0, 1.0, 1.0, 1.0); // 替代颜色（白色）
uniform float alpha_threshold_min = 0.05; // 排除完全透明
uniform float alpha_threshold_max = 0.95; // 排除完全不透明

void fragment() {
    vec4 tex = texture(TEXTURE, UV);

    // 判断是否是“半透明区域”
    bool is_half_alpha = tex.a > alpha_threshold_min && tex.a < alpha_threshold_max;

    if (is_half_alpha) {
        COLOR = override_color;  // 直接覆盖为不透明颜色
    } else {
        COLOR = tex;  // 其他部分照常显示
    }
}