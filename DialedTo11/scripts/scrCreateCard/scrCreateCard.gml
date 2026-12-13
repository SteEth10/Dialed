function scrCreateCard(_name, _cost, _bonus, _desc, _sprite, _heartGain, _heartLoss, _timeGain, _timeLoss, _specialEffect, _frameIndex) constructor{ 
	name = _name;
	cost = _cost;
	bonus = _bonus;
	desc = _desc;
	sprite = _sprite;
	heartGain = _heartGain;
	heartLoss = _heartLoss;
	timeGain = _timeGain;
	timeLoss = _timeLoss;
	specialEffect = _specialEffect;
	frameIndex = _frameIndex;
	
	counter = 0;
}

function buyCard(_slot) {
    var shopCard = global.shopCards[_slot];
    if (shopCard == undefined) return;//if no card exists, dont try to add nothing to the inventory

    var newCard = variable_clone(shopCard);//clone card struct before deleting card struct from shopCards
    array_push(global.cardInventory, newCard);//push card to inventory
    global.shopCards[_slot] = undefined; //delete card from shop

    var inst = instance_create_layer(oGame.cardXOrigin, oGame.cardYOrigin,
                                     "Instances", oHoverableItem, { card: newCard });
    layoutHand();

    //new card appears straight in its slot, the others slide to make room
    inst.x         = inst.targetX;
    inst.cardScale = inst.targetScale;
}

//of every card the mouse is inside, return the one whose centre is closest (noone if none)
function findHoveredCard() {
    var closestCard     = noone;
    var closestDistance = infinity;

    with (oHoverableItem) {
        if (!mouseInCard) continue;
        var distance = point_distance(mouse_x, mouse_y, x, y);
        if (distance < closestDistance) {
            closestDistance = distance;
            closestCard     = id;
        }
    }
    return closestCard;
}

function layoutHand() {
    var n = array_length(global.cardInventory); //stored in a number for repeated access
    if (n == 0) return;

    var width      = sprite_get_width(sCard); //base card width (80)
    var maxWidth   = oGame.handMaxWidth;
    var seperation = oGame.seperation;
    var scale      = 1;

    if (n > 1) {
        //row too long, shrink the gap so the row fits exactly
        if ((n - 1) * seperation + width > maxWidth) {
            seperation = (maxWidth - width) / (n - 1);
        }
        //less than a quarter of a card showing, lock gap at 1/4 and shrink cards instead
        if (seperation < width / 4) {
            scale      = maxWidth / (width * ((n - 1) / 4 + 1));
            seperation = (width * scale) / 4;
        }
    }

    var cardWidth = width * scale;

    with (oHoverableItem) {
        if (card == undefined) continue; //skip any room test card and only do the ones with structs assigned
        var i = array_get_index(global.cardInventory, card);

        targetX     = oGame.cardXOrigin + cardWidth / 2 + seperation * i; //x is the card's centre
        targetScale = scale;
        hitWidth    = (i == n - 1) ? cardWidth : seperation; //hover only the visible strip
        handDepth   = -999 - i; //later cards draw on top
    }
}