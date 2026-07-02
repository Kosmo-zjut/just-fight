class_name CharacterData
extends Resource
## 局外角色数据：定义角色的基础属性和技能

## 角色名
@export var char_name: String = ""
## 职业
@export var char_class: String = ""

## 基础属性
@export var base_health: int = 100
@export var base_speed: float = 260.0
@export var base_attack_damage: int = 24
@export var base_attack_radius: float = 58.0
@export var base_attack_cooldown: float = 0.35

## 技能列表 [{id, name, description}]
@export var skills: Array[Dictionary] = []


## 预置角色：杰夫
static func create_jeff() -> Resource:
	var data := new()
	data.char_name = "杰夫"
	data.char_class = "格斗家"
	data.base_health = 100
	data.base_speed = 260.0
	data.base_attack_damage = 24
	data.base_attack_radius = 58.0
	data.base_attack_cooldown = 0.35
	data.skills = [{
		"id": "blazing_dash",
		"name": "爆炎冲刺",
		"description": "冲刺留下燃烧路径，对敌人造成灼烧伤害"
	}]
	return data


## 检查角色是否拥有指定技能
func has_skill(skill_id: String) -> bool:
	for skill in skills:
		if skill.get("id", "") == skill_id:
			return true
	return false
