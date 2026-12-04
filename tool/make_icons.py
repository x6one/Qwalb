#!/usr/bin/env python3
"""Draw the قوالب mark and the iOS icon / launch images.

Original geometric lettering: a Kufi قاف on ink, with coral dots.
No third-party artwork.
"""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
FONT = ROOT / "assets/fonts/NotoKufiArabic-Bold.ttf"
INK = (0x29, 0x26, 0x3F, 255)
CORAL = (0xFF, 0xAE, 0x95, 255)
ICON_DIR = ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
LAUNCH_DIR = ROOT / "ios/Runner/Assets.xcassets/LaunchImage.imageset"

ICON_SPECS = [
    ("Icon-App-20x20@1x.png", 20),
    ("Icon-App-20x20@2x.png", 40),
    ("Icon-App-20x20@3x.png", 60),
    ("Icon-App-29x29@1x.png", 29),
    ("Icon-App-29x29@2x.png", 58),
    ("Icon-App-29x29@3x.png", 87),
    ("Icon-App-40x40@1x.png", 40),
    ("Icon-App-40x40@2x.png", 80),
    ("Icon-App-40x40@3x.png", 120),
    ("Icon-App-60x60@2x.png", 120),
    ("Icon-App-60x60@3x.png", 180),
    ("Icon-App-76x76@1x.png", 76),
    ("Icon-App-76x76@2x.png", 152),
    ("Icon-App-83.5x83.5@2x.png", 167),
    ("Icon-App-1024x1024@1x.png", 1024),
]


def render_mark(size: int, background) -> Image.Image:
    image = Image.new("RGBA", (size, size), background)
    draw = ImageDraw.Draw(image)
    # Optical size: the qaf bowl plus dots need margin for the home-screen mask.
    font = ImageFont.truetype(str(FONT), int(size * 0.62))
    text = "ق"
    box = draw.textbbox((0, 0), text, font=font)
    width = box[2] - box[0]
    height = box[3] - box[1]
    x = (size - width) / 2 - box[0]
    # Sit slightly above center so the two dots stay inside the icon mask.
    y = (size - height) / 2 - box[1] - size * 0.02
    draw.text((x, y), text, font=font, fill=CORAL)
    return image


def main() -> None:
    if not FONT.exists():
        raise SystemExit(f"missing font {FONT}")
    ICON_DIR.mkdir(parents=True, exist_ok=True)
    LAUNCH_DIR.mkdir(parents=True, exist_ok=True)
    for name, size in ICON_SPECS:
        render_mark(size, INK).convert("RGB").save(ICON_DIR / name, "PNG")
    for name, size in (
        ("LaunchImage.png", 180),
        ("LaunchImage@2x.png", 360),
        ("LaunchImage@3x.png", 540),
    ):
        render_mark(size, (0, 0, 0, 0)).save(LAUNCH_DIR / name, "PNG")
    print("wrote icons and launch images")


if __name__ == "__main__":
    main()
