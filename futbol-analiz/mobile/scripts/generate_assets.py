#!/usr/bin/env python3
"""Çift Model Futbol — uygulama ikonu ve açılış ekranı üreticisi (Pillow).

Özgün, marka/logo/arma İÇERMEYEN basit bir tasarım: koyu zemin (#0b0f14) üzerinde
üç olasılık çubuğu (1 / X / 2 → mavi / amber / kırmızı) ve üstte basit bir top dairesi.

Üretilen dosyalar (android/app/src/main/res altında):
  mipmap-*/ic_launcher.png             eski tip kare ikon (yuvarlatılmış köşe)
  mipmap-*/ic_launcher_round.png       eski tip yuvarlak ikon
  mipmap-*/ic_launcher_foreground.png  uyarlanabilir ikon ön katmanı (108dp tuval)
  mipmap-*/ic_launcher_monochrome.png  Android 13+ temalı ikon katmanı
  drawable*/splash.png                 açılış ekranı (Android 11 ve öncesi; 12+ sistem ekranı ikonu kullanır)

Kullanım:  python3 scripts/generate_assets.py   (mobile/ dizininden ya da herhangi bir yerden)
"""
from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageDraw

RES = Path(__file__).resolve().parent.parent / "android" / "app" / "src" / "main" / "res"

BG = (0x0B, 0x0F, 0x14, 255)
BALL = (0xE6, 0xED, 0xF3, 255)
BLUE = (0x3B, 0x82, 0xF6, 255)
AMBER = (0xF5, 0x9E, 0x0B, 255)
RED = (0xEF, 0x44, 0x44, 255)
CLEAR = (0, 0, 0, 0)
WHITE = (255, 255, 255, 255)

SS = 4  # süper örnekleme katsayısı (kenar yumuşatma için)

# Uyarlanabilir ikon tuvali 108 birimdir; güvenli bölge merkezde 66 birim çaplı dairedir.
# Logo bu birimlerle tanımlanır (merkez 54,54).
BALL_C = (54.0, 37.0)
BALL_R = 9.0
BAR_BASE_Y = 78.0
BAR_W = 9.0
BAR_GAP = 4.5
BARS = ((BLUE, 24.0), (AMBER, 13.0), (RED, 18.0))  # (renk, yükseklik) — 1 / X / 2
BAR_RADIUS = 2.0

DENSITIES = {"mdpi": 1.0, "hdpi": 1.5, "xhdpi": 2.0, "xxhdpi": 3.0, "xxxhdpi": 4.0}
SPLASH_PORT = {"mdpi": (320, 480), "hdpi": (480, 800), "xhdpi": (720, 1280), "xxhdpi": (960, 1600), "xxxhdpi": (1280, 1920)}


def _pentagon(cx: float, cy: float, r: float) -> list[tuple[float, float]]:
    return [(cx + r * math.sin(2 * math.pi * k / 5), cy - r * math.cos(2 * math.pi * k / 5)) for k in range(5)]


def draw_logo(img: Image.Image, unit: float, ox: float, oy: float, mono: bool = False) -> None:
    """Logoyu `img` üzerine çizer. 1 tasarım birimi = `unit` piksel; (ox, oy) = tasarım (0,0) noktasının pikseli."""
    d = ImageDraw.Draw(img)

    def p(x: float, y: float) -> tuple[float, float]:
        return (ox + x * unit, oy + y * unit)

    # Top: açık renkli daire, ortada koyu beşgen ve kenara uzanan beş kısa çizgi.
    cx, cy = BALL_C
    d.ellipse([p(cx - BALL_R, cy - BALL_R), p(cx + BALL_R, cy + BALL_R)], fill=WHITE if mono else BALL)
    inner = CLEAR if mono else BG
    pent = _pentagon(cx, cy, 3.4)
    d.polygon([p(*v) for v in pent], fill=inner)
    for vx, vy in pent:
        ang = math.atan2(vy - cy, vx - cx)
        ex, ey = cx + (BALL_R - 0.4) * math.cos(ang), cy + (BALL_R - 0.4) * math.sin(ang)
        d.line([p(vx, vy), p(ex, ey)], fill=inner, width=max(1, round(1.2 * unit)))

    # Üç olasılık çubuğu (alt kenarları ortak taban çizgisinde).
    total_w = 3 * BAR_W + 2 * BAR_GAP
    x = 54.0 - total_w / 2
    for color, h in BARS:
        box = [p(x, BAR_BASE_Y - h), p(x + BAR_W, BAR_BASE_Y)]
        d.rounded_rectangle(box, radius=BAR_RADIUS * unit, fill=WHITE if mono else color,
                            corners=(True, True, False, False))
        x += BAR_W + BAR_GAP


def _downscale(big: Image.Image, size: tuple[int, int]) -> Image.Image:
    return big.resize(size, Image.Resampling.LANCZOS)


def adaptive_layer(px: int, mono: bool = False) -> Image.Image:
    big = Image.new("RGBA", (px * SS, px * SS), CLEAR)
    draw_logo(big, unit=px * SS / 108.0, ox=0, oy=0, mono=mono)
    return _downscale(big, (px, px))


def legacy_icon(px: int, round_shape: bool) -> Image.Image:
    """Eski tip ikon: görünen alan uyarlanabilir tuvalin ortadaki 72 birimidir (18..90)."""
    s = px * SS
    big = Image.new("RGBA", (s, s), CLEAR)
    d = ImageDraw.Draw(big)
    inset = s * 0.02
    if round_shape:
        d.ellipse([inset, inset, s - inset, s - inset], fill=BG)
    else:
        d.rounded_rectangle([inset, inset, s - inset, s - inset], radius=s * 0.20, fill=BG)
    unit = s / 72.0
    draw_logo(big, unit=unit, ox=-18 * unit, oy=-18 * unit)
    return _downscale(big, (px, px))


def splash(w: int, h: int) -> Image.Image:
    big = Image.new("RGBA", (w * SS, h * SS), BG)
    # Logonun kapladığı alan yaklaşık x: 36..72, y: 28..78 (50 birim yükseklik).
    unit = 0.26 * min(w, h) * SS / 50.0
    ox = w * SS / 2 - 54.0 * unit
    oy = h * SS / 2 - 53.0 * unit
    draw_logo(big, unit=unit, ox=ox, oy=oy)
    return _downscale(big, (w, h)).convert("RGB")


def save(img: Image.Image, path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path, optimize=True)
    print(f"  {path.relative_to(RES)}  {img.size[0]}x{img.size[1]}")


def main() -> None:
    print(f"Kaynak dizini: {RES}")
    for name, k in DENSITIES.items():
        save(legacy_icon(round(48 * k), round_shape=False), RES / f"mipmap-{name}" / "ic_launcher.png")
        save(legacy_icon(round(48 * k), round_shape=True), RES / f"mipmap-{name}" / "ic_launcher_round.png")
        save(adaptive_layer(round(108 * k)), RES / f"mipmap-{name}" / "ic_launcher_foreground.png")
        save(adaptive_layer(round(108 * k), mono=True), RES / f"mipmap-{name}" / "ic_launcher_monochrome.png")
    for name, (w, h) in SPLASH_PORT.items():
        save(splash(w, h), RES / f"drawable-port-{name}" / "splash.png")
        save(splash(h, w), RES / f"drawable-land-{name}" / "splash.png")
    save(splash(480, 320), RES / "drawable" / "splash.png")


if __name__ == "__main__":
    main()
