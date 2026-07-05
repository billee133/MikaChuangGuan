extends Control


func _ready() -> void:
	$StartButton.pressed.connect(_on_start)
	$ContinueButton.pressed.connect(_on_continue)
	if Globals.load_game():
		$ContinueButton.disabled = false
		$ContinueButton.text = "继续游戏"


func _on_start() -> void:
	Globals.player_data = {
		"name": "冒险者", "coins": 1000000, "diamonds": 1000000,
		"score": 0, "stardust": 0, "exp": 0, "level": 1
	}
	Globals.owned_cards = []
	Globals.stage_progress = {}
	Globals.gacha_counters = {
		"common": { "counter": 0, "pity_rarity": "" },
		"rare": { "counter": 0, "pity_rarity": "" },
		"limited": { "counter": 0, "pity_rarity": "", "pool_id": "" }
	}
	Globals.save_game()
	get_tree().change_scene_to_file("res://scenes/WorldMapScene.tscn")


func _on_continue() -> void:
	get_tree().change_scene_to_file("res://scenes/WorldMapScene.tscn")
