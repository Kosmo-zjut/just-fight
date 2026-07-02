from __future__ import annotations

import argparse
from dataclasses import dataclass
from pathlib import Path


STYLE_ANCHOR = (
    "2D top-down pixel art game asset, clean silhouette, readable in gameplay, "
    "limited palette, crisp pixel edges, transparent background, no text, no UI frame, "
    "consistent fantasy action roguelite style"
)

NEGATIVE_PROMPT = (
    "realistic, 3d render, anime illustration, soft painting, watercolor, blurry, "
    "anti-aliased edges, inconsistent outfit, extra limbs, broken weapon, text, "
    "watermark, logo, background scene, dramatic lighting, perspective camera"
)


@dataclass(frozen=True)
class AssetPrompt:
    filename: str
    prompt: str
    negative: str = NEGATIVE_PROMPT


def character_prompts(character_id: str, description: str) -> list[AssetPrompt]:
    base = f"{STYLE_ANCHOR}, character: {description}"
    return [
        AssetPrompt(
            f"{character_id}_reference_48x48.png",
            f"{base}, single full-body character reference sprite, facing right, 48x48 pixels",
        ),
        AssetPrompt(
            f"{character_id}_idle_right_48x48_4f.png",
            f"{base}, 4-frame sprite sheet, idle animation, facing right, 48x48 pixels per frame, evenly spaced frames",
        ),
        AssetPrompt(
            f"{character_id}_run_right_48x48_6f.png",
            f"{base}, 6-frame sprite sheet, run animation cycle, facing right, 48x48 pixels per frame, evenly spaced frames",
        ),
        AssetPrompt(
            f"{character_id}_attack_right_64x64_6f.png",
            f"{base}, 6-frame sprite sheet, quick melee attack animation, facing right, 64x64 pixels per frame, clear windup hit recovery, consistent weapon",
        ),
    ]


def enemy_prompts(enemy_id: str, description: str, size: str = "32x32") -> list[AssetPrompt]:
    base = f"{STYLE_ANCHOR}, enemy: {description}"
    return [
        AssetPrompt(
            f"{enemy_id}_move_{size}_4f.png",
            f"{base}, 4-frame sprite sheet, simple movement loop, {size} pixels per frame, evenly spaced frames",
        ),
        AssetPrompt(
            f"{enemy_id}_telegraph_{size}_4f.png",
            f"{base}, 4-frame sprite sheet, attack warning telegraph animation, {size} pixels per frame, readable danger pose",
        ),
    ]


def vfx_prompts() -> list[AssetPrompt]:
    return [
        AssetPrompt(
            "vfx_slash_arc_64x64_6f.png",
            f"{STYLE_ANCHOR}, 6-frame sprite sheet, yellow white melee slash arc effect, 64x64 pixels per frame, transparent background",
        ),
        AssetPrompt(
            "vfx_hit_spark_32x32_4f.png",
            f"{STYLE_ANCHOR}, 4-frame sprite sheet, bright hit spark impact effect, 32x32 pixels per frame, transparent background",
        ),
        AssetPrompt(
            "vfx_enemy_spawn_marker_64x64_8f.png",
            f"{STYLE_ANCHOR}, 8-frame sprite sheet, enemy spawn warning marker on ground, 64x64 pixels per frame, transparent background",
        ),
    ]


def default_prompt_pack() -> list[AssetPrompt]:
    prompts: list[AssetPrompt] = []
    prompts.extend(
        character_prompts(
            "player_knight",
            "young blue-cloaked arena fighter with short sword, cyan accent color, compact heroic silhouette",
        )
    )
    prompts.extend(enemy_prompts("enemy_slime", "green slime chaser with simple round silhouette", "32x32"))
    prompts.extend(enemy_prompts("enemy_dasher", "orange horned imp dasher with aggressive triangular silhouette", "32x32"))
    prompts.extend(enemy_prompts("enemy_brute", "large crimson brute monster, heavy body, elite threat silhouette", "64x64"))
    prompts.extend(vfx_prompts())
    return prompts


def write_markdown(prompts: list[AssetPrompt], output_path: Path) -> None:
    lines = [
        "# Just Fight! AI Art Prompt Pack",
        "",
        "Generated prompt pack. Copy each prompt into your image tool, then save the result using the suggested filename.",
        "",
    ]

    for item in prompts:
        lines.extend(
            [
                f"## {item.filename}",
                "",
                "**Prompt**",
                "",
                "```text",
                item.prompt,
                "```",
                "",
                "**Negative Prompt**",
                "",
                "```text",
                item.negative,
                "```",
                "",
            ]
        )

    output_path.parent.mkdir(parents=True, exist_ok=True)
    output_path.write_text("\n".join(lines), encoding="utf-8")


def main() -> None:
    parser = argparse.ArgumentParser(description="Generate reusable AI art prompts for Just Fight!")
    parser.add_argument(
        "--output",
        default="docs/generated_art_prompts.md",
        help="Markdown file to write.",
    )
    args = parser.parse_args()

    output_path = Path(args.output)
    write_markdown(default_prompt_pack(), output_path)
    print(f"Wrote {output_path}")


if __name__ == "__main__":
    main()
