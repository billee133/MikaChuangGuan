extends SceneTree

func _initialize() -> void:
	print("Testing BattleScene instantiation...")
	var packed = load("res://scenes/BattleScene.tscn")
	if not packed:
		print("FAIL: could not load")
		quit()
	var instance = packed.instantiate()
	if instance:
		print("OK: instantiated")
		instance.queue_free()
	else:
		print("FAIL: instantiate returned null")
	quit()
