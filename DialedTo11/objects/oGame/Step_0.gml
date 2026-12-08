numberIndex = number mod 11;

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

// Update buttons
numberUpButton.update(mouse_x, mouse_y);
endShopButton.update(mouse_x, mouse_y);