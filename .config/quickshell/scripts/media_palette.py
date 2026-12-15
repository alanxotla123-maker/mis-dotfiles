#!/usr/bin/env python3
import colorsys
import hashlib
import json
import os
import sys
import urllib.request
from io import BytesIO

from PIL import Image

FALLBACK_PALETTE = ["#ffffff", "#e2e8f0", "#94a3b8"]
COVER_CACHE_DIR = os.path.expanduser("~/.cache/media-covers")
PALETTE_CACHE_DIR = os.path.expanduser("~/.cache/media-palette")


def clamp(val, low=0, high=255):
    return max(low, min(high, int(val)))


def rgb_to_hex(r, g, b):
    return f"#{clamp(r):02x}{clamp(g):02x}{clamp(b):02x}"


def luminance(r, g, b):
    return 0.299 * r + 0.587 * g + 0.114 * b


def adjust_saturation(r, g, b, factor=1.45):
    gray = luminance(r, g, b)
    return (
        clamp(gray + (r - gray) * factor),
        clamp(gray + (g - gray) * factor),
        clamp(gray + (b - gray) * factor),
    )


def boost_vibrancy(r, g, b):
    lum = luminance(r, g, b)
    h, s, v = colorsys.rgb_to_hsv(r / 255.0, g / 255.0, b / 255.0)
    h_deg = h * 360.0

    # Ensure colors extracted from dark covers remain visible on dark UI surfaces.
    if s >= 0.18 and v < 0.68:
        v = min(0.88, max(0.68, v * 1.65))
        s = min(1.0, max(0.42, s * 1.35))
        ro, go, bo = colorsys.hsv_to_rgb(h, s, v)
        r, g, b = clamp(ro * 255), clamp(go * 255), clamp(bo * 255)
        lum = luminance(r, g, b)

    if lum > 220:
        factor = 195.0 / lum
        r, g, b = clamp(r * factor), clamp(g * factor), clamp(b * factor)

    if 10 <= h_deg <= 38 and s >= 0.45:
        return adjust_saturation(r, g, b, 1.55)
    if s < 0.28 and lum > 130:
        return adjust_saturation(r, g, b, 1.75)
    return adjust_saturation(r, g, b, 1.35)


def shift_hue(r, g, b, delta_deg, s_mult=1.0, v_mult=1.0):
    h, s, v = colorsys.rgb_to_hsv(r / 255.0, g / 255.0, b / 255.0)
    h = (h + delta_deg / 360.0) % 1.0
    s = min(1.0, max(0.25, s * s_mult))
    v = min(1.0, max(0.35, v * v_mult))
    ro, go, bo = colorsys.hsv_to_rgb(h, s, v)
    return int(ro * 255), int(go * 255), int(bo * 255)


def is_skin_tone(r, g, b):
    h, s, v = colorsys.rgb_to_hsv(r / 255.0, g / 255.0, b / 255.0)
    h_deg = h * 360.0
    lum = luminance(r, g, b)

    if s >= 0.68 and v >= 0.50:
        return False

    cb = 128 - 0.168736 * r - 0.331264 * g + 0.5 * b
    cr = 128 + 0.5 * r - 0.418688 * g - 0.081312 * b

    if (8 <= h_deg <= 42) and (0.14 <= s <= 0.68) and v >= 0.16 and r > g and g >= b * 0.70:
        return True
    if (78 <= cb <= 128) and (132 <= cr <= 178) and r > g and s <= 0.68:
        return True
    if (h_deg <= 12 or h_deg >= 345) and (v <= 0.82 or lum <= 100):
        return True
    if (h_deg <= 45 or h_deg >= 335) and lum < 48 and (r >= g >= b * 0.7 or r >= b >= g * 0.7):
        return True
    return False


def load_image(target):
    os.makedirs(COVER_CACHE_DIR, exist_ok=True)

    if target.startswith("http://") or target.startswith("https://"):
        key = hashlib.md5(target.encode("utf-8")).hexdigest()
        local_cover = os.path.join(COVER_CACHE_DIR, f"{key}.jpg")
        if os.path.exists(local_cover) and os.path.getsize(local_cover) > 0:
            try:
                return Image.open(local_cover).convert("RGB"), f"file://{local_cover}"
            except Exception:
                pass
        req = urllib.request.Request(target, headers={"User-Agent": "Mozilla/5.0"})
        with urllib.request.urlopen(req, timeout=6.0) as resp:
            raw = resp.read()
        with open(local_cover, "wb") as out:
            out.write(raw)
        return Image.open(BytesIO(raw)).convert("RGB"), f"file://{local_cover}"

    path = target[7:] if target.startswith("file://") else target
    if not path or not os.path.exists(path):
        return None, ""
    return Image.open(path).convert("RGB"), f"file://{path}"


