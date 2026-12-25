extends Button
class_name CardVisual

var card: Card
var face_up: bool = false

func setup(new_card: Card):
	card = new_card
	update_visual()
	face_up = false
	
func update_visual():
	if face_up:
		text = str(card.rank) + "\n" + card.suit
	else:
		text = "?"
		
func peek_card(duration: float = 3.0):
	if face_up or card == null:
		return
	
	face_up = true
	update_visual()
	
	await get_tree().create_timer(duration).timeout
	
	face_up = false
	update_visual()
