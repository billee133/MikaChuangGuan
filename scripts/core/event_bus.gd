extends Node

# 全局事件总线 (Autoload)
# 用于模块间解耦通信


signal card_drawn(card_id: String, rarity: String)
signal card_selected(card_id: String)
signal stage_cleared(stage_id: String, score: int, stars: int)
signal currency_changed(currency_type: String, delta: int, new_amount: int)
signal card_duplicate(card_id: String, duplicate_count: int)
signal achievement_unlocked(achievement_id: String)
signal skin_equipped(skin_type: String, skin_id: String)
signal player_level_up(new_level: int)
signal scene_change_requested(to_scene: String, data: Dictionary)
