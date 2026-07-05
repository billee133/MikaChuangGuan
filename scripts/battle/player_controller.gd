extends CharacterBody2D
class_name PlayerController

var card_effects

@export var speed: float = 200.0
@export var jump_velocity: float = -400.0
@export var dash_distance: float = 80.0
@export var dash_duration: float = 0.13

var _gravity: float = 1200.0
var _double_jumps: int = 0
var _is_dashing: bool = false
var _can_dash: bool = true
var _is_attacking: bool = false
var _hit_count: int = 0
var _coins_collected: int = 0
var _stage_start_time: float = 0.0
var _took_damage: bool = false
var _facing_right: bool = true

var current_hp: int = 100
var max_hp: int = 100
var attack_power: int = 10
var attack_cooldown: float = 0.3
var _last_attack_time: float = 0.0

@onready var anim_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_area: Area2D = $AttackArea


func _ready() -> void:
	_setup_input()
	_stage_start_time = Time.get_ticks_msec()
	var frames: SpriteFrames = load("res://assets/sprites/characters/player_frames.tres")
	if frames:
		anim_sprite.sprite_frames = frames
	anim_sprite.play("idle")
	print("Player ready")


func _setup_input() -> void:
	if not InputMap.has_action("move_left"):
		InputMap.add_action("move_left")
		var e := InputEventKey.new()
		e.keycode = KEY_LEFT
		InputMap.action_add_event("move_left", e)
	if not InputMap.has_action("move_right"):
		InputMap.add_action("move_right")
		var e := InputEventKey.new()
		e.keycode = KEY_RIGHT
		InputMap.action_add_event("move_right", e)
	if not InputMap.has_action("player_jump"):
		InputMap.add_action("player_jump")
		var e1 := InputEventKey.new()
		e1.keycode = KEY_Z
		InputMap.action_add_event("player_jump", e1)
		var e2 := InputEventKey.new()
		e2.keycode = KEY_SPACE
		InputMap.action_add_event("player_jump", e2)
	if not InputMap.has_action("player_attack"):
		InputMap.add_action("player_attack")
		var e1 := InputEventKey.new()
		e1.keycode = KEY_X
		InputMap.action_add_event("player_attack", e1)
		var e2 := InputEventKey.new()
		e2.keycode = KEY_J
		InputMap.action_add_event("player_attack", e2)
	if not InputMap.has_action("player_dash"):
		InputMap.add_action("player_dash")
		var e := InputEventKey.new()
		e.keycode = KEY_SHIFT
		InputMap.action_add_event("player_dash", e)
	var frames: SpriteFrames = load("res://assets/sprites/characters/player_frames.tres")
	if frames:
		anim_sprite.sprite_frames = frames
	anim_sprite.play("idle")


func set_card_effects(ce) -> void:
	card_effects = ce


func _physics_process(delta: float) -> void:
	if _is_dashing:
		return

	var base_gravity: float = _gravity
	if card_effects and card_effects.get_modifier("gravity") != 1.0:
		base_gravity *= card_effects.get_modifier("gravity")

	if not is_on_floor():
		velocity.y += base_gravity * delta

	if not (card_effects and card_effects.has_rule("no_jump")):
		var dj: bool = card_effects and card_effects.has_rule("double_jump")
		var mj: int = 1 if not dj else 2
		if Input.is_action_just_pressed("player_jump"):
			if is_on_floor() or _double_jumps < mj - 1:
				velocity.y = jump_velocity
				_double_jumps += 1

	if is_on_floor():
		_double_jumps = 0

	var direction: float = 0.0
	if Input.is_action_pressed("move_left"): direction -= 1.0
	if Input.is_action_pressed("move_right"): direction += 1.0
	if card_effects and card_effects.has_rule("reverse_control"):
		direction *= -1

	var cs: float = speed
	if card_effects:
		cs *= card_effects.get_modifier("speed")

	if direction:
		velocity.x = direction * cs
		_facing_right = direction > 0
	else:
		velocity.x = move_toward(velocity.x, 0, cs)

	anim_sprite.flip_h = not _facing_right

	if Input.is_action_just_pressed("player_dash") and _can_dash and direction != 0:
		_start_dash(direction)

	if Input.is_action_just_pressed("player_attack") and not _is_attacking:
		_attack()

	move_and_slide()
	_update_anim(direction)


func _update_anim(direction: float) -> void:
	if _is_attacking:
		anim_sprite.play("attack")
	elif not is_on_floor():
		anim_sprite.play("jump")
	elif direction != 0:
		anim_sprite.play("walk")
	else:
		anim_sprite.play("idle")


func _start_dash(direction: float) -> void:
	_is_dashing = true
	_can_dash = false
	velocity.x = direction * dash_distance / dash_duration
	var t: Tween = create_tween()
	t.tween_callback(_end_dash).set_delay(dash_duration)


func _end_dash() -> void:
	_is_dashing = false
	velocity.x = 0
	var t: Tween = create_tween()
	t.tween_callback(func(): _can_dash = true).set_delay(0.5)


func _attack() -> void:
	var now: float = Time.get_ticks_msec() / 1000.0
	if now - _last_attack_time < attack_cooldown:
		return
	_last_attack_time = now
	_is_attacking = true
	anim_sprite.play("attack")

	attack_area.monitoring = true
	var atk: int = attack_power
	if card_effects:
		atk = int(atk * card_effects.get_modifier("attack"))

	for body in attack_area.get_overlapping_bodies():
		if body.has_method("take_damage"):
			body.take_damage(atk)
			_hit_count += 1

	await anim_sprite.animation_finished
	_is_attacking = false
	attack_area.monitoring = false


func take_damage(amount: int) -> void:
	_took_damage = true
	current_hp -= amount
	if current_hp <= 0:
		current_hp = 0
		_die()


func _die() -> void:
	Globals.battle_result = {"cleared": false, "reason": "death"}
	var bs: Node = get_parent()
	if bs and bs.has_method("_on_stage_finished"):
		bs._on_stage_finished(false)


func collect_coin(amount: int) -> void:
	_coins_collected += amount


func get_clear_time() -> float:
	return (Time.get_ticks_msec() - _stage_start_time) / 1000.0
