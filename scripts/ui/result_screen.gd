extends Control

# 关卡结算画面


@onready var title_label: Label = $TitleLabel
@onready var score_label: Label = $ScoreLabel
@onready var coin_label: Label = $CoinLabel
@onready var hit_label: Label = $HitLabel
@onready var time_label: Label = $TimeLabel
@onready var bonus_label: Label = $BonusLabel
@onready var continue_button: Button = $ContinueButton


func _ready() -> void:
	var result: Dictionary = Globals.battle_result
	var cleared: bool = result.get("cleared", false)

	if cleared:
		title_label.text = "通关成功!"
		title_label.modulate = Color(0.27, 1.0, 0.27, 1)

		var score: int = result.get("score", 0)
		var coins: int = result.get("coins", 0)
		var max_hit: int = result.get("max_hit", 0)
		var clear_time: float = result.get("clear_time", 0)
		var no_damage: bool = result.get("no_damage", false)
		var full_collect: bool = result.get("full_collect", false)

		score_label.text = "积分: +" + str(score)
		coin_label.text = "铜币: +" + str(coins)
		hit_label.text = "最大连击: " + str(max_hit)
		time_label.text = "用时: " + str(int(clear_time)) + "s"

		var bonuses: Array = []
		if no_damage:
			bonuses.append("★ 无伤通关 ×1.5")
		if full_collect:
			bonuses.append("★ 全收集 ×1.2")
		if clear_time <= 60:
			bonuses.append("★ 速通 ×1.3")
		bonus_label.text = "\n".join(bonuses)

		Globals.player_data.score += score
		Globals.player_data.coins += coins

		var stage_id: String = result.get("stage_id", "")
		var stars: int = 1
		if no_damage:
			stars += 1
		if clear_time <= 60:
			stars += 1

		if not Globals.stage_progress.has(stage_id):
			Globals.stage_progress[stage_id] = {
				"cleared": true,
				"stars": stars,
				"best_score": score
			}
		else:
			var existing: Dictionary = Globals.stage_progress[stage_id]
			existing["cleared"] = true
			existing["stars"] = max(existing.get("stars", 0), stars)
			existing["best_score"] = max(existing.get("best_score", 0), score)

		EventBus.stage_cleared.emit(stage_id, score, stars)
	else:
		title_label.text = "挑战失败..."
		title_label.modulate = Color(1.0, 0.27, 0.27, 1)
		score_label.text = ""
		coin_label.text = ""
		hit_label.text = ""
		time_label.text = ""
		bonus_label.text = "下次一定能行!"

	continue_button.pressed.connect(func():
		get_tree().change_scene_to_file("res://scenes/WorldMapScene.tscn")
	)

	Globals.save_game()
