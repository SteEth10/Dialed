numberIndex = number mod 11; // no eleven rn, put 12 for 11 to be present

// wire cubes: squash and stretch + new colour whenever the number changes
if (number != lastNumber) {
	lastNumber = number;
	var _col = numberColour(numberIndex);


	var _slowDownAmount = 1.5;
	var _level = numberIndex;
	var _speed = power(1.75, numberIndex/_slowDownAmount); //exponential speed increase slower by division

	// same speed and direction for both, so they stay locked together
	for (var i = 0; i < array_length(wireCubes); i++) {
		wireCubes[i].kick(0.2, _col);
		wireCubes[i].setSpeed(_speed);
	}
}
for (var i = 0; i < array_length(wireCubes); i++) {
	wireCubes[i].update();
}

// Only animate when the state changes
if (shopActive != shopWasActive) {

    if (shopActive) {
        animY = animate(shopCurrentY, shopTargetY, 50, EaseLinear);
    }
    else {
        animY = animate(shopCurrentY, shopStartY, 50, EaseLinear);
    }

    shopWasActive = shopActive;
}

// Update animation
shopCurrentY = animateUpdate(animY);

// Keep shop horizontally fixed
shopCurrentX = shopStartX;

// Update button position
endShopButton.x = shopCurrentX + shopWidth / 2;
endShopButton.y = shopCurrentY + shopHeight - 20;


for (var i = 0; i < consumableSlots; i++) {
consumableButton[i].x = shopCurrentX + (shopWidth / consumableSlots) * (i+0.5);
consumableButton[i].y = shopCurrentY + ((shopHeight/2 / consumableSlots) * (i+0.5)) + shopHeight/8;

var _shopCard = global.shopCards[i];
var _clicked = consumableButton[i].update(mouse_x, mouse_y);

if (shopActive && _shopCard != undefined && _clicked) { 
	if(cash >= _shopCard.cost){
		cash -= _shopCard.cost;
		buyCard(i); 
		checkCardBonus(); 
	} //creates oHoverable items and assigns the right struct values to it
	else{ show_debug_message("NOT ENOUGH CASH!");
	}
}
}
if(!shopActive && timer > 0){
	timer = max(0, timer - (delta_time / 1000000));
	
	if(timer <= 0 ){
	show_debug_message("TIMES UP!");	
	}
}

// Update buttons
numberUpButton.update(mouse_x, mouse_y);

endShopButton.update(mouse_x, mouse_y);



