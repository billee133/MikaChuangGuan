extends Node
class_name CardEffectSystem

# 卡牌效果解析器
# 负责将卡牌的效果应用到关卡，并在关卡结束后清除

var _active_effects: Array = []
var _modifier_stack: Dictionary = {}
var _rule_flags: Dictionary = {}


func apply_card_effects(card_data: Dictionary) -> void:
	_active_effects.clear()
	_modifier_stack.clear()
	_rule_flags.clear()

	var effects: Array = card_data.get("effects", [])
	for effect in effects:
		var effect_type: String = effect.get("type", "")
		var params: Dictionary = effect.get("params", {})
		_apply_single_effect(effect_type, params)
		_active_effects.append(effect)


func _apply_single_effect(effect_type: String, params: Dictionary) -> void:
	match effect_type:
		"modify_gravity":
			_modifier_stack["gravity"] = params.get("multiplier", 1.0)
		"modify_speed":
			_modifier_stack["speed"] = params.get("multiplier", 1.0)
		"modify_attack":
			_modifier_stack["attack"] = params.get("multiplier", 1.0)
		"modify_hp":
			_modifier_stack["hp"] = params.get("multiplier", 1.0)
		"modify_jump":
			_modifier_stack["jump"] = params.get("multiplier", 1.0)
		"unlock_double_jump":
			_rule_flags["double_jump"] = true
		"unlock_dash_attack":
			_rule_flags["dash_attack"] = true
			_modifier_stack["dash_attack_damage"] = params.get("damage_multiplier", 3.0)
		"unlock_wall_jump":
			_rule_flags["wall_jump"] = true
		"rule_no_attack":
			_rule_flags["no_attack"] = true
		"rule_no_jump":
			_rule_flags["no_jump"] = true
		"rule_no_touch_ground":
			_rule_flags["no_touch_ground"] = true
		"rule_reverse_control":
			_rule_flags["reverse_control"] = true
		"rule_vision_limit":
			_rule_flags["vision_limit"] = true
			_modifier_stack["vision_radius"] = params.get("radius", 64)
		"spawn_extra_enemies":
			_rule_flags["extra_enemies"] = true
			_modifier_stack["extra_enemy_count"] = params.get("count", 3)
			_modifier_stack["extra_enemy_id"] = params.get("enemy_id", "slime")
		"spawn_obstacles":
			_rule_flags["extra_obstacles"] = true
			_modifier_stack["extra_obstacle_count"] = params.get("count", 3)
			_modifier_stack["extra_obstacle_type"] = params.get("type", "spike")
		"spawn_platforms":
			_rule_flags["extra_platforms"] = true
			_modifier_stack["extra_platform_count"] = params.get("count", 5)
		"bonus_score":
			_modifier_stack["score_multiplier"] = params.get("multiplier", 1.0)
		"bonus_coins":
			_modifier_stack["coins_multiplier"] = params.get("multiplier", 1.0)
		"extra_life":
			_rule_flags["regen_hp"] = true


func get_modifier(modifier_name: String, default_value: float = 1.0) -> float:
	return _modifier_stack.get(modifier_name, default_value)


func has_rule(rule_name: String) -> bool:
	return _rule_flags.get(rule_name, false)


func get_score_multiplier() -> float:
	return _modifier_stack.get("score_multiplier", 1.0)


func get_coins_multiplier() -> float:
	return _modifier_stack.get("coins_multiplier", 1.0)


func get_extra_enemy_config() -> Dictionary:
	return {
		"count": _modifier_stack.get("extra_enemy_count", 0),
		"id": _modifier_stack.get("extra_enemy_id", "slime")
	}


func get_extra_obstacle_config() -> Dictionary:
	return {
		"count": _modifier_stack.get("extra_obstacle_count", 0),
		"type": _modifier_stack.get("extra_obstacle_type", "spike")
	}


func clear_effects() -> void:
	_active_effects.clear()
	_modifier_stack.clear()
	_rule_flags.clear()
