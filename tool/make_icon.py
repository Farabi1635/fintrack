"""Membuat logo FINTRACK (biru) sebagai PNG: ikon Android, foreground adaptive Android, dan ikon iOS.
Pemakaian: python tool/make_icon.py [folder_tujuan]   (default: assets/branding)"""
import os
import sys
from PIL import Image, ImageDraw

SS = 4  # supersampling untuk tepi halus


def render(size, bg, k, rounded=True):
    n = size * SS
    f = n / 512
    im = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    if bg:
        g = Image.new("RGBA", (n, n))
        gd = ImageDraw.Draw(g)
        top, bot = (0x25, 0x63, 0xEB), (0x1E, 0x3A, 0x8A)
        for y in range(n):
            t = y / (n - 1)
            gd.line([(0, y), (n, y)], fill=tuple(int(a + (b - a) * t) for a, b in zip(top, bot)) + (255,))
        if rounded:
            m = Image.new("L", (n, n), 0)
            ImageDraw.Draw(m).rounded_rectangle([0, 0, n - 1, n - 1], radius=134 * f, fill=255)
            im.paste(g, (0, 0), m)
        else:
            im.paste(g, (0, 0))
    d = ImageDraw.Draw(im)

    def p(x, y):
        return (f * (256 + (x - 256) * k), f * (256 + (y - 256) * k))

    white = (255, 255, 255, 255)
    c, r = p(256, 256), 150 * k * f
    d.ellipse([c[0] - r, c[1] - r, c[0] + r, c[1] + r], outline=(0x93, 0xC5, 0xFD, 255), width=int(22 * k * f))
    pts = [p(146, 336), p(222, 258), p(272, 304), p(350, 206)]
    lw = int(34 * k * f)
    d.line(pts, fill=white, width=lw, joint="curve")
    for q in (pts[0], pts[-1]):
        d.ellipse([q[0] - lw / 2, q[1] - lw / 2, q[0] + lw / 2, q[1] + lw / 2], fill=white)
    d.polygon([p(387, 159), p(324, 185), p(377, 227)], fill=white)
    return im.resize((size, size), Image.LANCZOS)


if __name__ == "__main__":
    out = sys.argv[1] if len(sys.argv) > 1 else "assets/branding"
    os.makedirs(out, exist_ok=True)
    render(1024, True, 1.0).save(os.path.join(out, "app_icon.png"))
    render(1024, False, 0.9).save(os.path.join(out, "icon_foreground.png"))
    # iOS: ikon persegi penuh tanpa transparansi (iOS membulatkan sendiri)
    render(1024, True, 1.0, rounded=False).convert("RGB").save(os.path.join(out, "ios_icon.png"))
    print("ok", out)
