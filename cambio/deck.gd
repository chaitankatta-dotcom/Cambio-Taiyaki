extends RefCounted
class_name Deck

var cards: Array[Card] = []
var suits = ["Hearts", "Diamonds", "Clubs", "Spades"]

func _init():
	for suit in suits:
		for rank in range(1,14):
			cards.append(Card.new(rank, suit))
			
	cards.append(Card.new(0, "Joker"))
	cards.append(Card.new(0, "Joker"))
	
	
func shuffle_deck():
	cards.shuffle()
	
	
func draw_card() -> Card:
	if cards.is_empty():
		return null
		
	return cards.pop_back()
	
