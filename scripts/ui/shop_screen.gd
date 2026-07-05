extends Control

# 商城画面


@onready var score_label: Label = $ScoreLabel
@onready var item_list: VBoxContainer = $ItemList
@onready var back_button: Button = $BackButton


func _ready() -> void:
	_update_score_display()

	var shop_config: Dictionary = Globals.get_shop_config()
	var categories: Array = shop_config.get("categories", [])

	for category in categories:
		var cat_label: Label = Label.new()
		cat_label.text = "--- " + category.get("name", "") + " ---"
		cat_label.add_theme_font_size_override("font_size", 20)
		cat_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		item_list.add_child(cat_label)

		for item in category.get("items", []):
			var item_btn: Button = Button.new()
			var cost: Dictionary = item.get("cost", {})
			var cost_type: String = cost.get("type", "score")
			var cost_amount: int = cost.get("amount", 0)
			var owned: bool = item.get("id", "") in Globals.unlocked_skins

			if owned:
				item_btn.text = item.get("name", "") + " [已拥有]"
				item_btn.disabled = true
			else:
				var cost_name: String = "积分" if cost_type == "score" else "钻石"
				item_btn.text = item.get("name", "") + " - " + str(cost_amount) + cost_name
				item_btn.pressed.connect(_on_item_pressed.bind(item))

			item_list.add_child(item_btn)

	back_button.pressed.connect(func():
		get_tree().change_scene_to_file("res://scenes/WorldMapScene.tscn")
	)


func _update_score_display() -> void:
	score_label.text = "积分: " + str(Globals.player_data.score)


func _on_item_pressed(item: Dictionary) -> void:
	var cost: Dictionary = item.get("cost", {})
	var cost_type: String = cost.get("type", "score")
	var cost_amount: int = cost.get("amount", 0)
	var item_id: String = item.get("id", "")

	var current_amount: int = Globals.player_data.get(cost_type, 0)
	if current_amount < cost_amount:
		score_label.text = "积分不足!"
		return

	Globals.player_data[cost_type] = current_amount - cost_amount
	Globals.unlocked_skins.append(item_id)
	Globals.save_game()

	_update_score_display()
	get_tree().reload_current_scene()
