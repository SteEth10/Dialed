number = 0;
numberIndex = 0;

numberArray = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10];

shopWidth = 300;
shopHeight = 300;

shopActive = false;
shopWasActive = false;

shopStartX = 300;
shopStartY = -1000;

shopTargetX = 300;
shopTargetY = 300;

shopCurrentX = shopStartX;
shopCurrentY = shopStartY;

animX = animate(shopStartX, shopStartX, 1, EaseLinear);
animY = animate(shopStartY, shopStartY, 1, EaseLinear);

#region buttons

buttonScale = 1;

numberUpButton = new Button(
    room_width / 2,
    room_height / 4 * 3,
    260 * buttonScale,
    70 * buttonScale,
    "Hit",
    {
        effects: false,
        grow: true,
        squash: true,
        sparks: true,
        onClick: method(id, numberUp)
    }
);

endShopButton = new Button(
    shopCurrentX + shopWidth / 2,
    shopCurrentY + shopHeight - 20,
    200,
    70,
    "End Shop",
    {
        effects: false,
        grow: true,
        squash: true,
        sparks: true,

        onClick: method(id, function() {
            shopActive = false;
        })
    }
);

#endregion
//rotateAnimX        = animate(xAngle, targetRotateDown, 30, EaseLinear);
//rotateAnimZ        = animate(zAngle, targetRotateAround, 30, EaseLinear);
//cameraDistanceAnim = animate(cameraDistance, targetCameraDistanceDown, 30, EaseLinear);

//step    zAngle = animateUpdate(rotateAnimZ);

function numberUp() {

    if (!shopActive) {

        number++;

        if (number mod 11 == 0) {
            shopActive = true;
        }

    }

}