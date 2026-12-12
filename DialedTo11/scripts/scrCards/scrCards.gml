function scrCards(){
	var cards = [];
	
	array_push(cards, new scrCreateCard(
	"Lucky 7s",
	25,
	7,
	"Number 7 earns an additional $7 every time it is hit",
	sCard,
	0,
	0,
	0,
	0,
	function sevenCheck(){
			if(global.numberIndex = 7){
				return true;	
			}
			return false;
	},
	0
));

array_push(cards, new scrCreateCard(
	"Odd Job",
	20,
	2,
	"Choose an odd number. It earns an additional $2 every time it is hit.",
	sCard,
	0,
	0,
	0,
	0,
	0,
	1
));

	array_push(cards, new scrCreateCard(
	"Time Bomb",
	10,
	10,
	"The chosen number earns an additional $10 but removes 5 seconds from the timer every time it is hit",
	sCard,
	0,
	0,
	0,
	0,
	0,
	2
));

array_push(cards, new scrCreateCard(
	"Prime Time",
	10,
	3,
	"Any prime number earns an additional $3 per hit.",
	sCard,
	0,
	0,
	0,
	0,
	0,
	3
));

array_push(cards, new scrCreateCard(
	"Double or nothing",
	15,
	10,
	"Choose any number. The hit now offers a 50% chance to double its payout, but a 50% chance to earn 0%",
	sCard,
	0,
	0,
	0,
	0,
	0,
	4
));

array_push(cards, new scrCreateCard(
	"High five",
	0,
	5,
	"$5 every hit on number 5",
	sCard,
	0,
	0,
	0,
	0,
	function fiveCheck(){
			if(global.numberIndex == 5){
				return true;	
			}
			return false;
	},
	5
));

array_push(cards, new scrCreateCard(
	"Low Ball",
	0,
	3,
	"$3 every hit on number 1",
	sCard,
	0,
	0,
	0,
	0,
	function oneCheck(){
			if(global.numberIndex == 1){
				return true;	
			}
			return false;
	},
	6
));

array_push(cards, new scrCreateCard(
	"Slow Burn",
	0,
	2,
	"+2 seconds every hit",
	sCard,
	0,
	0,
	0,
	0,
	0,
	7
));

array_push(cards, new scrCreateCard(
	"Opportunist",
	0,
	3,
	"+3 every hit",
	sCard,
	0,
	0,
	0,
	0,
	0,
	8
));
array_push(cards, new scrCreateCard(
	"Cash Back",
	15,
	10,
	"Every fifth hit earns $10",
	sCard,
	0,
	0,
	0,
	0,
	function cashBackCheck(){
		counter++;
		if counter = 5 {
			counter = 0;
			return true
		}
		return false;
	},
	9
));

array_push(cards, new scrCreateCard(
	"Month to Month",
	15,
	10,
	"Every fifth hit earns $10",
	sCard,
	0,
	0,
	0,
	0,
	function twentyfiveCheck(){
		counter++;
		if counter = 4 {
			if irandom(3)==0{
				counter = 0;
				return true
			}
		}
		return false;
	},
	10
));

array_push(cards, new scrCreateCard(
	"Lucky Break",
	20,
	10,
	"Every third hit has a 50% chance to earn 10$",
	sCard,
	0,
	0,
	0,
	0,
	function fiftyCheck(){
		counter++;
		if counter = 3 {
			if irandom(1)==0{
				counter = 0;
				return true
			}
		}
		return false;
	},
	11
));

array_push(cards, new scrCreateCard(
	"Clockwork",
	20,
	0,
	"Every hit earns +1 second",
	sCard,
	0,
	0,
	1,
	0,
	0,
	12
));

array_push(cards, new scrCreateCard(
	"Jackpot",
	30,
	25,
	"Every 20th hit earns an additional 25$",
	sCard,
	0,
	0,
	0,
	0,
	function jackpotCheck(){
		counter++;
		if counter = 20 {
			counter = 0;
			return true;
		}
		return false;
	},
	13
));

array_push(cards, new scrCreateCard(
	"First and last, please",
	25,
	0,
	"First number and last number earns the median of the two number values in $ when hit",
	sCard,
	0,
	0,
	0,
	0,
	0,
	14
));

array_push(cards, new scrCreateCard(
	"Triple threat",
	30,
	5,
	"Multiple of 3 earns 5$ per hit",
	sCard,
	0,
	0,
	0,
	0,
	0,
	15
));

array_push(cards, new scrCreateCard(
	"Nine Lives",
	30,
	10,
	"Number 9 earns +10$, but at a 9% heart loss chance",
	sCard,
	0,
	1,
	0,
	0,
	0,
	16
));

array_push(cards, new scrCreateCard(
	"Reaper",
	40,
	30,
	"30$ per hit, but add a 50% chance to lose a heart",
	sCard,
	0,
	1,
	0,
	0,
	0,
	17
));

array_push(cards, new scrCreateCard(
	"All in",
	45,
	30,
	"+10$ per hit, but lose $40 if heart loss succeeds",
	sCard,
	0,
	1,
	0,
	0,
	0,
	18
));

array_push(cards, new scrCreateCard(
	"Borrowed time",
	40,
	15,
	"+15$ per hit, but lose 7 seconds per hit",
	sCard,
	0,
	1,
	0,
	0,
	0,
	19
));

array_push(cards, new scrCreateCard(
	"Springboard",
	70,
	15,
	"Doubles dollar amount gained and lost, time gained and lost, and heart risk.",
	sCard,
	0,
	1,
	0,
	0,
	0,
	20
));

array_push(cards, new scrCreateCard(
	"Blood Money",
	25,
	20,
	"+20$ per hit, but lose one heart every fifth hit.",
	sCard,
	0,
	1,
	0,
	0,
	0,
	21
));

return cards;
}