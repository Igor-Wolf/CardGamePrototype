extends Node

const SMALL_CARD_SCALE = 0.6
const CARD_MOVE_SPEED = 0.2
const STARTING_HEALTH = 10
const BATTLE_POS_OFFSET = 25


@onready var end_turn_button = %EndTurnButton
@onready var opponent_Deck = %Deck2
@onready var battle_timer = %BattleTimer
@onready var opp_hand = %EnemyHand
@onready var player_deck = %Deck
@onready var card_manager = %cardManager
@onready var input_manager = %InputManager

@onready var player_health_text = %PlayerHealth
@onready var opponent_health_text = %OpponentHealth

@onready var player_discard = %PlayerDiscard
@onready var opponent_discard = %OpponentDiscard

var empty_monster_cards_slots = []
var opponent_cards_on_battlefield = []
var player_cards_on_battlefield = []
var player_cards_that_attacked_this_turn = []
var player_heath
var opponent_health
var is_opponents_turn = false

# Called when the node enters the scene tree for the first time.
func _ready():
	battle_timer.one_shot = true
	battle_timer.wait_time = 1.0
	
	empty_monster_cards_slots.append(%EnemyCardSlot1)
	empty_monster_cards_slots.append(%EnemyCardSlot2)
	empty_monster_cards_slots.append(%EnemyCardSlot3)
	empty_monster_cards_slots.append(%EnemyCardSlot4)
	empty_monster_cards_slots.append(%EnemyCardSlot5)
	
	
	player_heath = STARTING_HEALTH
	player_health_text.text = str(player_heath)
	opponent_health = STARTING_HEALTH
	opponent_health_text.text = str(opponent_health)



func direct_damage(damage):
	opponent_health = max(0, opponent_health - damage)
	opponent_health_text.text = str(opponent_health)
	


func _on_end_turn_button_pressed() -> void:
	is_opponents_turn = true
	card_manager.unselect_selected_monster()
	for card in player_cards_that_attacked_this_turn:
		if card.ability_script:
			card.ability_script.end_turn_reset()
	player_cards_that_attacked_this_turn = []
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
	
	if empty_monster_cards_slots.size() != 0:
		await try_play_card_highest_attack()
		
	if opponent_cards_on_battlefield.size() != 0:
		var enemy_cards_to_attack = opponent_cards_on_battlefield.duplicate()
		for card in enemy_cards_to_attack:
			if player_cards_on_battlefield.size() !=0:
				var card_to_attack = player_cards_on_battlefield.pick_random()
				
				attack(card, card_to_attack, "Opponent")
				#perform a direct attack
			else:
				await direct_attack(card, "Opponent")
	end_opponent_turn()
	
func attack(attacking_card, defending_card, attacker) -> void:
	if attacker == "Player":
		input_manager.inputs_disabled = true
		enable_end_turn_button(false)
		
		card_manager.selected_monster = null
		player_cards_that_attacked_this_turn.append(attacking_card)
	
	attacking_card.z_index = 5
	var new_pos = Vector2(defending_card.position.x, defending_card.position.y + BATTLE_POS_OFFSET )
	var tween = get_tree().create_tween()
	tween.tween_property(attacking_card, "position", new_pos, CARD_MOVE_SPEED)
	await wait(0.15)
	var tween2 = get_tree().create_tween()
	tween2.tween_property(attacking_card, "position", attacking_card.card_slot_card_is_in.position, CARD_MOVE_SPEED)
	
	# Card damage
	defending_card.health = max(0, defending_card.health - attacking_card.attack)
	defending_card.get_node("Health").text = str(defending_card.health)
	
	attacking_card.health = max(0, attacking_card.health - defending_card.attack)
	attacking_card.get_node("Health").text = str(attacking_card.health)
	
	await wait(1.0)
	attacking_card.z_index=0
	
	var card_was_destroyed = false
	
	
	if attacking_card.health == 0:
		destroy_card(attacking_card, attacker )
		card_was_destroyed = true
	if defending_card.health == 0:
		if attacker == "Player":			
			destroy_card(defending_card, "Opponent" )
		else:
			destroy_card(defending_card, "Player" )
			card_was_destroyed = true
	
	if card_was_destroyed:
		await wait(1.0)
	if attacker == "Player":
		if attacking_card.ability_script:
			await attacking_card.ability_script.trigger_ability(self, attacking_card, input_manager ,"after_attack")
		input_manager.inputs_disabled = false
		enable_end_turn_button(true)
		
	
	
