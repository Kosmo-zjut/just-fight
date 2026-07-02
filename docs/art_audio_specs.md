# Just Fight! Art And Audio Specs

## Project Direction

Just Fight! is a 2D top-down action roguelite arena game.

Core loop: move, aim, attack, dodge, defeat enemy waves, collect experience, choose random upgrades, survive escalating pressure, and defeat an elite or boss.

Reference feel:
- Vampire Survivors: enemy waves, fast readable progression, upgrade choices.
- 20 Minutes Till Dawn: active aiming, weapon builds, compact survival runs.
- Brotato: arena pressure, short runs, simple but expressive stats.
- Hades: snappy attacks, clear hit feedback, readable telegraphs.

The first playable target is a 5-minute arena run with one hero, one map, three enemy types, one elite, one basic weapon, several upgrade choices, and placeholder UI.

## Implemented Features (2026-06-30)

### Game Core
- Player: 8-directional WASD movement, mouse/space attack, shift dodge.
- Attack: melee arc attack area with configurable radius, damage, and cooldown.
- Upgrades: random 3-choice pool: damage, speed, cooldown, range, health, magnet.
- Enemy spawning: chaser, dasher, brute elite; scaling difficulty over time.
- Experience pickups with magnet mechanic.

### Dodge System
- Shift dodge: 2.2x speed boost for 0.14s, 0.9s cooldown.
- Dodge invincibility: player is immune to enemy contact damage while dodging.
- Collision passthrough: `CollisionShape2D` is disabled during dodge, allowing the player to phase through enemies. Terrain/arena walls still apply.

### Character System
- Out-of-run character data: `CharacterData` Resource (`scripts/resources/character_data.gd`).
- Current hero: **Jeff (杰夫)** / Fighter.
- Base stats: HP 100, Speed 260, Attack 24, Radius 58, Cooldown 0.35s.
- Each character can have unique dodge skills.

### Hero Skills
- **Blazing Dash (爆炎冲刺)** — Jeff's unique dodge skill.
  - Leaves a burning trail along the dodge path (every ~28px).
  - Trail damage: 6 burn damage every 0.35s for 1s.
  - Trail fades out with opacity tween.

### Damage Source System
- `DamageSource` Resource (`scripts/resources/damage_source.gd`).
- `SourceType` enum: PLAYER, ENEMY, BURN, DOT.
- `DamageTag` enum: MELEE, BURN, PROJECTILE.
- All `take_damage()` calls accept an optional `DamageSource` parameter for future damage-type modifiers (e.g., "+burn damage" upgrades).

### Arena Walls
- 4 `StaticBody2D` wall segments forming a 1220x660 arena boundary.
- Collision layer 4; enemies and the player are contained.

### UI
- Health bar, XP bar, timer, level display.
- Upgrade selection panel (pauses game, 3 random choices).
- Game Over panel with restart.
- **Pause menu**: Esc to pause/resume; disabled during upgrade/game-over.
- **Backpack panel**: Tab to open/close; emptyshell for future inventory system.
- Floating damage/XP text with fade-out animation.

### Debug System
- `DebugLogger` autoload (`scripts/debug_logger.gd`): writes runtime logs to `user://godot_debug_log.txt`.

### Tech Stack
- Godot 4.7 stable, Forward+ renderer, D3D12 on Windows.
- Jolt Physics for 2D.

## Visual Style

Primary style: pixel art, top-down or three-quarter top-down.

Avoid mixing:
- High-resolution painted characters with pixel tiles.
- 16 px characters with 64 px tiles unless deliberately scaled.
- Soft hand-painted VFX with sharp pixel sprites.
- UI styles that feel like a different game genre.

Preferred constraints:
- Pixel art with clean silhouettes.
- Strong contrast between player, enemies, projectiles, hazards, and pickups.
- Limited but not monotone palette.
- Readability over detail.

## Resolution And Scale

Target viewport:
- Base design resolution: 1280x720.
- Godot stretch: canvas_items, expand.

Pixel unit plan:
- Tile size: 32x32 px.
- Player sprite footprint: 32x32 or 48x48 px.
- Small enemies: 32x32 px.
- Medium enemies: 48x48 px.
- Elite or boss: 64x64 to 96x96 px.
- Pickups/icons: 16x16 or 32x32 px.

Import rules:
- Texture filter: nearest.
- Mipmaps: off for pixel art unless a specific asset needs scaling.
- Sprite sheets should have even frame sizes with no padding ambiguity.

## Character Assets

Player character requirements:
- Idle: 4 frames minimum.
- Run: 6 to 8 frames.
- Attack: 4 to 6 frames per main attack.
- Hurt: 2 to 3 frames or flash-only fallback.
- Death: 6 to 8 frames or dissolve/fade fallback.

Directional needs:
- Minimum viable: right-facing sprite flipped for left, shared front/back if acceptable.
- Preferred: 4 directions: down, up, left, right.
- Premium: 8 directions only if the asset pack already supports it.

Player readability:
- The player must have a distinct outline or strong value contrast.
- Weapon swing or projectile origin should be easy to identify.
- Important animations should complete quickly and not lock the player too long.

## Enemy Assets

Enemy roles for first version:
- Chaser: moves directly toward player.
- Dasher: pauses, telegraphs, then lunges.
- Shooter: keeps distance and fires slow projectiles.
- Elite: larger variant with one extra attack pattern.

Enemy animation requirements:
- Idle or move: 4 to 8 frames.
- Attack or telegraph: 3 to 6 frames.
- Hurt: flash fallback allowed.
- Death: 4 to 8 frames, or particle burst fallback.

