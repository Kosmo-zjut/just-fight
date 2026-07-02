extends Node2D

const CharacterData = preload("res://scripts/resources/character_data.gd")
const DamageSource = preload("res://scripts/resources/damage_source.gd")

const PLAYER_SCENE: PackedScene = preload("res://scenes/player.tscn")
const ENEMY_SCENE: PackedScene = preload("res://scenes/enemy.tscn")
const ATTACK_AREA_SCENE: PackedScene = preload("res://scenes/attack_area.tscn")
const EXPERIENCE_PICKUP_SCENE: PackedScene = preload("res://scenes/experience_pickup.tscn")
const FLOATING_TEXT_SCENE: PackedScene = preload("res://scenes/ui/floating_text.tscn")
const BURN_TRAIL_SCENE: PackedScene = preload("res://scenes/dodge_burn_trail.tscn")

## 燃烧路径生成间隔（每移动多少像素生成一段）
const BURN_TRAIL_SPACING := 28.0

var upgrade_pool: Array[Dictionary] = [
	{"id": "damage", "name": "锋锐之刃", "description": "攻击力 +8"},
	{"id": "speed", "name": "轻身步伐", "description": "移动速度 +32"},
	{"id": "cooldown", "name": "疾风连击", "description": "攻击冷却缩短"},
	{"id": "range", "name": "长臂强袭", "description": "攻击范围 +12"},
	{"id": "health", "name": "战意强体", "description": "最大生命 +25 并回复"},
	{"id": "magnet", "name": "灵魂磁铁", "description": "经验球自动吸附范围增大"},
]

## 当前角色数据
var character_data: Resource
var player
var elapsed_time := 0.0
var spawn_timer := 0.0
var spawn_interval := 1.25
var next_elite_time := 60.0
var level := 1
var experience := 0
var experience_required := 5
var pickup_magnet_bonus := 0.0
var shake_time := 0.0
var shake_strength := 0.0
var rng := RandomNumberGenerator.new()
## 上次生成燃烧路径的位置（用于间距控制）
var _last_burn_trail_pos := Vector2.ZERO
## 伤害来源缓存：玩家攻击
var _player_damage_source: Resource

@onready var hud: CanvasLayer = $HUD
@onready var enemies: Node2D = $Enemies
@onready var pickups: Node2D = $Pickups
@onready var attacks: Node2D = $Attacks
@onready var arena: Node2D = $Arena
@onready var feedback: Node2D = $Feedback
@onready var camera: Camera2D = $Camera2D

func _ready() -> void:
	if is_instance_valid(DebugLogger):
		DebugLogger.log("Main scene _ready() - game starting")
	rng.randomize()
	y_sort_enabled = true

	# 初始化角色（默认：杰夫）
	_init_character()
	# 构建地图边界墙
	_build_arena_walls()

	hud.upgrade_selected.connect(_on_upgrade_selected)
	hud.restart_requested.connect(_restart)
	hud.backpack_toggled.connect(_on_backpack_toggled)
	_spawn_player()
	hud.set_experience(experience, experience_required, level)


func _process(delta: float) -> void:
	elapsed_time += delta
	spawn_timer -= delta
	spawn_interval = maxf(0.35, 1.25 - elapsed_time / 210.0)
	_update_camera_shake(delta)

	# 爆炎冲刺：冲刺期间持续生成燃烧路径
	if is_instance_valid(player) and player.is_dodging:
		_spawn_burn_trail()

	if spawn_timer <= 0.0 and is_instance_valid(player):
		spawn_timer = spawn_interval
		_spawn_enemy()
	if elapsed_time >= next_elite_time and is_instance_valid(player):
		next_elite_time += 60.0
		_spawn_elite()
		hud.show_status("精英敌人来袭！")
		_start_shake(0.35, 8.0)

	hud.set_time(elapsed_time)


