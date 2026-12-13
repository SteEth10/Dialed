/// @desc How-to-play splash and game over screen

if (tutorialOpen) {
	var _w = display_get_gui_width();
	var _h = display_get_gui_height();
	var _cx = _w / 2;
	var _top = _h / 2 - 340;

	draw_set_alpha(0.88);
	draw_set_colour(c_black);
	draw_rectangle(0, 0, _w, _h, false);
	draw_set_alpha(1);

	draw_set_halign(fa_center);
	draw_set_valign(fa_top);

	draw_set_font(global.fontBig);
	draw_set_colour(c_yellow);
	draw_text(_cx, _top, "TETRAHEDRON");

	// the goal and the rules, one idea per line
	draw_set_font(global.fontSmall);
	draw_set_colour(c_white);
	var _rules = [
		"GOAL: get a high score and don't die.",
		"Score = seconds survived x hits.  3 hearts, and the clock keeps ticking.",
		"HIT cashes in the number in the cube. Bigger numbers pay more but can cost a heart.",
		"STAND skips the number safely, but costs time.  An 11 pays TRIPLE.",
		"Clearing a whole lap of your pips gives you time and a shop.",
	];
	for (var i = 0; i < array_length(_rules); i++) {
		draw_text(_cx, _top + 70 + i * 26, _rules[i]);
	}

	// the items, straight from scrItems() so names and prices always match the table
	draw_set_colour(c_aqua);
	draw_text(_cx, _top + 220, "ITEMS - click one in game to buy and use it");

	var _count = array_length(global.items);
	var _slotWidth = 230;
	var _startX = _cx - (_count - 1) * _slotWidth / 2;
	for (var i = 0; i < _count; i++) {
		var _item = global.items[i];
		var _x = _startX + i * _slotWidth;
		var _y = _top + 320;

		draw_sprite_ext(sItems, i, _x, _y, 0.8, 0.8, 0, c_white, 1);
		drawPriceTag(_x, _y + 44, _item.price, true);

		draw_set_halign(fa_center);
		draw_set_valign(fa_top);
		draw_set_font(global.fontMain);
		draw_set_colour(c_white);
		draw_text(_x, _y + 66, _item.name);
		draw_set_font(global.fontSmall);
		draw_set_colour(c_ltgray);
		draw_text_ext(_x, _y + 96, _item.description, -1, _slotWidth - 24);
	}

	startButton.draw();

	draw_set_halign(fa_left);
	draw_set_valign(fa_top);
	draw_set_font(global.fontMain);
	exit;
}

if (!gameOver) exit;

var _centreX = display_get_gui_width() / 2;
var _centreY = display_get_gui_height() / 2;

// dim the game
draw_set_alpha(0.8);
draw_set_colour(c_black);
draw_rectangle(0, 0, display_get_gui_width(), display_get_gui_height(), false);
draw_set_alpha(1);

draw_set_halign(fa_center);
draw_set_valign(fa_middle);

draw_set_font(global.fontBig);
draw_set_colour(c_red);
draw_text(_centreX, _centreY - 150, "GAME OVER");

draw_set_font(global.fontSmall);
draw_set_colour(c_ltgray);
draw_text(_centreX, _centreY - 105, gameOverReason);

draw_set_font(global.fontMain);
draw_set_colour(c_white);
draw_text(_centreX, _centreY - 50, "Time  " + string(floor(timePlayed)) + "s");
draw_text(_centreX, _centreY - 15, "Hits  " + string(hitCount));

draw_set_colour(c_yellow);
draw_text(_centreX, _centreY + 30, "Score  " + string(finalScore));

draw_set_colour(isNewHighScore ? c_lime : c_ltgray);
draw_text(_centreX, _centreY + 70, isNewHighScore ? "NEW HIGH SCORE!" : "High score  " + string(highScore));

playAgainButton.draw();

draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_font(global.fontMain);
