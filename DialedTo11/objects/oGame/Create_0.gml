// Fonts: Monocraft pixel font, as sprite fonts (see loadFonts in scrUI)
loadFonts();
global.textScale = 1;

number = 0;
global.numberIndex = 0;

global.cardInventory = [];
global.physicalCardIDs = [];
global.hoveredCard = noone; //set every End Step by findHoveredCard
previousInventorySize = 0;

global.numberArray = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]; // the dial: the number at each of the 11 positions. Items change it for the rest of the run

// ---- balance: tuned with a simulated playtest ----
riskStartNumber  = 6;   // numbers above this can cost a heart
riskPerNumber    = 8;   // % risk for each number above riskStartNumber
lapRiskShift     = 0.25; // the danger zone starts one number lower every 4 laps
payPerNumber     = 1;   // a hit pays the number x this
elevenMultiplier = 3;   // an 11 pays this many times over
standTimeCost    = 4;   // seconds a stand takes off the clock
lapTimeBonus     = 14;  // seconds for clearing a lap
itemInflation    = 0.25; // item prices rise 25% each lap
cardInflation    = 0.2;  // card prices rise 20% each lap

timer = 60;
cash = 0;

// score: seconds played x hits, best score saved to tetrahedron_save.ini
timePlayed = 0;
hitCount   = 0;
finalScore = 0;
gameOver   = false;
// the how-to-play splash shows once per launch (globals survive room_restart)
if (!variable_global_exists("tutorialSeen")) global.tutorialSeen = false;
tutorialOpen = !global.tutorialSeen;
gameOverReason = "";
isNewHighScore = false;
ini_open("tetrahedron_save.ini");
highScore = ini_read_real("scores", "high", 0);
ini_close();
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
global.items = scrItems(); // read by every oItem
global.shopCards = array_create(consumableSlots, undefined);
shopDeny = array_create(consumableSlots, 0); // 1 -> 0 after clicking a card you can't afford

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
        onClick: method(id, function() { numberUp(); }) // wrapped: the web build loses "self" when binding numberUp directly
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
        onClick: method(id, function() { stand(); })
    }
);

// closes the how-to-play splash (GUI layer)
startButton = new Button(
    display_get_gui_width() / 2,
    display_get_gui_height() / 2 + 290,
    220,
    56,
    "Let's go",
    {
        effects: false,
        grow: true,
        squash: true,
        onClick: method(id, function() { tutorialOpen = false; global.tutorialSeen = true; })
    }
);

