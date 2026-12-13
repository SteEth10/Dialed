selected = position_meeting(mouse_x, mouse_y, id);

if (state == "idle" and mouse_check_button_released(mb_left)) and selected {
		
    moveToUseX = animate(x, targetScreenX, moveSpd * 60, EaseInCubic);
    moveToUseY = animate(y, targetScreenY, moveSpd * 60, EaseInCubic);
    state = "moving";
}

x = animateUpdate(moveToUseX);
y = animateUpdate(moveToUseY);

if (state == "moving" && moveToUseX.finished && moveToUseY.finished) {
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


switch(item) {
		case 0:
		//the lie
			global.numberArray[global.numberIndex] = irandom(11);
		break;
	
		case 1:
		//Poison
			if !effectApplied {
				if global.numberArray[global.numberIndex] == 0 { global.numberArray[global.numberIndex] = 11 } else {
				global.numberArray[global.numberIndex] -= 1; }
			}
		break;
	
		case 2:
		//Apple
		if !effectApplied {
			repeat(5){ global.numberArray[global.numberIndex]++; 
				if global.numberArray[global.numberIndex] >= 12 { global.numberArray[global.numberIndex] = 0} }
		}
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

						instance_destroy();
						other.usageTimer = 0; // "other" = the oItem (Apple)
					}
				}
			if usageTimer > 0 { usageTimer++; } // freeze the timer until a card is killed
		break;
	
		case 4:
		//Serpent
		if !effectApplied {
			
			var rangeCheck = max(0, global.numberIndex-1);
				global.numberArray[global.numberIndex] = global.numberArray[rangeCheck]
		}	
		break;
	}


effectApplied = true;
}