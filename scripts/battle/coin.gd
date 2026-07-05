extends Area2D
class_name Coin

var _value: int = 10
var _collected: bool = false


func _ready() -> void:
	body_entered.connect(_on_collected)
	var tween: Tween = create_tween().set_loops()
	tween.tween_property($Sprite2D, "position:y", -3, 0.6)
	tween.tween_property($Sprite2D, "position:y", 3, 0.6)


func _on_collected(body: Node2D) -> void:
	if _collected:
		return
	if body is PlayerController:
		_collected = true
		body.collect_coin(_value)
		var tween: Tween = create_tween()
		tween.tween_property(self, "scale", Vector2.ZERO, 0.15)
		tween.tween_callback(queue_free)
