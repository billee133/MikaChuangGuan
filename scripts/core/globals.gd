extends Node

# 全局游戏状态管理 (Autoload)
# 所有跨场景数据统一管理，避免单例滥用

# ===== 玩家数据 =====
var player_data: Dictionary = {
	"name": "冒险者",
	"coins": 0,
	"diamonds": 0,
	"score": 0,
	"stardust": 0,
	"exp": 0,
	"level": 1
}

# ===== 持有卡牌 =====
# Array of { "id": String, "count": int, "level": int, "is_favorite": bool }
var owned_cards: Array = []

# ===== 进度 =====
# Dictionary: { "world_id-stage_id": { "cleared": bool, "stars": int, "best_score": int } }
var stage_progress: Dictionary = {}

# ===== 解锁内容 =====
var unlocked_characters: Array = ["hero_001"]
var current_character: String = "hero_001"
var unlocked_skins: Array = []
var equipped_skins: Dictionary = {}

# ===== 抽卡计数器 =====
var gacha_counters: Dictionary = {
	"common": { "counter": 0, "pity_rarity": "" },
	"rare": { "counter": 0, "pity_rarity": "" },
	"limited": { "counter": 0, "pity_rarity": "", "pool_id": "" }
}

# ===== 成就 =====
var achievements: Dictionary = {}

# ===== 设置 =====
var settings: Dictionary = {
	"sfx_volume": 0.8,
	"music_volume": 0.6,
	"language": "zh"
}

# ===== 运行时临时数据 (不存档) =====
var current_stage_id: String = ""
var selected_card_id: String = ""
var selected_card_level: int = 1
var battle_result: Dictionary = {}

# ===== 数据缓存 =====
var _card_db: Dictionary = {}
var _stage_db: Dictionary = {}
var _gacha_config: Dictionary = {}
var _shop_config: Dictionary = {}


func _ready() -> void:
	_load_data_files()


func _load_data_files() -> void:
	_card_db = _load_json("res://data/cards.json")
	_stage_db = _load_json("res://data/stages.json")
	_gacha_config = _load_json("res://data/gacha.json")
	_shop_config = _load_json("res://data/shop.json")


func _load_json(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Failed to load: " + path)
		return {}
	var json := JSON.new()
	var parse := json.parse(file.get_as_text())
	file.close()
	if parse != OK:
		push_error("JSON parse error in: " + path)
		return {}
	return json.data


func get_card_db() -> Dictionary:
	return _card_db


func get_stage_db() -> Dictionary:
	return _stage_db


func get_gacha_config() -> Dictionary:
	return _gacha_config


func get_shop_config() -> Dictionary:
	return _shop_config


func save_game() -> void:
	var save_data: Dictionary = {
		"version": 1,
		"player": player_data,
		"cards": owned_cards,
		"progress": stage_progress,
		"unlocked_characters": unlocked_characters,
		"current_character": current_character,
		"unlocked_skins": unlocked_skins,
		"equipped_skins": equipped_skins,
		"gacha_counters": gacha_counters,
		"achievements": achievements,
		"settings": settings
	}
	var file := FileAccess.open("user://save.dat", FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_data))
		file.close()


func load_game() -> bool:
	if not FileAccess.file_exists("user://save.dat"):
		return false
	var file := FileAccess.open("user://save.dat", FileAccess.READ)
	if file == null:
		return false
	var json := JSON.new()
	var parse := json.parse(file.get_as_text())
	file.close()
	if parse != OK:
		return false
	var data: Dictionary = json.data
	player_data = data.get("player", player_data)
	owned_cards = data.get("cards", owned_cards)
	stage_progress = data.get("progress", stage_progress)
	unlocked_characters = data.get("unlocked_characters", unlocked_characters)
	current_character = data.get("current_character", current_character)
	unlocked_skins = data.get("unlocked_skins", unlocked_skins)
	equipped_skins = data.get("equipped_skins", equipped_skins)
	gacha_counters = data.get("gacha_counters", gacha_counters)
	achievements = data.get("achievements", achievements)
	settings = data.get("settings", settings)
	return true
