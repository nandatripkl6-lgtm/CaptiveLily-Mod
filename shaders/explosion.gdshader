shader_type canvas_item;
render_mode unshaded;
// 可控参数
uniform float strength: hint_range(0.0, 0.1, 0.001) = 0.08;
uniform float radius: hint_range(0.0, 1.0, 0.001) = 0.25;
uniform float aberration: hint_range(0.0, 1.0, 0.001) = 0.425;
uniform float width: hint_range(0.0, 0.1, 0.0001) = 0.04;
uniform float feather: hint_range(0.0, 1.0, 0.001) = 0.135;

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;

// 自动计算节点中心的屏幕坐标（SCREEN_UV）
varying vec2 center_uv;

void vertex() {
	// 本地坐标中心是 (0.5, 0.5) → 注意这里单位是相对于纹理/区域中心
	center_uv = (SCREEN_MATRIX * CANVAS_MATRIX * MODEL_MATRIX * vec4(0.5, 0.5, 0.0, 1.0)).xy;
	center_uv = (center_uv + 1.0) / 2.0;
}

void fragment() {
	vec2 st = SCREEN_UV;

	// 为了让圆形保持比例
	float aspect_ratio = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 scaled_st = (st - vec2(0.0, 0.5)) / vec2(1.0, aspect_ratio) + vec2(0.0, 0.5);
	vec2 scaled_center = (center_uv - vec2(0.0, 0.5)) / vec2(1.0, aspect_ratio) + vec2(0.0, 0.5);
	vec2 dist_center = scaled_st - scaled_center;

	// 波纹 mask
	float mask =
		(1.0 - smoothstep(radius - feather, radius, length(dist_center))) *
		smoothstep(radius - width - feather, radius - width, length(dist_center));

	vec2 offset = normalize(dist_center) * strength * mask;
	vec2 biased_st = scaled_st - offset;
	vec2 abber_vec = offset * aberration * mask;

	vec2 final_st = st * (1.0 - mask) + biased_st * mask;

	// 色差采样
	vec4 red = texture(SCREEN_TEXTURE, final_st + abber_vec);
	vec4 blue = texture(SCREEN_TEXTURE, final_st - abber_vec);
	vec4 ori = texture(SCREEN_TEXTURE, final_st);

	COLOR = vec4(red.r, ori.g, blue.b, 1.0);
}