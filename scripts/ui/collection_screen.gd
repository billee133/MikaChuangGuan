extends Control

# 卡牌图鉴画面


@onready var progress_label: Label = $ProgressLabel
@onready var card_grid: GridContainer = $CardGrid
@onready var back_button: Button = $BackButton


func _ready() -> void:
	var card_db: Dictionary = Globals.get_card_db()
	var all_cards: Array = card_db.get("cards", [])
	var total: int = all_cards.size()

	var owned_ids: Array = []
	for card in Globals.owned_cards:
		owned_ids.append(card.get("id", ""))

	progress_label.text = "收集进度: " + str(owned_ids.size()) + "/" + str(total)

	for card_data in all_cards:
		var card_id: String = card_data.get("id", "")
		var is_owned: bool = card_id in owned_ids

		var card_btn: Button = Button.new()
		if is_owned:
			var rarity: String = card_data.get("rarity", "N")
			var level: int = 1
			for c in Globals.owned_cards:
				if c.get("id", "") == card_id:
					level = c.get("level", 1)
			card_btn.text = card_data.get("name", "") + "\n[" + rarity + "]\nLv." + str(level)
		else:
			card_btn.text = "?"
			card_btn.disabled = true

		card_btn.custom_minimum_size = Vector2(120, 80)
		card_grid.add_child(card_btn)

	back_button.pressed.connect(func():
		get_tree().change_scene_to_file("res://scenes/WorldMapScene.tscn")
	)
