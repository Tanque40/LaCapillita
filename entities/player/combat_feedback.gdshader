shader_type canvas_item;
uniform float flash = 0.0;
uniform float injury = 0.0;

void fragment() {
	vec2 uv = floor(UV * vec2(320.0, 180.0)) / vec2(320.0, 180.0);
	vec2 edge = abs(uv - 0.5) * 2.0;
	float grain = fract(sin(dot(uv, vec2(86.2, 78.7))) * 783.89);
	float border = smoothstep(0.55, 1.1, length(pow(edge, vec2(2.0))) + 0.08 * grain);
	float hurt = border * injury * 0.85;
	vec2 delta = (uv - vec2(0.62, 1.13)) * vec2(1.77, 1.0);
	float glare = 0.34 * flash * (1.0 - smoothstep(0.05, 0.69, length(delta)));
	vec3 light = mix(vec3(1.0, 0.39, 0.06), vec3(1.0, 0.93, 0.59), glare);
	COLOR = vec4(mix(vec3(0.46, 0.012, 0.083), light, glare / max(glare + hurt, 0.001)), max(glare, hurt));
}
