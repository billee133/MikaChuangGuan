extends Area2D
class_name Goal

func _ready() -> void:
	body_entered.connect(_on_reached)

	var tween: Tween = create_tween().set_loops()
	tween.tween_property($Sprite2D, "scale", Vector2(2.2, 1.8), 0.5)
	tween.tween_property($Sprite2D, "scale", Vector2(1.8, 2.2), 0.5)


func _on_reached(body: Node2D) -> void:
	if body is PlayerController:
		var battle = get_parent()
		if battle.has_method("_on_goal_reached"):
			battle._on_goal_reached()
		else:
			var root = get_tree().current_scene
			if root and root.has_method("_on_goal_reached"):
				root._on_goal_reached()
