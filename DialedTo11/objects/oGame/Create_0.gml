number = 0;
global.numberIndex = 0;

global.cardInventory = []
global.hoveredCard = noone; //set every End Step by findHoveredCard
previousInventorySize = 0;

global.numberArray = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10];

HP = 3;
maxHP = 3;
heartRowX = 1000;
heartRowY = 100;
heartOffset = 100;

shopWidth = 400;
shopHeight = 400;

shopActive = false;
shopWasActive = false;

shopStartX = 200;
shopStartY = -1000;

shopTargetX = 200;
shopTargetY = 200;

shopCurrentX = shopStartX;
shopCurrentY = shopStartY;

animX = animate(shopStartX, shopStartX, 1, EaseLinear);
animY = animate(shopStartY, shopStartY, 1, EaseLinear);

consumableSlots = 4; 

global.cards = scrCards();
global.shopCards = array_create(consumableSlots, undefined);

//Draw cards in inventory

//In hand

cardXOrigin  = 300;
cardYOrigin  = 1000;
seperation   = 100;    // preferred gap between cards
handMaxWidth = 800;   // hard limit: left edge of first card to right edge of last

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
    shopCurrentY + shopHeight,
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


for (var i = 0; i < consumableSlots; i++) {
consumableButton[i] = new Button( 
	shopCurrentX + (shopWidth / consumableSlots) * (i+0.5), //remember to check step for real move changes
    shopCurrentY + ((shopHeight/2 / consumableSlots) * (i+0.5)) + shopHeight/8,
	85, 
	105, 
	"", {
    effects: false,
    radius:  0,                          // square corners (0 = sharp)
    border:  5,
    color:      c_ltgray,
    hoverColor: c_navy,
    textColor:  c_black,
	shadow: false,
	gloss: false,
    onClick: method(self, function() {
        show_debug_message("clicked"); // check step event for buy card logic
		})	
	});
}

#endregion

#region wire cubes

/// @desc One colour per number (0..10), walking round the colour wheel from aqua.
function numberColour(_index) {
	return make_colour_hsv((128 + _index * 23) mod 256, 190, 255);
}

lastNumber = number; //for colour switching


// Both cubes spin round one fixed, slightly tilted axis: a single axis turns at an even
// rate, so the motion reads as one continuous spin (three-axis tumbling rocks).
var _spin = { colour: numberColour(0), style: "axis", axis: [0.2, 0.8, 0.5], speed: 0, solid: true };   // solid: false shows every edge
wireCubes = [
	new WireVFX(x, y, 64, _spin),
	new WireVFX(x, y, 64, { colour: _spin.colour, style: "axis", axis: _spin.axis, speed: 0, solid: _spin.solid, ax: -45, ay: -45, az: -35 })
];

#endregion

//rotateAnimX        = animate(xAngle, targetRotateDown, 30, EaseLinear);
//rotateAnimZ        = animate(zAngle, targetRotateAround, 30, EaseLinear);
//cameraDistanceAnim = animate(cameraDistance, targetCameraDistanceDown, 30, EaseLinear);

//step    zAngle = animateUpdate(rotateAnimZ);
function genShopCards(){
	for(var i = 0; i < consumableSlots; i++){
		var randomIndex = irandom(array_length(global.cards)-1);
		
		global.shopCards[i] = global.cards[randomIndex];
		show_debug_message(global.cards[randomIndex].name);
		//show_debug_message(global.cards[randomIndex].desc);
	}
}
function checkCardBonus(){
	var _prevStats = variable_clone(global.card_stats);
	global.card_stats = variable_clone(global.base_card_stats);
	for(var i = 0; i < array_length(global.cardInventory); i++){
		var tempCard = global.cardInventory[i];	
		for(var j = 0; j <array_length(global.numberArray); j++){
				global.card_stats[j] += tempCard.bonus;
		}
		
	}
	for(var i = 0; i < array_length(global.card_stats); i++){
		if (global.card_stats[i] > _prevStats[i]){
			global.card_flash[i] = 1.0;	
		}
	}
}

function numberUp() {

    if (!shopActive) {

        number++;
		screenShake(numberIndex*2) //change when switching values to the switched value
		
        if (number mod 11 == 0) {
            shopActive = true;
			genShopCards();
        }

    }

}