// shown on the game over screen (GUI layer)
playAgainButton = new Button(
    display_get_gui_width() / 2,
    display_get_gui_height() / 2 + 150,
    220,
    60,
    "Play again",
    {
        effects: false,
        grow: true,
        squash: true,
        onClick: function() { room_restart(); }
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
chargeSound     = -1; // polyhedron charge-up sound playing right now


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
#region rules


// Every dial check goes through these, so they always agree.
// The lap is as long as numberArray: add a number there and everything follows.
function dialLength() { return array_length(global.numberArray); }
function dialIndex()  { return number mod dialLength(); } // 0 .. dialLength-1, so the 11 is always reached
function lapsCleared() { return number div dialLength(); }

/// Today's price: _basePrice plus _inflation for every lap cleared.
function inflatedPrice(_basePrice, _inflation) {
	return round(_basePrice * (1 + lapsCleared() * _inflation));
}
function itemPriceNow(_basePrice) { return inflatedPrice(_basePrice, itemInflation); }
function cardPriceNow(_card)      { return inflatedPrice(_card.cost, cardInflation); }

/// How many times Springboard doubles card effects (x2 per Springboard).
function springboardMultiplier() {
	var _multi = 1;
	for (var i = 0; i < array_length(global.cardInventory); i++) {
		if (global.cardInventory[i].name == "Springboard") _multi *= 2;
	}
	return _multi;
}

/// Rebuilds the PIPS table: what each number pays with the cards you own.
function checkCardBonus() {
	var _prevStats = variable_clone(global.card_stats);
	global.card_stats = variable_clone(global.base_card_stats);

	for (var i = 0; i < array_length(global.cardInventory); i++) {
		var _card = global.cardInventory[i];

		for (var j = 0; j < 11; j++) {
			var _pipNum = j + 1;
			var _add = 0;

			switch (_card.name) {
				case "Low Ball":       if (_pipNum == 1) _add = _card.bonus; break;
				case "High Five":      if (_pipNum == 5) _add = _card.bonus; break;
				case "Lucky 7s":       if (_pipNum == 7) _add = _card.bonus; break;
				case "Nine Lives":     if (_pipNum == 9) _add = _card.bonus; break;
				case "Time Bomb":      if (_pipNum == 10) _add = _card.bonus; break;
				case "First and Last": if (_pipNum == 1 || _pipNum == 11) _add = _card.bonus; break;
				case "Odd Job":        if (_pipNum mod 2 == 1) _add = _card.bonus; break;
				case "Triple Threat":  if (_pipNum mod 3 == 0) _add = _card.bonus; break;
				case "Prime Time":
					if (_pipNum == 2 || _pipNum == 3 || _pipNum == 5 || _pipNum == 7 || _pipNum == 11) _add = _card.bonus;
					break;
				// every number
				case "Opportunist":
				case "Reaper":
				case "Borrowed Time":
				case "Blood Money":
				case "All In":
					_add = _card.bonus;
					break;
			}
			global.card_stats[j] += _add;
		}
	}

	global.card_stats[10] *= elevenMultiplier;           // an 11 pays extra
	var _multi = springboardMultiplier();
	for (var j = 0; j < 11; j++) global.card_stats[j] *= _multi;

	for (var i = 0; i < array_length(global.card_stats); i++) {
		if (global.card_stats[i] > _prevStats[i]) global.card_flash[i] = 1.0;
	}
}

/// Chance (0-100) the dial itself takes a heart on number _num.
/// The danger zone starts above riskStartNumber and creeps lower every lap.
function baseDamageRisk(_num) {
	var _lap = lapsCleared();
	var _stepsIntoDanger = _num - riskStartNumber + floor(_lap * lapRiskShift);
	return clamp(_stepsIntoDanger * riskPerNumber, 0, 100);
}

/// Chance (0-100) that this card takes a heart on a hit of number _num.
function cardDamageRisk(_card, _num, _multi) {
	switch (_card.name) {
		case "Reaper":      return min(100, _card.risk * _multi);
		case "Nine Lives":  return (_num == 9) ? min(100, _card.risk * _multi) : 0;
		case "Blood Money": return (_card.counter + 1 >= _card.hitsPerHeart) ? 100 : 0;
	}
	return 0;
}

/// Chance (0-100) that the next hit takes a heart.
function nextHitDamageRisk() {
	var _num   = global.numberArray[dialIndex()];
	var _multi = springboardMultiplier();
	var _safe  = 1 - baseDamageRisk(_num) / 100;
	for (var i = 0; i < array_length(global.cardInventory); i++) {
		_safe *= 1 - cardDamageRisk(global.cardInventory[i], _num, _multi) / 100;
	}
	return round((1 - _safe) * 100);
}

/// Cashes in the number at dial position _hitIndex and applies every card.
function checkHit(_hitIndex) {
	var _num    = global.numberArray[_hitIndex];
	var _gained = global.card_stats[_num - 1];
	var _multi  = springboardMultiplier();
	var _hurtBy = ""; // who took the heart, if anyone (one heart per hit at most)

	// the dial's own risk
	var _dialRisk = baseDamageRisk(_num);
	if (random(100) < _dialRisk) _hurtBy = "The dial";

	for (var i = 0; i < array_length(global.cardInventory); i++) {
		var _card = global.cardInventory[i];

		switch (_card.name) {
			case "Cash Back":
				_card.counter++;
				if (_card.counter >= 5) {
					_card.counter = 0;
					_gained += _card.bonus * _multi;
					showEffectPopup("Cash Back: +$" + string(_card.bonus * _multi), c_lime);
				}
				break;

			case "Month to Month":
				_card.counter++;
				if (_card.counter >= 4) {
					_card.counter = 0;
					if (irandom(3) == 0) {
						_gained += _card.bonus * _multi;
						showEffectPopup("Month to Month: +$" + string(_card.bonus * _multi), c_lime);
					} else {
						showEffectPopup("Month to Month: no payout (25% chance)", c_ltgray);
					}
				}
				break;

			case "Lucky Break":
				_card.counter++;
				if (_card.counter >= 3) {
					_card.counter = 0;
					if (irandom(1) == 0) {
						_gained += _card.bonus * _multi;
						showEffectPopup("Lucky Break: +$" + string(_card.bonus * _multi), c_lime);
					} else {
						showEffectPopup("Lucky Break: no payout (50% chance)", c_ltgray);
					}
				}
				break;

			case "Jackpot":
				_card.counter++;
				if (_card.counter >= 20) {
					_card.counter = 0;
					_gained += _card.bonus * _multi;
					showEffectPopup("Jackpot: +$" + string(_card.bonus * _multi), c_lime);
				}
				break;

			case "Nine Lives":
			case "Reaper":
				var _risk = cardDamageRisk(_card, _num, _multi);
				if (_risk > 0) {
					if (random(100) < _risk) _hurtBy = _card.name;
					else showEffectPopup(_card.name + ": no damage (" + string(_risk) + "% risk)", c_ltgray);
				}
				break;

			case "Blood Money":
				_card.counter++;
				if (_card.counter >= _card.hitsPerHeart) {
					_card.counter = 0;
					_hurtBy = "Blood Money";
				} else {
					showEffectPopup("Blood Money: no damage (" + string(_card.hitsPerHeart - _card.counter) + " hits left)", c_ltgray);
				}
				break;

			case "Slow Burn": // time for playing it safe
				if (_num <= 5) {
					timer += _card.bonus * _multi;
					showEffectPopup("Slow Burn: +" + string(_card.bonus * _multi) + "s", c_yellow);
				}
				break;

			case "Borrowed Time":
				timer = max(0, timer - _card.timeCost * _multi);
				showEffectPopup("Borrowed Time: -" + string(_card.timeCost * _multi) + "s", c_red);
				break;

			case "Time Bomb":
				if (_num == 10) {
					timer = max(0, timer - _card.timeCost * _multi);
					showEffectPopup("Time Bomb: -" + string(_card.timeCost * _multi) + "s", c_red);
				}
				break;
		}
	}

	// Double or Nothing: the whole hit is a coin flip
	for (var i = 0; i < array_length(global.cardInventory); i++) {
		if (global.cardInventory[i].name != "Double or Nothing") continue;
		if (irandom(1) == 0) { _gained *= 2; showEffectPopup("Double or Nothing: doubled!", c_lime); }
		else                 { _gained = 0;  showEffectPopup("Double or Nothing: nothing", c_red); }
	}

	// one heart at most per hit
	if (_hurtBy != "") {
		HP = max(0, HP - 1);
		showEffectPopup(_hurtBy + ": -1 heart", c_red);

		for (var i = 0; i < array_length(global.cardInventory); i++) {
			var _card = global.cardInventory[i];
			if (_card.name == "All In") {
				cash = max(0, cash - _card.cashLoss * _multi);
				showEffectPopup("All In: -$" + string(_card.cashLoss * _multi), c_red);
			}
		}
	} else if (_dialRisk > 0) {
		showEffectPopup("No damage (" + string(_dialRisk) + "% risk)", c_ltgray);
	}

	cash += _gained;
	if (_num == 11) showEffectPopup("DIALED TO 11! x" + string(elevenMultiplier), c_yellow);
	showEffectPopup("Hit " + string(_num) + ": +$" + string(_gained), c_lime);
	global.card_flash[_num - 1] = 1.0;
}

/// Moves the dial on one number. After 11 the lap is cleared: time bonus and shop (item changes stay).
function advanceDial() {
	number++;
	global.numberIndex = dialIndex(); // keep it current for anything drawn this frame
	if (global.numberIndex == 0) { // wrapped round: lap cleared
		timer += lapTimeBonus;
		showEffectPopup("Lap cleared: +" + string(lapTimeBonus) + "s", c_yellow);

		// Clockwork: extra time per lap
		for (var i = 0; i < array_length(global.cardInventory); i++) {
			var _card = global.cardInventory[i];
			if (_card.name != "Clockwork") continue;
			timer += _card.bonus * springboardMultiplier();
			showEffectPopup("Clockwork: +" + string(_card.bonus * springboardMultiplier()) + "s", c_yellow);
		}
		shopActive = true;
		genShopCards();
	}
}

/// HIT: cash in the number in the cube, then move on.
function numberUp() {
	if (shopActive) return;
	hitCount++;
	screenShake(global.numberIndex * 2);
	checkHit(dialIndex());
	advanceDial();
}

/// STAND: skip the number safely, but it costs time.
function stand() {
	if (shopActive) return;
	timer = max(0, timer - standTimeCost);
	showEffectPopup("Stand: -" + string(standTimeCost) + "s", c_ltgray);
	standFadeTimer = standFadeLength; // shape goes gray, then comes back in the new colour
	advanceDial();
}

/// Stops the run, works out the score and saves a new high score.
function endGame(_reason) {
	gameOver = true;
	gameOverReason = _reason;
	finalScore = floor(timePlayed) * hitCount;
	isNewHighScore = finalScore > highScore;

	if (isNewHighScore) {
		highScore = finalScore;
		ini_open("tetrahedron_save.ini");
		ini_write_real("scores", "high", highScore);
		ini_close();
	}
}

#endregion
