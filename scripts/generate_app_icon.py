from pathlib import Path
from PIL import Image, ImageChops, ImageColor, ImageDraw, ImageFilter


ROOT = Path(__file__).resolve().parents[1]
APPICON_DIR = ROOT / "VanityMirror" / "Assets.xcassets" / "AppIcon.appiconset"


ICON_SIZES = {
    "AppIcon-20@2x.png": 40,
    "AppIcon-20@3x.png": 60,
    "AppIcon-29@2x.png": 58,
    "AppIcon-29@3x.png": 87,
    "AppIcon-40@2x.png": 80,
    "AppIcon-40@3x.png": 120,
    "AppIcon-60@2x.png": 120,
    "AppIcon-60@3x.png": 180,
    "AppIcon-76@2x.png": 152,
    "AppIcon-83.5@2x.png": 167,
    "AppIcon-1024.png": 1024,
}


def hex_color(value: str) -> tuple[int, int, int, int]:
    rgb = ImageColor.getrgb(value)
    return rgb[0], rgb[1], rgb[2], 255


def make_vertical_gradient(size: int, top: str, bottom: str) -> Image.Image:
    top_rgba = hex_color(top)
    bottom_rgba = hex_color(bottom)
    gradient = Image.new("RGBA", (size, size))
    draw = ImageDraw.Draw(gradient)
    for y in range(size):
        t = y / max(size - 1, 1)
        row = tuple(int(top_rgba[i] + (bottom_rgba[i] - top_rgba[i]) * t) for i in range(4))
        draw.line([(0, y), (size, y)], fill=row)
    return gradient


def add_glow(base: Image.Image, bbox: tuple[int, int, int, int], color: str, blur: int, alpha: int) -> None:
    glow = Image.new("RGBA", base.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(glow)
    fill = ImageColor.getrgb(color) + (alpha,)
    draw.rounded_rectangle(bbox, radius=int((bbox[2] - bbox[0]) * 0.24), fill=fill)
    glow = glow.filter(ImageFilter.GaussianBlur(blur))
    base.alpha_composite(glow)


def create_master_icon(size: int = 1024) -> Image.Image:
    canvas = make_vertical_gradient(size, "#FFE8F2", "#C8D8FF")
    canvas = ImageChops.multiply(canvas, make_vertical_gradient(size, "#FFF4FA", "#E2EBFF"))

    top_light = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(top_light)
    draw.ellipse((90, 40, size - 80, int(size * 0.58)), fill=(255, 255, 255, 82))
    draw.ellipse((int(size * 0.08), int(size * 0.62), int(size * 0.74), size + 120), fill=(255, 214, 230, 72))
    top_light = top_light.filter(ImageFilter.GaussianBlur(48))
    canvas.alpha_composite(top_light)

    card_bbox = (192, 176, 832, 848)
    add_glow(canvas, (176, 164, 848, 864), "#FFFFFF", blur=36, alpha=64)

    draw = ImageDraw.Draw(canvas)
    draw.rounded_rectangle(card_bbox, radius=178, fill=(31, 27, 44, 255))

    border = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    border_draw = ImageDraw.Draw(border)
    border_draw.rounded_rectangle(card_bbox, radius=178, outline=(255, 255, 255, 168), width=8)
    border = border.filter(ImageFilter.GaussianBlur(1))
    canvas.alpha_composite(border)

    ring_center = (size // 2, 430)
    outer_radius = 188
    inner_radius = 134

    ring = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    ring_draw = ImageDraw.Draw(ring)
    ring_draw.ellipse(
        (
            ring_center[0] - outer_radius,
            ring_center[1] - outer_radius,
            ring_center[0] + outer_radius,
            ring_center[1] + outer_radius,
        ),
        fill=(255, 250, 255, 255),
    )
    ring_draw.ellipse(
        (
            ring_center[0] - inner_radius,
            ring_center[1] - inner_radius,
            ring_center[0] + inner_radius,
            ring_center[1] + inner_radius,
        ),
        fill=(12, 13, 18, 255),
    )
    ring_glow = ring.filter(ImageFilter.GaussianBlur(20))
    canvas.alpha_composite(ring_glow)
    canvas.alpha_composite(ring)

    inner_glass = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    glass_draw = ImageDraw.Draw(inner_glass)
    glass_draw.rounded_rectangle((348, 266, 676, 594), radius=118, fill=(8, 12, 20, 255))
    glass_draw.rounded_rectangle((348, 266, 676, 594), radius=118, outline=(166, 204, 255, 188), width=5)
    inner_glass = inner_glass.filter(ImageFilter.GaussianBlur(0.4))
    canvas.alpha_composite(inner_glass)

    highlight = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    highlight_draw = ImageDraw.Draw(highlight)
    highlight_draw.rounded_rectangle((364, 282, 660, 420), radius=96, fill=(255, 255, 255, 18))
    highlight_draw.ellipse((420, 660, 604, 808), fill=(255, 246, 250, 255))
    highlight_draw.ellipse((444, 676, 580, 796), fill=(247, 231, 239, 255))
    highlight = highlight.filter(ImageFilter.GaussianBlur(1))
    canvas.alpha_composite(highlight)

    sparkle = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    sparkle_draw = ImageDraw.Draw(sparkle)
    sparkle_draw.polygon([(730, 250), (746, 286), (782, 302), (746, 318), (730, 354), (714, 318), (678, 302), (714, 286)], fill=(255, 255, 255, 238))
    sparkle_draw.polygon([(280, 258), (288, 278), (308, 286), (288, 294), (280, 314), (272, 294), (252, 286), (272, 278)], fill=(255, 255, 255, 208))
    sparkle = sparkle.filter(ImageFilter.GaussianBlur(0.4))
    canvas.alpha_composite(sparkle)

    return canvas


def main() -> None:
    APPICON_DIR.mkdir(parents=True, exist_ok=True)
    master = create_master_icon()

    for filename, size in ICON_SIZES.items():
        image = master.resize((size, size), Image.Resampling.LANCZOS)
        image.save(APPICON_DIR / filename)


if __name__ == "__main__":
    main()
