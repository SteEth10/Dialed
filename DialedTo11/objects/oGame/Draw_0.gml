// current number, centred in the cube
draw_set_font(global.fontBig);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_text(x, y, global.numberArray[global.numberIndex]);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_font(global.fontMain);

hitButton.draw();

// damage risk of the next hit, above the Hit button: green when safe, red when deadly
if (!shopActive) {
	var _risk = nextHitDamageRisk();
	var _riskText = (_risk == 0) ? "SAFE" : string(_risk) + "% DAMAGE RISK";
	var _riskX = hitButton.x;
	var _riskY = hitButton.y - hitButton.h / 2 - 12;

	draw_set_font(global.fontSmall);
	draw_set_halign(fa_center);
	draw_set_valign(fa_bottom);
	draw_set_alpha((_risk == 0) ? 1 : 0.8 + sin(current_time * 0.008) * 0.2); // risky = gentle pulse
	draw_set_colour(c_black);
	draw_text(_riskX + 2, _riskY + 2, _riskText);
	draw_set_colour(merge_colour(c_lime, c_red, _risk / 100));
	draw_text(_riskX, _riskY, _riskText);

	// heart icon to the left: whole when safe, broken when there's risk
	var _heartX = _riskX - string_width(_riskText) / 2 - 14;
	draw_sprite_ext(_risk == 0 ? sHeart : sHeartBroken, 0, _heartX, _riskY - string_height(_riskText) / 2, 0.25, 0.25, 0, c_white, draw_get_alpha());

	draw_set_alpha(1);
	draw_set_halign(fa_left);
	draw_set_valign(fa_top);
	draw_set_font(global.fontMain);
}
standButton.draw();

//ditherSet();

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

shader_reset();

endShopButton.draw();

for (var i = 0; i < consumableSlots; i++) {
consumableButton[i].draw();
}

// shop cards, each with a price tag sitting on its bottom edge
for (var i = 0; i < consumableSlots; i++) {
	var _card = global.shopCards[i];
	if (_card == undefined) continue;

	var _button = consumableButton[i];
	var _x = _button.x + denyShake(shopDeny[i]);

	draw_sprite(_card.sprite, _card.frameIndex, _x, _button.y);
	var _price = cardPriceNow(_card);
	drawPriceTag(_x, _button.y + _button.h / 2, _price, cash >= _price);
}


for (var i = 0; i < maxHP; i++;) {
	if (i < HP) {
    draw_sprite(sHeart, animateExternalSprite(sHeart), heartRowX + heartOffset * i, heartRowY);
} else {	draw_sprite(sHeartBroken, 0, heartRowX + heartOffset * i, heartRowY); }
}

//draw_text(mouse_x, mouse_y - 30, global.numberArray);


//cash
draw_set_halign(fa_center);
draw_set_valign(fa_top);
draw_set_colour(c_lime);
draw_set_font(global.fontBig);
draw_text(room_width / 2, 20, "$" + string(cash));

//time
draw_set_colour(timer <= 10 ? c_red : c_white);
draw_set_font(global.fontMain);
draw_text(room_width / 2, 80, "TIME: " + string_format(timer, 1, 1) + "s");
draw_set_halign(fa_left);

draw_set_font(global.fontSmall);
var arrayString = "";
for (var i = 0; i < array_length(global.numberArray); i++) {
	arrayString = arrayString  + string(global.numberArray[i]) + ">";
}

draw_text( room_width/4*2.8, room_height/4*3, "My Dice Pips: \n" + arrayString);
/*
if array_length(global.cardInventory) > 0 {
	for(var i = 0; i < array_length(global.cardInventory); i++;){
		var stringList = "";
		stringList += global.cardInventory[i].name;
		draw_text(mouse_x, mouse_y + string_height(stringList)*i, stringList);
	}
}

