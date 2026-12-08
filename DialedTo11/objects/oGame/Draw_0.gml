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


for (var i = 0; i < array_length(wireCubes); i++) {
	wireCubes[i].draw();
}


