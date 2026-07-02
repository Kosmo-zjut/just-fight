extends Node

const MAIN_SCENE := preload("res://scenes/main.tscn")
const DamageSource := preload("res://scripts/resources/damage_source.gd")

func _ready() -> void:
	await _run()


func _run() -> void:
	var main = MAIN_SCENE.instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame

	assert(is_instance_valid(main.player), "Player should spawn")
	assert(main.enemies.get_child_count() >= 1, "At least one enemy should spawn quickly")

	var player = main.player
	player.take_damage(1, DamageSource.enemy_contact("test"))
	assert(player.health == player.max_health - 1, "Player should accept damage source argument")

	main._on_player_attack_requested(player.global_position, Vector2.LEFT, 999, 120.0)
	await get_tree().create_timer(0.3).timeout

	player.dodge_started.emit()
	await get_tree().process_frame
	player.dodge_ended.emit()
	await get_tree().process_frame

	print("SMOKE_GAMEPLAY_OK")
	get_tree().quit()
