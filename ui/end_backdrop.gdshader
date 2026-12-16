shader_type canvas_item;
render_mode unshaded;

uniform bool victory = false;
uniform sampler2D frozen_view : hint_screen_texture, filter_linear_mipmap, repeat_disable;

void fragment() {
	// Conserva las siluetas de la última vista en tonos de tinta y terracota.
	vec3 scene = textureLod(frozen_view, SCREEN_UV, 2.2).rgb;
	float value = dot(scene, vec3(0.299, 0.587, 0.114));
	vec2 p = UV * 2.0 - 1.0;
	float vignette = 1.0 - smoothstep(0.35, 1.35, length(p));
	float grain = fract(52.982 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711, 0.00584))));
	vec3 paper = vec3(0.09, 0.035, 0.04) + vec3(0.48, 0.17, 0.10) * value;
	paper += vec3(0.09, 0.01, 0.0) * (1.0 - smoothstep(0.0, 0.95, length(p)));
	if (victory) {
		vec2 origin = p + vec2(0.0, 0.32);
		float rays = pow(abs(sin(atan(origin.y, origin.x) * 24.0)), 5.0);
		paper = vec3(0.014, 0.08, 0.11) + vec3(0.055, 0.21, 0.18) * value;
		paper += vec3(0.21, 0.17, 0.045) * (1.0 + 0.26 * rays) * exp(-3.0 * length(origin));
	}
	COLOR = vec4(paper * mix(0.24, 1.0, vignette) + (grain - 0.5) * 0.04, 1.0);
}
