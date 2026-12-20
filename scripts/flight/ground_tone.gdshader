shader_type canvas_item;
// Map / ground tone: slightly less saturated and darker so gameplay pops.
uniform float saturation = 0.9;
uniform float value = 0.95;

void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	float g = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	c.rgb = mix(vec3(g), c.rgb, saturation) * value;
	COLOR = c;
}
