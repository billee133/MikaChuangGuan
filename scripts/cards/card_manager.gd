extends Node
class_name CardManager

# 卡牌管理器 - 抽卡、卡牌数据查询


func draw_card(pool_id: String) -> Dictionary:
	var config: Dictionary = Globals.get_gacha_config()
	if config.is_empty() or not config.get("pools", {}).has(pool_id):
		push_error("Invalid gacha pool: " + pool_id)
		return {}

	var pool: Dictionary = config["pools"][pool_id]
	var probs: Dictionary = pool["probabilities"]
	var pity: Dictionary = pool.get("pity", {})
	var counter: Dictionary = Globals.gacha_counters.get(pool_id, { "counter": 0 })

	var rarity: String = _determine_rarity(probs, pity, counter)
	Globals.gacha_counters[pool_id]["counter"] = counter.get("counter", 0) + 1

	var card: Dictionary = _pick_random_card(pool_id, rarity)
	if card.is_empty():
		card = _get_fallback_card(rarity)

	card["_rarity"] = rarity
	return card


func _determine_rarity(probs: Dictionary, pity: Dictionary, counter: Dictionary) -> String:
	var current_count: int = counter.get("counter", 0) + 1

	var rarity_order: Array = ["SSR", "SR", "R", "N"]
	for rarity in rarity_order:
		if pity.has(rarity):
			var pity_count: int = pity[rarity]["count"]
			if current_count >= pity_count:
				Globals.gacha_counters["common"]["counter"] = 0
				return rarity

	var rand_val: float = randf()
	var cumulative: float = 0.0
	for rarity in rarity_order:
		if probs.has(rarity):
			cumulative += probs[rarity]
			if rand_val < cumulative:
				return rarity

	return "N"


func _pick_random_card(pool_id: String, rarity: String) -> Dictionary:
	var card_db: Dictionary = Globals.get_card_db()
	var all_cards: Array = card_db.get("cards", [])
	var filtered: Array = []

	for card in all_cards:
		var pools: Array = card.get("pools", [])
		if rarity == card.get("rarity", "") and pool_id in pools:
			filtered.append(card)

	if filtered.is_empty():
		return {}

	var chosen: Dictionary = filtered[randi() % filtered.size()]
	return chosen.duplicate()


func _get_fallback_card(rarity: String) -> Dictionary:
	return {
		"id": "card_000",
		"name": "空白卡",
		"rarity": rarity,
		"type": "buff",
		"description": "什么效果也没有",
		"effects": [],
		"score_multiplier": 1.0,
		"max_level": 1
	}


func get_card_by_id(card_id: String) -> Dictionary:
	var card_db: Dictionary = Globals.get_card_db()
	for card in card_db.get("cards", []):
		if card.get("id", "") == card_id:
			return card.duplicate()
	return {}


func get_card_level(card_id: String) -> int:
	for card in Globals.owned_cards:
		if card.get("id", "") == card_id:
			return card.get("level", 1)
	return 1


func add_card_to_inventory(card_id: String) -> void:
	for card in Globals.owned_cards:
		if card.get("id", "") == card_id:
			card["count"] = card.get("count", 0) + 1
			EventBus.card_duplicate.emit(card_id, card["count"])
			return

	Globals.owned_cards.append({
		"id": card_id,
		"count": 1,
		"level": 1,
		"is_favorite": false
	})
