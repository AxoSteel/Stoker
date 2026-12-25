shader_type sky;
render_mode disable_fog;
uniform sampler2D clouds : repeat_enable, filter_linear_mipmap;

void sky() {
	vec3 d = EYEDIR;
	vec3 sun = normalize(vec3(0.39,0.22,-1.0));
	float alignment = max(dot(d,sun),0.);
	float h = max(0.,d.y);
	vec3 sky_color = mix(vec3(1.,.79,.52),vec3(.29,.40,.44), smoothstep(.0,.54,h));
	vec2 uv = d.xz / (h+.06)*.075 + vec2(TIME*.0008,0.);
	float n = texture(clouds,uv).r*.75+texture(clouds,uv*2.7).r*.25;
	float mass = smoothstep(.23,.75,n)*smoothstep(.0,.22,h);
	vec3 cloud = mix(vec3(.67,.64,.56),vec3(.17,.22,.23),mass);
	sky_color = mix(sky_color, cloud, smoothstep(.22,.62,n)*smoothstep(.01,.17,h));
	sky_color += vec3(.57,.34,.13)*pow(alignment,8.) + vec3(.78,.56,.27)*pow(alignment,160.);
	sky_color += vec3(1.,.9,.65)*(1.-smoothstep(.029,.032,distance(d,sun)));
	COLOR = mix(vec3(.64,.62,.51),sky_color,smoothstep(-.05,.05,d.y));
}
