extends Label

## 浮动文字：显示伤害/经验数字，向上飘动并淡出后自动销毁

func setup(text_content: String, pos: Vector2, color: Color) -> void:
	text = text_content
	self.position = pos
	# Label 没有直接 color 属性，需要通过主题覆盖设置文字颜色
	add_theme_color_override("font_color", color)

	# 向上飘动 + 淡出动画
	var tween: Tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "position:y", position.y - 36, 0.8)
	tween.parallel().tween_property(self, "modulate:a", 0.0, 0.8)
	tween.finished.connect(queue_free)
