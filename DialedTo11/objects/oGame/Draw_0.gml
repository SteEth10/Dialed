draw_text(x, y, numberIndex);

numberUpButton.draw();

draw_rectangle_colour(
    shopCurrentX,
    shopCurrentY,
    shopCurrentX + shopWidth,
    shopCurrentY + shopHeight, 
	c_gray, c_gray, c_gray, c_gray,
	false
);

endShopButton.draw();