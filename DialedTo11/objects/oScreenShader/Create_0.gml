/// @desc Optional: covers the whole screen, GUI included, with the scrDither effect

// >>> change the look here (palettes are listed in scrDither) <<<
palette = global.palettes.fullColour;
levels = 5;       // posterize steps per colour channel, 1 or more: fewer = harsher (a palette sets its own)
//white and bright colours get duller at inbetween values in levels
ditherOn = false; // true = dither between the steps, false = flat posterized colour

screenSurface = -1; // the finished screen
resultSurface = -1; // the same, after the shader
capturing = false;
