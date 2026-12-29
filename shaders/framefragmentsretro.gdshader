shader_type canvas_item;

uniform float color_depth : hint_range(4.0, 32.0) = 12.0; // Lower = crunchier retro colors
uniform float dither_strength : hint_range(0.0, 1.0) = 0.6;

// Classic 4x4 PS1 Bayer dithering matrix
const float bayer[16] = float[16](
	0.0,  8.0,  2.0, 10.0,
	12.0, 4.0, 14.0, 6.0,
	3.0, 11.0,  1.0, 9.0,
	15.0, 7.0, 13.0, 5.0
);

void fragment() {
	vec4 col = texture(TEXTURE, UV);
	
	// Keep the transparent background invisible
	if (col.a < 0.01) {
		discard;
	}
	
	// Align the dither pattern to the exact chunky pixel grid
	ivec2 pos = ivec2(UV / TEXTURE_PIXEL_SIZE) % 4;
	float dither = (bayer[pos.y * 4 + pos.x] / 16.0) - 0.5;
	
	// Apply retro dithering and crush the color depth
	col.rgb += (dither / color_depth) * dither_strength;
	col.rgb = floor(col.rgb * color_depth + 0.5) / color_depth;
	
	COLOR = col;
}