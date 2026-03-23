extends Node2D

## 主游戏场景 - Roguelike版
## 包含: 关卡系统、敌人、道具、升级

@onready var player := $Player
@onready var camera := $Player/Camera2D
@onready var level_label := $UI/LevelLabel
@onready var biome_label := $UI/BiomeLabel
@onready var hp_label := $UI/HPLabel
@onready var level_info := $UI/LevelInfo
@onready var background := $Background

var current_level := 1
var max_levels := 3
var current_biome := 0

# 生物群系配置
var biome_data = {
	0: {"name": "炽热沙漠", "bg_color": Color(0.9, 0.7, 0.4), "enemy_count": 3},
	1: {"name": "繁茂雨林", "bg_color": Color(0.2, 0.5, 0.3), "enemy_count": 5},
	2: {"name": "冰封雪山", "bg_color": Color(0.7, 0.8, 0.95), "enemy_count": 4}
}


func _ready() -> void:
	camera.limit_left = 0
	camera.limit_right = 1280
	camera.limit_top = 0
	camera.limit_bottom = 720
	load_level(1)


func _process(_delta: float) -> void:
	# 更新UI
	update_ui()
	
	# 检查玩家死亡
	if player.global_position.y > 800:
		restart_level()
	
	# 检查关卡完成
	check_level_complete()


func update_ui() -> void:
	hp_label.text = "HP: %d/%d" % [player.current_hp, player.current_max_hp]
	level_info.text = "等级: %d" % player.level


func load_level(level_num: int) -> void:
	current_level = level_num
	current_biome = (level_num - 1) % 3
	
	var data = biome_data[current_biome]
	
	# 更新UI
	level_label.text = "关卡 %d" % level_num
	biome_label.text = data["name"]
	background.color = data["bg_color"]
	
	# 放置敌人
	spawn_enemies(data["enemy_count"], level_num)
	
	# 重置玩家位置
	player.global_position = Vector2(100, 500)


func spawn_enemies(count: int, level_num: int) -> void:
	# 清除旧敌人
	for child in get_children():
		if child.has_method("take_damage") and child != player:
			child.queue_free()
	
	var enemy_scene = load("res://scenes/enemy.tscn")
	
	for i in range(count):
		var enemy = enemy_scene.instantiate()
		
		# 根据关卡设置敌人类型
		if level_num == 3 and i == count - 1:
			enemy.enemy_type = 2  # BOSS
			enemy.health = 300
			enemy.damage = 30
			enemy.experience_reward = 100
		elif level_num >= 2 and randf() < 0.4:
			enemy.enemy_type = 1  # ELITE
			enemy.health = 80
			enemy.damage = 20
			enemy.experience_reward = 30
		else:
			enemy.enemy_type = 0  # NORMAL
			enemy.health = 30
			enemy.damage = 10
			enemy.experience_reward = 10
		
		enemy.set_enemy_stats()
		enemy.player = player
		enemy.global_position = Vector2(300 + randf() * 600, 200 + randf() * 300)
		add_child(enemy)


func check_level_complete() -> void:
	var enemies_remaining = 0
	for child in get_children():
		if child.has_method("take_damage") and child != player and child.is_alive:
			enemies_remaining += 1
	
	if enemies_remaining == 0:
		if current_level < max_levels:
			show_next_level()
		else:
			show_victory()


func show_next_level() -> void:
	$UI/MessageLabel.text = "关卡完成! 前往下一关..."
	$UI/MessageLabel.visible = true
	
	await get_tree().create_timer(2.0).timeout
	load_level(current_level + 1)
	$UI/MessageLabel.visible = false


func show_victory() -> void:
	$UI/MessageLabel.text = "🎉 恭喜通关!"
	$UI/MessageLabel.visible = true


func restart_level() -> void:
	# 简单重生
	player.global_position = Vector2(100, 500)
	player.velocity = Vector2.ZERO
	player.current_hp = player.current_max_hp