def sample_palette(img):
    small = img.resize((80, 80))
    quantized = small.quantize(colors=36, method=Image.Quantize.MEDIANCUT)
    raw_palette = quantized.getpalette()
    counts = quantized.getcolors() or []
    total = 80 * 80

    candidates = []
    for count, idx in counts:
        r, g, b = raw_palette[idx * 3], raw_palette[idx * 3 + 1], raw_palette[idx * 3 + 2]
        lum = luminance(r, g, b)
        if lum < 18 or lum > 240 or is_skin_tone(r, g, b):
            continue
        h, s, v = colorsys.rgb_to_hsv(r / 255.0, g / 255.0, b / 255.0)
        if s < 0.20 or lum < 30:
            continue
        freq = count / total
        score = (s ** 1.30) * (0.8 + (freq ** 0.5) * 2.5) * (v ** 0.5)
        if s >= 0.70 and v >= 0.60:
            score *= 1.40
        candidates.append(((r, g, b), score, h, lum, v))

    if not candidates:
        return FALLBACK_PALETTE

    candidates.sort(key=lambda item: item[1], reverse=True)
    selected = []
    for rgb, _, h, lum, v in candidates:
        if len(selected) >= 1 and lum < 45 and v < 0.40:
            continue
        distinct = True
        for _, prev_h, prev_lum in selected:
            h_diff = min(abs(h - prev_h), 1.0 - abs(h - prev_h)) * 360.0
            if h_diff < 25 and abs(lum - prev_lum) < 30:
                distinct = False
                break
        if distinct:
            selected.append((rgb, h, lum))
        if len(selected) >= 3:
            break

    if len(selected) >= 3:
        colors = [boost_vibrancy(*selected[i][0]) for i in range(3)]
    elif len(selected) == 2:
        c1 = boost_vibrancy(*selected[0][0])
        c2 = boost_vibrancy(*selected[1][0])
        c3 = boost_vibrancy(*shift_hue(*c1, 24, 1.0, 1.15))
        colors = [c1, c2, c3]
    elif len(selected) == 1:
        c1 = boost_vibrancy(*selected[0][0])
        c2 = boost_vibrancy(*shift_hue(*c1, 18, 0.95, 1.05))
        c3 = boost_vibrancy(*shift_hue(*c1, -16, 1.0, 0.95))
        colors = [c1, c2, c3]
    else:
        return FALLBACK_PALETTE

    return [rgb_to_hex(*c) for c in colors]


def extract(target):
    if not target:
        return {"primary": FALLBACK_PALETTE[0], "secondary": FALLBACK_PALETTE[1], "accent": FALLBACK_PALETTE[2], "localArt": ""}

    os.makedirs(PALETTE_CACHE_DIR, exist_ok=True)
    cache_key = hashlib.md5(target.encode("utf-8")).hexdigest()
    cache_path = os.path.join(PALETTE_CACHE_DIR, f"{cache_key}.json")

    if os.path.exists(cache_path):
        try:
            with open(cache_path, "r", encoding="utf-8") as fh:
                cached = json.load(fh)
            local_art = cached.get("localArt", "")
            if not local_art or os.path.exists(local_art.replace("file://", "")):
                return cached
        except Exception:
            pass

    try:
        img, local_art = load_image(target)
        if img is None:
            return {"primary": FALLBACK_PALETTE[0], "secondary": FALLBACK_PALETTE[1], "accent": FALLBACK_PALETTE[2], "localArt": ""}
        colors = sample_palette(img)
        result = {
            "primary": colors[0],
            "secondary": colors[1],
            "accent": colors[2],
            "localArt": local_art,
        }
        with open(cache_path, "w", encoding="utf-8") as out:
            json.dump(result, out)
        return result
    except Exception:
        return {"primary": FALLBACK_PALETTE[0], "secondary": FALLBACK_PALETTE[1], "accent": FALLBACK_PALETTE[2], "localArt": ""}


if __name__ == "__main__":
    arg = sys.argv[1] if len(sys.argv) > 1 else ""
    print(json.dumps(extract(arg)))
