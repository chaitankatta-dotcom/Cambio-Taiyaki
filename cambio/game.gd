extends Node2D

var deck = Deck.new()

var player_hand: Array[Card] = []
var computer_hand: Array[Card] = []

func _ready():
	deck.shuffle_deck()
	deal_cards()
	
	print("Player cards: ", player_hand.size())
	print("Computer cards: ", computer_hand.size())
	print("Deck remaining: ", deck.cards.size())
	print("Your bottom two cards")
	print(player_hand[2].rank, " of ", player_hand[2].suit)
	print(player_hand[3].rank, " of ", player_hand[3].suit)
	
	
func deal_cards():
	for i in range(4):
		player_hand.append(deck.draw_card())
		computer_hand.append(deck.draw_card())
