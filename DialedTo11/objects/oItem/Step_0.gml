if (oGame.gameOver || oGame.tutorialOpen) exit; // frozen behind the splash / game over screen

selected = position_meeting(mouse_x, mouse_y, id);

// hover tooltip, anchored above the item (the tooltip draws on the GUI layer)
if (selected && state == "idle") {
	var _camera = view_camera[0];
	var _guiX = (x - camera_get_view_x(_camera)) * display_get_gui_width() / camera_get_view_width(_camera);
	var _guiY = (bbox_top - camera_get_view_y(_camera)) * display_get_gui_height() / camera_get_view_height(_camera);
	uiTooltipShow(global.tooltip, tooltipTitle, tooltipDescription, _guiX, _guiY);
}

// buy and use the item when it's clicked
if (state == "idle" and mouse_check_button_released(mb_left)) and selected {
	var _price = oGame.itemPriceNow(price);
	if (oGame.cash >= _price) {
		oGame.cash -= _price;
		moveToUseX = animate(x, targetScreenX, moveSpd * 60, EaseInCubic);
		moveToUseY = animate(y, targetScreenY, moveSpd * 60, EaseInCubic);
		state = "moving";
		playSwooshInSound();
	} else {
		denyTimer = 1; // can't afford it: wobble
	}
}
denyTimer = max(0, denyTimer - 0.025);

x = animateUpdate(moveToUseX);
y = animateUpdate(moveToUseY);

if (state == "moving" && moveToUseX.finished && moveToUseY.finished) {
	
	depth = -100;
    state = "used";
	effectApplied = false; // since it wont flip back after it gets put into the used state
}

if usageTimer <= 0 { 
	//flag for restock?
	
	//death
	instance_destroy();
	
}

if state == "used" {
	image_angle = sin(current_time * 0.01) * 20;
	screenShake(2);
	
	//particles
	
	usageTimer--;


if (!effectApplied) showEffectPopup(effectText, c_aqua);

switch(item) {
		case 0:
		//The Lie: the number spins randomly while the item is used, landing on 1-11
			global.numberArray[global.numberIndex] = irandom_range(1, 11);
		break;
	
		case 1:
		//Poison: -1, never below 1
			if !effectApplied { global.numberArray[global.numberIndex] = max(1, global.numberArray[global.numberIndex] - 1); }
		break;
	
		case 2:
		//Apple: +5, never above 11
			if !effectApplied { global.numberArray[global.numberIndex] = min(11, global.numberArray[global.numberIndex] + 5); }
		break;
	
		case 3:
		//Fire
			with (instance_nearest(mouse_x, mouse_y, oHoverableItem)) {	
					if mouseInCard{ drawKillSprite = true; } else { drawKillSprite = false; } 
					
						if mouseInCard and mouse_check_button_released(mb_left) {
							// remove this card's data from the inventory
							var invIndex = array_get_index(global.cardInventory, card);
							if invIndex != -1 { array_delete(global.cardInventory, invIndex, 1); }

							// stop tracking this instance so no stale (destroyed) id is left behind
							var idIndex = array_get_index(global.physicalCardIDs, id);
							if idIndex != -1 { array_delete(global.physicalCardIDs, idIndex, 1); }

						showEffectPopup("Fire: " + card.name + " burned", c_orange);
						with (oGame) checkCardBonus(); // the burned card stops paying
						instance_destroy();
						other.usageTimer = 0; // "other" = the oItem (Apple)
					}
				}
			if usageTimer > 0 { usageTimer++; } // freeze the timer until a card is killed
		break;
	
		case 4:
		//Serpent: copy the previous position's number (nothing before the first one)
		if !effectApplied && global.numberIndex > 0 {
			global.numberArray[global.numberIndex] = global.numberArray[global.numberIndex - 1];
		}
		break;
	}


effectApplied = true;
}