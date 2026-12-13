// how-to-play splash: everything waits until "Let's go"
if (tutorialOpen) {
	startButton.update(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0));
	exit;
}

// game over: everything stops until Play again is clicked
if (gameOver) {
	playAgainButton.update(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0));
	exit;
}
if (HP <= 0)    { endGame("Out of hearts"); exit; }
if (timer <= 0) { endGame("Out of time");   exit; }

global.numberIndex = dialIndex(); // position on the dial: 0 shows 1 ... 10 shows 11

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

	// charge-up sound: higher number = higher pitch, 11 gets the big charge
	if (chargeSound != -1) fadeOutSoundClip(chargeSound); // quick fade, no pop
	chargeSound = playChargeSound(_level);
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
        playSwooshInSound();
    }
    else {
        animY = animate(shopCurrentY, shopStartY, 50, EaseLinear);
        playSwooshOutSound();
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
	if(cash >= cardPriceNow(_shopCard)){
		cash -= cardPriceNow(_shopCard);
		buyCard(i); 
		checkCardBonus(); 
	} //creates oHoverable items and assigns the right struct values to it
	else{ shopDeny[i] = 1; // too expensive: shake the card
	}
}

// shop pop-up: same tooltip as the cards in hand, anchored above the hovered shop card
if (shopActive && _shopCard != undefined && consumableButton[i].hovered) {
	var _cam = view_camera[0];
	var _gx = (consumableButton[i].x - camera_get_view_x(_cam)) * display_get_gui_width() / camera_get_view_width(_cam);
	var _gy = ((consumableButton[i].y - consumableButton[i].h / 2 - 20) - camera_get_view_y(_cam)) * display_get_gui_height() / camera_get_view_height(_cam);
	uiTooltipShow(global.tooltip, _shopCard.name, _shopCard.desc, _gx, _gy);
}

shopDeny[i] = max(0, shopDeny[i] - 0.025); // ~40 frames
}
if(!shopActive && timer > 0){
	var _seconds = delta_time / 1000000;
	timer = max(0, timer - _seconds);
	timePlayed += _seconds;
}

// Update buttons
standButton.update(mouse_x, mouse_y);

hitButton.update(mouse_x, mouse_y);

endShopButton.update(mouse_x, mouse_y);



