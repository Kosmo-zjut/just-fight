extends CharacterBody2D

const DamageSource = preload("res://scripts/resources/damage_source.gd")

signal died(enemy: Node, experience_value: int)
signal damaged(amount: int, position: Vector2)

@export var move_speed := 115.0
@export var max_health := 48
@export var attack_damage := 10
@export var attack_range := 38.0
@export var attack_cooldown := 1.2
@export var experience_value := 1

## 攻击判定生成延迟（给玩家反应时间）
const ATTACK_WINDUP := 0.35
const STAGGER_DURATION := 0.45

var health := max_health
var target: Node2D
var attack_timer := 0.0
var stagger_timer := 0.0
var kind := "chaser"
var is_elite := false
var attack_sequence := 0

## 状态机
enum State { CHASE, ATTACK, STAGGER }
var _state := State.CHASE

@onready var sprite: Polygon2D = $Body

func _ready() -> void:
	y_sort_enabled = true


func setup(enemy_kind: String, player: Node2D, wave_time: float, elite := false) -> void:
	target = player
	kind = enemy_kind
	is_elite = elite
	var scaling := 1.0 + wave_time / 180.0

	match enemy_kind:
		"dasher":
			move_speed = 170.0
			max_health = int(38 * scaling)
			attack_damage = 16
			attack_range = 48.0
			attack_cooldown = 0.9
			experience_value = 2
			sprite.modulate = Color(1.0, 0.55, 0.2)
			scale = Vector2(1.1, 1.1)
		"brute":
			move_speed = 78.0
			max_health = int(105 * scaling)
			attack_damage = 24
			attack_range = 56.0
			attack_cooldown = 1.5
			experience_value = 4
			sprite.modulate = Color(0.95, 0.2, 0.38)
			scale = Vector2(1.55, 1.55)
		_:
			move_speed = 112.0
			max_health = int(45 * scaling)
			attack_damage = 10
			attack_range = 38.0
			attack_cooldown = 1.2
			experience_value = 1
			sprite.modulate = Color(0.55, 1.0, 0.35)

	if is_elite:
		move_speed *= 0.92
		max_health = int(max_health * 2.6)
		attack_damage = int(attack_damage * 1.35)
		experience_value *= 5
		scale *= 1.65
		sprite.modulate = Color(1.0, 0.25, 0.75)

	health = max_health


func _physics_process(delta: float) -> void:
	attack_timer = maxf(attack_timer - delta, 0.0)
	stagger_timer = maxf(stagger_timer - delta, 0.0)
	if not is_instance_valid(target):
		velocity = Vector2.ZERO
		return

	if _state == State.STAGGER:
		velocity = Vector2.ZERO
		if stagger_timer <= 0.0:
			_state = State.CHASE
		move_and_slide()
		return

	var to_target := target.global_position - global_position
	var distance := to_target.length()

	match _state:
		State.CHASE:
			if distance <= attack_range and attack_timer <= 0.0:
				_enter_attack()
			else:
				velocity = to_target.normalized() * move_speed

		State.ATTACK:
			# 攻击中不移动
			velocity = Vector2.ZERO

	# 横向翻转 sprite 来面向目标，而不是旋转整个身体
	if abs(velocity.x) > 1.0:
		sprite.scale.x = abs(sprite.scale.x) * sign(velocity.x)
	move_and_slide()
	z_index = int(global_position.y)


func _enter_attack() -> void:
	_state = State.ATTACK
	attack_timer = attack_cooldown
	attack_sequence += 1
	var current_attack_sequence := attack_sequence
	# 攻击前摇
	_flash_attack()

	# 延迟后生成攻击判定
	await get_tree().create_timer(ATTACK_WINDUP).timeout
	if not is_instance_valid(self) or not is_instance_valid(target) or current_attack_sequence != attack_sequence or _state != State.ATTACK:
		return

	_perform_attack()

	# 攻击后摇，结束后回到追逐
	await get_tree().create_timer(0.3).timeout
	if is_instance_valid(self) and current_attack_sequence == attack_sequence and _state == State.ATTACK:
		_state = State.CHASE


func _perform_attack() -> void:
	if not is_instance_valid(target):
		return
	if global_position.distance_to(target.global_position) <= attack_range + 22.0 and target.has_method("take_damage"):
		target.call_deferred("take_damage", attack_damage, DamageSource.enemy_contact(kind))


func take_damage(amount: int, _source: Resource = null) -> void:
	health = maxi(health - amount, 0)
	damaged.emit(amount, global_position)
	stagger()
	_flash_hit()
	if health == 0:
		died.emit(self, experience_value)
		call_deferred("queue_free")


func stagger(duration := STAGGER_DURATION) -> void:
	if is_elite:
		return
	attack_sequence += 1
	_state = State.STAGGER
	stagger_timer = maxf(stagger_timer, duration)
	velocity = Vector2.ZERO


func _flash_hit() -> void:
	var original := sprite.modulate
	sprite.modulate = Color.WHITE
	var tween: Tween = create_tween()
	tween.tween_property(sprite, "modulate", original, 0.09)


func _flash_attack() -> void:
	var original := sprite.modulate
	sprite.modulate = Color.RED
	var tween: Tween = create_tween()
	tween.tween_property(sprite, "modulate", original, 0.3)
