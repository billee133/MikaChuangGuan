extends Node2D

@onready var _player = $Player
@onready var _card_effects = $CardEffects
@onready var _level_gen = $LevelGen
@onready var hp_label: Label = $UI/HPLabel
@onready var coin_label: Label = $UI/CoinLabel
@onready var score_label: Label = $UI/ScoreLabel
@onready var time_label: Label = $UI/TimeLabel
@onready var hit_label: Label = $UI/HitLabel
@onready var tile_map: TileMap = $TileMap
@onready var enemy_spawns: Node2D = $EnemySpawnPoints
@onready var collectibles: Node2D = $Collectibles

var _stage_config: Dictionary = {}
var _current_score: int = 0
var _stage_coins: int = 0
var _full_collect: bool = false
var _has_debuff_card: bool = false
var _is_no_card_challenge: bool = false
var _goal: Node2D


func _ready() -> void:
	print("BattleScene _ready")
	_stage_config = _find_stage_config()
	if _stage_config.is_empty():
		return

	var layout: Dictionary = _stage_config.get("layout", {})
	if layout.is_empty():
		return

	var result: Dictionary = _level_gen.build_level(_stage_config, tile_map, enemy_spawns, collectibles)
	_player.position = result.get("player_start", Vector2(100, 400))
	_level_gen.spawn_enemies(_stage_config)
	_level_gen.spawn_coins(_stage_config)
	_goal = _level_gen.spawn_goal(layout)
	add_child(_goal)

	var cam: Camera2D = _player.get_node("Camera2D")
	if cam:
		cam.enabled = true
		cam.make_current()
		var gw: int = layout.get("world_width", 60)
		var gy: int = layout.get("ground_y", 35)
		cam.limit_left = 0
		cam.limit_right = gw * 16
		cam.limit_top = -200
		cam.limit_bottom = (gy + 5) * 16

	_apply_card_effects()
	_stage_coins = _stage_config.get("collectibles", {}).get("coins", 200)
	_stage_coins += _stage_config.get("collectibles", {}).get("hidden_coins", 0)
	Globals.battle_result = {}


func _find_stage_config() -> Dictionary:
	var db: Dictionary = Globals.get_stage_db()
	for w in db.get("worlds", []):
		for s in w.get("stages", []):
			if s.get("id", "") == Globals.current_stage_id:
				return s.duplicate(true)
	return {}


func _apply_card_effects() -> void:
	if Globals.selected_card_id.is_empty():
		_is_no_card_challenge = true
		return

	var card_mgr = load("res://scripts/cards/card_manager.gd").new()
	var card_data: Dictionary = card_mgr.get_card_by_id(Globals.selected_card_id)
	card_mgr.queue_free()
	if card_data.is_empty():
		return

	_card_effects.apply_card_effects(card_data)
	if _player and _player.has_method("set_card_effects"):
		_player.set_card_effects(_card_effects)

	_player.max_hp = int(_player.max_hp * _card_effects.get_modifier("hp", 1.0))
	_player.current_hp = _player.max_hp
	_player.attack_power = int(_player.attack_power * _card_effects.get_modifier("attack", 1.0))

	if card_data.get("type", "") in ["debuff", "rule"]:
		_has_debuff_card = true

	var gy: int = _stage_config.get("layout", {}).get("ground_y", 35)
	_level_gen.spawn_extra_enemies(_card_effects, gy)


func _process(delta: float) -> void:
	if not is_instance_valid(_player):
		return

	hp_label.text = "HP: " + str(_player.current_hp) + "/" + str(_player.max_hp)
	coin_label.text = "金币: " + str(_player._coins_collected)
	hit_label.text = "HIT: " + str(_player._hit_count)

	var elapsed: float = _player.get_clear_time()
	var mins: int = int(elapsed / 60.0)
	var secs: int = int(elapsed) % 60
	time_label.text = "时间: %d:%02d" % [mins, secs]

	_current_score = _calculate_score(elapsed)
	score_label.text = "积分: " + str(_current_score)

	if Input.is_action_just_pressed("ui_cancel"):
		_on_stage_finished(false)


func _calculate_score(elapsed: float) -> int:
	var base: int = _stage_config.get("base_score", 1000)
	var mult: float = 1.0
	var hits: int = _player._hit_count
	if hits >= 50: mult *= 1.5
	elif hits >= 30: mult *= 1.2
	elif hits >= 10: mult *= 1.1
	if not _player._took_damage: mult *= 1.5
	if elapsed <= _stage_config.get("time_bonus_threshold", 60): mult *= 1.3
	if _player._coins_collected >= _stage_coins:
		_full_collect = true
		mult *= 1.2
	if _has_debuff_card: mult *= 1.5
	if _is_no_card_challenge: mult *= 2.0
	mult *= _card_effects.get_score_multiplier()
	return int(base * mult)


func _on_goal_reached() -> void:
	_on_stage_finished(true)


func _on_stage_finished(cleared: bool) -> void:
	var cm: float = _card_effects.get_coins_multiplier()
	var boss: bool = _stage_config.get("type", "") == "boss"
	var bd: int = 30 if cleared and boss else (10 if cleared else 0)

	Globals.battle_result = {
		"cleared": cleared,
		"stage_id": Globals.current_stage_id,
		"score": _current_score if cleared else 0,
		"coins": int(_player._coins_collected * cm),
		"diamonds": bd,
		"max_hit": _player._hit_count,
		"no_damage": not _player._took_damage,
		"full_collect": _full_collect,
		"clear_time": _player.get_clear_time(),
		"card_used": Globals.selected_card_id
	}

	_card_effects.clear_effects()
	get_tree().change_scene_to_file("res://scenes/ResultScene.tscn")
