extends Node2D

const CARD_SCENE = preload("res://card_visual.tscn")

var deck = Deck.new()

var player_hand: Array[Card] = []
var computer_hand: Array[Card] = []

var player_visuals: Array[CardVisual] = []
var computer_visuals: Array[CardVisual] = []

var discard_pile: Array[Card] = []
var drawn_card: Card = null

var draw_button: Button
var discard_button: Button

var cambio_button: Button
var cambio_called: bool = false
@onready var turn_label: Label = $TurnLabel
enum Turn {
	STARTING_PEEK,
	PLAYER,
	PICK_SELF,
	PICK_OPPONENT,
	PEEKING,
	COMPUTER,
	GAME_OVER
}

var current_turn: Turn = Turn.STARTING_PEEK

func _ready():
	deck.shuffle_deck()
	deal_cards()
	display_cards()
	create_piles()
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
		player_card.pressed.connect(on_player_card_pressed.bind(i))
		player_card.gui_input.connect(on_player_card_input.bind(i))
		
		player_card.position = Vector2(
			center_x - 105 + column * 110,
			screen_size.y - 320 + row * 160
		)
		
		player_visuals.append(player_card)
		
		var computer_card = CARD_SCENE.instantiate()
		add_child(computer_card)
		computer_card.setup(computer_hand[i])
		computer_card.pressed.connect(on_computer_card_pressed.bind(i))
		
		computer_card.position = Vector2(
			center_x - 105 + column * 110,
			10 + row * 160
		)
		
		computer_visuals.append(computer_card)
	
func starting_peek():
	draw_button.text = "Memorize!"
	turn_label.text = "Memorize your cards!"
	
	player_visuals[2].peek_card(5.0)
	await player_visuals[3].peek_card(5.0)
	
	start_player_turn()

func create_piles():
	var screen_size = get_viewport_rect().size
	var center =  screen_size / 2
	
	draw_button = Button.new()
	draw_button.custom_minimum_size = Vector2(100, 150)
	draw_button.position = center + Vector2(-200, -75)
	draw_button.text = "DRAW\n" + str(deck.cards.size())
	add_child(draw_button)
	
	discard_button = Button.new()
	discard_button.custom_minimum_size = Vector2(100, 150)
	discard_button.position = center + Vector2(100, -75)
	discard_button.text = "DISCARD\nEMPTY"
	add_child(discard_button)
	
	draw_button.pressed.connect(on_draw_pressed)
	discard_button.pressed.connect(on_discard_pressed)
	
	cambio_button = Button.new()
	cambio_button.text = "Call Cambio"
	cambio_button.custom_minimum_size = Vector2(160, 50)
	cambio_button.position = Vector2(20, 140)
	cambio_button.disabled = true
	add_child(cambio_button)
	
	cambio_button.pressed.connect(call_cambio)
	
func on_draw_pressed():
	print("You clicked the draw pile!")
	if current_turn != Turn.PLAYER:
		return
		
	if drawn_card != null:
		return
		
	drawn_card = deck.draw_card()
	if drawn_card == null:
		finish_round()
		return
		
	draw_button.text = drawn_card.get_display_text()# + "\n" + drawn_card.suit
	
func discard_card(card: Card):
	discard_pile.append(card)
	
	discard_button.text = card.get_display_text()# + "\n" + card.suit
	
	drawn_card = null
	
	draw_button.text = "DRAW\n" + str(deck.cards.size())
	
	
func on_discard_pressed():
	if drawn_card == null:
		return
	
	var power = drawn_card.power
	discard_card(drawn_card)
	if power == Card.Power.PEEK_SELF and player_hand.count(null) < player_hand.size():
		current_turn = Turn.PICK_SELF
		turn_label.text =  "Choose one of your cards to peek!"
		return
		
	if power == Card.Power.PEEK_OPPONENT and computer_hand.count(null) < player_hand.size():
		current_turn = Turn.PICK_OPPONENT
		turn_label.text = "Choose a computer card to peek!"
		return	
	computer_turn()
		
func on_player_card_pressed(index: int):
	if player_hand[index] == null:
		return
	
	if current_turn == Turn.PICK_SELF:
		current_turn = Turn.PEEKING
		turn_label.text = "Memorize your card!"
		
		await player_visuals[index].peek_card(3.0)
		
		computer_turn()
		return
		
	if drawn_card == null:
		return
		
	var old_card = player_hand[index]
	player_hand[index] = drawn_card
	player_visuals[index].setup(drawn_card)
	
	discard_card(old_card)
	computer_turn()
		

func start_player_turn():
	current_turn = Turn.PLAYER
	draw_button.text = "DRAW\n" + str(deck.cards.size())
	turn_label.text = "Your turn!"
	cambio_button.disabled = cambio_called
	print("Your turn!")
	check_auto_cambio()
	
