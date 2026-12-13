var _x = x + denyShake(denyTimer);
draw_sprite_ext(sprite_index, image_index, _x, y, image_xscale, image_yscale, image_angle, image_blend, image_alpha);

if (state == "idle") {
	if (selected) draw_sprite(sSelect, animateExternalSprite(sSelect), _x, y);
	var _price = oGame.itemPriceNow(price);
	drawPriceTag(_x, bbox_bottom, _price, oGame.cash >= _price); // sits on the item's bottom edge
}
