shader_type canvas_item;

uniform vec3 top_color : source_color = vec3(1.0, 0.718, 0.302);
uniform vec3 bottom_color : source_color = vec3(0.961, 0.620, 0.176);


void fragment() {
	vec4 tex = COLOR;
	float luma = dot(tex.rgb, vec3(0.299, 0.587, 0.114));
	// Aplica el degradado solo en los píxeles brillantes del texto, respetando el contorno
	vec3 grad = mix(top_color, bottom_color, clamp(UV.y, 0.0, 1.0));
	float mask = smoothstep(0.45, 0.75, luma);
	vec3 final_rgb = mix(tex.rgb, tex.rgb * grad, mask);
	COLOR = vec4(final_rgb, tex.a);
}
