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
    if (shopCard == undefined) return; //if no card exists, dont try to add nothing to the inventory

    var newCard = variable_clone(shopCard); //clone card struct before deleting card struct from shopCards
    array_push(global.cardInventory, newCard);//push card to inventory
    global.shopCards[_slot] = undefined; //delete card from shop

    var i = array_length(global.cardInventory) - 1;
    with (instance_create_layer(oGame.cardXOrigin + oGame.seperation * i, oGame.cardYOrigin,
                                "Instances", oHoverableItem, { card: newCard })) { //pass in the clone as card!
        itemTitleText       = card.name;
        itemDescriptionText = card.desc;
        activeSprite        = card.sprite;
        activeSubimage      = card.frameIndex;
        itemWidth           = sprite_get_width(card.sprite);
        itemHeight          = sprite_get_height(card.sprite);
    }
}