extends Control

@onready var stage_buttons: Array = $StageList.get_children()
@onready var gacha_button: Button = $GachaButton
@onready var shop_button: Button = $ShopButton
@onready var collection_button: Button = $CollectionButton


func _ready() -> void:
	if stage_buttons.is_empty():
		push_error("WorldMap: no stage buttons found!")
		return

	for i in stage_buttons.size():
		var btn: Button = stage_buttons[i]
		var stage_id: String = "1-" + str(i + 1)
		btn.pressed.connect(_on_stage_pressed.bind(stage_id))

	gacha_button.pressed.connect(_on_gacha_pressed)
	shop_button.pressed.connect(_on_shop_pressed)
	collection_button.pressed.connect(_on_collection_pressed)

	_update_unlocks()


func _update_unlocks() -> void:
	var db: Dictionary = Globals.get_stage_db()
	var worlds: Array = db.get("worlds", [])
	if worlds.is_empty():
		push_warning("WorldMap: no worlds data in stages.json")
		return
	var all_stages: Array = worlds[0].get("stages", [])
	if all_stages.is_empty():
		return

	for i in stage_buttons.size():
		var btn: Button = stage_buttons[i]
		if i == 0:
			btn.disabled = false
			continue
		var prev_id: String = "1-" + str(i)
		var prev_progress: Dictionary = Globals.stage_progress.get(prev_id, {})
		btn.disabled = not prev_progress.get("cleared", false)


func _on_stage_pressed(stage_id: String) -> void:
	Globals.current_stage_id = stage_id
	Globals.selected_card_id = ""
	_switch_scene("res://scenes/DrawCardScene.tscn")


func _on_gacha_pressed() -> void:
	_switch_scene("res://scenes/GachaScene.tscn")


func _on_shop_pressed() -> void:
	_switch_scene("res://scenes/ShopScene.tscn")


func _on_collection_pressed() -> void:
	_switch_scene("res://scenes/CollectionScene.tscn")


func _switch_scene(path: String) -> void:
	var err: int = get_tree().change_scene_to_file(path)
	if err != OK:
		push_error("WorldMap: failed to load " + path + " error=" + str(err))
