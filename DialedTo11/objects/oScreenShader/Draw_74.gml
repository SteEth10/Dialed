/// @desc Start capturing: copy the game, then let every Draw GUI event land on top
var _w = display_get_gui_width();
var _h = display_get_gui_height();

screenSurface = surfaceEnsure(screenSurface, _w, _h);
surface_set_target(screenSurface);
capturing = true;

draw_clear(c_black);
gpu_set_blendenable(false);
draw_surface_stretched(application_surface, 0, 0, _w, _h);
gpu_set_blendenable(true);
