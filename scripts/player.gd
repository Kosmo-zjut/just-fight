extends CharacterBody2D

signal attack_requested(origin: Vector2, direction: Vector2, damage: int, radius: float)
signal health_changed(current: int, maximum: int)
signal dodge_started
signal dodge_ended
signal died

@export var move_speed := 260.0
@export var max_health := 100
@export var attack_damage := 24
@export var attack_radius := 58.0
@export var attack_cooldown := 0.35
@export var attack_lock_duration := 0.28
@export var attack_lunge_speed := 80.0
@export var dodge_speed_multiplier := 2.2
@export var dodge_duration := 0.14
@export var dodge_cooldown := 0.9
@export var arena_half_extents := Vector2(610.0, 330.0)
@export var use_sprite_art := true

var health := max_health
var attack_timer := 0.0
var attack_lock_timer := 0.0
var dodge_timer := 0.0
var dodge_cooldown_timer := 0.0
var facing_direction := Vector2.RIGHT
var facing_sign := 1.0
var attack_facing_direction := Vector2.RIGHT
var attack_facing_sign := 1.0
var character_data: Resource
var is_dodging := false
var was_dodging := false

@onready var body: Polygon2D = $Body
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_marker: Marker2D = $AttackMarker

func _ready() -> void:
	y_sort_enabled = true
	_apply_character_data()
	health = max_health
	if use_sprite_art and sprite.sprite_frames != null and sprite.sprite_frames.get_frame_count("idle") > 0:
		body.visible = false
		sprite.visible = true
		sprite.play("idle")
	else:
		sprite.visible = false
	health_changed.emit(health, max_health)


func _physics_process(delta: float) -> void:
	attack_timer = maxf(attack_timer - delta, 0.0)
	attack_lock_timer = maxf(attack_lock_timer - delta, 0.0)
	dodge_timer = maxf(dodge_timer - delta, 0.0)
	dodge_cooldown_timer = maxf(dodge_cooldown_timer - delta, 0.0)
	was_dodging = is_dodging
	is_dodging = dodge_timer > 0.0
	if was_dodging and not is_dodging:
		dodge_ended.emit()

	var input_vector := _get_move_input()
	if attack_lock_timer <= 0.0 and input_vector.length() > 0.0:
		facing_direction = input_vector.normalized()
		if abs(input_vector.x) > 0.1:
			facing_sign = _nonzero_sign(input_vector.x)
	facing_direction = _snap_attack_direction(facing_direction)

	if _wants_dodge() and dodge_cooldown_timer <= 0.0 and input_vector.length() > 0.0:
		dodge_timer = dodge_duration
		dodge_cooldown_timer = dodge_cooldown
		is_dodging = true
		dodge_started.emit()

	if _wants_attack() and attack_timer <= 0.0:
		var attack_direction := Vector2(facing_sign, 0.0)
		facing_direction = attack_direction
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			var mouse_direction := get_global_mouse_position() - global_position
			if abs(mouse_direction.x) > 8.0:
				facing_sign = _nonzero_sign(mouse_direction.x)
				facing_direction = Vector2(facing_sign, 0.0)
				attack_direction = facing_direction
		facing_direction = attack_direction
		attack_facing_direction = attack_direction
		attack_facing_sign = _nonzero_sign(attack_direction.x)
		facing_sign = attack_facing_sign
		attack_timer = attack_cooldown
		attack_lock_timer = attack_lock_duration
		attack_requested.emit(global_position, attack_direction, attack_damage, attack_radius)
		_flash(Color.WHITE)

	var speed := move_speed
	if dodge_timer > 0.0:
		speed *= dodge_speed_multiplier

	if attack_lock_timer > 0.0:
		var lunge_ratio := attack_lock_timer / attack_lock_duration
		facing_direction = attack_facing_direction
		facing_sign = attack_facing_sign
		velocity = attack_facing_direction * attack_lunge_speed * lunge_ratio
	else:
		velocity = input_vector * speed
	move_and_slide()
	global_position.x = clampf(global_position.x, -arena_half_extents.x, arena_half_extents.x)
	global_position.y = clampf(global_position.y, -arena_half_extents.y, arena_half_extents.y)
	z_index = int(global_position.y)

	attack_marker.position = Vector2(facing_sign * 44.0, 0.0)
	_update_visual_facing()


func take_damage(amount: int, _source: Resource = null) -> void:
	if health <= 0:
		return

	health = maxi(health - amount, 0)
	health_changed.emit(health, max_health)
	_flash(Color.RED)
	if health == 0:
		died.emit()
		queue_free()


func apply_upgrade(upgrade_id: String) -> void:
	match upgrade_id:
		"damage":
			attack_damage += 8
		"speed":
			move_speed += 32.0
		"cooldown":
			attack_cooldown = maxf(attack_cooldown - 0.05, 0.14)
		"range":
			attack_radius += 12.0
		"health":
			max_health += 25
			health = mini(health + 25, max_health)
			health_changed.emit(health, max_health)
		"magnet":
			pass


func _apply_character_data() -> void:
	if character_data == null:
		return
	max_health = int(character_data.get("base_health"))
	move_speed = float(character_data.get("base_speed"))
	attack_damage = int(character_data.get("base_attack_damage"))
	attack_radius = float(character_data.get("base_attack_radius"))
	attack_cooldown = float(character_data.get("base_attack_cooldown"))


func _get_move_input() -> Vector2:
	var input_vector := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		input_vector.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		input_vector.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		input_vector.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		input_vector.y += 1.0
	return input_vector.normalized()


func _wants_attack() -> bool:
	return Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_key_pressed(KEY_SPACE)


func _wants_dodge() -> bool:
	return Input.is_key_pressed(KEY_SHIFT)


func _snap_attack_direction(direction: Vector2) -> Vector2:
	if abs(direction.x) >= abs(direction.y):
		return Vector2(_nonzero_sign(direction.x), 0.0)
	return Vector2(0.0, _nonzero_sign(direction.y))


func _nonzero_sign(value: float) -> float:
	if value < 0.0:
		return -1.0
	return 1.0


func _update_visual_facing() -> void:
	if sprite.visible:
		sprite.scale.x = abs(sprite.scale.x) * facing_sign
	else:
		body.scale.x = abs(body.scale.x) * facing_sign


func _flash(color: Color) -> void:
	if sprite.visible:
		sprite.modulate = color
		var sprite_tween := create_tween()
		sprite_tween.tween_property(sprite, "modulate", Color.WHITE, 0.12)
		return

	body.color = color
	var tween := create_tween()
	tween.tween_property(body, "color", Color(0.2, 0.85, 1.0), 0.12)
