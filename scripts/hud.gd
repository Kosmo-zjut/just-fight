extends CanvasLayer

signal upgrade_selected(upgrade_id: String)
signal restart_requested
## 背包打开/关闭信号
signal backpack_toggled(open: bool)

@onready var health_bar: ProgressBar = %HealthBar
@onready var xp_bar: ProgressBar = %XpBar
@onready var timer_label: Label = %TimerLabel
@onready var level_label: Label = %LevelLabel
@onready var upgrade_panel: PanelContainer = %UpgradePanel
@onready var upgrade_buttons: VBoxContainer = %UpgradeButtons
@onready var game_over_panel: PanelContainer = %GameOverPanel
@onready var final_label: Label = %FinalLabel
@onready var pause_panel: PanelContainer = %PausePanel
@onready var backpack_panel: PanelContainer = %BackpackPanel

var _backpack_open := false
var _status_version := 0

func _ready() -> void:
	upgrade_panel.visible = false
	game_over_panel.visible = false
	pause_panel.visible = false
	backpack_panel.visible = false


## 处理 Esc 键切换暂停状态, Tab 键切换背包
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		# 升级中或已死亡时不允许暂停
		if upgrade_panel.visible or game_over_panel.visible or not get_tree().current_scene:
			return
		_toggle_pause()
	if event.is_action_pressed("backpack_toggle"):
		# 已暂停或结束时不响应
		if get_tree().paused and not _backpack_open:
			return
		_toggle_backpack()


func _toggle_pause() -> void:
	var paused := not get_tree().paused
	get_tree().paused = paused
	pause_panel.visible = paused


func _on_resume_button_pressed() -> void:
	_toggle_pause()


func _toggle_backpack() -> void:
	_backpack_open = not _backpack_open
	get_tree().paused = _backpack_open
	backpack_panel.visible = _backpack_open
	backpack_toggled.emit(_backpack_open)


func set_health(current: int, maximum: int) -> void:
	health_bar.max_value = maximum
	health_bar.value = current


func set_experience(current: int, required: int, level: int) -> void:
	xp_bar.max_value = required
	xp_bar.value = current
	level_label.text = "Lv %d" % level


func show_status(message: String) -> void:
	## 在屏幕底部显示临时状态文字，2 秒后恢复为操作提示
	_status_version += 1
	var version := _status_version
	%HelpLabel.text = message
	var timer: SceneTreeTimer = get_tree().create_timer(2.0)
	timer.timeout.connect(func() -> void:
		if version == _status_version:
			%HelpLabel.text = "WASD/方向键: 移动  |  鼠标/空格: 攻击  |  Shift: 闪避"
	)


func set_time(seconds: float) -> void:
	var total := int(seconds)
	var minutes := int(total / 60)
	var remainder := total % 60
	timer_label.text = "%02d:%02d" % [minutes, remainder]


func show_upgrade_choices(choices: Array) -> void:
	get_tree().paused = true
	upgrade_panel.visible = true
	for child in upgrade_buttons.get_children():
		child.queue_free()

	for choice in choices:
		var button := Button.new()
		button.text = "%s\n%s" % [choice["name"], choice["description"]]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(420, 72)
		button.pressed.connect(func() -> void:
			upgrade_panel.visible = false
			get_tree().paused = false
			upgrade_selected.emit(choice["id"])
		)
		upgrade_buttons.add_child(button)


func show_game_over(survival_time: float, level: int) -> void:
	get_tree().paused = true
	game_over_panel.visible = true
	final_label.text = "存活 %s | 等级 %d" % [timer_label.text, level]


func _on_restart_button_pressed() -> void:
	get_tree().paused = false
	restart_requested.emit()
