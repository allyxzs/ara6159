#!/usr/bin/env python3
"""Generate assets/print.png, assets/demo.gif and assets/logo.svg (PIL)."""
import json, os
from PIL import Image, ImageDraw, ImageFont
CFG = json.loads(open(os.path.join(os.path.dirname(__file__), "config.json")).read())
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def font(sz, bold=False):
    p = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf" if bold else "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
    return ImageFont.truetype(p, sz) if os.path.exists(p) else ImageFont.load_default()
def hx(c): return tuple(int(c[i:i+2], 16) for i in (1, 3, 5))
ACC, BG, CARD, MUT = hx(CFG["palette"]), (11, 15, 20), (24, 30, 38), (167, 179, 192)
def frame(W, H, frac):
    im = Image.new("RGB", (W, H), BG); d = ImageDraw.Draw(im, "RGBA")
    lay = CFG["layout"]
    if lay == "atlas":
        for x in range(0, W, 44): d.line([(x, 0), (x, H)], fill=(255, 255, 255, 14))
        for y in range(0, H, 44): d.line([(0, y), (W, y)], fill=(255, 255, 255, 14))
    elif lay == "crossing":
        for k in range(-2, 14):
            d.polygon([(k*110, H), (k*110+55, H), (k*110+55+H//2, H//2), (k*110+H//2, H//2)], fill=ACC+(16,))
    elif lay == "seasons":
        for k, col in enumerate([(251,146,60),(45,212,191),(56,189,248),(244,114,182)]):
            d.pieslice([W-340, -160, W-20, 160], 90*k, 90*k+90, fill=col+(34,))
    else:
        for k in range(26):
            r = 30 + k * 26
            d.ellipse([W - r, -r // 2, W + r, r], outline=ACC + (26,))
    d.rounded_rectangle([36, 32, W - 36, 150], 26, fill=CARD)
    d.text((60, 48), "ARA %d - CRYSTAL" % CFG["n"], font=font(20, True), fill=ACC)
    d.text((60, 78), CFG["name"][:44], font=font(38, True), fill=(244, 246, 248))
    d.text((60, 124), CFG["function"][:78], font=font(19), fill=MUT)
    vals, outs = CFG["result"], CFG["outputs"]
    big = vals[0] * frac
    if lay in ("journal", "seasons", "shield"):
        cx, cy, R = W // 2, 330, 120
        d.ellipse([cx - R, cy - R, cx + R, cy + R], outline=ACC, width=10)
        d.arc([cx - R, cy - R, cx + R, cy + R], -90, -90 + 300 * frac, fill=(255, 255, 255), width=6)
        s = ("%.2f" % big).rstrip("0").rstrip(".")
        d.text((cx, cy), s, font=font(54 if len(s) <= 6 else 38, True), fill=ACC, anchor="mm")
        y0 = 480
    elif lay == "atlas":
        cols = 7
        shown = int(98 * frac)
        for i in range(98):
            x = 60 + (i % 14) * 76; y = 190 + (i // 14) * 52
            col = ACC if i < shown else (52, 62, 74)
            d.rounded_rectangle([x, y, x+60, y+38], 10, fill=col+(200,) if i < shown else col)
        s = str(shown)
        d.text((60, 560), s + " / 98", font=font(44, True), fill=ACC)
        y0 = 10**9
    else:
        x0 = 36 if lay not in ("path", "sticky") else 330
        d.rounded_rectangle([x0, 172, W - 36, 330], 26, fill=CARD)
        s = ("%.2f" % big).rstrip("0").rstrip(".")
        d.text((x0 + 28, 196), outs[0], font=font(20), fill=MUT)
        d.text((x0 + 28, 228), s, font=font(76, True), fill=ACC)
        if lay in ("path", "sticky"):
            d.rounded_rectangle([36, 172, 306, 560], 26, fill=CARD)
            for j, lab in enumerate(CFG["inputs"]):
                d.text((58, 200 + j * 88), lab[:26], font=font(17), fill=MUT)
                d.rounded_rectangle([58, 228 + j * 88, 284, 262 + j * 88], 12, outline=(70, 80, 92))
                d.text((70, 234 + j * 88), str(CFG["defaults"][j]), font=font(19, True), fill=(244, 246, 248))
        y0 = 356
    if y0 < 10**8:
        mx = max(abs(v) for v in vals) or 1
        cw = (W - 72 - 36) // 4 if lay not in ("path", "sticky") else (W - 330 - 36 - 36) // 4
        sx = 36 if lay not in ("path", "sticky") else 330
        for j in range(4):
            x = sx + j * (cw + 12)
            d.rounded_rectangle([x, y0, x + cw, y0 + 128], 20, fill=CARD)
            d.text((x + 16, y0 + 14), outs[j][:24], font=font(16), fill=MUT)
            d.text((x + 16, y0 + 48), "%.2f" % (vals[j] * frac), font=font(30, True), fill=(244, 246, 248))
            d.rounded_rectangle([x + 16, y0 + 96, x + cw - 16, y0 + 106], 5, fill=(50, 58, 68))
            w = int((cw - 32) * min(abs(vals[j]) / mx, 1) * frac)
            d.rounded_rectangle([x + 16, y0 + 96, x + 16 + max(w, 4), y0 + 106], 5, fill=ACC)
    d.text((36, H - 38), "127.0.0.1:%d - EN/PT/ES - local-first" % CFG["port"], font=font(17), fill=MUT)
    return im
os.makedirs(os.path.join(ROOT, "assets"), exist_ok=True)
frame(1200, 675, 1.0).resize((820, 460)).save(os.path.join(ROOT, "assets/print.png"))
frames = [frame(1200, 675, 0.15 + 0.85 * k / 7).resize((640, 360)) for k in range(8)]
frames[0].save(os.path.join(ROOT, "assets/demo.gif"), save_all=True, append_images=frames[1:], duration=1875, loop=0)
open(os.path.join(ROOT, "assets/logo.svg"), "w").write(CFG["logo_svg"])
print("assets ok", CFG["n"])
