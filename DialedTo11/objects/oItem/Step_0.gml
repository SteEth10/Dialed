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
}

if state == "used" {
	image_angle = sin(current_time * 0.01) * 20;
	screenShake(2);
	
	//particles
	
	usageTimer--;
}

if usageTimer <= 0 { 
	//flag for restock?
	
	//death
	instance_destroy();
	
}
	
