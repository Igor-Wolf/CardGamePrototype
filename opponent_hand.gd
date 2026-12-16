extends Node2D

const CARD_WIDTH = 160
const HAND_Y_POSITION = -30
const DEFAULT_CARD_MOVE_SPEED = 0.1

var opponent_hand: Array[EnemyCard] = []
var center_screen_x: float = 0.0


func _ready():
	center_screen_x = get_viewport_rect().size.x / 2.0


func add_card_to_hand(card: EnemyCard, speed: float) -> void:
	if card not in opponent_hand:
		opponent_hand.insert(0, card)
		update_hand_positions(speed)
	else:
		animate_card_to_position(
			card,
			card.starting_position,
			DEFAULT_CARD_MOVE_SPEED
		)


func update_hand_positions(speed: float) -> void:
	center_screen_x = get_viewport_rect().size.x / 2.0

	for i in range(opponent_hand.size()):
		var new_position: Vector2 = Vector2(
			calculate_card_position(i),
			HAND_Y_POSITION
		)

		var card: EnemyCard = opponent_hand[i]
		card.starting_position = new_position

		animate_card_to_position(card, new_position, speed)


func animate_card_to_position(card: EnemyCard, new_position: Vector2, speed: float) -> void:
	var tween = get_tree().create_tween()
	tween.tween_property(card, "position", new_position, speed)


func calculate_card_position(index: int) -> float:
	var total_width = (opponent_hand.size() - 1) * CARD_WIDTH

	var x_offset = center_screen_x - index * CARD_WIDTH + total_width / 2.0

	return x_offset


func remove_card_from_hand(card: EnemyCard) -> void:
	if card in opponent_hand:
		opponent_hand.erase(card)
		update_hand_positions(DEFAULT_CARD_MOVE_SPEED)
