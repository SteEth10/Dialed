function scrCards(){
	var cards = [];
	
	array_push(cards, new scrCreateCard(
	"Lucky 7s",
	25,
	7,
	"Number 7 earns an additional $7 every time it is hit",
	sTest1,
	0,
	0,
	0,
	0,
	function effectCheck(){
			if(global.numberIndex = 7){
				return true;	
			}
			else{
				return false;	
			}
	}
));

array_push(cards, new scrCreateCard(
	"Odd Job",
	20,
	2,
	"Choose an odd number. It earns an additional $2 every time it is hit.",
	sTest2,
	0,
	0,
	0,
	0,
	0
));

	array_push(cards, new scrCreateCard(
	"Time Bomb",
	10,
	10,
	"The chosen number earns an additional $10 but removes 5 seconds from the timer every time it is hit",
	sTest3,
	0,
	0,
	0,
	0,
	0
));

array_push(cards, new scrCreateCard(
	"Prime Time",
	10,
	3,
	"Any prime number earns an additional $3 per hit.",
	sTest4,
	0,
	0,
	0,
	0,
	0
));

array_push(cards, new scrCreateCard(
	"Double or nothing",
	15,
	10,
	"Choose any number. The hit now offers a 50% chance to double its payout, but a 50% chance to earn 0%",
	sTest5,
	0,
	0,
	0,
	0,
	0
));

array_push(cards, new scrCreateCard(
	"High five",
	0,
	5,
	"$5 every hit on number 5",
	sTest5,
	0,
	0,
	0,
	0,
	function effectCheck(){
			if(global.numberIndex = 5){
				return true;	
			}
			else{
				return false;	
			}
	}
));

array_push(cards, new scrCreateCard(
	"Low Ball",
	0,
	3,
	"$3 every hit on number 1",
	sTest5,
	0,
	0,
	0,
	0,
	function effectCheck(){
			if(global.numberIndex = 1){
				return true;	
			}
			else{
				return false;	
			}
	}
));

array_push(cards, new scrCreateCard(
	"Slow Burn",
	0,
	2,
	"+2 seconds every hit",
	sTest5,
	0,
	0,
	0,
	0,
	0
));

array_push(cards, new scrCreateCard(
	"Opportunist",
	0,
	3,
	"+3 every hit",
	sTest5,
	0,
	0,
	0,
	0,
	0
));
return cards;
}