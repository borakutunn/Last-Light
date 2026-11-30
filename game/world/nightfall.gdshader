shader_type sky;

float hash21(vec2 cell) {
	return fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
}

void sky() {
	float lift = max(EYEDIR.y, 0.0);
	vec3 horizon = vec3(0.31, 0.39, 0.44);
	vec3 zenith = vec3(0.056, 0.10, 0.18);
	vec3 sky_color = mix(horizon, zenith, smoothstep(0.0, 0.53, pow(lift, 0.8)));
	vec3 drift = normalize(vec3(-0.45, 0.02, -1.0));
	float afterglow = pow(max(dot(EYEDIR, drift), 0.0), 3.0) * exp(-lift * 12.0);
	sky_color += afterglow * vec3(0.11, 0.075, 0.066);
	float cloud_phase = EYEDIR.x * 9.0 + EYEDIR.z * 5.0;
	float cloud = sin(lift * 68.0 + sin(cloud_phase) * 0.9) * sin(cloud_phase + lift * 14.0);
	float veil = smoothstep(0.52, 0.87, cloud) * smoothstep(0.02, 0.1, lift) * (1.0 - smoothstep(0.12, 0.34, lift));
	sky_color += vec3(0.042, 0.052, 0.060) * veil;

	if (!AT_CUBEMAP_PASS) {
		vec2 coord = SKY_COORDS * vec2(570.0, 285.0);
		vec2 cell = floor(coord);
		float seed = hash21(cell);
		vec2 offset = vec2(hash21(cell + vec2(11.0, 0.0)), hash21(cell + vec2(0.0, 7.0)));
		float star = 1.0 - smoothstep(0.02, 0.14, length(fract(coord) - mix(vec2(0.18), vec2(0.82), offset)));
		sky_color += step(0.984, seed) * star * smoothstep(0.055, 0.28, lift) * vec3(0.48, 0.58, 0.66);
	}
	COLOR = sky_color;
}
