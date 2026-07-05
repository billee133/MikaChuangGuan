extends CharacterBody2D
class_name EnemyBase

@export var enemy_id: String = ""
@export var hp: int = 20
@export var attack_power: int = 5
@export var move_speed: float = 30.0
@export var score_reward: int = 50
@export var patrol_left: float = 0.0
@export var patrol_right: float = 0.0

var _is_dead: bool = false
var _direction: int = -1
var _gravity: float = 1200.0

@onready var anim_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hurt_area: Area2D = $HurtArea


func _ready() -> void:
	_setup_animation()
	hurt_area.body_entered.connect(_on_player_entered)


func _setup_animation() -> void:
	var all_frames: SpriteFrames = load("res://assets/sprites/enemies/enemy_frames.tres")
	if all_frames and all_frames.has_animation(enemy_id):
		anim_sprite.sprite_frames = all_frames
		anim_sprite.play(enemy_id)
	elif all_frames and all_frames.has_animation("slime"):
		anim_sprite.sprite_frames = all_frames
		anim_sprite.play("slime")


func _physics_process(delta: float) -> void:
	if _is_dead:
		return
	if not is_on_floor():
		velocity.y += _gravity * delta
	var hit_wall: bool = is_on_wall()
	if hit_wall:
		_direction *= -1
	velocity.x = _direction * move_speed
	anim_sprite.flip_h = _direction < 0
	move_and_slide()


func take_damage(amount: int) -> void:
	if _is_dead:
		return
	hp -= amount
	if hp <= 0:
		_die()


func _die() -> void:
	_is_dead = true
	velocity = Vector2.ZERO
	set_collision_layer_value(1, false)
	set_collision_mask_value(1, false)
	var tween: Tween = create_tween()
	tween.tween_property(self, "modulate", Color.TRANSPARENT, 0.3)
	tween.tween_callback(queue_free)


func _on_player_entered(body: Node2D) -> void:
	if body.has_method("take_damage") and not _is_dead:
		body.take_damage(attack_power)
