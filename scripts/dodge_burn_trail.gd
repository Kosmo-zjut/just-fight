extends Area2D

const DamageSourceRes = preload("res://scripts/resources/damage_source.gd")
## 爆炎冲刺留下的燃烧路径
## 敌人踩上后受到灼烧伤害（DOT），短暂存在后自毁

const BURN_DAMAGE := 6
const BURN_INTERVAL := 0.35
const LIFETIME := 1.0

var _burn_source: Resource
var _affected_enemies: Array[Node] = []
var _burn_timer: SceneTreeTimer

func setup(source_character_id: String, pos: Vector2, direction: Vector2) -> void:
	global_position = pos
	rotation = direction.angle()
	z_index = int(pos.y) - 4
	_burn_source = DamageSourceRes.burn(source_character_id)
	_burn_timer = get_tree().create_timer(LIFETIME)
	_burn_timer.timeout.connect(_fade_out)


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node) -> void:
	if not body.is_in_group("enemies") or not body.has_method("take_damage"):
		return
	if body in _affected_enemies:
		return
	_affected_enemies.append(body)
	_apply_burn(body)


func _on_body_exited(body: Node) -> void:
	_affected_enemies.erase(body)


func _apply_burn(target: Node) -> void:
	## 持续灼烧：每隔 BURN_INTERVAL 造成一次伤害
	var burn_loop := func():
		while is_instance_valid(target) and target in _affected_enemies and is_instance_valid(self):
			target.call_deferred("take_damage", BURN_DAMAGE, _burn_source)
			await get_tree().create_timer(BURN_INTERVAL).timeout
	target.get_tree().create_timer(0.01).timeout.connect(burn_loop)


func _fade_out() -> void:
	# 渐变消失
	var tween: Tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.2)
	tween.finished.connect(queue_free)
	# 清空受影响列表，停止灼烧
	_affected_enemies.clear()
