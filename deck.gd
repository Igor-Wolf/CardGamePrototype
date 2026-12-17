class_name Deck extends Node2D

@onready var _cardManager = %cardManager
@onready var _player_hand = %PlayerHand
@onready var _deck = %Deck


var player_deck = ["Knight", "Archer", "Knight", "Demon", "Soldier", "Soldier", "Soldier", "Tornado"]
var card_database_reference
var drawn_card_this_turn = false

const CARD_SCENE_PATH = "res://Scenes/card.tscn"
const CARD_DRAW_SPEED = 0.2
const STARTING_HAND_SIZE = 5



# Called when the node enters the scene tree for the first time.
func _ready():
	player_deck.shuffle()
	_deck.get_node("RichTextLabel").set_deferred("text", str(player_deck.size()))
	
	card_database_reference = preload("res://card_database.gd")
	
	for i in range(STARTING_HAND_SIZE):
		draw_card()
		drawn_card_this_turn = false
	drawn_card_this_turn = true




func draw_card():
	if drawn_card_this_turn:
		return
	drawn_card_this_turn = true
	var card_drawn_name = player_deck[0]
	player_deck.erase(card_drawn_name)
	_deck.get_node("RichTextLabel").set_deferred("text", str(player_deck.size()))
	
	if player_deck.size() == 0:
		_deck.get_node("Area2D/CollisionShape2D").set_deferred("disabled", true)
		_deck.get_node("Sprite2D").set_deferred("visible", false)
		_deck.get_node("RichTextLabel").set_deferred("visible", false)

	
	
	var card_scene = preload(CARD_SCENE_PATH)
	var new_card : Card= card_scene.instantiate()
	var card_image_path = "res://Assets/CardImages/" +card_drawn_name+ ".jpeg"
	new_card.get_node("Control/TextureRect").texture = load(card_image_path)
	new_card.card_type = card_database_reference.CARDS[card_drawn_name][2]
	
	if new_card.card_type == "Monster":
		new_card.health = card_database_reference.CARDS[card_drawn_name][1]
		new_card.attack = card_database_reference.CARDS[card_drawn_name][0]
		new_card.get_node("Attack").text = str(new_card.attack)
		new_card.get_node("Health").text = str(new_card.health)
	else:
		new_card.get_node("Attack").visible = false
		new_card.get_node("Health").visible = false
		
	var new_card_ability_script_path = card_database_reference.CARDS[card_drawn_name][3]
	if new_card_ability_script_path:
		new_card.ability_script = load(new_card_ability_script_path).new()
		new_card.get_node("Ability").text = card_database_reference.CARDS[card_drawn_name][4]
	else:
		new_card.get_node("Ability").visible = false

		

	_cardManager.add_child(new_card)
	new_card.name = "Card"
	_player_hand.add_card_to_hand(new_card, CARD_DRAW_SPEED)
	new_card.get_node("AnimationPlayer").play("card_flip")
		
		
func reset_drawn() -> void:
	drawn_card_this_turn = false
