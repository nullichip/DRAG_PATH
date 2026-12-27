shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_back, unshaded;
// Colors
uniform vec4 core_color : source_color = vec4(0.18, 0.15, 0.22, 1.0); // Dark greyish-purple
uniform vec4 dirt_color : source_color = vec4(0.08, 0.06, 0.10, 1.0); // Darker murky inclusions
uniform vec4 edge_color : source_color = vec4(0.75, 0.70, 0.85, 1.0); // Pale clear-ish edge tint

// Controls
uniform sampler2D dirt_noise; // Assign a NoiseTexture2D here
uniform float dirt_amount : hint_range(0.0, 1.0) = 0.65;
uniform float core_alpha : hint_range(0.0, 1.0) = 0.75;      // Lower = more transparent middle
uniform float core_solidness : hint_range(0.0, 0.95) = 0.5; // Higher = wider core before edge fade
uniform float edge_clarity : hint_range(0.0, 1.0) = 0.35;   // Lower = clearer edges
uniform float edge_sharpness : hint_range(1.0, 8.0) = 2.5;
uniform float facet_contrast : hint_range(0.0, 1.0) = 0.4;

void fragment() {
	// 1. Force sharp, distinct triangle facets
	vec3 flat_normal = normalize(cross(dFdy(VERTEX), dFdx(VERTEX)));
	NORMAL = flat_normal;

	// 2. Fresnel: 0.0 in the center, 1.0 on the angled edges/spikes
	float fresnel = pow(1.0 - clamp(abs(dot(flat_normal, VIEW)), 0.0, 1.0), edge_sharpness);

	// 3. "Dirty" smoky texture inside the crystal
	float noise_val = texture(dirt_noise, UV * 2.0).r;
	vec3 dirty_core = mix(core_color.rgb, dirt_color.rgb, noise_val * dirt_amount);

	// 4. Blend dirty center into lighter, clearer edges
	vec3 final_color = mix(dirty_core, edge_color.rgb, fresnel * 0.75);

	// 5. Extra contrast so every emerging triangle pops
	float facet_shade = dot(flat_normal, normalize(vec3(0.4, 0.8, 0.6))) * 0.5 + 0.5;
	ALBEDO = final_color * mix(1.0, facet_shade * 1.4, facet_contrast);

	// 6. Control transparency separately for the core and the edges
	float edge_mask = smoothstep(core_solidness, 1.0, fresnel);
	ALPHA = mix(core_alpha, edge_clarity, edge_mask);
	ROUGHNESS = mix(0.65, 0.15, fresnel); // Dusty inside, glassy on the edges
	SPECULAR = 0.35;
}