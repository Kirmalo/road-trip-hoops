#!/usr/bin/env python3
"""Ball call looks, preview v1 (P13-23, owner Q3 in VISION "Phase 13 plan answers").

A wide-open CPU teammate calls for the ball, visual only (no sound). This draws four original looks for the owner
to pick from, over real game shots (docs/release/screenshots/shot_1.png, shot_5.png) at game size (1:1):

  A  BALL! BUBBLE    a comic speech bubble with "BALL!" in team color pops over his head
  B  HAND UP         a raised open-hand glyph with flashing motion lines over his head (an overlay, no new frames)
  C  PULSE RING      team-color rings pulse out from under his feet, a small arrow bounces over his head
  D  EDGE TAG + !    off screen: a team-color tag at the screen edge points to him; on screen: a "!" badge

Writes:
  docs/art/ball_call_v1.png   labeled sheet, 1280 wide: each look on a BLUE and a RED player (D: the edge tag and
                              the on-screen badge)
  docs/art/ball_call_v1.gif   the four looks animated (12 frames, about 1 s, looping), 2 x 2 grid, 1280 x 720

All overlay art is drawn at ART_PX screen pixels per art pixel (aliased shapes, nearest neighbour upscale, dark
outlines like the UI). Nothing is downloaded; the backdrops are the game's own screenshots.

Usage:  python3 tools/art/make_ball_call.py [--out DIR]   (default DIR: docs/art)
Needs:  Pillow, numpy
"""
import math
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
SHOTS = os.path.join(ROOT, "docs", "release", "screenshots")

ART_PX = 3                      # screen pixels per art pixel (the player sheets read about 2.5-3 px per pixel)
FRAMES = 12                     # gif frames
FRAME_MS = 83                   # about 1 s per loop

DARK = (20, 18, 28)
WHITE = (250, 250, 246)
SHADE = (200, 204, 214)
BALL_OR = (236, 120, 40)
BALL_DK = (150, 64, 20)

TEAMS = {
    "blue": {"main": (70, 145, 240), "light": (165, 210, 255), "deep": (28, 60, 150)},
    "red": {"main": (232, 72, 62), "light": (255, 170, 160), "deep": (130, 26, 24)},
}

# Players in the backdrops (screen px): top of the head and the centre of the feet ring.
SPOTS = {
    "blue": {"shot": "shot_1.png", "head": (782, 230), "feet": (772, 387)},
    "red": {"shot": "shot_5.png", "head": (697, 314), "feet": (710, 470)},
}

# 5 x 7 pixel font, only what the looks need.
FONT = {
    "B": ["1111.", "1...1", "1...1", "1111.", "1...1", "1...1", "1111."],
    "A": [".111.", "1...1", "1...1", "11111", "1...1", "1...1", "1...1"],
    "L": ["1....", "1....", "1....", "1....", "1....", "1....", "11111"],
    "!": ["1", "1", "1", "1", "1", ".", "1"],
}


# ---------------------------------------------------------------- small drawing kit (art resolution, RGBA)

def new_layer(w, h):
    return Image.new("RGBA", (w, h), (0, 0, 0, 0))


def dilate(mask, r=1):
    for _ in range(r):
        mask = mask.filter(ImageFilter.MaxFilter(3))
    return mask


def paint(layer, mask, color, xy=(0, 0)):
    """Paint `color` through L `mask` onto `layer` at xy (hard edges)."""
    solid = Image.new("RGBA", mask.size, color + (255,))
    m = mask.point(lambda v: 255 if v >= 128 else 0)
    layer.paste(solid, xy, m)


def text_mask(text, bold=2):
    """The pixel font as an L mask; every font pixel is bold x bold art pixels."""
    w = sum(len(FONT[c][0]) + 1 for c in text) - 1
    m = Image.new("L", (w * bold, 7 * bold), 0)
    d = ImageDraw.Draw(m)
    x = 0
    for c in text:
        rows = FONT[c]
        for j, row in enumerate(rows):
            for i, ch in enumerate(row):
                if ch == "1":
                    d.rectangle([(x + i) * bold, j * bold, (x + i) * bold + bold - 1, j * bold + bold - 1], 255)
        x += len(rows[0]) + 1
    return m


