extends CharacterBody2D

## 玩家角色控制器 - Roguelike版
## 支持: 左右移动、跳跃、属性系统、道具拾取

@export var base_speed := 300.0
@export var base_jump := -500.0

# 当前属性（受道具影响）
var current_speed := 300.0
var current_jump := -500.0
var current_max_hp := 100
var current_hp := 100
var attack_power := 10

# 等级
var level := 1
var experience := 0
var experience_to_next := 20

@onready var sprite := $Sprite2D
@onready var health_bar := $HealthBar

var facing_right := true
var is_invincible := false
var invincibility_duration := 1.0


func _ready() -> void:
	update_attributes()


func _physics_process(delta: float) -> void:
	var input_dir := Input.get_axis("move_left", "move_right")
	
	if input_dir != 0:
		velocity.x = move_toward(velocity.x, input_dir * current_speed, 1500 * delta)
		if input_dir > 0 and not facing_right:
			facing_right = true
			sprite.scale.x = 1
		elif input_dir < 0 and facing_right:
			facing_right = false
			sprite.scale.x = -1
	else:
		velocity.x = move_toward(velocity.x, 0, 800 * delta)
	
	# 跳跃
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = current_jump
	
	# 重力
	if not is_on_floor():
		velocity.y += 980.0 * delta
	
	move_and_slide()


func update_attributes() -> void:
	# 根据基础值更新当前属性
	current_speed = base_speed
	current_jump = base_jump
	current_max_hp = 100 + (level - 1) * 20


func add_experience(exp: int) -> void:
	experience += exp
	while experience >= experience_to_next:
		experience -= experience_to_next
		level_up()


func level_up() -> void:
	level += 1
	experience_to_next = int(experience_to_next * 1.5)
	current_hp = current_max_hp
	# 升级特效可以在这里添加


func take_damage(damage: int) -> void:
	if is_invincible:
		return
	
	current_hp -= damage
	if health_bar:
		health_bar.value = float(current_hp) / current_max_hp * 100
	
	if current_hp <= 0:
		die()
	else:
		start_invincibility()


func start_invincibility() -> void:
	is_invincible = true
	var tween = create_tween()
	tween.tween_property(sprite, "modulate:a", 0.5, invincibility_duration / 2)
	tween.tween_property(sprite, "modulate:a", 1.0, invincibility_duration / 2)
	await tween.finished
	is_invincible = false


func heal(amount: int) -> void:
	current_hp = min(current_hp + amount, current_max_hp)
	if health_bar:
		health_bar.value = float(current_hp) / current_max_hp * 100


func apply_boost(boost_type: String, amount: float, duration: float = 0) -> void:
	match boost_type:
		"speed":
			current_speed += amount
		"jump":
			current_jump -= amount
		"attack":
			attack_power += int(amount)
		"max_hp":
			current_max_hp += int(amount)
			current_hp += int(amount)


func die() -> void:
	# 游戏结束逻辑
	get_tree().reload_current_scene()
