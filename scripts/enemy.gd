extends Node2D

## 敌人基类

enum EnemyType { NORMAL, ELITE, BOSS }

@export var enemy_type := EnemyType.NORMAL
@export var health := 30
@export var damage := 10
@export var experience_reward := 10
@export var patrol_range := 100.0

var current_health := 30
var player: Node2D
var velocity := Vector2.ZERO
var direction := 1
var start_position := Vector2.ZERO
var is_alive := true


func _ready() -> void:
	current_health = health
	start_position = global_position
	set_enemy_stats()


func set_enemy_stats() -> void:
	match enemy_type:
		EnemyType.NORMAL:
			health = 30
			damage = 10
			experience_reward = 10
		EnemyType.ELITE:
			health = 80
			damage = 20
			experience_reward = 30
		EnemyType.BOSS:
			health = 300
			damage = 30
			experience_reward = 100
	current_health = health


func _physics_process(delta: float) -> void:
	if not is_alive:
		return
	
	# 简单AI：巡逻
	patrol(delta)
	
	# 检测玩家
	if is_instance_valid(player):
		var dist = global_position.distance_to(player.global_position)
		if dist < 150:
			# 追击玩家
			chase_player(delta)


func patrol(delta: float) -> void:
	velocity.x = direction * 50
	global_position.x += velocity.x * delta
	
	if abs(global_position.x - start_position.x) > patrol_range:
		direction *= -1


func chase_player(delta: float) -> void:
	if not is_instance_valid(player):
		return
	
	var dir = sign(player.global_position.x - global_position.x)
	velocity.x = dir * 100
	global_position.x += velocity.x * delta


func take_damage(dmg: int) -> void:
	current_health -= dmg
	if current_health <= 0:
		die()


func die() -> void:
	is_alive = false
	# 掉落道具
	drop_item()
	# 给予经验
	if is_instance_valid(player) and player.has_method("add_experience"):
		player.add_experience(experience_reward)
	queue_free()


func drop_item() -> void:
	# 根据敌人类型掉落不同品质的道具
	var drop_chance = 1.0
	var item_quality = "common"
	
	match enemy_type:
		EnemyType.NORMAL:
			drop_chance = 0.3
			item_quality = "common"
		EnemyType.ELITE:
			drop_chance = 0.7
			item_quality = "rare"
		EnemyType.BOSS:
			drop_chance = 1.0
			item_quality = "epic"
	
	if randf() < drop_chance:
		create_item_drop(item_quality)


func create_item_drop(quality: String) -> void:
	var item_scene = load("res://scenes/item.tscn")
	var item = item_scene.instantiate()
	item.quality = quality
	item.global_position = global_position
	get_parent().add_child(item)
