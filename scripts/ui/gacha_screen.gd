extends Control

# 抽卡画面 (卡池抽卡)


@onready var coin_label: Label = $CoinLabel
@onready var common_draw: Button = $CommonDraw
@onready var rare_draw: Button = $RareDraw
@onready var back_button: Button = $BackButton

var _card_manager: CardManager


func _ready() -> void:
	_card_manager = CardManager.new()
	add_child(_card_manager)

	_update_display()
	common_draw.pressed.connect(_on_common_draw.bind("common"))
	rare_draw.pressed.connect(_on_rare_draw.bind("rare"))
	back_button.pressed.connect(func():
		get_tree().change_scene_to_file("res://scenes/WorldMapScene.tscn")
	)


func _update_display() -> void:
	var coins: int = Globals.player_data.get("coins", 0)
	var diamonds: int = Globals.player_data.get("diamonds", 0)
	coin_label.text = "铜币: " + str(coins) + " | 钻石: " + str(diamonds)


func _on_common_draw(_pool_id: String) -> void:
	if Globals.player_data.coins < 1000:
		coin_label.text = "铜币不足!"
		return

	Globals.player_data.coins -= 1000
	var card: Dictionary = _card_manager.draw_card("common")
	_card_manager.add_card_to_inventory(card.get("id", ""))
	EventBus.card_drawn.emit(card.get("id", ""), card.get("rarity", "N"))
	Globals.save_game()
	_update_display()


func _on_rare_draw(_pool_id: String) -> void:
	if Globals.player_data.diamonds < 150:
		coin_label.text = "钻石不足!"
		return

	Globals.player_data.diamonds -= 150
	var card: Dictionary = _card_manager.draw_card("rare")
	_card_manager.add_card_to_inventory(card.get("id", ""))
	EventBus.card_drawn.emit(card.get("id", ""), card.get("rarity", "N"))
	Globals.save_game()
	_update_display()
