// Posterize / dither / palette effect (shdDither), usable from any object:
//
//     ditherSet();                                          // the default look, set below
//     ditherSet(global.palettes.monitorGlow, 1, true);      // or choose your own
//     draw_self();                                          // sprites, text, shapes, surfaces...
//     shader_reset();
//
// To cover the whole screen instead, put an oScreenShader in the room.
// Don't do both in one room, or the object gets the effect twice.

// PALETTES: paste hex codes from lospec.com with a # in front, 2 to 16 colours, any order.
// Keep one colour per line: GameMaker reads "[#" as something else and won't compile.
global.palettes = {
	// https://lospec.com/palette-list/1bit-monitor-glow
	monitorGlow: [
		#222323,
		#f0f6f0,
	],
	// empty = no palette, keeps the game's own colours
	fullColour: [],
};

/// @desc Turns the effect on for everything drawn until shader_reset().
/// _palette   one of global.palettes, or any array of colours
/// _levels    posterize steps per colour channel, 1 or more: fewer = harsher (a palette sets its own)
/// _ditherOn  true = dither between the steps, false = flat posterized colour
function ditherSet(_palette = global.palettes.fullColour, _levels = 3, _ditherOn = false) {
	static uLevels      = shader_get_uniform(shdDither, "u_fLevels");
	static uDither      = shader_get_uniform(shdDither, "u_fDither");
	static uPalette     = shader_get_uniform(shdDither, "u_vPalette");
	static uPaletteSize = shader_get_uniform(shdDither, "u_fPaletteSize");

	var _count = min(array_length(_palette), 16);

	shader_set(shdDither);
	shader_set_uniform_f(uLevels, _levels);
	shader_set_uniform_f(uDither, _ditherOn);
	shader_set_uniform_f(uPaletteSize, _count);
	if (_count > 0) shader_set_uniform_f_array(uPalette, __paletteToShader(_palette, _count));
}

/// @desc Sorts a palette darkest to lightest and turns it into the 0-1 numbers the shader needs.
function __paletteToShader(_palette, _count) {
	var _sorted = [];
	array_copy(_sorted, 0, _palette, 0, _count);
	array_sort(_sorted, function(_a, _b) {
		var _brightA = colour_get_red(_a) * 0.299 + colour_get_green(_a) * 0.587 + colour_get_blue(_a) * 0.114;
		var _brightB = colour_get_red(_b) * 0.299 + colour_get_green(_b) * 0.587 + colour_get_blue(_b) * 0.114;
		return sign(_brightA - _brightB);
	});

	var _rgb = array_create(16 * 3, 0);
	for (var i = 0; i < _count; i++) {
		_rgb[i * 3]     = colour_get_red(_sorted[i]) / 255;
		_rgb[i * 3 + 1] = colour_get_green(_sorted[i]) / 255;
		_rgb[i * 3 + 2] = colour_get_blue(_sorted[i]) / 255;
	}
	return _rgb;
}

/// @desc Returns a surface of this size, reusing the given one when it still fits.
function surfaceEnsure(_surface, _w, _h) {
	if (surface_exists(_surface)) {
		if (surface_get_width(_surface) == _w && surface_get_height(_surface) == _h) return _surface;
		surface_free(_surface);
	}
	return surface_create(_w, _h);
}
