mouseOverCard = point_in_rectangle(
    mouse_x, mouse_y,
    x - itemWidth / 2, y - itemHeight / 2,
    x + itemWidth / 2, y + itemHeight / 2);

if (mouseOverCard) {
    // The tooltip draws on the GUI layer, so convert the item's top-center from
    // room pixels to GUI pixels. (If you don't use views or camera zoom, these
    // two lines can simply be x and y - itemHeight / 2.)
    var camera = view_camera[0];
    var itemTopCenterGuiX = (x - camera_get_view_x(camera))
                          * display_get_gui_width() / camera_get_view_width(camera);
    var itemTopCenterGuiY = ((y - itemHeight / 2) - camera_get_view_y(camera))
                          * display_get_gui_height() / camera_get_view_height(camera);

    uiTooltipShow(global.tooltip, itemTitleText, itemDescriptionText,
                  itemTopCenterGuiX, itemTopCenterGuiY);
}

// Mouse position relative to the card's origin
var mX = (mouse_x - x);
var mY = (mouse_y - y);

// Keep the result between -1 and +1.
mX = clamp(mX, -1, 1);
mY = clamp(mY, -1, 1);

//Establish target direction
var targetX = -mY * maxTilt;
var targetY = mX * maxTilt;

if !mouseOverCard {
    targetX = 0;
    targetY = 0;
} 

//Smooth rotation of 3D angle
rotX = lerp(rotX, targetX, tiltSpeed);
rotY = lerp(rotY, targetY, tiltSpeed);