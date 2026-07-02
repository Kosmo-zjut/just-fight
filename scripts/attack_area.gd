extends Area2D

const DamageSource = preload("res://scripts/resources/damage_source.gd")

@export var lifetime := 0.35

var damage := 1
var damage_source: Resource
var hit_targets: Array[Node] = []

const ATTACK_REACH_RATIO := 0.95
const ATTACK_WIDTH_RATIO := 0.58

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var visual: Polygon2D = $Visual


func setup(origin: Vector2, direction: Vector2, attack_damage: int, radius: float, source: Resource = null) -> void:
	damage = attack_damage
	damage_source = source

	var attack_direction := Vector2.RIGHT
	if direction.x < 0.0:
		attack_direction = Vector2.LEFT
	var reach: float = radius * ATTACK_REACH_RATIO
	var half_width: float = radius * ATTACK_WIDTH_RATIO

	var rect_size := Vector2(reach, half_width * 2.0)

	var rect := RectangleShape2D.new()
	rect.size = rect_size
	collision_shape.shape = rect

	collision_shape.position = attack_direction * (reach * 0.5)

	visual.position = collision_shape.position
	visual.scale = Vector2(rect_size.x / 96.0, rect_size.y / 96.0)
	visual.scale.x *= sign(attack_direction.x)

	global_position = origin
	z_index = int(origin.y) - 2


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	var tween: Tween = create_tween()
	tween.tween_property(visual, "modulate:a", 0.0, lifetime)
	await get_tree().create_timer(lifetime).timeout
	queue_free()


func _on_body_entered(body: Node) -> void:
	if body in hit_targets:
		return
	if body.is_in_group("enemies") and body.has_method("take_damage"):
		hit_targets.append(body)
		body.call_deferred("take_damage", damage, damage_source)
		if body.has_method("stagger"):
			body.call_deferred("stagger")
