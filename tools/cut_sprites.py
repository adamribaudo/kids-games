"""Cuts the Secret Bobo art out of the Gemini source images.

    python tools/cut_sprites.py <folder with the Gemini_Generated_Image_*.jpg files>

Characters: the flat grey background becomes transparent, loose bits that are
not part of the character (speed lines, bubbles, dirt specks) are dropped, and
the result is cropped, padded and shrunk into games/secret_bobo/art/.
The level picture is only shrunk.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

OUT = Path(__file__).resolve().parent.parent / "games" / "secret_bobo" / "art"

# name -> (source id, height in the saved texture)
SPRITES = {
    "unicorn": ("wjj0d2wjj0d2wjj0", 300),
    "cat": ("hv9u18hv9u18hv9u", 220),
    "worm": ("6r6e156r6e156r6e", 240),
    "dino": ("50zyj550zyj550zy", 340),
    "fish": ("uae8o3uae8o3uae8", 220),
}
LEVEL = ("625eu9625eu9625e", 1080)
WORK_HEIGHT = 1000
# Room round the character so the movement shader has somewhere to push pixels.
PAD = 0.12


def largest_blob(mask: Image.Image) -> Image.Image:
    """Drops thin and small loose bits, keeping whatever is joined to a thick part.

    Works on a quarter-size copy: shrink the shape until only thick parts are
    left, then grow them back without ever leaving the original shape.
    """
    small = mask.resize((mask.width // 4, mask.height // 4), Image.BILINEAR)
    small = small.point(lambda v: 255 if v > 127 else 0)
    shape = np.asarray(small) > 0
    seed = np.asarray(small.filter(ImageFilter.MinFilter(9))) > 0
    while True:
        grown = np.asarray(Image.fromarray((seed * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(3))) > 0
        grown &= shape
        if (grown == seed).all():
            break
        seed = grown
    keep = Image.fromarray((seed * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(3))
    keep = keep.resize(mask.size, Image.NEAREST)
    return Image.fromarray(np.minimum(np.asarray(mask), np.asarray(keep)))


def cut(source: Path, height: int) -> Image.Image:
    image = Image.open(source).convert("RGB")
    scale = WORK_HEIGHT / image.height
    image = image.resize((round(image.width * scale), WORK_HEIGHT), Image.LANCZOS)
    rgb = np.asarray(image).astype(int)
    spread = rgb.max(axis=2) - rgb.min(axis=2)
    level = rgb.mean(axis=2)
    background = (spread < 16) & (level > 165) & (level < 230)
    mask = Image.fromarray((~background * 255).astype(np.uint8))
    mask = mask.filter(ImageFilter.MedianFilter(5)).filter(ImageFilter.MinFilter(3))
    mask = largest_blob(mask).filter(ImageFilter.GaussianBlur(0.7))
    image.putalpha(mask)

    box = mask.point(lambda v: 255 if v > 20 else 0).getbbox()
    image = image.crop(box)
    pad = round(max(image.size) * PAD)
    padded = Image.new("RGBA", (image.width + pad * 2, image.height + pad * 2), (0, 0, 0, 0))
    padded.paste(image, (pad, pad))
    scale = height / padded.height
    return padded.resize((round(padded.width * scale), height), Image.LANCZOS)


def main() -> None:
    folder = Path(sys.argv[1])
    OUT.mkdir(parents=True, exist_ok=True)
    for name, (source, height) in SPRITES.items():
        sprite = cut(folder / f"Gemini_Generated_Image_{source}.jpg", height)
        sprite.save(OUT / f"{name}.png")
        print(name, sprite.size)
    source, height = LEVEL
    level = Image.open(folder / f"Gemini_Generated_Image_{source}.jpg").convert("RGB")
    level = level.resize((round(level.width * height / level.height), height), Image.LANCZOS)
    level.save(OUT / "level.jpg", quality=88)
    print("level", level.size)


if __name__ == "__main__":
    main()