func computer_turn():
	current_turn = Turn.COMPUTER
	
	if cambio_called:
		turn_label.text = "Computer's final turn!"
	else:
		turn_label.text = "Computer's turn!"
	
	draw_button.text = "Computer\nThinking..."
	
	await get_tree().create_timer(2.0).timeout
	
	var computer_draw = deck.draw_card()
	
	if computer_draw != null:
		discard_card(computer_draw)
	
	if cambio_called or computer_draw == null:
		finish_round()
	else:
		start_player_turn()

func calculate_score(hand: Array[Card]) -> float:
	
	var total_points: float = 0.0
	var card_count: int = 0
	
	for card in hand:
		if card == null:
			continue
			
		card_count += 1
		total_points += card.points
	if card_count == 0:
		return -0.5
	else:
		return total_points

func _unhandled_input(event: InputEvent):
	if event.is_action_pressed("restart"):
		return get_tree().reload_current_scene()

func on_player_card_input(event: InputEvent, index: int):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			if event.pressed:
				print("Attempting to burn card ", index)
				attempt_burn(index)

func attempt_burn(index: int):
	if current_turn == Turn.GAME_OVER:
		return
	if player_hand[index] == null:
		return
	if current_turn == Turn.PICK_SELF and player_hand.count(null) ==  player_hand.size():
		computer_turn()
		return
	if discard_pile.is_empty():
		return
	
	var selected_player_card = player_hand[index]
	var top_card_discard_pile = discard_pile.back()
	if selected_player_card.rank == top_card_discard_pile.rank:
		discard_pile.append(selected_player_card)
		discard_button.text = selected_player_card.get_display_text()
		player_visuals[index].hide()
		player_hand[index] = null
		check_auto_cambio()
		print("Successful burn!")
	else:
		give_penalty_card()
		print("Incorrect burn! Penalty card!")

func give_penalty_card():
	var penalty_card = deck.draw_card()
	if penalty_card == null:
		return
	var empty_slot = player_hand.find(null)
	if empty_slot != -1:
		player_hand[empty_slot] = penalty_card
		player_visuals[empty_slot].setup(penalty_card)
		player_visuals[empty_slot].show()
	else:
		player_hand.append(penalty_card)
		var new_index = player_hand.size() - 1
		var new_visual = CARD_SCENE.instantiate()
		add_child(new_visual)
		new_visual.setup(penalty_card)
		player_visuals.append(new_visual)
		new_visual.pressed.connect(on_player_card_pressed.bind(new_index))
		new_visual.gui_input.connect(on_player_card_input.bind(new_index))
		var extra_index = new_index - 4
		var column = floori(extra_index / 2.0)
		var row = 1 - (extra_index % 2)
		var screen_size = get_viewport_rect().size
		var center_x = screen_size.x / 2
		 
		new_visual.position = Vector2(
			center_x + 210 + column * 110,
			screen_size.y - 320 + row * 160
		)
	if current_turn == Turn.PLAYER and drawn_card == null:
		draw_button.text = "DRAW\n" + str(deck.cards.size())
		
	print("Penalty card received!")
	
func call_cambio():
	if cambio_called:
		return
	
	if current_turn == Turn.STARTING_PEEK:
		return
		
	if current_turn == Turn.GAME_OVER:
		return
	
	cambio_called = true
	cambio_button.disabled = true
	if current_turn in [Turn.PICK_SELF, Turn.PICK_OPPONENT, Turn.PEEKING]:
		return
	
	print("You Called Cambio!")
	#turn_label.text = "You Called Cambio!"
	
	if current_turn == Turn.COMPUTER:
		turn_label.text = "Computer's final turn!"
	elif drawn_card != null:
		turn_label.text = "Cambio! Finish your turn!"
	else:
		computer_turn()
		
	

func finish_round():
	current_turn = Turn.GAME_OVER
	
	draw_button.disabled = true
	discard_button.disabled = true
	cambio_button.disabled = true
	
	draw_button.text = "Round over!"
	
	for visual in player_visuals + computer_visuals:
		if visual.visible:
			visual.face_up = true
			visual.update_visual()
			visual.disabled = true
			
	var player_score = calculate_score(player_hand)
	var computer_score = calculate_score(computer_hand)
	var result = ""
	
	if player_score < computer_score:
		result = "You win!"
	elif computer_score < player_score:
		result = "Computer wins!"
	else:
		result = "It's a tie!"
		
	turn_label.text = result
	turn_label.text += "\nYour score: " + str(player_score)
	turn_label.text += "\nComputer score: " + str(computer_score)
	turn_label.text += "\nPress R to restart"
	
	print(result)
	print("Player score: ", player_score)
	print("Computer score: ", computer_score)
	
func check_auto_cambio():
	if current_turn != Turn.PLAYER:
		return
	
	if drawn_card != null:
		return
	if player_hand.count(null) == player_hand.size():
		call_cambio()
			
func on_computer_card_pressed(index: int):
	if current_turn != Turn.PICK_OPPONENT:
		return
	if computer_hand[index] == null:
		return
	
	current_turn = Turn.PEEKING
	turn_label.text = "Memorize the computer's card!"
	
	await computer_visuals[index].peek_card(3.0)
	
	computer_turn()
