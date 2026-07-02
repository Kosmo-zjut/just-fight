# AI 美术生成自动化流程

## 目标

减少重复写提示词，让 Just Fight! 的 AI 美术生成保持统一风格、统一尺寸、统一命名，并方便后续接入不同生图工具。

本流程先解决：
- 不用每次重写角色设定。
- 不用每次重写像素风规格。
- 不用每次重写动作帧要求。
- 批量生成角色、敌人、武器、特效、地图、UI 的提示词。

后续可以继续接入：
- OpenAI 图像生成 API。
- ComfyUI。
- Stable Diffusion WebUI。
- Midjourney 手动批量提示词。
- 其他支持 API 或工作流文件的生图工具。

## 推荐工作流

```text
资源规格文档
-> 角色/敌人/特效需求表
-> 自动生成提示词
-> 批量生图
-> 筛选结果
-> 切图/命名/透明背景
-> 放入 assets 目录
-> Godot 中验证
```

AI 负责生成候选图，Codex 负责组织、命名、接入项目，你负责最终判断“这张像不像、能不能用”。

## 固定风格锚点

所有提示词都应包含这些约束：

```text
2D top-down pixel art game asset, 32x32 pixel tile grid, clean silhouette, readable in gameplay, limited palette, crisp pixel edges, transparent background, no text, no UI frame, consistent style, fantasy action roguelite
```

中文理解：
- 2D 俯视角。
- 像素风。
- 轮廓清晰。
- 游戏中容易看懂。
- 有限调色板。
- 边缘清楚。
- 透明背景。
- 不要文字。
- 不要 UI 框。
- 风格统一。

## 负面提示词

尽量统一使用：

```text
realistic, 3d render, anime illustration, soft painting, watercolor, blurry, anti-aliased edges, inconsistent outfit, extra limbs, broken weapon, text, watermark, logo, background scene, dramatic lighting, perspective camera
```

中文理解：
- 不要写实。
- 不要 3D。
- 不要厚涂或水彩。
- 不要模糊边缘。
- 不要服装漂移。
- 不要多肢体。
- 不要武器变形。
- 不要文字、水印、logo。
- 不要带完整背景。

## 角色生成原则

先生成角色基准图，再生成动画。

推荐顺序：

```text
character_reference
idle_right
run_right
attack_right
hurt
death
```

第一版只做右方向即可：
- 右方向可以在 Godot 中翻转成左方向。
- 上下方向等玩法稳定后再补。

角色动作不要一口气生成四方向全套。先做一个方向并在 Godot 中验证手感，再扩展方向。

## 敌人生成原则

敌人要比玩家简单。

第一版敌人只需要：

```text
move
attack_or_telegraph
death_optional
```

受伤可以先用 Godot 闪白代替。
死亡可以先用粒子或爆开特效代替。

## 特效生成原则

特效应该和角色动作分开生成。

推荐单独生成：

```text
slash_arc
hit_spark
magic_bolt
explosion
level_up
pickup_sparkle
enemy_spawn_marker
elite_warning_marker
```

这样角色动画不会被 AI 画乱，特效也可以复用到多个角色和武器。

## 文件命名

沿用项目资源规格：

```text
player_knight_idle_right_32x32_4f.png
player_knight_run_right_32x32_6f.png
player_knight_attack_right_64x64_8f.png
enemy_slime_move_32x32_4f.png
vfx_slash_arc_64x64_6f.png
tileset_arena_dungeon_32x32.png
```

## 自动化脚本

项目内提供提示词生成脚本：

```text
tools/generate_art_prompts.py
```

它不会直接联网生图，而是根据预设生成一批稳定提示词。这样无论你用哪个生图工具，都可以复制同一套提示词。

后续如果要真正自动生成图片，需要先确定生图后端：
- 如果用 OpenAI 图像 API，需要 API key。
- 如果用 ComfyUI，需要本地 ComfyUI 服务和工作流。
- 如果用 Stable Diffusion WebUI，需要本地 WebUI API。
- 如果用网页工具，通常只能半自动复制提示词。

## 最小推荐路线

第一批只生成：

```text
player_knight_reference
player_knight_idle_right_4f
player_knight_run_right_6f
player_knight_attack_right_6f
enemy_slime_move_4f
enemy_bat_move_4f
enemy_brute_move_4f
vfx_slash_arc_6f
vfx_hit_spark_4f
```

不要一开始生成所有方向、所有动作、所有角色。先让一套最小资源在 Godot 里跑起来。

## 判断一张图能不能用

检查：
- 缩小到实际游戏尺寸后是否看得清。
- 每帧角色轮廓是否一致。
- 武器是否每帧都还是同一把。
- 服装主色是否稳定。
- 动作是否能循环。
- 是否有透明背景。
- 是否没有文字和水印。

如果这些不满足，优先重新生成，而不是强行接入。
