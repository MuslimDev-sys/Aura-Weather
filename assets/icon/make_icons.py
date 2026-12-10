from PIL import Image, ImageDraw, ImageFilter

S = 1024
BLUE_TOP = (24, 96, 196)
BLUE_BOTTOM = (58, 160, 228)
SUN = (255, 206, 84)


def background(size=S):
    img = Image.new("RGB", (size, size), BLUE_TOP)
    draw = ImageDraw.Draw(img)
    for y in range(size):
        t = y / (size - 1)
        color = tuple(
            int(BLUE_TOP[i] + (BLUE_BOTTOM[i] - BLUE_TOP[i]) * t) for i in range(3)
        )
        draw.line([(0, y), (size, y)], fill=color)

    glow = Image.new("L", (size, size), 0)
    gd = ImageDraw.Draw(glow)
    gd.ellipse(
        [-size * 0.30, -size * 0.55, size * 0.80, size * 0.50],
        fill=70,
    )
    glow = glow.filter(ImageFilter.GaussianBlur(120))
    img.paste(Image.new("RGB", (size, size), (255, 255, 255)), (0, 0), glow)
    return img


def mark(size=S, scale=1.0):
    layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    cx, cy = size // 2, size // 2

    def point(x, y):
        return (cx + (x - S / 2) * scale, cy + (y - S / 2) * scale)

    def radius(r):
        return r * scale

    # Soft glow behind the sun.
    sun_center = point(700, 380)
    glow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    gdraw = ImageDraw.Draw(glow)
    gr = radius(170)
    gdraw.ellipse(
        [
            sun_center[0] - gr,
            sun_center[1] - gr,
            sun_center[0] + gr,
            sun_center[1] + gr,
        ],
        fill=(255, 214, 100, 50),
    )
    glow = glow.filter(ImageFilter.GaussianBlur(int(34 * scale)))
    layer.alpha_composite(glow)

    # Sun.
    sun_r = radius(128)
    draw.ellipse(
        [
            sun_center[0] - sun_r,
            sun_center[1] - sun_r,
            sun_center[0] + sun_r,
            sun_center[1] + sun_r,
        ],
        fill=SUN,
    )

    # Shadow under the cloud.
    shadow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    sdraw = ImageDraw.Draw(shadow)
    _draw_cloud(sdraw, point, radius, fill=(12, 45, 90, 70), offset=(0, 22 * scale))
    shadow = shadow.filter(ImageFilter.GaussianBlur(int(16 * scale)))
    layer.alpha_composite(shadow)

    _draw_cloud(draw, point, radius, fill=(255, 255, 255, 255))
    return layer


def _draw_cloud(draw, point, radius, fill, offset=(0, 0)):
    ox, oy = offset

    def circle(x, y, r):
        cx, cy = point(x, y)
        rr = radius(r)
        draw.ellipse(
            [cx - rr + ox, cy - rr + oy, cx + rr + ox, cy + rr + oy],
            fill=fill,
        )

    circle(380, 575, 148)
    circle(600, 605, 118)
    circle(500, 615, 120)
    circle(285, 640, 98)

    x1, y1 = point(240, 620)
    x2, y2 = point(720, 740)
    draw.rounded_rectangle(
        [x1 + ox, y1 + oy, x2 + ox, y2 + oy],
        radius=radius(60),
        fill=fill,
    )


def full_icon():
    img = background().convert("RGBA")
    img.alpha_composite(mark(scale=1.0))
    img.convert("RGB").save("assets/icon/app_icon.png")


def foreground_icon():
    mark(scale=0.9).save("assets/icon/app_icon_foreground.png")


if __name__ == "__main__":
    full_icon()
    foreground_icon()
    print("icons written")
