extends Node
class_name LevelGenerator

var _enemy_scene: PackedScene
var _coin_scene: PackedScene
var _goal_scene: PackedScene
var _parent: Node2D


func build_level(stage_config: Dictionary, tile_map: TileMap,
	enemy_spawns: Node2D, collectibles_container: Node2D) -> Dictionary:
	_enemy_scene = preload("res://scenes/Enemy.tscn")
	_coin_scene = preload("res://scenes/Coin.tscn")
	_goal_scene = preload("res://scenes/Goal.tscn")
	_parent = tile_map.get_parent()

	var layout: Dictionary = stage_config.get("layout", {})
	if layout.is_empty():
		return { "player_start": Vector2(100, 400), "goal_pos": Vector2(600, 400) }

	_setup_tileset(tile_map)
	_build_ground(layout, tile_map)
	_build_platforms(layout, tile_map)
	_build_ceilings(layout, tile_map)
	_build_decorations(layout, tile_map)
	_build_collision_bodies(layout, tile_map)

	var ps = layout.get("player_start", { "x": 2, "y": 33 })
	var result: Dictionary = {
		"player_start": Vector2(ps.get("x", 2) * 16, ps.get("y", 33) * 16),
		"goal_pos": _to_world(layout.get("goal", { "x": 58, "y": 33 })),
	}
	return result


func _setup_tileset(tile_map: TileMap) -> void:
	var tex: Texture2D = load("res://assets/sprites/tilesets/tileset_forest.png")
	if not tex:
		return

	var ts := TileSet.new()
	var src := TileSetAtlasSource.new()
	src.texture = tex
	src.texture_region_size = Vector2i(16, 16)

	for row in range(3):
		for col in range(3):
			src.create_tile(Vector2i(col, row))

	ts.add_source(src, 0)
	tile_map.tile_set = ts


func _build_ground(layout: Dictionary, tile_map: TileMap) -> void:
	var gy: int = layout.get("ground_y", 35)
	var ww: int = layout.get("world_width", 60)
	var segs: Array = layout.get("ground_segments", [])
	var gaps: Array = layout.get("gaps", [])

	var gs: Dictionary = {}
	for gap in gaps:
		var gx: int = gap.get("x", 0)
		for xi in range(gx, gx + gap.get("width", 1)):
			gs[xi] = true

	for seg in segs:
		for x in range(seg.get("start", 0), seg.get("end", ww)):
			if gs.has(x):
				continue
			tile_map.set_cell(0, Vector2i(x, gy), 0, Vector2i(0, 0), 0)
			for dy in range(1, 5):
				tile_map.set_cell(0, Vector2i(x, gy + dy), 0, Vector2i(0, 1), 0)


func _build_platforms(layout: Dictionary, tile_map: TileMap) -> void:
	for plat in layout.get("platforms", []):
		for x in range(plat.get("x", 0), plat.get("x", 0) + plat.get("w", 3)):
			tile_map.set_cell(0, Vector2i(x, plat.get("y", 0)), 0, Vector2i(1, 1), 0)


func _build_ceilings(layout: Dictionary, tile_map: TileMap) -> void:
	for ceiling in layout.get("ceilings", []):
		for x in range(ceiling.get("x", 0), ceiling.get("x", 0) + ceiling.get("w", 3)):
			tile_map.set_cell(0, Vector2i(x, ceiling.get("y", 0)), 0, Vector2i(0, 1), 0)


func _build_decorations(layout: Dictionary, tile_map: TileMap) -> void:
	for dec in layout.get("decorations", []):
		tile_map.set_cell(0, Vector2i(dec.get("x", 0), dec.get("y", 0)), 0, Vector2i(2, 2), 0)


