/// @desc Stop capturing and draw the whole screen through the shader
if (!capturing) exit;
surface_reset_target();
capturing = false;

var _prevFilter = gpu_get_texfilter();
gpu_set_texfilter(false);
gpu_set_blendenable(false);

// shade at game size first, so the dots keep their size when the window is scaled
resultSurface = surfaceEnsure(resultSurface, surface_get_width(screenSurface), surface_get_height(screenSurface));
surface_set_target(resultSurface);
ditherSet(palette, levels, ditherOn);
draw_surface_ext(screenSurface, 0, 0, 1, 1, 0, c_white, 1);
shader_reset();
surface_reset_target();

gpu_set_colorwriteenable(true, true, true, false); // the screen itself stays opaque
draw_surface_ext(resultSurface, 0, 0, 1, 1, 0, c_white, 1);
gpu_set_colorwriteenable(true, true, true, true);

gpu_set_blendenable(true);
gpu_set_texfilter(_prevFilter);
