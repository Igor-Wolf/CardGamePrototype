class_name Deck extends Node2D

@onready var _cardManager = %cardManager
@onready var _player_hand = %PlayerHand
@onready var _deck = %Deck


var player_deck = ["Knight", "Archer", "Knight", "Demon", "Soldier"]
var card_database_reference

const CARD_SCENE_PATH = "res://Scenes/card.tscn"
const CARD_DRAW_SPEED = 0.2



# Called when the node enters the scene tree for the first time.
func _ready():
	player_deck.shuffle()
	_deck.get_node("RichTextLabel").set_deferred("text", str(player_deck.size()))
	
	card_database_reference = preload("res://card_database.gd")


func draw_card():
	var card_drawn_name = player_deck[0]
	player_deck.erase(card_drawn_name)
	_deck.get_node("RichTextLabel").set_deferred("text", str(player_deck.size()))
	
	if player_deck.size() == 0:
		_deck.get_node("Area2D/CollisionShape2D").set_deferred("disabled", true)
		_deck.get_node("Sprite2D").set_deferred("visible", false)
		_deck.get_node("RichTextLabel").set_deferred("visible", false)

	
	
	var card_scene = preload(CARD_SCENE_PATH)
	var new_card = card_scene.instantiate()
	var card_image_path = "res://Assets/CardImages/" + card_drawn_name + ".jpeg"

	new_card.get_node("Control/TextureRect").texture = load(card_image_path)
	new_card.get_node("Attack").text = str(card_database_reference.CARDS[card_drawn_name][0])
	new_card.get_node("Health").text = str(card_database_reference.CARDS[card_drawn_name][1])

	_cardManager.add_child(new_card)
	new_card.name = "Card"
	_player_hand.add_card_to_hand(new_card, CARD_DRAW_SPEED)
	new_card.get_node("AnimationPlayer").play("card_flip")
		