func _build_collision_bodies(layout: Dictionary, tile_map: TileMap) -> void:
	"""用 StaticBody2D 替代 TileSet 物理碰撞"""
	var gy: int = layout.get("ground_y", 35)
	var ww: int = layout.get("world_width", 60)
	var segs: Array = layout.get("ground_segments", [])
	var gaps: Array = layout.get("gaps", [])

	var gs: Dictionary = {}
	for gap in gaps:
		for xi in range(gap.get("x", 0), gap.get("x", 0) + gap.get("width", 1)):
			gs[xi] = true

	for seg in segs:
		var sx: int = seg.get("start", 0)
		var ex: int = seg.get("end", ww)
		var seg_start: int = -1
		for x in range(sx, ex):
			if gs.has(x):
				if seg_start >= 0:
					_make_floor(seg_start, x - 1, gy, 5)
					seg_start = -1
			else:
				if seg_start < 0:
					seg_start = x
		if seg_start >= 0:
			_make_floor(seg_start, ex - 1, gy, 5)

	for plat in layout.get("platforms", []):
		var px: int = plat.get("x", 0)
		var py: int = plat.get("y", 0)
		var pw: int = plat.get("w", 3)
		_make_floor(px, px + pw - 1, py, 1)

	for ceiling in layout.get("ceilings", []):
		var cx: int = ceiling.get("x", 0)
		var cy: int = ceiling.get("y", 0)
		var cw: int = ceiling.get("w", 3)
		_make_wall(cx, cx + cw - 1, cy, cy - 3)


func _make_floor(x1: int, x2: int, y: int, height: int) -> void:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2((x2 - x1 + 1) * 16, height * 16)
	shape.shape = rect
	shape.position = Vector2(0, height * 8)
	body.add_child(shape)
	body.position = Vector2((x1 + x2 + 1) * 8, y * 16)
	_parent.add_child(body)


func _make_wall(x1: int, x2: int, y1: int, y2: int) -> void:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	var h: int = abs(y2 - y1) + 1
	rect.size = Vector2((x2 - x1 + 1) * 16, h * 16)
	shape.shape = rect
	shape.position = Vector2(0, -h * 8)
	body.add_child(shape)
	body.position = Vector2((x1 + x2 + 1) * 8, y1 * 16)
	_parent.add_child(body)


func spawn_enemies(stage_config: Dictionary) -> void:
	for entry in stage_config.get("enemies", []):
		var eid: String = entry.get("id", "slime")
		for i in range(entry.get("count", 1)):
			var enemy: EnemyBase = _enemy_scene.instantiate()
			enemy.enemy_id = eid
			var edb: Dictionary = Globals.get_stage_db().get("enemies", {})
			var ec: Dictionary = edb.get(eid, {})
			enemy.hp = ec.get("hp", 20)
			enemy.attack_power = ec.get("attack", 5)
			enemy.move_speed = 20.0 if ec.get("speed") == "slow" else 40.0
			enemy.score_reward = ec.get("score_reward", 50)
			var gy: int = stage_config.get("layout", {}).get("ground_y", 35)
			enemy.position = Vector2((4 + randi() % 48 + i * 2) * 16, (gy - 2) * 16)
			enemy.patrol_left = enemy.position.x - 48
			enemy.patrol_right = enemy.position.x + 48
			_parent.add_child(enemy)


func spawn_extra_enemies(effect_system, ground_y: int) -> void:
	if effect_system and effect_system.has_rule("extra_enemies"):
		var extra: Dictionary = effect_system.get_extra_enemy_config()
		for i in range(extra.get("count", 0)):
			var enemy: EnemyBase = _enemy_scene.instantiate()
			enemy.enemy_id = extra.get("id", "slime")
			enemy.position = Vector2(300 + i * 150 + randi() % 100, (ground_y - 2) * 16)
			_parent.add_child(enemy)


func spawn_coins(stage_config: Dictionary) -> void:
	var coins: int = stage_config.get("collectibles", {}).get("coins", 200)
	var hidden: int = stage_config.get("collectibles", {}).get("hidden_coins", 0)
	var gy: int = stage_config.get("layout", {}).get("ground_y", 35)

	var cc: int = int(coins / 10.0)
	for i in range(cc):
		var coin := _coin_scene.instantiate()
		coin.position = Vector2(60 + randi() % 680, (gy - 8) * 16 + randi() % 100)
		_parent.add_child(coin)

	for i in range(int(hidden / 25.0)):
		var coin := _coin_scene.instantiate()
		coin.position = Vector2(100 + randi() % 700, (gy - 10) * 16 + randi() % 50)
		_parent.add_child(coin)


func spawn_goal(layout: Dictionary) -> Node2D:
	var gp: Dictionary = layout.get("goal", { "x": 58, "y": 33 })
	var goal: Node2D = _goal_scene.instantiate()
	goal.position = Vector2(gp.get("x", 58) * 16, gp.get("y", 33) * 16)
	return goal


func _to_world(tp: Dictionary) -> Vector2:
	return Vector2(tp.get("x", 0) * 16, tp.get("y", 0) * 16)
