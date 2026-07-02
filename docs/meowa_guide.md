# Meowa 游戏资产生成 - 完整指南

> API Key: `ma_live_WOa6mtq7b1LM2Qo6tC_pXzdtpW7vtlnO`
> 余额: 600 credits + 180 trial credits (trial 在 2026-07-31 过期)
> CLI: `tools/meowa-skills/skills/game-assets/meowart_api.py`

---

## 0. 常用 CREDIT 消耗

| 类别 | 每次消耗 | 备注 |
|------|:---:|------|
| 像素角色 (pixel_char_*) | ~5 credits | 一次生成 2 个 |
| 像素物品/道具 (food/object) | ~5 credits | 一次生成 8 个 |
| HD 角色 (hd_char_*) | ~10 credits | 单张 |
| 像素纹理 (texture-gen) | ~10 credits | 单张可平铺 |
| Tileset (tileset-gen) | ~15 credits | dual-grid 15 张 |
| 去背景 (remove-bg) | ~2 credits | 像素/HD 模式 |
| 像素化 (pixelate) | ~3 credits | 大图→像素 |
| 动画 (animate) | ~8 credits | WebP/GIF/SpriteSheet |
| 音效 (sound/sfx) | ~5 credits | 单条/音效包 |
| 音乐 (music demo) | ~20 credits | 30s 试听 |
| 无缝循环 (self-loop) | ~5 credits | 单方向/四向 |

---

## 1. 像素精灵 (Pixel Sprite) — 角色/怪物/物品/Icon

### 查看模板列表
```bash
python skills/game-assets/meowart_api.py pixel-gen-template-info
```

### 可用人物模板

| 模板 | 风格 | 尺寸 | 数量 | 
|------|------|:---:|:---:|
| pixel_char_1 | 高精度奇幻复古 | 128px | 2 |
| pixel_char_2 | Q版奇幻 | 128px | 2 |
| **pixel_char_3** | **国风高精细复古** | 128px | 2 |
| pixel_char_4 | Q版国风 | 128px | 2 |
| pixel_char_5 | 温馨绘本 | 128px | 2 |
| pixel_char_6 | 治愈系可爱 | 128px | 2 |
| pixel_char_7 | 无面孔幻想 | 128px | 2 |
| pixel_char_8 | 低分辨率中世纪厚描边 | 64px | 2 |
| pixel_char_9 | 极简童话 | 128px | 2 |
| pixel_char_10 | 精致童话 | 128px | 2 |
| 无描边人物 | 治愈系Q版 | 128px | 2 |
| wuxia_character_5x5 | 武侠像素小人 | 32px | 15 |
| template5x5 | 5x5通用 | - | 15 |

### 物品/Icon 模板 (一次 8 个 64x64)
`food`, `object` 等

### 设置朝向
```bash
python skills/game-assets/meowart_api.py pixel-gen-run \
  --template-name pixel_char_3 \
  --requirement "角色描述" \
  --template-config '{"direction":"front"}'
```
支持: `front`, `left`, `right`, `back`

### 参考图生成
```bash
python skills/game-assets/meowart_api.py pixel-gen-run \
  --template-name pixel_char_1 \
  --requirement "保持这张图的风格和配色" \
  --reference-file ./reference.png
```

---

## 2. HD 资产 (高清角色/物品)

### 查看模板
```bash
python skills/game-assets/meowart_api.py hd-gen-template-info
```

### 生成示例
```bash
python skills/game-assets/meowart_api.py hd-gen-run \
  --template-name hd_char_1 \
  --requirement "角色描述" \
  --template-config '{"direction":"front"}' \
  --hd-remove-bg-mode batch
```

---

## 3. 纹理 & Tileset

### 可平铺纹理
```bash
python skills/game-assets/meowart_api.py texture-gen-run \
  --prompt "mossy cracked stone floor" \
  --texture-name "砖墙" \
  --texture-name "苔藓石块"
```

### Dual-grid 地形 Tileset
```bash
python skills/game-assets/meowart_api.py tileset-gen-run \
  --prompt "lush grass foreground plus shallow blue water background"
```

---

## 4. 图片后处理

### 去背景
```bash
# 像素图去白底
python skills/game-assets/meowart_api.py remove-background-run \
  --image-file ./pixel.png --method pixel

# HD 图去底
python skills/game-assets/meowart_api.py remove-background-run \
  --image-file ./hd.png --method hd
```

### 大图→像素化
```bash
python skills/game-assets/meowart_api.py pixelate-run \
  --image-file ./large_ai_output.png
```

### 无缝循环
```bash
python skills/game-assets/meowart_api.py self-loop-run \
  --image-file ./tile.png --direction horizontal
# 四向无缝: --mode full
```

---

## 5. 动画

```bash
python skills/game-assets/meowart_api.py animate-run \
  --image-file ./sprite.png \
  --prompt "character idle breathing" \
  --is-pixel \
  --output-format spritesheet
```
输出格式: `webp`, `gif`, `spritesheet`

---

## 6. 音效

```bash
# 单条
python skills/game-assets/meowart_api.py sound-run \
  --prompt "8-bit sword slash for pixel RPG" --duration 1

# 音效包
python skills/game-assets/meowart_api.py sound-run \
  --prompt "combat pack: slash, block, pickup, drink" \
  --sound-pack --count 4 --duration 1
```

---

## 7. 音乐

```bash
# 仅生成描述
python skills/game-assets/meowart_api.py music-run \
  --prompt "A cozy pixel RPG village theme with flute"

# 生成 30s demo
python skills/game-assets/meowart_api.py music-run \
  --prompt "A cozy pixel RPG village theme with flute" \
  --audio-generate --demo
```

---

## 8. 通用生成 (Gemini)

非像素概念图、大背景、UI 视觉稿时使用：
```bash
python skills/game-assets/meowart_api.py gemini-generate-content \
  --text "high-res fantasy arena concept art, 16:9"
```

> 像素资产不要用这个，优先用 pixel-gen-run。

---

## 9. 查询余额

```bash
python skills/game-assets/meowart_api.py credits-balance
```

## 10. API Key 页面

https://meowa.ai/#/api-keys

## 11. 常用环境变量

```powershell
$env:MEOWART_API_KEY = "ma_live_xxxx"
```
