extends SceneTree
func _initialize() -> void:
	var scenes := ["TitleScene","WorldMapScene","DrawCardScene","BattleScene","ResultScene","ShopScene","GachaScene","CollectionScene","Enemy","Coin","Goal"]
	for s in scenes:
		var p = load("res://scenes/"+s+".tscn")
		print("OK" if p else "FAIL","  ",s)
	quit()
