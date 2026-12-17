
extends Node2D

const COLLISION_MASK_CARD = 1
const COLLISION_MASK_PLAYER_SLOT = 2

const HOVER_DURATION = 0.2
const DEFAULT_CARD_MOVE_SPEED = 0.1
const DEFAULT_CARD_SCALE = 0.8
const CARD_BIGGER_SCALE = 0.85
const HOVER_SCALE = Vector2(CARD_BIGGER_SCALE, CARD_BIGGER_SCALE)
const NORMAL_SCALE = Vector2(DEFAULT_CARD_SCALE, DEFAULT_CARD_SCALE)
const CARD_SMALER_SCALE = 0.6

var played_monster_card_this_turn = false
var screen_size
var card_being_dragged : Card = null
var is_hovering_on_card = false
@onready var _player_hand_reference = %PlayerHand
@onready var _inputManager = %InputManager
@onready var _battle_manager = %Battlemanager

var card_tweens = {}

var selected_monster


func _ready():
	screen_size = get_viewport_rect().size
	
	_inputManager.connect("left_mouse_button_released", on_left_click_released )


func _process(delta):
	if card_being_dragged:
		var mouse_pos = get_global_mouse_position()

		card_being_dragged.position = Vector2(
			clamp(mouse_pos.x, 0, screen_size.x),
			clamp(mouse_pos.y, 0, screen_size.y)
		)

func card_clicked(card) -> void:
	if card.card_slot_card_is_in:
		if _battle_manager.is_opponents_turn:
			return
			
		
			
		if card in _battle_manager.player_cards_that_attacked_this_turn:
			return
			
		if card.card_type != "Monster":
			return
			
		if _battle_manager.opponent_cards_on_battlefield.size() == 0:
			_battle_manager.direct_attack(card, "Player")
			
		else:
			select_card_for_battle(card)
	else:
		# Card in hand
		start_drag(card)

func select_card_for_battle(card) -> void:
	if selected_monster:
		if selected_monster == card:
			card.position.y += 20
			selected_monster = null
		else:
			selected_monster.position.y += 20
			selected_monster = card
			card.position.y -= 20
	else:
		
		selected_monster = card
		card.position.y -= 20

# DRAG AND DROP

func start_drag(card):
	card_being_dragged = card

	highlight_card(card, false)
	card.z_index = 3


func finish_drag():
	if card_being_dragged:
		var card : Card = card_being_dragged
		var card_slot_found = raycast_check_for_card_slot()

		if card_slot_found and not card_slot_found.card_in_slot:
			if card_being_dragged.card_type == card_slot_found.card_slot_type:
				if card.card_type == "Monster" && played_monster_card_this_turn:
					_player_hand_reference.add_card_to_hand(card_being_dragged, DEFAULT_CARD_MOVE_SPEED)
					card_being_dragged = null
					return
				
				_player_hand_reference.remove_card_from_hand(card_being_dragged)
				# Carta colocada em um slot vazio
				card.position = card_slot_found.position
				card_slot_found.card_in_slot = true
				card.z_index = 1
				is_hovering_on_card = false
				card.scale =Vector2( CARD_SMALER_SCALE, CARD_SMALER_SCALE)
				card.card_slot_card_is_in = card_slot_found
				card_slot_found.get_node("Area2D/CollisionShape2D").disabled = true
				
				if card_being_dragged.card_type == "Monster":
					_battle_manager.player_cards_on_battlefield.append(card)
					played_monster_card_this_turn = true
				
				if card_being_dragged.ability_script:
					
					card_being_dragged.ability_script.trigger_ability(_battle_manager, card_being_dragged, _inputManager, "card_placed")
				card_being_dragged = null

				return
		_player_hand_reference.add_card_to_hand(card_being_dragged, DEFAULT_CARD_MOVE_SPEED)
		card_being_dragged = null		
		highlight_card(card, false)
		
		
func unselect_selected_monster() ->void:
	if selected_monster:
		selected_monster.position.y +=	20	
		selected_monster = null
		
		
# SIGNALS

func connect_card_signals(card):
	card.connect("hovered", on_hovered_over_card)
	card.connect("hovered_off", on_hovered_off_card)
	
	
func on_left_click_released():
	if card_being_dragged:
		finish_drag()


func on_hovered_over_card(card):
	if card.card_slot_card_is_in:
		return
	
	if !is_hovering_on_card and !card_being_dragged:
		highlight_card(card, true)
		is_hovering_on_card = true


func on_hovered_off_card(card : Card):
	if !card.defeated:
		if !card.card_slot_card_is_in:
			if !card_being_dragged:
				highlight_card(card, false)

				var new_card_hovered = raycast_check_for_card()

				if new_card_hovered:
					highlight_card(new_card_hovered, true)
				else:
					is_hovering_on_card = false


# HIGHLIGHT / TWEEN

func highlight_card(card, hovered):
	if card_tweens.has(card):
		card_tweens[card].kill()

	var tween = create_tween()
	card_tweens[card] = tween

	card.z_index = 2 if hovered else 1

	var target_scale = HOVER_SCALE if hovered else NORMAL_SCALE

	tween.tween_property(
		card,
		"scale",
		target_scale,
		HOVER_DURATION
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


# RAYCAST

func raycast_check_for_card():
	var space_state = get_world_2d().direct_space_state

	var parameters: PhysicsPointQueryParameters2D = PhysicsPointQueryParameters2D.new()

	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collision_mask = COLLISION_MASK_CARD

	var result: Array[Dictionary] = space_state.intersect_point(parameters)

	if result.size() > 0:
		return get_card_with_highest_z_index(result)

	return null

func raycast_check_for_card_slot():
	var space_state = get_world_2d().direct_space_state

	var parameters = PhysicsPointQueryParameters2D.new()

	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true

	# Detectar somente slots do jogador
	parameters.collision_mask = COLLISION_MASK_PLAYER_SLOT

	var result = space_state.intersect_point(parameters)

	if result.size() > 0:
		var slot = result[0].collider.get_parent()
		return slot

	return null


func get_card_with_highest_z_index(cards: Array[Dictionary]):
	var highest_z_card = cards[0].collider.get_parent()
	var highest_z_index = highest_z_card.z_index

	for i in range(1, cards.size()):
		var current_card = cards[i].collider.get_parent()

		if current_card.z_index > highest_z_index:
			highest_z_card = current_card
			highest_z_index = current_card.z_index

	return highest_z_card
	
func reset_played_monster() -> void:
	played_monster_card_this_turn = false
