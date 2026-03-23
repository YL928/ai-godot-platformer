extends Area2D

## 道具掉落物品
## 品质: common(白), rare(蓝), epic(紫), legendary(金)

enum Quality { COMMON, RARE, EPIC, LEGENDARY }

@export var quality := Quality.COMMON

var boost_type := ""
var boost_amount := 0.0


func _ready() -> void:
	set_item_properties()
	body_entered.connect(_on_body_entered)


func set_item_properties() -> void:
	var color: Color
	var item_name := ""
	
	match quality:
		Quality.COMMON:
			color = Color.WHITE
			item_name = "强化石"
			boost_type = "attack"
			boost_amount = 5.0
		Quality.RARE:
			color = Color(0.3, 0.5, 1.0)
			item_name = "敏捷宝石"
			boost_type = "speed"
			boost_amount = 30.0
		Quality.EPIC:
			color = Color(0.6, 0.3, 0.9)
			item_name = "力量结晶"
			boost_type = "attack"
			boost_amount = 15.0
		Quality.LEGENDARY:
			color = Color(1.0, 0.8, 0.0)
			item_name = "神圣之心"
			boost_type = "max_hp"
			boost_amount = 50.0
	
	# 设置显示颜色
	$Sprite2D.modulate = color
	$Label.text = item_name


func _on_body_entered(body: String) -> void:
	if body.has_method("apply_boost"):
		body.apply_boost(boost_type, boost_amount)
		queue_free()
