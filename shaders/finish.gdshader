shader_type canvas_item;
render_mode unshaded, blend_mul;
uniform float damage = 0.0;
void fragment() {
	vec2 p = UV - 0.5;
	float v = smoothstep(.055,.54,dot(p,p));
	float grain = fract(52.982 * fract(dot(FRAGCOORD.xy+floor(TIME*9.),vec2(.06711056,.00583715))));
	vec3 c = vec3(1.0-v*.49-grain*.056);
	COLOR=vec4(c * mix(vec3(1.),vec3(.95,.12,.08),damage*(v+.2)),1.);
}
