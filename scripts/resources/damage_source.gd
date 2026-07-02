class_name DamageSource
extends Resource
## 伤害来源描述：记录每次伤害的来源类型和标签，为后续伤害加成（如灼烧伤害提升）提供基础

enum SourceType { PLAYER, ENEMY, BURN, DOT }
enum DamageTag { MELEE, BURN, PROJECTILE }

## 伤害来源类型
@export var source_type: SourceType = SourceType.PLAYER
## 来源 ID（角色名/技能名，如 "jeff_blazing_dash"）
@export var source_id: String = ""
## 伤害标签（可叠加多个）
@export var tags: Array[DamageTag] = []
## 基础伤害倍率（默认为 1.0）
@export var base_modifier: float = 1.0


## 便捷构造：玩家攻击来源
static func player_melee() -> Resource:
	var ds := new()
	ds.source_type = SourceType.PLAYER
	ds.source_id = "jeff"
	ds.tags = [DamageTag.MELEE]
	return ds


## 便捷构造：灼烧伤害来源
static func burn(source_character_id: String = "") -> Resource:
	var ds := new()
	ds.source_type = SourceType.BURN
	ds.source_id = source_character_id
	ds.tags = [DamageTag.BURN]
	return ds


## 便捷构造：敌人伤害来源
static func enemy_contact(enemy_kind: String = "") -> Resource:
	var ds := new()
	ds.source_type = SourceType.ENEMY
	ds.source_id = enemy_kind
	ds.tags = [DamageTag.MELEE]
	return ds


## 获取最终伤害值（考虑倍率）
func get_final_damage(base_damage: float) -> float:
	return base_damage * base_modifier
