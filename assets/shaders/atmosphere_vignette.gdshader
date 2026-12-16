shader_type canvas_item;
// Subtle sci-fi atmospheric edge vignette (gl_compatibility & Android safe).

uniform float intensity : hint_range(0.0, 1.0) = 0.32;
uniform float softness : hint_range(0.1, 1.0) = 0.55;
uniform vec4 tint : source_color = vec4(0.02, 0.04, 0.08, 1.0);

void fragment() {
	vec2 centered = UV - vec2(0.5);
	float dist = length(centered) * 1.41421356;
	float vig = smoothstep(1.0 - softness, 1.0, dist) * intensity;
	COLOR = vec4(tint.rgb, vig);
}
