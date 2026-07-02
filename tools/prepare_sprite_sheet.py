from __future__ import annotations

import argparse
from pathlib import Path

from PIL import Image, ImageChops


def remove_light_checkerboard(image: Image.Image) -> Image.Image:
    rgba = image.convert("RGBA")
    pixels = rgba.load()
    for y in range(rgba.height):
        for x in range(rgba.width):
            r, g, b, a = pixels[x, y]
            is_neutral = abs(r - g) <= 4 and abs(g - b) <= 4 and abs(r - b) <= 4
            if is_neutral and r >= 190:
                pixels[x, y] = (255, 255, 255, 0)
    return rgba


def remove_light_edge_noise(image: Image.Image, threshold: int = 218) -> Image.Image:
    rgba = image.convert("RGBA")
    pixels = rgba.load()
    width = rgba.width
    height = rgba.height
    to_clear: list[tuple[int, int]] = []

    for y in range(height):
        for x in range(width):
            r, g, b, a = pixels[x, y]
            if a == 0:
                continue
            is_light_neutral = r >= threshold and g >= threshold and b >= threshold and max(r, g, b) - min(r, g, b) <= 18
            if not is_light_neutral:
                continue

            transparent_neighbors = 0
            for ny in range(max(0, y - 1), min(height, y + 2)):
                for nx in range(max(0, x - 1), min(width, x + 2)):
                    if nx == x and ny == y:
                        continue
                    if pixels[nx, ny][3] == 0:
                        transparent_neighbors += 1

            if transparent_neighbors >= 2:
                to_clear.append((x, y))

    for x, y in to_clear:
        pixels[x, y] = (255, 255, 255, 0)

    return rgba


def find_non_background_bounds(image: Image.Image, tolerance: int = 18) -> tuple[int, int, int, int]:
    rgba = remove_light_edge_noise(remove_light_checkerboard(image))
    alpha_bounds = rgba.getchannel("A").getbbox()
    if alpha_bounds is not None:
        return alpha_bounds

    corners = [
        rgba.getpixel((0, 0)),
        rgba.getpixel((rgba.width - 1, 0)),
        rgba.getpixel((0, rgba.height - 1)),
        rgba.getpixel((rgba.width - 1, rgba.height - 1)),
    ]
    background = tuple(sum(channel) // len(corners) for channel in zip(*corners))
    bg = Image.new("RGBA", rgba.size, background)
    diff = ImageChops.difference(rgba, bg)
    mask = diff.convert("L").point(lambda p: 255 if p > tolerance else 0)
    bounds = mask.getbbox()
    if bounds is None:
        return (0, 0, rgba.width, rgba.height)
    return bounds


def split_horizontal_sheet(source: Path, output: Path, frames: int, frame_size: int) -> None:
    image = remove_light_edge_noise(remove_light_checkerboard(Image.open(source)))
    source_frame_width = image.width // frames
    output_sheet = Image.new("RGBA", (frame_size * frames, frame_size), (0, 0, 0, 0))

    for frame_index in range(frames):
        frame = image.crop(
            (
                frame_index * source_frame_width,
                0,
                (frame_index + 1) * source_frame_width,
                image.height,
            )
        )
        bounds = find_non_background_bounds(frame)
        cropped = frame.crop(bounds)
        cropped.thumbnail((frame_size, frame_size), Image.Resampling.NEAREST)
        x = frame_index * frame_size + (frame_size - cropped.width) // 2
        y = frame_size - cropped.height
        output_sheet.alpha_composite(cropped, (x, y))

    output.parent.mkdir(parents=True, exist_ok=True)
    output_sheet.save(output)


def main() -> None:
    parser = argparse.ArgumentParser(description="Prepare an AI-generated horizontal sprite sheet.")
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--frames", type=int, default=4)
    parser.add_argument("--frame-size", type=int, default=48)
    args = parser.parse_args()

    split_horizontal_sheet(args.source, args.output, args.frames, args.frame_size)
    print(f"Wrote {args.output}")


if __name__ == "__main__":
    main()
