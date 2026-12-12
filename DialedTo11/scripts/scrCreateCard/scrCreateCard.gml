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