def outlined_sprite(parts, pad=3, outline=1):
    """parts: list of (L mask, color) of one size, painted in order; one dark outline around their union."""
    w, h = parts[0][0].size
    union = Image.new("L", (w + 2 * pad, h + 2 * pad), 0)
    for m, _ in parts:
        union.paste(255, (pad, pad), m)
    spr = new_layer(*union.size)
    paint(spr, dilate(union, outline), DARK)
    for m, col in parts:
        paint(spr, m, col, (pad, pad))
    return spr


def scaled(spr, k):
    if abs(k - 1.0) < 1e-3:
        return spr
    w = max(1, round(spr.width * k))
    h = max(1, round(spr.height * k))
    return spr.resize((w, h), Image.NEAREST)


def blit(layer, spr, x, y):
    """Paste spr with its top-left at (x, y), art px, alpha-over."""
    layer.alpha_composite(spr, (int(round(x)), int(round(y)))) if 0 <= x and 0 <= y else _blit_clip(layer, spr, x, y)


def _blit_clip(layer, spr, x, y):
    x, y = int(round(x)), int(round(y))
    sx, sy = max(0, -x), max(0, -y)
    if sx >= spr.width or sy >= spr.height:
        return
    layer.alpha_composite(spr.crop((sx, sy, spr.width, spr.height)), (x + sx, y + sy))


def ease_pop(t, t_end=0.25):
    """0 -> 1.25 -> 1 over [0, t_end], then 1."""
    if t >= t_end:
        return 1.0
    u = t / t_end
    if u < 0.6:
        return 0.3 + (1.25 - 0.3) * (u / 0.6)
    return 1.25 - 0.25 * ((u - 0.6) / 0.4)


# ---------------------------------------------------------------- the four looks
# Each look draws onto an art-resolution layer; (hx, hy) = top of the head, (fx, fy) = feet ring centre, art px.