func destroy_card(card, card_owner) ->void :
	var new_pos
	if card_owner == "Player":
		card.defeated = true
		card.get_node("Area2D/CollisionShape2D").disabled = true

		new_pos = player_discard.position
		if card in player_cards_on_battlefield:
			player_cards_on_battlefield.erase(card)
			card.card_slot_card_is_in.get_node("Area2D/CollisionShape2D").disabled = false

	else:
		new_pos = opponent_discard.position
		if card in opponent_cards_on_battlefield:
			opponent_cards_on_battlefield.erase(card)
	card.card_slot_card_is_in.card_in_slot = false
	card.card_slot_card_is_in = null
	var tween = get_tree().create_tween()
	tween.tween_property(card, "position", new_pos, CARD_MOVE_SPEED)
	
	
func direct_attack(card , attacker) -> void:
	var new_pos_y
	if attacker == "Opponent":
		new_pos_y = 1080
	else:
		input_manager.inputs_disabled = true
		enable_end_turn_button(false)

		new_pos_y = 0
		player_cards_that_attacked_this_turn.append(card)
		
	var new_pos = Vector2(card.position.x, new_pos_y)
	
	
	card.z_index = 5
	
	var tween = get_tree().create_tween()
	tween.tween_property(card, "position", new_pos, CARD_MOVE_SPEED)
	await wait(0.15)
	
	if attacker == "Opponent":
		player_heath = max(0, player_heath - card.attack)
		player_health_text.text = str(player_heath)
		
		#Deal damage to player
	else:
		opponent_health = max(0, opponent_health - card.attack)
		opponent_health_text.text = str(opponent_health)
		
	var tween2 = get_tree().create_tween()
	tween2.tween_property(card, "position", card.card_slot_card_is_in.position, CARD_MOVE_SPEED)
	card.z_index = 0
	await wait(1)
	
	if attacker == "Player":
		if card.ability_script:
			await card.ability_script.trigger_ability(self, card, input_manager ,"after_attack")
		input_manager.inputs_disabled = false
		enable_end_turn_button(true)
		
	
func enemy_card_selected(defending_card):
	var attacking_card = card_manager.selected_monster
	if attacking_card:
		if defending_card in opponent_cards_on_battlefield:
			if input_manager.inputs_disabled == false:
				card_manager.selected_monster = null
				attack(attacking_card,defending_card, "Player")
	
	
func try_play_card_highest_attack() -> void:
		#Get random empty slot to play the card in 
	var opponent_hand = opp_hand.opponent_hand
	if opponent_hand.size() == 0:
		end_opponent_turn()
	
	var random_empty_monster_card_slot = empty_monster_cards_slots.pick_random()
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
	card_with_highest_atk.card_slot_card_is_in = random_empty_monster_card_slot
	opponent_cards_on_battlefield.append(card_with_highest_atk)
	# Wait one second to opponent plays
	await wait(1)
	
func end_opponent_turn() -> void:
	#Reset player deck draw
	player_deck.reset_drawn()
	card_manager.reset_played_monster()
	is_opponents_turn = false
	end_turn_button.disabled = false
	end_turn_button.visible = true
	


func wait(wait_time) -> void:
	# Wait one second to opponent plays
	battle_timer.wait_time = wait_time
	battle_timer.start()
	await battle_timer.timeout
	
	

func enable_end_turn_button(is_enabled):
	if is_enabled:
		end_turn_button.disabled = false
		end_turn_button.visible = true
	else:
		end_turn_button.disabled = true
		end_turn_button.visible = false

	
	