Enemy readability:
- Chasers should be visually simple.
- Dashers need an obvious charge pose or warning mark.
- Shooters need a visible projectile spawn point.
- Elites need larger silhouette and stronger color accent.

## Weapons

Weapon categories:
- Melee arc: sword, axe, punch, slash.
- Projectile: knife, magic bolt, bullet, arrow.
- Area effect: shockwave, fire circle, poison cloud.
- Orbiting or summoned weapon: later feature, not first milestone.

Weapon asset requirements:
- Icon: 32x32 px.
- In-world sprite: 16x16 to 48x48 px depending on weapon.
- Melee slash: sprite sheet or particle effect with 4 to 6 frames.
- Projectile: clear silhouette and small trail.

Gameplay clarity:
- Player attacks should have a clear start, active hit moment, and recovery.
- Enemy attacks need stronger telegraphing than player attacks.
- Hit effects should be short and bright, usually under 0.2 seconds.

## Magic And VFX

VFX types:
- Hit spark.
- Slash arc.
- Projectile trail.
- Explosion or burst.
- Level-up effect.
- Pickup sparkle.
- Enemy spawn marker.
- Elite warning marker.

VFX specs:
- Small effects: 32x32 px.
- Medium effects: 64x64 px.
- Large effects: 96x96 or 128x128 px.
- Frame count: 4 to 12 frames.
- Duration: usually 0.1 to 0.5 seconds.

Rules:
- VFX should not hide enemy telegraphs.
- Damage, healing, pickups, and danger should use different colors.
- If the screen gets busy, reduce opacity or duration before reducing gameplay information.

## Maps And Environment

First map:
- One enclosed arena.
- Tile size: 32x32 px.
- Walkable floor, walls or boundary, simple props.
- No complex pathfinding obstacles in the first version.

Tileset requirements:
- Ground/floor tiles.
- Boundary/wall tiles.
- At least 4 decorative prop types.
- Optional: animated hazards after the first playable version.

Map readability:
- Gameplay space must remain clear.
- Decorations should not look like enemies, pickups, or projectiles.
- Collision objects must visually match their blocking shape.

## UI Assets

Required UI:
- Health bar.
- Experience bar.
- Timer.
- Level-up choice panel.
- Pause menu.
- Game over screen.
- Weapon/upgrade icons.

UI style:
- Compact, readable, game-first.
- Pixel UI is preferred if it matches the sprite style.
- Use icons where possible.
- Avoid large decorative panels during combat.

Icon specs:
- 32x32 px for normal upgrade icons.
- 64x64 px for large choice cards if needed.
- Transparent PNG preferred.

## Audio Direction

Music style:
- Energetic dark fantasy, arcade action, or synth roguelite.
- Loops should support repeated 5-minute runs.
- Avoid vocals for gameplay tracks.

Music needs:
- Main menu loop: 60 to 120 seconds.
- Arena combat loop: 90 to 180 seconds.
- Elite or boss layer/track: 60 to 120 seconds.
- Game over sting: 2 to 6 seconds.
- Victory sting: 3 to 8 seconds.

File formats:
- OGG Vorbis for looping music.
- WAV for short sound effects during iteration.
- OGG for compressed final SFX if needed.

## Sound Effects

Required SFX:
- Player attack swing.
- Player attack hit.
- Player hurt.
- Enemy hurt.
- Enemy death.
- Projectile fire.
- Projectile impact.
- Pickup collect.
- Level up.
- Upgrade selected.
- UI hover/click.
- Elite warning.

SFX rules:
- Combat SFX should be short and layered.
- Player feedback sounds should be clearer than enemy ambient noise.
- Avoid long tails on common repeated sounds.
- Pitch variation should be used for repeated enemy hits.

Suggested loudness hierarchy:
- Critical warnings and level-up: loudest.
- Player hit and enemy hit: strong.
- Basic attacks: moderate.
- Pickups and UI: light.
- Ambient loops: quiet.

## Asset Folder Plan

Use this layout unless the project later develops a stronger convention:

```text
assets/
  art/
    characters/
      player/
      enemies/
    vfx/
    weapons/
    tilesets/
    ui/
  audio/
    music/
    sfx/
  fonts/
  third_party/
    README.md
```

Every third-party asset pack should be documented in `assets/third_party/README.md` with:
- Asset name.
- Source URL.
- Author.
- License.
- Whether commercial use is allowed.
- Whether attribution is required.
- Date downloaded.
- Any modifications made.

## Naming Rules

Use lowercase snake_case:

```text
player_knight_run_32x32.png
enemy_slime_move_32x32.png
weapon_sword_icon_32x32.png
vfx_slash_arc_64x64.png
tileset_arena_dungeon_32x32.png
sfx_player_hit_01.wav
music_arena_loop_01.ogg
```

Godot resource names should match source asset names where practical.

## License Rules

Preferred licenses:
- CC0.
- Public domain.
- Paid commercial license with clear terms.
- CC BY if attribution is acceptable.

Avoid unless explicitly approved:
- Non-commercial licenses.
- No-derivatives licenses.
- Unclear reposted asset packs.
- Assets ripped from commercial games.
- AI-generated assets with unclear usage rights from third-party marketplaces.

## Prototype Asset Strategy

Phase 1:
- Use placeholder shapes or free CC0 assets.
- Prioritize gameplay clarity over beauty.

Phase 2:
- Replace with a coherent free or paid asset pack.
- Keep dimensions and animation requirements consistent.

Phase 3:
- Commission or generate custom hero, enemies, VFX, and music after the core loop is fun.

Do not spend heavily on final art before the first playable loop is tested.
