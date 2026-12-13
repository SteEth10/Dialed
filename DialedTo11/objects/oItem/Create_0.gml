targetScreenX = room_width/2;
targetScreenY = room_height/2;

targetScreenX = room_width / 2;
targetScreenY = room_height / 2;

moveToUseX = animate(x, x, 1, EaseLinear);
moveToUseY = animate(y, y, 1, EaseLinear);
moveToUseX.finished = true;
moveToUseY.finished = true;

moveSpd = 0.75; // in seconds

state = "idle";      // idle -> moving -> used
image_speed = 0;

selected = true;

image_speed = 0;

usageTimer = 60*1;

item = image_index;

effectApplied = false;

depth = 1;