def bubble_sprite(team):
    tm = text_mask("BALL!", 2)
    tw, th = tm.size
    bw, bh = tw + 10, th + 8
    tail = 7
    w, h = bw, bh + tail
    body = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(body)
    d.rounded_rectangle([0, 0, bw - 1, bh - 1], radius=5, fill=255)
    d.polygon([(bw // 2 - 6, bh - 2), (bw // 2 + 1, bh - 2), (bw // 2 - 8, h - 1)], fill=255)
    shade = Image.new("L", (w, h), 0)
    ImageDraw.Draw(shade).rectangle([2, bh - 3, bw - 3, bh - 2], fill=255)
    shade = Image.composite(shade, Image.new("L", (w, h), 0), body)
    text = Image.new("L", (w, h), 0)
    text.paste(tm, (5, 4))
    text_ol = Image.composite(dilate(text, 1), Image.new("L", (w, h), 0), body)
    spr = outlined_sprite([(body, WHITE), (shade, SHADE), (text_ol, DARK), (text, TEAMS[team]["main"])],
                          pad=3, outline=2)
    tip = (3 + bw // 2 - 8, 3 + h - 1)      # the tail's tip in the sprite
    return spr, tip


def look_a(layer, team, t, hx, hy, fx, fy):
    spr, tip = bubble_sprite(team)
    k = ease_pop(t)
    wob = 0 if t < 0.25 else (1 if (int(t * FRAMES) // 3) % 2 else 0)
    s = scaled(spr, k)
    tx, ty = tip[0] * k, tip[1] * k
    ax, ay = hx + 1, hy - 2 - wob            # the tail points at the top of his head
    blit(layer, s, ax - tx, ay - ty)
    if t < 0.3:                               # pop ticks around the bubble
        cx, cy = ax - tx + s.width / 2, ay - ty + s.height / 2 - 3
        r = s.width / 2 + 3 + 6 * (t / 0.3)
        d = ImageDraw.Draw(layer)
        for ang in (-150, -110, -70, -30, 10):
            a = math.radians(ang)
            x0, y0 = cx + math.cos(a) * r, cy + math.sin(a) * r * 0.55
            x1, y1 = cx + math.cos(a) * (r + 4), cy + math.sin(a) * (r + 4) * 0.55
            d.line([(x0, y0), (x1, y1)], fill=DARK + (255,), width=3)
            d.line([(x0, y0), (x1, y1)], fill=TEAMS[team]["light"] + (255,), width=1)


def hand_sprite(team):
    w, h = 17, 22
    # four fingers 2 px wide with a 1 px gap between them (the outline fills the gaps dark), palm, thumb
    fingers = Image.new("L", (w, h), 0)
    fd = ImageDraw.Draw(fingers)
    for x, top in ((3, 2), (6, 0), (9, 1), (12, 3)):
        fd.rounded_rectangle([x, top, x + 1, 10], radius=1, fill=255)
    body = Image.new("L", (w, h), 0)
    ImageDraw.Draw(body).rounded_rectangle([3, 8, 14, 17], radius=3, fill=255)
    ImageDraw.Draw(body).polygon([(3, 13), (0, 8), (1, 7), (5, 10)], fill=255)
    body.paste(255, (0, 0), fingers)
    shade = Image.new("L", (w, h), 0)
    ImageDraw.Draw(shade).rectangle([11, 12, 14, 17], fill=255)
    shade = Image.composite(shade, Image.new("L", (w, h), 0), body)
    cuff = Image.new("L", (w, h), 0)
    ImageDraw.Draw(cuff).rectangle([4, 17, 13, 21], fill=255)
    cuff_hi = Image.new("L", (w, h), 0)
    ImageDraw.Draw(cuff_hi).rectangle([4, 17, 13, 17], fill=255)
    return outlined_sprite([(body, WHITE), (shade, SHADE), (cuff, TEAMS[team]["main"]),
                            (cuff_hi, TEAMS[team]["light"])], pad=3, outline=1)


def look_b(layer, team, t, hx, hy, fx, fy):
    f = int(t * FRAMES)
    spr = hand_sprite(team)
    ang = (8, 4, -4, -8, -4, 4)[f % 6]                    # a small wave
    rot = spr.rotate(ang, resample=Image.NEAREST, expand=True)
    bob = (0, -1, -2, -1)[f % 4]
    cx, cy = hx + 8, hy - 13 + bob                           # over his head, toward his ball side
    k = ease_pop(t, 0.17)
    rot = scaled(rot, k)
    d = ImageDraw.Draw(layer)
    if f < 3:                                                 # the flash behind the hand
        r = 9 + f * 4
        pts = []
        for i in range(16):
            a = math.radians(i * 22.5)
            rr = r if i % 2 == 0 else r * 0.55
            pts.append((cx + math.cos(a) * rr, cy + math.sin(a) * rr))
        d.polygon(pts, fill=TEAMS[team]["light"] + (255,), outline=DARK + (255,))
    blit(layer, rot, cx - rot.width / 2, cy - rot.height / 2)
    if f % 4 < 3:                                             # motion lines, flashing
        for (a, r0) in ((-150, 14), (-120, 15), (-60, 15), (-30, 14)):
            rad = math.radians(a)
            x0, y0 = cx + math.cos(rad) * r0, cy - 2 + math.sin(rad) * r0
            x1, y1 = cx + math.cos(rad) * (r0 + 4), cy - 2 + math.sin(rad) * (r0 + 4)
            d.line([(x0, y0), (x1, y1)], fill=DARK + (255,), width=3)
            d.line([(x0, y0), (x1, y1)], fill=TEAMS[team]["main"] + (255,), width=1)


def arrow_sprite(team, w=13, h=9):
    m = Image.new("L", (w, h), 0)
    ImageDraw.Draw(m).polygon([(0, 0), (w - 1, 0), (w // 2, h - 1)], fill=255)
    hi = Image.new("L", (w, h), 0)
    ImageDraw.Draw(hi).line([(1, 0), (w - 2, 0)], fill=255)
    return outlined_sprite([(m, TEAMS[team]["main"]), (hi, TEAMS[team]["light"])], pad=2, outline=1)


def look_c(layer, team, t, hx, hy, fx, fy):
    d = ImageDraw.Draw(layer)
    base_rx, base_ry = 13, 4.5
    for ph in (0.0, 0.5):                                     # two rings, half a beat apart
        u = (t + ph) % 1.0
        k = 1.0 + 0.9 * u
        rx, ry = base_rx * k, base_ry * k
        col = TEAMS[team]["main"] if u < 0.55 else TEAMS[team]["light"]
        wid = 2 if u < 0.7 else 1
        box = [fx - rx, fy - ry, fx + rx, fy + ry]
        d.ellipse([box[0] - 1, box[1] - 1, box[2] + 1, box[3] + 1], outline=DARK + (255,), width=wid + 2)
        d.ellipse(box, outline=col + (255,), width=wid)
    f = int(t * FRAMES)
    bounce = (0, 1, 2, 3, 3, 2, 1, 0, 0, 0, 0, 0)[f % 12]
    spr = arrow_sprite(team)
    blit(layer, spr, hx - spr.width / 2, hy - 6 - spr.height - (3 - bounce) * 1)


def bang_badge(team):
    """A round team-color badge with a white '!'."""
    r = 7
    w = 2 * r + 1
    disc = Image.new("L", (w, w), 0)
    ImageDraw.Draw(disc).ellipse([0, 0, w - 1, w - 1], fill=255)
    hi = Image.new("L", (w, w), 0)
    ImageDraw.Draw(hi).arc([1, 1, w - 2, w - 2], 200, 290, fill=255)
    bang = Image.new("L", (w, w), 0)
    bang.paste(text_mask("!", 2), (r - 1, 1))
    return outlined_sprite([(disc, TEAMS[team]["main"]), (hi, TEAMS[team]["light"]), (bang, WHITE)],
                           pad=2, outline=1)


def edge_tag(team, point_left=True):
    """An arrow tag at the screen edge: team color, a little ball inside, the point toward him."""
    w, h = 24, 15
    tag = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(tag)
    d.polygon([(0, h // 2), (7, 0), (w - 1, 0), (w - 1, h - 1), (7, h - 1)], fill=255)
    hi = Image.new("L", (w, h), 0)
    ImageDraw.Draw(hi).line([(8, 1), (w - 2, 1)], fill=255)
    ball = Image.new("L", (w, h), 0)
    ImageDraw.Draw(ball).ellipse([10, 2, 20, 12], fill=255)
    ball_ol = dilate(ball, 1)
    seams = Image.new("L", (w, h), 0)
    sd = ImageDraw.Draw(seams)
    sd.line([(15, 2), (15, 12)], fill=255)
    sd.line([(10, 7), (20, 7)], fill=255)
    sd.arc([7, 3, 13, 11], -60, 60, fill=255)
    sd.arc([17, 3, 23, 11], 120, 240, fill=255)
    seams = Image.composite(seams, Image.new("L", (w, h), 0), ball)
    spr = outlined_sprite([(tag, TEAMS[team]["main"]), (hi, TEAMS[team]["light"]), (ball_ol, DARK),
                           (ball, BALL_OR), (seams, BALL_DK)], pad=2, outline=1)
    return spr if point_left else spr.transpose(Image.FLIP_LEFT_RIGHT)


def look_d_edge(layer, team, t, edge_y, x_edge=0):
    f = int(t * FRAMES)
    nudge = (0, 1, 2, 2, 1, 0)[f % 6]                        # slides toward the edge and back
    spr = edge_tag(team)
    blit(layer, spr, x_edge + 2 + nudge, edge_y - spr.height / 2)


def look_d_on(layer, team, t, hx, hy, fx, fy):
    f = int(t * FRAMES)
    spr = bang_badge(team)
    k = ease_pop(t, 0.17)
    hop = (0, 2, 3, 2, 0, 0)[f % 6]
    s = scaled(spr, k)
    blit(layer, s, hx - s.width / 2, hy - 4 - s.height - hop)


# ---------------------------------------------------------------- composing over the game shots

def load_shot(name):
    return Image.open(os.path.join(SHOTS, name)).convert("RGBA")


def render_view(team, box, look, t, edge=False):
    """The shot of `team`'s spot cropped to box (screen px, x0, y0, x1, y1) with the look drawn at time t."""
    sp = SPOTS[team]
    shot = load_shot(sp["shot"])
    x0, y0, x1, y1 = box
    view = shot.crop(box)
    aw, ah = -(-view.width // ART_PX), -(-view.height // ART_PX)
    layer = new_layer(aw, ah)
    hx, hy = (sp["head"][0] - x0) / ART_PX, (sp["head"][1] - y0) / ART_PX
    fx, fy = (sp["feet"][0] - x0) / ART_PX, (sp["feet"][1] - y0) / ART_PX
    if edge:
        look(layer, team, t, (sp["head"][1] + sp["feet"][1]) / 2 / ART_PX - y0 / ART_PX)
    else:
        look(layer, team, t, hx, hy, fx, fy)
    big = layer.resize((aw * ART_PX, ah * ART_PX), Image.NEAREST).crop((0, 0, view.width, view.height))
    view.alpha_composite(big)
    return view


def font(size, bold=True):
    for p in ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf" if bold else
              "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",):
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    try:
        return ImageFont.load_default(size=size)
    except TypeError:
        return ImageFont.load_default()


LOOKS = [
    ("A", "BALL! BUBBLE", "A comic speech bubble pops over his head, BALL! in his team color.", look_a),
    ("B", "HAND UP", "A raised open hand waves over him, team-color cuff, motion lines flash.", look_b),
    ("C", "PULSE RING", "Team-color rings pulse out under his feet, a small arrow bounces over his head.", look_c),
    ("D", "EDGE TAG + !", "Off screen: a team-color tag at the screen edge points at him. On screen: a ! badge.",
     None),
]


def box_around(team, w, h, dx=0, dy=40):
    """A w x h crop centred on the player (a bit above his middle, room for the look), kept inside the shot."""
    sp = SPOTS[team]
    cx = (sp["head"][0] + sp["feet"][0]) // 2 + dx
    cy = (sp["head"][1] + sp["feet"][1]) // 2 - dy
    x0 = max(0, min(1280 - w, cx - w // 2))
    y0 = max(0, min(720 - h, cy - h // 2))
    return (x0, y0, x0 + w, y0 + h)


def edge_box(team, w, h):
    """A crop at the screen's left edge, at the player's height (he stands off to the left in this picture)."""
    sp = SPOTS[team]
    cy = (sp["head"][1] + sp["feet"][1]) // 2
    y0 = max(0, min(720 - h, cy - h // 2))
    return (0, y0, w, y0 + h)


def edge_view(team, box, t):
    return render_view(team, box, lambda layer, tm, tt, ey: look_d_edge(layer, tm, tt, ey), t, edge=True)


def mark_edge(img, x, y0, y1):
    d = ImageDraw.Draw(img)
    for y in range(y0, y1, 10):
        d.line([(x, y), (x, y + 5)], fill=(255, 220, 60), width=2)


def caption(d, xy, text, size=16, fill=(235, 235, 240), back=False):
    f = font(size, bold=False)
    if back:
        x0, y0, x1, y1 = d.textbbox(xy, text, font=f)
        d.rectangle([x0 - 5, y0 - 4, x1 + 5, y1 + 4], fill=(20, 18, 28, 220))
    d.text(xy, text, font=f, fill=fill)


def make_sheet(path):
    W = 1280
    pw, ph = 620, 300
    margin, gap = 15, 10
    head_h, row_title, row_cap = 92, 40, 30
    row_h = row_title + ph + row_cap + 18
    H = head_h + row_h * 4 + 10
    img = Image.new("RGBA", (W, H), (26, 26, 34, 255))
    d = ImageDraw.Draw(img)
    d.text((margin, 14), "BALL CALL LOOKS v1   -   PICK ONE: A, B, C OR D", font=font(34), fill=(255, 214, 70))
    caption(d, (margin, 58), "A wide-open CPU teammate calls for the ball (visual only, no sound). Drawn at game "
            "size (1:1) over real game shots; left BLUE, right RED.", 17)
    t_hold = 0.5                                              # a settled frame for the sheet
    for i, (key, name, desc, look) in enumerate(LOOKS):
        y = head_h + i * row_h
        d.rectangle([margin, y, margin + 52, y + row_title - 6], fill=(255, 214, 70))
        d.text((margin + 14, y + 1), key, font=font(30), fill=DARK)
        d.text((margin + 66, y + 2), name, font=font(28), fill=(255, 255, 255))
        vy = y + row_title
        if look is not None:
            left = render_view("blue", box_around("blue", pw, ph), look, t_hold)
            right = render_view("red", box_around("red", pw, ph), look, t_hold)
        else:
            left = edge_view("blue", edge_box("blue", pw, ph), t_hold)
            mark_edge(left, 1, 0, ph)
            right = render_view("red", box_around("red", pw, ph), look_d_on, t_hold)
        img.alpha_composite(left, (margin, vy))
        img.alpha_composite(right, (margin + pw + gap, vy))
        d.rectangle([margin - 1, vy - 1, margin + pw, vy + ph], outline=(90, 90, 104))
        d.rectangle([margin + pw + gap - 1, vy - 1, margin + 2 * pw + gap, vy + ph], outline=(90, 90, 104))
        if look is None:
            caption(d, (margin + 70, vy + 8), "LEFT SCREEN EDGE (BLUE teammate off screen to the left)", 16,
                    (255, 220, 60), back=True)
            caption(d, (margin + pw + gap + 8, vy + 8), "ON SCREEN (RED)", 16, (255, 220, 60), back=True)
        caption(d, (margin, vy + ph + 6), desc, 18)
    img.convert("RGB").save(path, optimize=True)


def make_gif(path):
    W, H = 1280, 720
    cw, ch = 640, 360
    bar = 34
    frames = []
    for f in range(FRAMES):
        t = f / FRAMES
        img = Image.new("RGBA", (W, H), (26, 26, 34, 255))
        d = ImageDraw.Draw(img)
        cells = [
            ("A", "BALL! BUBBLE", [("blue", look_a, cw)]),
            ("B", "HAND UP", [("red", look_b, cw)]),
            ("C", "PULSE RING", [("blue", look_c, cw)]),
            ("D", "EDGE TAG + !", [("edge", None, cw // 2), ("red", look_d_on, cw // 2)]),
        ]
        for i, (key, name, views) in enumerate(cells):
            ox, oy = (i % 2) * cw, (i // 2) * ch
            d.rectangle([ox + 6, oy + 4, ox + 36, oy + bar - 4], fill=(255, 214, 70))
            d.text((ox + 13, oy + 3), key, font=font(24), fill=DARK)
            d.text((ox + 46, oy + 4), name, font=font(22), fill=(255, 255, 255))
            x = ox
            for team, look, vw in views:
                vh = ch - bar - 4
                if team == "edge":
                    v = edge_view("blue", edge_box("blue", vw - 2, vh), t)
                    mark_edge(v, 1, 0, vh)
                else:
                    v = render_view(team, box_around(team, vw - 2, vh, dy=30), look, t)
                img.alpha_composite(v, (x + 1, oy + bar))
                x += vw
        frames.append(img.convert("RGB"))
    # one shared palette keeps the backdrop steady between frames
    strip = Image.new("RGB", (W, H * 3))
    for j, k in enumerate((0, FRAMES // 3, 2 * FRAMES // 3)):
        strip.paste(frames[k], (0, H * j))
    pal = strip.quantize(colors=255, method=Image.MEDIANCUT)
    q = [fr.quantize(palette=pal, dither=Image.NONE) for fr in frames]
    q[0].save(path, save_all=True, append_images=q[1:], duration=FRAME_MS, loop=0, optimize=True, disposal=1)


def main():
    out = os.path.join(ROOT, "docs", "art")
    if "--out" in sys.argv:
        out = sys.argv[sys.argv.index("--out") + 1]
    os.makedirs(out, exist_ok=True)
    png = os.path.join(out, "ball_call_v1.png")
    gif = os.path.join(out, "ball_call_v1.gif")
    make_sheet(png)
    make_gif(gif)
    for p in (png, gif):
        print("wrote", os.path.relpath(p, ROOT), os.path.getsize(p), "bytes")


if __name__ == "__main__":
    main()
