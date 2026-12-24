shader_type canvas_item;
// "Lacquered" pickups: a cream sticker outline so they read on any ground,
// a bevel (light top-left rim, darker bottom-right rim) and a glossy shine
// band that sweeps across each item every couple of seconds.
uniform vec4 rim_col : source_color = vec4(1.0, 0.97, 0.86, 1.0);
uniform float rim_px = 6.0;
uniform float bevel_px = 4.0;
uniform float sweep_every = 2.4;
uniform float pad = 0.12;   // the quad is drawn this much bigger on each side
varying flat float phase;

void vertex() {
	// one phase per item: taken from the item's own x position
	vec2 c = VERTEX - (UV - 0.5) * vec2(52.0);
	phase = fract(c.x * 0.0137 + c.y * 0.0003);
}

// 1 inside the picture, 0 outside (the quad is bigger than the texture)
float inb(vec2 uv) {
	vec2 k = step(vec2(0.0), uv) * step(uv, vec2(1.0));
	return k.x * k.y;
}

void fragment() {
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec2 uv = (UV - 0.5) * (1.0 + 2.0 * pad) + 0.5;
	vec4 c = vec4(texture(TEXTURE, uv).rgb, (texture(TEXTURE, uv).a * inb(uv))) * COLOR;
	// sticker outline
	float around = 0.0;
	for (int i = 0; i < 8; i++) {
		float a = float(i) * 0.785398;
		around = max(around, (texture(TEXTURE, uv + vec2(cos(a), sin(a)) * px * rim_px).a * inb(uv + vec2(cos(a), sin(a)) * px * rim_px)));
	}
	around = smoothstep(0.15, 0.55, around);
	vec4 outl = vec4(rim_col.rgb, rim_col.a * around * COLOR.a);
	// bevel
	float tl = (texture(TEXTURE, uv - px * bevel_px).a * inb(uv - px * bevel_px));
	float br = (texture(TEXTURE, uv + px * bevel_px).a * inb(uv + px * bevel_px));
	vec3 col = c.rgb;
	col = mix(col, vec3(1.0), (1.0 - tl) * 0.45 * c.a);
	col *= 1.0 - (1.0 - br) * 0.28;
	// gloss sweep
	float tt = fract(TIME / sweep_every + phase);
	float s = tt / 0.28 * 1.7 - 0.35;
	float d = (uv.x + uv.y) * 0.5;
	float band = (1.0 - smoothstep(0.0, 0.07, abs(d - s))) * step(tt, 0.28);
	col = mix(col, vec3(1.0), band * 0.75);
	// soft fixed highlight (lacquer)
	float hl = 1.0 - smoothstep(0.0, 0.22, length(uv - vec2(0.33, 0.27)));
	col = mix(col, vec3(1.0), hl * 0.22);
	vec4 body = vec4(col, c.a);
	COLOR = mix(outl, body, c.a);
}
