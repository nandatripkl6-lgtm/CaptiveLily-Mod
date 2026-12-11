shader_type canvas_item;
render_mode unshaded;

// ===== 屏幕纹理 =====
uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;

// ===== Radial Blur（径向模糊） =====
uniform vec2  blur_center = vec2(0.5, 0.5);               // 模糊/特效中心（UV）
uniform float blur_power  : hint_range(0.0, 1.0) = 0.01;  // 0.005~0.02 常用
uniform int   sampling_count : hint_range(1, 64) = 6;     // 6~10 性能/质量折中

// ===== Chromatic Aberration（仅色差，无位移） =====
uniform float aberration_px  : hint_range(0.0, 10.0, 0.01) = 2.0; // 以“像素”为单位
uniform float aberration_mix : hint_range(0.0, 1.0, 0.001) = 1.0;

// 在一圈区域内出现色差；想全屏可设 width=0, radius=1, feather=1
uniform float radius  : hint_range(0.0, 1.0, 0.001) = 0.25;
uniform float width   : hint_range(0.0, 0.5, 0.0001) = 0.04;
uniform float feather : hint_range(0.0, 1.0, 0.001) = 0.135;

// ===== Vignette（暗角） =====
uniform float vignette_strength : hint_range(0.0, 1.0, 0.001) = 0.6; // 暗化强度
uniform float vignette_radius   : hint_range(0.0, 1.0, 0.001) = 0.55; // 开始变暗的半径
uniform float vignette_softness : hint_range(0.0, 1.0, 0.001) = 0.25; // 过渡宽度

// ===== Flash（中心闪光） =====
uniform float flash_intensity : hint_range(0.0, 3.0, 0.001) = 0.4;   // 加到颜色上的强度
uniform float flash_radius    : hint_range(0.0, 1.0, 0.001) = 0.35;  // 闪光半径
uniform float flash_softness  : hint_range(0.0, 1.0, 0.001) = 0.25;  // 边缘柔化

// ---- 径向模糊采样 ----
vec3 sample_radial_blur(vec2 uv) {
    vec2 direction = uv - blur_center;
    vec3 acc = vec3(0.0);
    float invN = 1.0 / float(sampling_count);
    for (int i = 0; i < sampling_count; i++) {
        vec2 suv = uv - blur_power * direction * float(i);
        acc += texture(SCREEN_TEXTURE, suv).rgb * invN;
    }
    return acc;
}

void fragment() {
    vec2 st = SCREEN_UV;

    // --- 为保持“环形”在宽高比下仍为圆 ---
    float aspect_ratio = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
    vec2 scaled_st     = (st - vec2(0.0, 0.5)) / vec2(1.0, aspect_ratio) + vec2(0.0, 0.5);
    vec2 scaled_center = (blur_center - vec2(0.0, 0.5)) / vec2(1.0, aspect_ratio) + vec2(0.0, 0.5);
    vec2 dist_center   = scaled_st - scaled_center;
    float dist         = length(dist_center);

    // --- 色差环形掩码（只控制色差，不影响暗角/闪光） ---
    float ring_mask = 1.0;
    if (width > 0.0) {
        ring_mask =
            (1.0 - smoothstep(radius - feather, radius, dist)) *
             smoothstep(radius - width - feather, radius - width, dist);
    } else {
        // 近似全屏：半径外逐渐衰减
        ring_mask = 1.0 - smoothstep(radius - feather, radius, dist);
    }

    // --- 色差方向（中心防NaN） ---
    vec2 dir = normalize(dist_center);
    if (!all(greaterThan(abs(dist_center), vec2(1e-6)))) {
        dir = vec2(1.0, 0.0);
    }
    vec2 ab_off = dir * aberration_px * SCREEN_PIXEL_SIZE * aberration_mix * ring_mask;

    // --- 对 R/G/B 分别做“（带偏移）径向模糊采样” ---
    vec3 col_r = sample_radial_blur(st + ab_off);
    vec3 col_g = sample_radial_blur(st);
    vec3 col_b = sample_radial_blur(st - ab_off);
    vec3 col   = vec3(col_r.r, col_g.g, col_b.b);

    // --- Vignette 暗角（从 vignette_radius 开始暗，softness 控制过渡宽度） ---
    float vig_t = smoothstep(vignette_radius, vignette_radius + vignette_softness, dist);
    float vig   = vig_t * vignette_strength;
    col *= (1.0 - vig);

    // --- 中央 Flash 闪光（中心亮，向外衰减） ---
    float flash_t = 1.0 - smoothstep(max(0.0, flash_radius - flash_softness), flash_radius, dist);
    float flash   = flash_t * flash_intensity;
    col += flash;

    COLOR = vec4(clamp(col, 0.0, 999.0), 1.0);
}
