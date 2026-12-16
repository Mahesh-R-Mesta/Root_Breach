shader_type canvas_item;
// Briefly paints a sprite white on damage. Drive `flash` from 0..1.
uniform float flash : hint_range(0.0, 1.0) = 0.0;
uniform vec3 flash_color : source_color = vec3(1.0);

void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	c.rgb = mix(c.rgb, flash_color, flash * c.a);
	COLOR = c;
}
