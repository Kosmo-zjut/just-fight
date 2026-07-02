extends Node
## 运行时调试日志系统：自动记录所有错误/警告/异常到文件
## 作为 autoload 使用 (在 Project Settings 中注册为 "DebugLogger")
## 日志文件位置: user://godot_debug_log.txt

const LOG_PATH := "user://godot_debug_log.txt"

var _file: FileAccess
var _error_count := 0
var _warning_count := 0
var _has_crashed := false

func _init() -> void:
	_file = FileAccess.open(LOG_PATH, FileAccess.WRITE)
	if _file:
		var sep := "="
		_file.store_line(sep.repeat(60))
		_file.store_line("Just Fight! Debug Log")
		_file.store_line("Started: %s" % Time.get_datetime_string_from_system())
		_file.store_line(sep.repeat(60))
		_file.store_line("")


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		_flush_summary()


## 记录一行日志
func log(msg: String) -> void:
	if _file:
		var ts := Time.get_datetime_string_from_system()
		_file.store_line("[%s] %s" % [ts, msg])
		_file.flush()


## 记录一个错误
func log_error(msg: String) -> void:
	_error_count += 1
	if _file:
		var ts := Time.get_datetime_string_from_system()
		_file.store_line("[%s] ERROR #%d: %s" % [ts, _error_count, msg])
		_file.store_line("")
		_file.flush()
	print("ERROR: %s" % msg)


## 记录一个警告
func log_warning(msg: String) -> void:
	_warning_count += 1
	if _file:
		var ts := Time.get_datetime_string_from_system()
		_file.store_line("[%s] WARNING #%d: %s" % [ts, _warning_count, msg])
		_file.flush()


## 标记严重崩溃
func log_crash(msg: String) -> void:
	_has_crashed = true
	log_error("CRASH: %s" % msg)


func _flush_summary() -> void:
	if _file:
		var sep := "="
		var dash := "-"
		_file.store_line("")
		_file.store_line(dash.repeat(60))
		_file.store_line("Summary")
		_file.store_line(dash.repeat(60))
		_file.store_line("  Errors:   %d" % _error_count)
		_file.store_line("  Warnings: %d" % _warning_count)
		_file.store_line("  Crashed:  %s" % ("Yes" if _has_crashed else "No"))
		_file.store_line(sep.repeat(60))
		_file.store_line("")
		_file.close()
