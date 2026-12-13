if (oGame.gameOver || oGame.tutorialOpen) exit; // frozen behind the splash / game over screen

//mouse can be inside several cards, oGame End Step picks the closest one
mouseOverCard = (global.hoveredCard == id);

y = animateUpdate(animUp);

//slide and scale toward the slot layoutHand gave this card
x          = lerp(x, targetX, 0.2);
cardScale  = lerp(cardScale, targetScale, 0.2);

//drawn size 
itemWidth  = baseWidth  * cardScale;
itemHeight = baseHeight * cardScale;

var layoutWidth   = baseWidth  * cardScale;
var layoutHeight  = baseHeight * cardScale;
var hitStripWidth = baseWidth * (cardScale / max(targetScale, 0.001)); 

//only the visible strip of the card counts as hovering it
var cardLeft = x - layoutWidth / 2;
mouseInCard = point_in_rectangle(mouse_x, mouse_y,
    cardLeft,                 y - layoutHeight / 2,
    cardLeft + hitStripWidth, y + layoutHeight / 2); 

if (mouseOverCard) {
    // The tooltip draws on the GUI layer, so convert the item's top-center from
    // room pixels to GUI pixels. 
    var camera = view_camera[0];
    var itemTopCenterGuiX = (x - camera_get_view_x(camera))
                          * display_get_gui_width() / camera_get_view_width(camera);
    var itemTopCenterGuiY = ((y - itemHeight / 2) - camera_get_view_y(camera))
                          * display_get_gui_height() / camera_get_view_height(camera);

    uiTooltipShow(global.tooltip, itemTitleText, itemDescriptionText,
                  itemTopCenterGuiX, itemTopCenterGuiY);
				  
	depth = handDepth - 1000; //hovered card jumps above the whole hand
} else { depth = handDepth; }

// Mouse position relative to the card's origin, -1 at one edge to +1 at the other
var mX = clamp((mouse_x - x) / (itemWidth  / 2), -1, 1);
var mY = clamp((mouse_y - y) / (itemHeight / 2), -1, 1);

//Establish target direction
var targetRotX = -mY * maxTilt;
var targetRotY = mX * maxTilt;

if !mouseOverCard {
    targetRotX = 0;
    targetRotY = 0;
}

//Smooth rotation of 3D angle
rotX = lerp(rotX, targetRotX, tiltSpeed);
rotY = lerp(rotY, targetRotY, tiltSpeed);
