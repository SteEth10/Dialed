number = 0;
global.numberIndex = 0;

global.cardInventory = [];
global.physicalCardIDs = [];
global.hoveredCard = noone; //set every End Step by findHoveredCard
previousInventorySize = 0;

global.numberArray = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10];

timer = 60;
cash = 0;
HP = 3;
maxHP = 3;
heartRowX = 1050;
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

hitButton = new Button(
    room_width / 2.5 *1.5,
    room_height / 4 * 3,
    200 * buttonScale,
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

standButton = new Button(
    room_width / 2.5 *1,
    room_height / 4 * 3,
    200 * buttonScale,
    70 * buttonScale,
    "Stand",
    {
        effects: false,
        grow: true,
        squash: true,
        sparks: true,
		color:      make_color_rgb(50, 170, 80),   // Button reads "color", not "baseCol"
		hoverColor: make_color_rgb(90, 215, 120),
        onClick: method(id, function(){
			number++;
			standFadeTimer = standFadeLength; // shape goes gray, then comes back in the new colour
		})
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

standFadeLength = 30;  // frames the shape stays gray after Stand (includes the ~9 frame fade in)
standFadeTimer  = 0;


// Both cubes spin round one fixed, slightly tilted axis: a single axis turns at an even
// rate, so the motion reads as one continuous spin (three-axis tumbling rocks).
var _spin = { colour: numberColour(0), style: "axis", axis: [0.2, 0.8, 0.5], speed: 0, solid: true };   // solid: false shows every edge
wireCubes = [
	new WireVFX(x, y, 128, _spin),
	new WireVFX(x, y, 128, { colour: _spin.colour, style: "axis", axis: _spin.axis, speed: 0, solid: _spin.solid, ax: -45, ay: -45, az: -35 })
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
		
		for(var j = 0; j < 11; j++){
				var pipNum = j+1;
				
				switch(tempCard.name){
					case "Low Ball":
					if (pipNum == 1) global.card_stats[j] += tempCard.bonus;
					break;
					case "High Five":
					if(pipNum == 5) global.card_stats[j] += tempCard.bonus;
					break;
					case "Lucky 7s":
					if(pipNum == 7) global.card_stats[j] += tempCard.bonus;
					break;
					case "Nine Lives":
					if(pipNum == 9) global.card_stats[j] += tempCard.bonus;
					break;
					case "Prime Time":
					if(pipNum == 2 || pipNum == 3 || pipNum == 5 || pipNum == 7 || pipNum == 11) global.card_stats[j] += tempCard.bonus;
					break;
					case "Triple Threat": 
					if(pipNum mod 3 == 0) global.card_stats[j] += tempCard.bonus;
					break;
					case "First and Last":
					if(pipNum == 1 || pipNum == 11) global.card_stats[j] += tempCard.bonus;
					break;
					case "Opportunist" :
					global.card_stats[j] += tempCard.bonus;
					break;
					case "Reaper" :
					global.card_stats[j] += tempCard.bonus;
					break;
					case "Borrowed Time" :
					global.card_stats[j] += tempCard.bonus;
					break;
					case "Bloody Money" :
					global.card_stats[j] += tempCard.bonus;
					break;
					case "All In" :
					global.card_stats[j] += 10;
					break;
					
				}
		}
		
	}
	
	for(var i = 0; i < array_length(global.cardInventory); i++){
		if(global.cardInventory[i].name	== "Springboard"){
			for(var j = 0; j < 11; j++){
				global.card_stats[j] *=2;	
			}
		}
	}
	
	for(var i = 0; i < array_length(global.card_stats); i++){
		if (global.card_stats[i] > _prevStats[i]){
			global.card_flash[i] = 1.0;	
		}
	}
}

function checkHit(_hitIndex){
	var _pipNum = _hitIndex + 1;
	var _gained = global.card_stats[_hitIndex];
	var _multi = 1; 
	
	for(var i = 0; i < array_length(global.cardInventory); i++){
		if (global.cardInventory[i].name == "Springboard") _multi *=2;	
	}
	
	for(var i = 0; i < array_length(global.cardInventory);i++){
		var _tempCard = global.cardInventory[i];
		
		switch(_tempCard.name){
			case "Cash Back": 
			_tempCard.counter++;
			if(_tempCard.counter >= 5){
				_tempCard.counter = 0; 
				_gained += _tempCard.bonus * _multi;
			}
			break;
			case"Month to Month":
			_tempCard.counter++;
			if(_tempCard.counter >= 4){
				_tempCard.counter = 0; 
				if(irandom(3) == 0)_gained += _tempCard.bonus * _multi;
			}
			break;
			case"Lucky Break":
			_tempCard.counter++;
			if(_tempCard.counter >= 3){
				_tempCard.counter = 0; 
				if(irandom(1) == 0)_gained += _tempCard.bonus * _multi;
			}
			break;
			case"Jackpot":
			_tempCard.counter++;
			if(_tempCard.counter >= 20){
				_tempCard.counter = 0; 
				_gained += _tempCard.bonus * _multi;
			}
			break;
			case"Nine Lives":
			_tempCard.counter++;
			if(_pipNum == 9 && random(100) < (9 * _multi)){
				//lose a heart 
				HP = max(0, HP-1);
			}
			break;
			case"Blood Money":
			_tempCard.counter++;
			if(_tempCard.counter >= 5){
				_tempCard.counter = 0; 
				//lose a heart
				HP = max(0, HP-1);
			}
			break;
			case"Reaper":
			_tempCard.counter++;
			if( random(100) < (50 * _multi)){
				//lose a heart
				HP = max(0, HP-1);
			}
			case"Slow Burn": 
			timer += 2 * _multi;
			break;
			case"Clockwork":
			timer += 1 * _multi;
			break;
			case"Borrowed Time":
			timer = max(0, timer - (7 *_multi));
			break;
		}
		
		
	}
	cash += _gained
	global.card_flash[_hitIndex] = 1.0;
}

function numberUp() {

    if (!shopActive) {

        number++;
		var _hitIndex = (number -1) mod 11;
		screenShake(global.numberIndex*2) //change when switching values to the switched value
		checkHit(_hitIndex);
		
        if (number mod 11 == 0) {
            shopActive = true;
			genShopCards();
        }

    }

}