func _draw() -> void:
	var arena_rect := Rect2(Vector2(-640, -360), Vector2(1280, 720))
	draw_rect(arena_rect, Color(0.08, 0.095, 0.105), true)

	for y in range(-360, 361, 48):
		var shade := Color(0.1, 0.12, 0.13, 0.38)
		draw_line(Vector2(-640, y), Vector2(640, y + 160), shade, 1.0)
		draw_line(Vector2(-640, y + 160), Vector2(640, y), shade, 1.0)

	for y in range(-330, 331, 80):
		draw_line(Vector2(-610, y), Vector2(610, y), Color(0.16, 0.18, 0.18, 0.45), 1.0)

	draw_rect(arena_rect, Color(0.62, 0.7, 0.72), false, 4.0)


func _init_character() -> void:
	## 默认使用杰夫角色数据
	character_data = CharacterData.create_jeff()
	_player_damage_source = DamageSource.player_melee()


func _build_arena_walls() -> void:
	## 构建四条边界墙 StaticBody2D，限定地图范围
	const WALL_THICKNESS := 16.0
	const HW := 610.0
	const HH := 330.0

	var walls: Array[Dictionary] = [
		{"pos": Vector2(0, -HH - WALL_THICKNESS / 2.0), "size": Vector2(HW * 2 + WALL_THICKNESS * 2, WALL_THICKNESS)},
		{"pos": Vector2(0, HH + WALL_THICKNESS / 2.0), "size": Vector2(HW * 2 + WALL_THICKNESS * 2, WALL_THICKNESS)},
		{"pos": Vector2(-HW - WALL_THICKNESS / 2.0, 0), "size": Vector2(WALL_THICKNESS, HH * 2)},
		{"pos": Vector2(HW + WALL_THICKNESS / 2.0, 0), "size": Vector2(WALL_THICKNESS, HH * 2)},
	]

	for wall_data in walls:
		var body := StaticBody2D.new()
		body.collision_layer = 4
		var col := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = wall_data["size"]
		col.shape = rect
		col.position = wall_data["pos"]
		body.add_child(col)
		arena.add_child(body)


func _spawn_player() -> void:
	player = PLAYER_SCENE.instantiate()
	player.character_data = character_data
	player.global_position = Vector2.ZERO
	add_child(player)
	player.attack_requested.connect(_on_player_attack_requested)
	player.health_changed.connect(hud.set_health)
	player.died.connect(_on_player_died)

	# 如果角色有 "blazing_dash" 技能，绑定燃烧路径生成
	if character_data.has_method("has_skill") and character_data.has_skill("blazing_dash"):
		player.dodge_started.connect(_on_dodge_started)
		player.dodge_ended.connect(_on_dodge_ended)


func _spawn_enemy() -> void:
	var enemy = ENEMY_SCENE.instantiate()
	var spawn_position := _random_spawn_position()
	enemy.global_position = spawn_position
	enemies.add_child(enemy)
	enemy.setup(_pick_enemy_kind(), player, elapsed_time)
	enemy.died.connect(_on_enemy_died)
	enemy.damaged.connect(_on_enemy_damaged)


func _spawn_elite() -> void:
	var enemy = ENEMY_SCENE.instantiate()
	enemy.global_position = _random_spawn_position()
	enemies.add_child(enemy)
	enemy.setup("brute", player, elapsed_time, true)
	enemy.died.connect(_on_enemy_died)
	enemy.damaged.connect(_on_enemy_damaged)


func _random_spawn_position() -> Vector2:
	var side := rng.randi_range(0, 3)
	match side:
		0:
			return Vector2(rng.randf_range(-610.0, 610.0), -330.0)
		1:
			return Vector2(rng.randf_range(-610.0, 610.0), 330.0)
		2:
			return Vector2(-610.0, rng.randf_range(-330.0, 330.0))
		_:
			return Vector2(610.0, rng.randf_range(-330.0, 330.0))


func _pick_enemy_kind() -> String:
	if elapsed_time > 80.0 and rng.randf() < 0.12:
		return "brute"
	if elapsed_time > 25.0 and rng.randf() < 0.22:
		return "dasher"
	return "chaser"


