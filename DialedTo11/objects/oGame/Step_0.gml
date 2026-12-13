global.numberIndex = number mod 11; // no eleven rn, put 12 for 11 to be present

// wire cubes: squash and stretch + new colour whenever the number changes
if (number != lastNumber) {
	lastNumber = number;
	var _col = numberColour(global.numberArray[global.numberIndex]);
	if (standFadeTimer > 0) _col = c_gray; // Stand: fade to gray first, real colour comes after the timer


	var _slowDownAmount = 2;
	var _level = global.numberArray[global.numberIndex];
	var _speed = power(1.75, global.numberArray[global.numberIndex]/_slowDownAmount); //exponential speed increase slower by division

	// same speed and direction for both, so they stay locked together
	for (var i = 0; i < array_length(wireCubes); i++) {
		wireCubes[i].kick(0.2, _col);
		wireCubes[i].setSpeed(_speed);
	}
}
// Stand gray-out: when the timer runs out, fade back to this number's colour
if (standFadeTimer > 0) {
	standFadeTimer--;
	if (standFadeTimer == 0) {
		var _back = numberColour(global.numberArray[global.numberIndex]);
		for (var i = 0; i < array_length(wireCubes); i++) {
			wireCubes[i].setColour(_back);
		}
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

if consumableButton[i].update(mouse_x, mouse_y) { buyCard(i); } //creates oHoverable items and assigns the right struct values to it
}
	

// Update buttons
standButton.update(mouse_x, mouse_y);

hitButton.update(mouse_x, mouse_y);

endShopButton.update(mouse_x, mouse_y);



