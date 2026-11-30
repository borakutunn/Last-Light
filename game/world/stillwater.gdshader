shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec2 basin_center;
uniform vec2 basin_size;

varying vec2 lake_position;

void vertex() {
	lake_position = VERTEX.xz;
}

void fragment() {
	vec2 basin = (lake_position - basin_center) / basin_size;
	float shallows = smoothstep(0.45, 1.09, length(basin));
	float bands = sin(lake_position.y * 3.7 + sin(lake_position.x * 0.52) * 1.5 - TIME * 0.72);
	float ripples = pow(max(bands, 0.0), 12.0) * (0.5 + 0.5 * sin(lake_position.x * 1.9 + TIME * 0.38));
	ALBEDO = mix(vec3(0.09, 0.19, 0.23), vec3(0.17, 0.30, 0.30), shallows);
	ALBEDO += vec3(0.06, 0.10, 0.11) * ripples;
	ROUGHNESS = 0.33 + ripples * 0.11;
	SPECULAR = 0.63;
}
