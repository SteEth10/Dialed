/// Every card the shop can offer. Effects live in oGame's checkCardBonus() and checkHit().
/// makeCard(name, cost, bonus, description, sprite frame, { extra settings })
function scrCards() {
	return [
		// numbers that pay more
		makeCard("Lucky 7s",       20, 12, "Number 7 pays +$12.", 0),
		makeCard("Odd Job",        20,  3, "Odd numbers pay +$3.", 1),
		makeCard("Time Bomb",      15, 12, "Number 10 pays +$12, but hitting it costs 5 seconds.", 2, { timeCost: 5 }),
		makeCard("Prime Time",     15,  3, "Prime numbers (2, 3, 5, 7, 11) pay +$3.", 3),
		makeCard("High Five",      10,  5, "Number 5 pays +$5.", 5),
		makeCard("Low Ball",        6,  4, "Number 1 pays +$4.", 6),
		makeCard("First and Last", 20,  6, "Numbers 1 and 11 pay +$6.", 14),
		makeCard("Triple Threat",  20,  6, "Multiples of 3 (3, 6, 9) pay +$6.", 15),
		makeCard("Opportunist",    30,  2, "Every number pays +$2.", 8),

		// payouts on a schedule
		makeCard("Cash Back",      15, 10, "Every 5th hit earns +$10.", 9),
		makeCard("Month to Month", 15, 20, "Every 4th hit has a 25% chance to earn +$20.", 10),
		makeCard("Lucky Break",    20, 10, "Every 3rd hit has a 50% chance to earn +$10.", 11),
		makeCard("Jackpot",        30, 60, "Every 20th hit earns +$60.", 13),

		// time
		makeCard("Slow Burn",      40,  1, "Hitting a 5 or lower adds +1 second.", 7),
		makeCard("Clockwork",      45,  6, "Clearing a lap adds +6 more seconds.", 12),

		// risky
		makeCard("Double or Nothing", 15, 0, "Every hit: 50% chance to double its pay, 50% chance to earn $0.", 4),
		makeCard("Nine Lives",     20, 15, "Number 9 pays +$15, but has a 9% chance to cost a heart.", 16, { risk: 9 }),
		makeCard("Reaper",         35, 15, "Every number pays +$15, but every hit has an 8% chance to cost a heart.", 17, { risk: 8 }),
		makeCard("All In",         35,  8, "Every number pays +$8, but losing a heart also costs $40.", 18, { cashLoss: 40 }),
		makeCard("Borrowed Time",  25, 20, "Every number pays +$20, but every hit costs 1 second.", 19, { timeCost: 1 }),
		makeCard("Blood Money",    25, 12, "Every number pays +$12, but every 12th hit costs a heart.", 21, { hitsPerHeart: 12 }),
		makeCard("Springboard",    35,  0, "Doubles all hit pay, plus time and heart risk from cards.", 20),
	];
}

/// Builds one card. _extra can set risk (% heart chance), timeCost (seconds), cashLoss ($) or hitsPerHeart.
function makeCard(_name, _cost, _bonus, _description, _frame, _extra = {}) {
	var _card = new scrCreateCard(_name, _cost, _bonus, _description, sCard, 0, 0, 0, 0, 0, _frame);
	_card.risk         = _extra[$ "risk"]         ?? 0;
	_card.timeCost     = _extra[$ "timeCost"]     ?? 0;
	_card.cashLoss     = _extra[$ "cashLoss"]     ?? 0;
	_card.hitsPerHeart = _extra[$ "hitsPerHeart"] ?? 0;
	return _card;
}


/// The five table items, in sItems frame order: name, price, what it does, and the pop-up when used.
function scrItems() {
	return [
		{ name: "The Lie", price: 4,  description: "Scrambles the current number into a random one (1-11).",  effectText: "The Lie: number scrambled" },
		{ name: "Poison",  price: 4,  description: "Lowers the current number by 1.",                         effectText: "Poison: number -1" },
		{ name: "Apple",   price: 5,  description: "Raises the current number by 5 (max 11).",                effectText: "Apple: number +5" },
		{ name: "Fire",    price: 12, description: "Burns a card from your hand. Click the card to burn.",    effectText: "Fire: click a card to burn it" },
		{ name: "Serpent", price: 5,  description: "Copies the previous number onto the current one.",        effectText: "Serpent: copied the last number" },
	];
}
