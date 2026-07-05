extends Control

# 抽卡画面 - 每关开始前的抽卡阶段

var _card_manager: CardManager
var _drawn_cards: Array = []
var _selected_index: int = -1
var _draw_count: int = 0


@onready var stage_label: Label = $StageLabel
@onready var card_slots: Array = [$CardSlot1, $CardSlot2, $CardSlot3]
@onready var draw_button: Button = $DrawButton
@onready var reroll_button: Button = $RerollButton
@onready var confirm_button: Button = $ConfirmButton


func _ready() -> void:
	_card_manager = CardManager.new()
	add_child(_card_manager)

	stage_label.text = "当前关卡: " + Globals.current_stage_id

	draw_button.pressed.connect(_on_draw_pressed)
	reroll_button.pressed.connect(_on_reroll_pressed)
	confirm_button.pressed.connect(_on_confirm_pressed)

	for i in card_slots.size():
		var slot: ColorRect = card_slots[i]
		slot.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				_on_card_selected(i)
		)


func _on_draw_pressed() -> void:
	_drawn_cards.clear()
	_selected_index = -1
	confirm_button.disabled = true

	for i in 3:
		var card_data: Dictionary = _card_manager.draw_card("common")
		_drawn_cards.append(card_data)
		_update_card_display(i, card_data)

	draw_button.disabled = true
	_draw_count = 1
	reroll_button.disabled = false
	reroll_button.text = "重抽 (1000铜币)"


func _on_reroll_pressed() -> void:
	if _draw_count >= 3:
		return

	if _draw_count == 1:
		if Globals.player_data.coins < 1000:
			reroll_button.text = "铜币不足!"
			return
		Globals.player_data.coins -= 1000
	elif _draw_count == 2:
		if Globals.player_data.coins < 2000:
			reroll_button.text = "铜币不足!"
			return
		Globals.player_data.coins -= 2000

	_drawn_cards.clear()
	_selected_index = -1
	confirm_button.disabled = true

	for i in 3:
		var card_data: Dictionary = _card_manager.draw_card("common")
		_drawn_cards.append(card_data)
		_update_card_display(i, card_data)

	_draw_count += 1
	if _draw_count >= 3:
		reroll_button.disabled = true


func _on_card_selected(index: int) -> void:
	if _drawn_cards.is_empty():
		return
	_selected_index = index
	for i in card_slots.size():
		var slot: ColorRect = card_slots[i]
		slot.modulate = Color(1, 1, 1, 0.5) if i != index else Color(1, 1, 1, 1)
	confirm_button.disabled = false


func _on_confirm_pressed() -> void:
	print("CONFIRM CLICKED start")
	if _selected_index < 0:
		print("no card selected, returning")
		return

	print("selected card index=", _selected_index)
	var selected_card: Dictionary = _drawn_cards[_selected_index]
	Globals.selected_card_id = selected_card.get("id", "")
	Globals.selected_card_level = _card_manager.get_card_level(selected_card.get("id", ""))
	EventBus.card_selected.emit(Globals.selected_card_id)

	print("loading BattleScene...")
	var packed = load("res://scenes/BattleScene.tscn")
	if not packed:
		push_error("FAILED to load BattleScene!")
		return
	print("loaded, changing scene...")
	get_tree().change_scene_to_packed(packed)
	print("change_scene called OK")


func _update_card_display(index: int, card_data: Dictionary) -> void:
	var slot: ColorRect = card_slots[index]
	slot.modulate = Color(1, 1, 1, 1)

	var rarity: String = card_data.get("rarity", "N")
	match rarity:
		"N":
			slot.modulate = Color(0.75, 0.75, 0.75, 1)
		"R":
			slot.modulate = Color(0.27, 0.53, 1.0, 1)
		"SR":
			slot.modulate = Color(0.8, 0.27, 1.0, 1)
		"SSR":
			slot.modulate = Color(1.0, 0.53, 0.0, 1)

	var card_label: Label
	if slot.get_child_count() > 0 and slot.get_child(0) is Label:
		card_label = slot.get_child(0)
	else:
		card_label = Label.new()
		card_label.size = Vector2(120, 140)
		card_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		card_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		card_label.autowrap_mode = TextServer.AUTOWRAP_WORD
		slot.add_child(card_label)

	card_label.text = card_data.get("name", "??") + "\n[" + rarity + "]\n" + card_data.get("description", "")
