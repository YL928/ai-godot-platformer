extends Node2D

## 关卡管理系统
## 三个关卡: 沙漠(1) -> 雨林(2) -> 雪山(3)

enum Biome { DESERT, JUNGLE, SNOW }

var current_level := 1
var max_levels := 3
var current_biome := Biome.DESERT

@onready var player := $Player
@onready var ui := $UI
@onready var level_label := $UI/LevelLabel
@onready var biome_label := $UI/BiomeLabel
@onready var background := $Background

# 关卡配置
var biome_data = {
	Biome.DESERT: {
		"name": "炽热沙漠",
		"bg_color": Color(0.9, 0.7, 0.4),
		"platform_color": Color(0.7, 0.5, 0.3),
		"enemy_type": 0,  # NORMAL
		"enemy_count": 3,
		"boss": false
	},
	Biome.JUNGLE: {
		"name": "繁茂雨林",
		"bg_color": Color(0.2, 0.5, 0.3),
		"platform_color": Color(0.3, 0.4, 0.2),
		"enemy_type": 0,  # NORMAL + ELITE
		"enemy_count": 5,
		"boss": false
	},
	Biome.SNOW: {
		"name": "冰封雪山",
		"bg_color": Color(0.8, 0.9, 1.0),
		"platform_color": Color(0.6, 0.7, 0.8),
		"enemy_type": 1,  # ELITE + BOSS
		"enemy_count": 4,
		"boss": true
	}
}


func _ready() -> void:
	load_level(current_level)


func load_level(level_num: int) -> void:
	current_level = level_num
	current_biome = Biome.get_biome_for_index(level_num - 1)
	
	var data = biome_data[current_biome]
	
	# 更新UI
	level_label.text = "关卡 %d" % level_num
	biome_label.text = data["name"]
	
	# 更新背景颜色
	background.color = data["bg_color"]
	
	# 生成平台和敌人
	setup_level(data)


func setup_level(data: Dictionary) -> void:
	# 清除旧的敌人
	for child in get_children():
		if child.name.begins_with("Enemy"):
			child.queue_free()
	
	# 放置平台（根据关卡调整）
	adjust_platforms(data["platform_color"])
	
	# 生成敌人
	spawn_enemies(data)


func adjust_platforms(platform_color: Color) -> void:
	# 根据关卡调整平台布局
	match current_biome:
		Biome.DESERT:
			# 标准布局
			pass
		Biome.JUNGLE:
			# 更复杂的布局
			pass
		Biome.SNOW:
			# 挑战性布局
			pass


func spawn_enemies(data: Dictionary) -> void:
	var enemy_scene = load("res://scenes/enemy.tscn")
	var count = data["enemy_count"]
	
	for i in range(count):
		var enemy = enemy_scene.instantiate()
		
		# 根据关卡设置敌人类型
		if data.get("boss") and i == count - 1:
			enemy.enemy_type = 2  # BOSS
		elif current_level >= 2 and randf() < 0.4:
			enemy.enemy_type = 1  # ELITE
		else:
			enemy.enemy_type = 0  # NORMAL
		
		# 随机位置
		enemy.global_position = Vector2(300 + randf() * 600, 200 + randf() * 300)
		add_child(enemy)


func _on_enemy_defeated() -> void:
	# 检查是否通关
	var enemies_remaining = 0
	for child in get_children():
		if child.name.begins_with("Enemy"):
			enemies_remaining += 1
	
	if enemies_remaining == 0:
		if current_level < max_levels:
			# 下一关
			show_next_level_message()
		else:
			# 通关
			show_victory_message()


func show_next_level_message() -> void:
	$UI/MessageLabel.text = "下一关: %s" % biome_data[Biome.get_biome_for_index(current_level)]["name"]
	$UI/MessageLabel.visible = true
	
	await get_tree().create_timer(3.0).timeout
	load_level(current_level + 1)
	$UI/MessageLabel.visible = false


func show_victory_message() -> void:
	$UI/MessageLabel.text = "🎉 恭喜通关！"
	$UI/MessageLabel.visible = true


func restart_game() -> void:
	current_level = 1
	load_level(1)
	player.global_position = Vector2(100, 500)
	player.current_hp = player.current_max_hp


# Biome扩展
extension_constants:
	Biome.DESERT = 0
	Biome.JUNGLE = 1
	Biome.SNOW = 2


func get_biome_for_index(idx: int) -> int:
	match idx % 3:
		0: return Biome.DESERT
		1: return Biome.JUNGLE
		_: return Biome.SNOW
