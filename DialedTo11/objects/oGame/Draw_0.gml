draw_text(x, y, global.numberArray[global.numberIndex]);

hitButton.draw();
standButton.draw();

for (var i = 0; i < array_length(wireCubes); i++) {
	wireCubes[i].draw();
}

draw_roundrect_colour(
    shopCurrentX,
    shopCurrentY,
    shopCurrentX + shopWidth,
    shopCurrentY + shopHeight, 
	c_gray, c_gray,
	false
);

endShopButton.draw();

for (var i = 0; i < consumableSlots; i++) {
consumableButton[i].draw();
}

for (var i = 0; i < consumableSlots; i++){
	var currentCard = global.shopCards[i];
	
	if(currentCard != undefined){
		draw_sprite_ext(
			currentCard.sprite,
			currentCard.frameIndex,
			consumableButton[i].x,
			consumableButton[i].y,
			1,
			1,
			0,
			c_white,
			1
			);
	}
}


for (var i = 0; i < maxHP; i++;) {
	if (i < HP) {
    draw_sprite(sHeart, animateExternalSprite(sHeart), heartRowX + heartOffset * i, heartRowY);
} else {	draw_sprite(sHeartBroken, 0, heartRowX + heartOffset * i, heartRowY); }
}

draw_text(mouse_x, mouse_y - 30, global.numberArray);


//cash
draw_set_halign(fa_center);
draw_set_valign(fa_top);
draw_set_colour(c_lime);
draw_text_transformed(room_width / 2, 24, "$" + string(cash), 2, 2, 0);

//time
draw_set_colour(timer <= 10 ? c_red : c_white);
draw_text_transformed(room_width / 2, 64, "TIME: " + string_format(timer, 1, 1) + "s", 1.5, 1.5, 0);
draw_set_halign(fa_left);
/*
if array_length(global.cardInventory) > 0 {
	for(var i = 0; i < array_length(global.cardInventory); i++;){
		var stringList = "";
		stringList += global.cardInventory[i].name;
		draw_text(mouse_x, mouse_y + string_height(stringList)*i, stringList);
	}
}

