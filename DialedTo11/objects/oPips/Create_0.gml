// what each number pays before cards: the number x payPerNumber (oGame is created first)
global.base_card_stats = array_create(11, 0);
for (var i = 0; i < 11; i++) global.base_card_stats[i] = (i + 1) * oGame.payPerNumber;

global.card_stats = variable_clone(global.base_card_stats);
global.card_stats[10] *= oGame.elevenMultiplier; // an 11 pays extra (checkCardBonus keeps this up)
global.card_flash = array_create(11,0); // going to be used to flash table box after card updates bonus 

function pip_box(_colour, _x, _y, _width, _height, _stats){
	draw_set_font(global.fontSmall); // 11 rows only get ~29px each
	//draw shadow
	var shadowOffset = 4;
	draw_set_colour(c_grey);
	draw_set_alpha(0.5);
	draw_rectangle(_x + shadowOffset,_y + shadowOffset,_x+_width + shadowOffset,_y+_height + shadowOffset ,false);
	draw_set_alpha(1);
	
	//draw box
	draw_set_colour(_colour);
	draw_rectangle(_x,_y,_x+_width,_y+_height,false);
	
	//header box
	var headerHeight = 50;
	draw_set_colour(c_maroon);
	draw_rectangle(_x,_y,_x+_width,_y+headerHeight,false);
	
	//header text
	draw_set_colour(c_white);
	draw_set_valign(fa_middle);
	draw_set_halign(fa_center);
	draw_text(_x + (_width/2), _y + headerHeight/2 , "PIPS");
	
	//sub header
	var columnSplit = _x + (_width *0.3);
	var subHeaderHeight = 32;
	var subHeaderY = _y + headerHeight;
	draw_set_colour(c_black);
	draw_set_alpha(0.25);
	draw_rectangle(_x, subHeaderY, _x + _width, subHeaderY + subHeaderHeight, false);
	draw_set_alpha(1);
	
	//sub header text
	draw_set_colour(c_white);
	draw_set_halign(fa_center);
	draw_text(_x + (columnSplit - _x)/2, subHeaderY + (subHeaderHeight/2), "NUMBER");
	draw_text(columnSplit + (_x + _width - columnSplit)/2, subHeaderY + (subHeaderHeight/2), "BONUS");
	
	//rows
	var rows = array_length(_stats);
	var bodyY = subHeaderY + subHeaderHeight;
	var bodyHeight = _height - headerHeight - subHeaderHeight;
	var rowHeight = bodyHeight / rows; 
	var padding = 25; 
	var leftCentreX = _x + ((_width * 0.3)/2);
	var rightCentreX = columnSplit + ((_width * 0.7) / 2);
	
	var shadeColour = merge_colour(_colour, c_black, 0.15); // same as the old 15% black overlay

	for(var i = 0; i < rows; i++){
		var rowTop = bodyY + (i * rowHeight);
		var rowBottom = bodyY + ((i + 1) * rowHeight); // next row's top, so the rows connect with no gaps
		var rowCentreY = rowTop + (rowHeight / 2);

		//row rectangle, alternate shade
		var rowColour = (i % 2 == 1) ? shadeColour : _colour;
		draw_rectangle_colour(_x, rowTop, _x + _width, rowBottom, oGame.numberColour(i), rowColour, rowColour,oGame.numberColour(i), false);

		var flash = global.card_flash[i];
		if(flash > 0){
			draw_set_colour(c_yellow);
			draw_set_alpha(flash * 0.45);
			draw_rectangle(_x, rowTop, _x + _width, rowTop + rowHeight, false);
			draw_set_alpha(1);
		}
		
		//draw numbers and bonuses (too small - need to import font) 

		draw_set_halign(fa_center);
		draw_set_colour(c_white);
		draw_text(leftCentreX, rowCentreY, string(i + 1));
		draw_set_colour(c_lime);
		draw_text(rightCentreX, rowCentreY, "+" + string(_stats[i]));
	}
	
	draw_set_halign(fa_left);
	draw_set_valign(fa_top);
	draw_set_font(global.fontMain);
}