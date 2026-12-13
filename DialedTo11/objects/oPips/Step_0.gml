for(var i = 0; i < array_length(global.card_flash); i++){
	if(global.card_flash[i] > 0){
		global.card_flash[i] = max(0, global.card_flash[i] - 0.03);	
	}
}