func _on_player_attack_requested(origin: Vector2, direction: Vector2, damage: int, radius: float) -> void:
	var attack = ATTACK_AREA_SCENE.instantiate()
	attacks.add_child(attack)
	attack.setup(origin, direction, damage, radius, _player_damage_source)


func _on_enemy_died(enemy: Node, experience_value: int) -> void:
	var pickup = EXPERIENCE_PICKUP_SCENE.instantiate()
	pickups.add_child(pickup)
	pickup.setup(enemy.global_position, experience_value, player)
	pickup.magnet_distance += pickup_magnet_bonus
	pickup.collected.connect(_on_experience_collected)
	_spawn_floating_text("+%d xp" % experience_value, enemy.global_position + Vector2(0, -24), Color(0.7, 0.45, 1.0))
	_start_shake(0.06, 2.5)


func _on_enemy_damaged(amount: int, hit_position: Vector2) -> void:
	_spawn_floating_text(str(amount), hit_position + Vector2(0, -20), Color(1.0, 0.92, 0.35))


func _on_experience_collected(value: int) -> void:
	experience += value
	while experience >= experience_required:
		experience -= experience_required
		level += 1
		experience_required = int(5 + level * 3)
		hud.show_upgrade_choices(_roll_upgrade_choices())
	hud.set_experience(experience, experience_required, level)


func _roll_upgrade_choices() -> Array:
	var choices := upgrade_pool.duplicate()
	choices.shuffle()
	return choices.slice(0, 3)


func _on_upgrade_selected(upgrade_id: String) -> void:
	if is_instance_valid(player):
		player.apply_upgrade(upgrade_id)
	if upgrade_id == "magnet":
		pickup_magnet_bonus += 45.0
	hud.show_status("升级强化已获取")
	hud.set_experience(experience, experience_required, level)


func _on_player_died() -> void:
	hud.show_game_over(elapsed_time, level)


func _restart() -> void:
	get_tree().reload_current_scene()


## 背包切换回调（后续填充内容）
func _on_backpack_toggled(_open: bool) -> void:
	if _open:
		hud.show_status("背包 — 即将开放")
	else:
		hud.show_status("背包已关闭")


## 爆炎冲刺：开始冲刺时重置间距记录
func _on_dodge_started() -> void:
	_last_burn_trail_pos = player.global_position
	# 在起始位置立刻生成一段燃烧路径
	_spawn_burn_trail()


## 爆炎冲刺：冲刺期间每帧检查是否生成新燃烧路径段
func _on_dodge_ended() -> void:
	# 冲刺结束时在最终位置也留下一段
	_spawn_burn_trail()


func _spawn_burn_trail() -> void:
	if not is_instance_valid(player):
		return
	var pos: Vector2 = player.global_position
	# 间距控制：与上一段距离不够则不生成
	if pos.distance_to(_last_burn_trail_pos) < BURN_TRAIL_SPACING:
		return
	_last_burn_trail_pos = pos

	var trail = BURN_TRAIL_SCENE.instantiate()
	feedback.add_child(trail)
	trail.setup(character_data.get("char_name"), pos, player.facing_direction)


func _spawn_floating_text(text: String, pos: Vector2, color: Color) -> void:
	var floating_text = FLOATING_TEXT_SCENE.instantiate()
	feedback.add_child(floating_text)
	floating_text.setup(text, pos, color)


func _start_shake(duration: float, strength: float) -> void:
	shake_time = maxf(shake_time, duration)
	shake_strength = maxf(shake_strength, strength)


func _update_camera_shake(delta: float) -> void:
	if shake_time <= 0.0:
		camera.offset = Vector2.ZERO
		shake_strength = 0.0
		return

	shake_time -= delta
	camera.offset = Vector2(
		rng.randf_range(-shake_strength, shake_strength),
		rng.randf_range(-shake_strength, shake_strength)
	)
	shake_strength = maxf(shake_strength - delta * 18.0, 0.0)
