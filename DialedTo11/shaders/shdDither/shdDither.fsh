//
// Reduces whatever is drawn to a few colours, with or without a dither pattern
// Turn it on with ditherSet() from scrDither, which sends the settings below
//
varying vec2 v_vTexcoord;
varying vec4 v_vColour;

#define MAX_COLOURS 16
uniform vec3 u_vPalette[MAX_COLOURS]; // darkest first
uniform float u_fPaletteSize;         // 0 = no palette, keep the game's own colours
uniform float u_fLevels;              // steps per colour channel when there's no palette
uniform float u_fDither;              // 1 = dither between steps, 0 = flat posterized steps

float Dither2x2(vec2 position) { //This is solely going to be a screen position thing for this dither shader
	int x = int(mod(position.x, 2.0)); //divide posX by two and take the integer of the remainder
	int y = int(mod(position.y, 2.0));
	int index = x + y * 2;
	
	if (index == 0) return 0.25;
	if (index == 1) return 0.75;
	if (index == 2) return 1.00;
	/*if (index == 3)*/ return 0.50;
}

// the bigger patterns are the 2x2 one repeated inside itself
float Dither4x4(vec2 position) {
	return Dither2x2(position) + (Dither2x2(position / 2.0) - 1.0) / 4.0;
}

float Dither8x8(vec2 position) {
	return Dither2x2(position) + (Dither4x4(position / 2.0) - 1.0) / 4.0;
}

void main()
{
	vec4 source = v_vColour * texture2D(gm_BaseTexture, v_vTexcoord);
	vec3 base = source.rgb;
	
	// how far towards the next step a colour must be to round up: halfway, or set by the dither pattern
	// swap in Dither2x2 or Dither4x4 for a coarser pattern
	float threshold = 0.45;
	if (u_fDither > 0.5) threshold = Dither8x8(floor(gl_FragCoord.xy));
	float rounding = 1.0 - threshold;
	
	// no palette: round each colour channel
	if (u_fPaletteSize < 2.0) {
		gl_FragColor = vec4(floor(base * u_fLevels + rounding) / u_fLevels, source.a);
		return;
	}
	
	// palette: round the brightness to one of its colours
	// (strong colours like red and blue are lifted a little so they don't vanish)
	float brightness = dot(base, vec3(0.299, 0.587, 0.114));
	brightness = mix(brightness, max(base.r, max(base.g, base.b)), 0.4);
	int chosen = int(floor(brightness * (u_fPaletteSize - 1.0) + rounding));
	
	for (int i = 0; i < MAX_COLOURS; i++) {
		if (i == chosen) gl_FragColor = vec4(u_vPalette[i], source.a);
	}
}
