function scrCards(){
	var cards = [];
	
	array_push(cards, new scrCreateCard(
	"Test Card 1",
	10,
	"odd number bonus",
	sTest1,
	0,
	0,
	0,
	0,
	0
));

array_push(cards, new scrCreateCard(
	"Test Card 2",
	10,
	"even number bonus",
	sTest2,
	0,
	0,
	0,
	0,
	0
));

	array_push(cards, new scrCreateCard(
	"Test Card 3",
	10,
	"$5 every hit on number 5",
	sTest3,
	0,
	0,
	0,
	0,
	0
));

array_push(cards, new scrCreateCard(
	"Test Card 4",
	10,
	"+2 seconds every hit",
	sTest4,
	0,
	0,
	0,
	0,
	0
));
array_push(cards, new scrCreateCard(
	"Test Card 5",
	10,
	"Number 7 earns an additional $7 every time it is hit",
	sTest5,
	0,
	0,
	0,
	0,
	0
));

return cards;
}