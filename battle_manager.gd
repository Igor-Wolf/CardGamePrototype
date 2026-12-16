extends Node

const SMALL_CARD_SCALE = 0.6
const CARD_MOVE_SPEED = 0.2


@onready var end_turn_button = %EndTurnButton
@onready var opponent_Deck = %Deck2
@onready var battle_timer = %BattleTimer
@onready var opp_hand = %EnemyHand
@onready var player_deck = %Deck
@onready var card_manager = %cardManager

var empty_monster_cards_slots = []

# Called when the node enters the scene tree for the first time.
func _ready():
	battle_timer.one_shot = true
	battle_timer.wait_time = 1.0
	
	empty_monster_cards_slots.append(%EnemyCardSlot1)
	empty_monster_cards_slots.append(%EnemyCardSlot2)
	empty_monster_cards_slots.append(%EnemyCardSlot3)
	empty_monster_cards_slots.append(%EnemyCardSlot4)
	empty_monster_cards_slots.append(%EnemyCardSlot5)



func _on_end_turn_button_pressed():
	opponent_turn()


func opponent_turn():
	end_turn_button.disabled = true
	end_turn_button.visible = false
	
	# Wait one second to opponent plays
	battle_timer.start()
	await battle_timer.timeout
	
	if opponent_Deck.opponent_deck.size() !=0:
		opponent_Deck.draw_card()	
		# Wait one second to opponent plays
		battle_timer.start()
		await battle_timer.timeout
	
	#Check if free cards slots, and if no, end turn
	
	if empty_monster_cards_slots.size() == 0:
		end_opponent_turn()
		return
	
	#Try play card an wait 1 sec if played
	await try_play_card_highest_attack()
	
	end_opponent_turn()
	
	
func try_play_card_highest_attack() -> void:
		#Get random empty slot to play the card in 
	var opponent_hand = opp_hand.opponent_hand
	if opponent_hand.size() == 0:
		end_opponent_turn()
	
	var random_empty_monster_card_slot = empty_monster_cards_slots[randi_range(0,empty_monster_cards_slots.size())]
	empty_monster_cards_slots.erase(random_empty_monster_card_slot)
	
	#Play the card in hard with hightst attack
	var card_with_highest_atk = opponent_hand[0]
	for card in opponent_hand:
		if card.attack > card_with_highest_atk.attack:
			card_with_highest_atk = card
	# Animate card to position
	var tween = get_tree().create_tween()
	tween.tween_property(card_with_highest_atk, "position", random_empty_monster_card_slot.position, CARD_MOVE_SPEED)
	var tween2 = get_tree().create_tween()
	tween2.tween_property(card_with_highest_atk, "scale", Vector2(SMALL_CARD_SCALE,SMALL_CARD_SCALE), CARD_MOVE_SPEED)
	card_with_highest_atk.get_node("AnimationPlayer").play("card_flip")
	
	#Remove card from opponents hand
	
	opp_hand.remove_card_from_hand(card_with_highest_atk)
	# Wait one second to opponent plays
	battle_timer.start()
	await battle_timer.timeout
	
func end_opponent_turn() -> void:
	#Reset player deck draw
	player_deck.reset_drawn()
	card_manager.reset_played_monster()
	end_turn_button.disabled = false
	end_turn_button.visible = true
	
