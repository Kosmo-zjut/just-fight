extends Area2D

signal collected(value: int)

@export var value := 1
@export var magnet_distance := 90.0
@export var magnet_speed := 320.0

var target: Node2D

func setup(spawn_position: Vector2, experience_value: int, player: Node2D) -> void:
	global_position = spawn_position
	value = experience_value
	target = player


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		return
	var distance := global_position.distance_to(target.global_position)
	if distance <= magnet_distance:
		global_position = global_position.move_toward(target.global_position, magnet_speed * delta)


func _on_body_entered(body: Node) -> void:
	if body == target:
		collected.emit(value)
		queue_free()
