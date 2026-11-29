shader_type canvas_item;

uniform float intensity : hint_range(0.0, 1.0) = 0.0;
uniform float pulse_speed : hint_range(0.0, 20.0) = 2.2;
uniform float pulse_amount : hint_range(0.0, 0.5) = 0.28;
uniform vec3 color_blue : source_color = vec3(0.14, 0.56, 1.0);
uniform vec3 color_purple : source_color = vec3(0.64, 0.18, 0.96);
uniform float inner_radius : hint_range(0.1, 1.0) = 0.56;
uniform float outer_radius : hint_range(0.4, 1.5) = 1.04;


void fragment() {
	vec2 centered = UV - vec2(0.5);
	// Relación elíptica suave para cubrir esquinas sin invadir el centro
	vec2 scaled = vec2(centered.x * 1.12, centered.y * 1.24);
	float dist = length(scaled) * 1.42;

	float edge = smoothstep(inner_radius, outer_radius, dist);
	float wave = 0.5 + 0.5 * sin(TIME * pulse_speed);
	float pulse = mix(1.0 - pulse_amount, 1.0, wave);

	float grad_t = clamp(0.5 + 0.35 * sin(TIME * 0.9 + UV.x * 2.2 - UV.y * 1.8), 0.0, 1.0);
	vec3 tint = mix(color_blue, color_purple, grad_t);

	float alpha = edge * intensity * pulse * 0.85;
	COLOR = vec4(tint, clamp(alpha, 0.0, 0.9));
}
