extends Node2D

func _ready():
	var card1 = Card.new(7, "Hearts")
	var card2 = Card.new(12, "Spades")
	var card3 = Card.new(13, "Diamonds")
	var card4 = Card.new(0, "Joker")
	
	print(card1.points)
	print(card2.points)
	print(card3.points)
	print(card4.points)
	
	print(Card.Power.find_key(card1.power))
	print(Card.Power.find_key(card2.power))
	print(Card.Power.find_key(card3.power))
	print(Card.Power.find_key(card4.power))
