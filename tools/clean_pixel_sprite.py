from __future__ import annotations

import argparse
from pathlib import Path

from PIL import Image


def is_light_neutral(pixel: tuple[int, int, int, int], threshold: int) -> bool:
    r, g, b, a = pixel
    if a == 0:
        return False
    return r >= threshold and g >= threshold and b >= threshold and max(r, g, b) - min(r, g, b) <= 18


def transparent_neighbor_count(pixels, width: int, height: int, x: int, y: int) -> int:
    count = 0
    for ny in range(max(0, y - 1), min(height, y + 2)):
        for nx in range(max(0, x - 1), min(width, x + 2)):
            if nx == x and ny == y:
                continue
            if pixels[nx, ny][3] == 0:
                count += 1
    return count


def visible_neighbor_count(pixels, width: int, height: int, x: int, y: int) -> int:
    count = 0
    for ny in range(max(0, y - 1), min(height, y + 2)):
        for nx in range(max(0, x - 1), min(width, x + 2)):
            if nx == x and ny == y:
                continue
            if pixels[nx, ny][3] > 0:
                count += 1
    return count


def clean_sprite(
    source: Path,
    output: Path,
    light_threshold: int,
    edge_neighbors: int,
    remove_singletons: bool,
) -> dict[str, int]:
    image = Image.open(source).convert("RGBA")
    pixels = image.load()
    width, height = image.size
    to_clear: set[tuple[int, int]] = set()

    stats = {
        "visible_before": 0,
        "whiteish_before": 0,
        "semi_before": 0,
        "light_edge_cleared": 0,
        "singletons_cleared": 0,
    }

    for y in range(height):
        for x in range(width):
            pixel = pixels[x, y]
            if pixel[3] > 0:
                stats["visible_before"] += 1
            if pixel[3] > 0 and pixel[3] < 255:
                stats["semi_before"] += 1
            if pixel[3] > 0 and pixel[0] > 220 and pixel[1] > 220 and pixel[2] > 220:
                stats["whiteish_before"] += 1

            if is_light_neutral(pixel, light_threshold):
                if transparent_neighbor_count(pixels, width, height, x, y) >= edge_neighbors:
                    to_clear.add((x, y))
                    stats["light_edge_cleared"] += 1
                    continue

            if remove_singletons and pixel[3] > 0 and visible_neighbor_count(pixels, width, height, x, y) <= 1:
                to_clear.add((x, y))
                stats["singletons_cleared"] += 1

    for x, y in to_clear:
        pixels[x, y] = (255, 255, 255, 0)

    stats["cleared_total"] = len(to_clear)
    stats["visible_after"] = 0
    stats["whiteish_after"] = 0
    stats["semi_after"] = 0

    for y in range(height):
        for x in range(width):
            pixel = pixels[x, y]
            if pixel[3] > 0:
                stats["visible_after"] += 1
            if pixel[3] > 0 and pixel[3] < 255:
                stats["semi_after"] += 1
            if pixel[3] > 0 and pixel[0] > 220 and pixel[1] > 220 and pixel[2] > 220:
                stats["whiteish_after"] += 1

    output.parent.mkdir(parents=True, exist_ok=True)
    image.save(output)
    return stats


def main() -> None:
    parser = argparse.ArgumentParser(description="Clean common AI dirty pixels from RGBA pixel sprites.")
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--light-threshold", type=int, default=218)
    parser.add_argument("--edge-neighbors", type=int, default=1)
    parser.add_argument("--keep-singletons", action="store_true")
    args = parser.parse_args()

    stats = clean_sprite(
        args.source,
        args.output,
        light_threshold=args.light_threshold,
        edge_neighbors=args.edge_neighbors,
        remove_singletons=not args.keep_singletons,
    )
    for key, value in stats.items():
        print(f"{key}: {value}")
    print(f"wrote: {args.output}")


if __name__ == "__main__":
    main()
