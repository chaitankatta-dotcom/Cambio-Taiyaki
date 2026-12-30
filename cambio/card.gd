extends RefCounted
class_name Card

enum Power {
	NONE,
	PEEK_SELF,
	PEEK_OPPONENT,
	BLIND_SWAP,
	SINGLE_PEEK_SWAP,
	DOUBLE_PEEK_SWAP
}

var rank: int
var suit: String
var points: int
var power: Power

func _init(card_rank: int, card_suit: String):
	rank = card_rank
	suit = card_suit
	points = calculate_points()
	power = calculate_power()
	
func calculate_power() -> Power:
	match rank:
		7, 8:
			return Power.PEEK_SELF
		9, 10:
			return Power.PEEK_OPPONENT
		11:
			return Power.BLIND_SWAP
		12:
			return Power.SINGLE_PEEK_SWAP
		13: 
			return Power.DOUBLE_PEEK_SWAP
		_:
			return Power.NONE

func calculate_points() -> int:
	if rank == 0:
		return 0
		
	if rank == 13 and suit in ["Hearts", "Diamonds"]:
		return -1
		
	if rank >= 11:
		return 10
		
	return rank

func get_rank_name() -> String:
	if rank == 0:
		return "Joker"
	
	if rank == 1:
		return "A"
		
	if rank == 11:
		return "J"
		
	if rank == 12:
		return "Q"
		
	if rank == 13:
		return "K"
	
	return str(rank)	

func get_display_text() -> String:
	if rank == 0:
		return "Joker"
	else:
		return get_rank_name() + ("\n") + suit
