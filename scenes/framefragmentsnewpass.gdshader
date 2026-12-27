shader_type spatial;
render_mode cull_front, unshaded;

uniform vec4 outline_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float outline_width : hint_range(0.0, 0.1) = 0.025;
uniform float warp_strength : hint_range(0.0, 0.15) = 0.03; // How far the lines jump
uniform float fps : hint_range(1.0, 24.0) = 10.0;           // Lower = choppier Spider-Verse vibe
uniform float glitch_chance : hint_range(0.0, 1.0) = 0.25;  // How often big spikes happen

// Simple pseudo-random generator
float hash(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

void vertex() {
	// Step time so it animates on "twos/threes" like a comic book
	float stepped_time = floor(TIME * fps);
	
	// Random value per vertex that changes every stepped frame
	float rand_val = hash(floor(VERTEX * 10.0) + stepped_time);
	float rand_dir = hash(floor(VERTEX * 15.0) - stepped_time) * 2.0 - 1.0;
	
	// Base outline thickness + subtle hand-drawn "boil"
	float thickness = outline_width + (rand_val * warp_strength * 0.4);
	
	// Occasional bigger glitch warp on random vertices
	if (rand_val > (1.0 - glitch_chance)) {
		thickness += warp_strength * 2.0;
		VERTEX.x += rand_dir * warp_strength;
	}
	
	// Push vertices outward along their normals (same as "Grow")
	VERTEX += NORMAL * thickness;
}

void fragment() {
	ALBEDO = outline_color.rgb;
}