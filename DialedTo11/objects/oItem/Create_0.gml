targetScreenX = room_width/2;
targetScreenY = room_height/2;

moveToUseX = animate(x, x, 1, EaseLinear);
moveToUseY = animate(y, y, 1, EaseLinear);
moveToUseX.finished = true;
moveToUseY.finished = true;

moveSpd = 0.75; // in seconds

state = "idle";      // idle -> moving -> used
image_speed = 0;

selected = false;

image_speed = 0;

usageTimer = 60*1;

item = image_index;

// name, price, description and pop-up text all come from scrItems() (scrCards.gml)
var _data = global.items[item];
price              = _data.price; // base price; oGame.itemPriceNow() adds inflation
effectText         = _data.effectText;
tooltipTitle       = _data.name;
tooltipDescription = _data.description;
denyTimer = 0; // 1 -> 0 after trying to buy without enough cash

effectApplied = false;

depth = 1;