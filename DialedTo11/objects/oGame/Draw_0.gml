draw_text(x, y, numberIndex);

numberUpButton.draw();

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
	var currentCard = shopCards[i];
	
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

for (var i = 0; i < array_length(wireCubes); i++) {
	wireCubes[i].draw();
}


