extends Node2D

const CARD_SCENE = preload("res://card_visual.tscn")

var deck = Deck.new()

var player_hand: Array[Card] = []
var computer_hand: Array[Card] = []

var player_visuals: Array[CardVisual] = []
var computer_visuals: Array[CardVisual] = []

func _ready():
	deck.shuffle_deck()
	deal_cards()
	display_cards()
	starting_peek()
	
func deal_cards():
	for i in range(4):
		player_hand.append(deck.draw_card())
		computer_hand.append(deck.draw_card())
		
func display_cards():
	var screen_size = get_viewport_rect().size
	var center_x = screen_size.x / 2
	
	for i in range(4):
		var column = i % 2
		var row = floori(i / 2.0)
		
		var player_card = CARD_SCENE.instantiate()
		add_child(player_card)
		player_card.setup(player_hand[i])
		
		player_card.position = Vector2(
			center_x - 105 + column * 110,
			screen_size.y - 320 + row * 160
		)
		
		player_visuals.append(player_card)
		
		var computer_card = CARD_SCENE.instantiate()
		add_child(computer_card)
		computer_card.setup(computer_hand[i])
		
		computer_card.position = Vector2(
			center_x - 105 + column * 110,
			10 + row * 160
		)
		
		computer_visuals.append(computer_card)
	
func starting_peek():
	player_visuals[2].peek_card(5.0)
	player_visuals[3].peek_card(5.0)
