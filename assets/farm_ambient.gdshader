shader_type canvas_item;

uniform float foliage_amount : hint_range(0.0, 0.006) = 0.00145;
uniform float water_amount : hint_range(0.0, 0.006) = 0.0011;
uniform float highlight_amount : hint_range(0.0, 0.2) = 0.045;

void fragment() {
	vec2 uv = UV;
	vec4 source = texture(TEXTURE, uv);

	// Определяем листву по преобладанию зелёного канала, не затрагивая древесину и камень.
	float green_delta = max(source.g - max(source.r, source.b), 0.0);
	float foliage = smoothstep(0.035, 0.19, green_delta) * smoothstep(0.16, 0.48, source.g);

	// Вода определяется по синему каналу: здесь движение должно быть быстрее и слабее.
	float blue_delta = max(source.b - max(source.r, source.g), 0.0);
	float water = smoothstep(0.025, 0.16, blue_delta) * smoothstep(0.12, 0.42, source.b);

	float wind_phase = TIME * 1.55 + UV.y * 38.0 + UV.x * 11.0;
	float wind = sin(wind_phase) + 0.22 * sin(wind_phase * 1.73);
	vec2 animated_uv = uv;
	animated_uv.x += wind * foliage_amount * foliage;
	animated_uv.y += cos(TIME * 1.1 + UV.x * 24.0) * foliage_amount * 0.22 * foliage;
	animated_uv.x += sin(TIME * 2.35 + UV.y * 84.0) * water_amount * water;

	vec4 animated = texture(TEXTURE, animated_uv);
	float leaf_breath = 1.0 + highlight_amount * 0.12 * foliage * sin(TIME * 2.0 + UV.y * 42.0);
	animated.rgb *= leaf_breath;
	animated.rgb += vec3(0.025, 0.052, 0.075) * water * (0.45 + 0.55 * sin(TIME * 3.1 + UV.y * 92.0));
	COLOR = animated * COLOR;
}
