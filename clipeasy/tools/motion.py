#!/usr/bin/env python3
"""ClipEasy ad - motion engine v2 ("Corte em arcos").

Visual language taken from the ClipEasy mark (a "C" built from concentric arcs
around a play triangle):
  * studio environment: deep violet with slow concentric arcs + floor reflection
  * arc-wipe transitions sweeping like the "C"
  * loupe zoom with an arc ring, tap ripples that burst into arc segments
  * key words highlighted like ClipEasy's own word-by-word captions

Everything is drawn in code (PIL + numpy). Device frame is an original drawing,
not Apple artwork. The only third-party asset is the official ClipEasy app icon.
"""
import math, os, subprocess
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageChops

FPS = 30
W, H = 1080, 1920
FONT_DIR = "/usr/share/fonts/opentype/inter/"

NIGHT = (17, 6, 31)
PLUM = (44, 15, 76)
BRAND = (152, 64, 204)
LILAC = (205, 168, 244)
MIST = (246, 239, 251)
WHITE = (255, 255, 255)


# ------------------------------------------------------------------ easing
def clamp(x, a=0.0, b=1.0):
    return max(a, min(b, x))


def ease_out(t):
    t = clamp(t); return 1 - (1 - t) ** 3


def ease_in(t):
    t = clamp(t); return t ** 3


def ease_io(t):
    t = clamp(t); return 4 * t ** 3 if t < 0.5 else 1 - (-2 * t + 2) ** 3 / 2


def ease_expo(t):
    t = clamp(t); return 1 if t >= 1 else 1 - 2 ** (-10 * t)


def back_out(t, s=1.70158):
    t = clamp(t) - 1; return t * t * ((s + 1) * t + s) + 1


def spring(t, f=2.2, d=5.5):
    t = max(0.0, t); return 1 - math.exp(-d * t) * math.cos(2 * math.pi * f * t)


def lerp(a, b, u):
    return a + (b - a) * u


def font(name, size):
    return ImageFont.truetype(FONT_DIR + name, int(size))


# ------------------------------------------------------------------ source io
class Source:
    """Sequential reader; frame(t) returns the frame at local time t (t monotonic)."""

    def __init__(self, path, t_in, dur, size, speed=1.0, mode="cover"):
        w, h = size
        vf = []
        if speed != 1.0:
            vf.append("setpts=PTS/%f" % speed)
        vf.append("fps=%d" % FPS)
        if mode == "cover":
            vf += ["scale=%d:%d:force_original_aspect_ratio=increase:flags=lanczos" % (w, h),
                   "crop=%d:%d" % (w, h)]
        else:
            vf.append("scale=%d:%d:flags=lanczos" % (w, h))
        cmd = ["ffmpeg", "-v", "error", "-ss", "%.3f" % t_in, "-t", "%.3f" % (dur * speed + 0.5),
               "-i", path, "-vf", ",".join(vf), "-f", "rawvideo", "-pix_fmt", "rgb24", "-"]
        self.p = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
        self.size, self.n, self.idx, self.last = (w, h), w * h * 3, -1, None

    def frame(self, t):
        want = int(round(t * FPS))
        while self.idx < want:
            buf = self.p.stdout.read(self.n)
            if len(buf) < self.n:
                break
            self.last = Image.frombuffer("RGB", self.size, buf, "raw", "RGB", 0, 1)
            self.idx += 1
        if self.last is None:
            self.last = Image.new("RGB", self.size, NIGHT)
        return self.last

    def close(self):
        try:
            self.p.stdout.close(); self.p.kill()
        except Exception:
            pass


class Still:
    def __init__(self, path, size):
        im = Image.open(path).convert("RGB")
        w, h = size
        s = max(w / im.width, h / im.height)
        im = im.resize((round(im.width * s), round(im.height * s)), Image.LANCZOS)
        x, y = (im.width - w) // 2, (im.height - h) // 2
        self.im = im.crop((x, y, x + w, y + h))

    def frame(self, t):
        return self.im

    def close(self):
        pass


# ------------------------------------------------------------------ environment
_grain = None


def grain_layer(i):
    global _grain
    if _grain is None:
        rng = np.random.default_rng(3)
        _grain = [Image.fromarray(rng.normal(128, 22, (H // 2, W // 2)).clip(0, 255)
                                  .astype(np.uint8)).resize((W, H), Image.BILINEAR)
                  for _ in range(4)]
    return _grain[i % 4]


_env_base = None


def env_base():
    global _env_base
    if _env_base is None:
        y = np.linspace(0, 1, H)[:, None, None]
        top, bot = np.array(NIGHT, float), np.array(PLUM, float)
        g = top * (1 - y) + bot * y
        g = np.repeat(g, W, axis=1)
        # soft vignette
        yy, xx = np.mgrid[0:H, 0:W]
        r = np.sqrt(((xx - W / 2) / (W * 0.75)) ** 2 + ((yy - H * 0.48) / (H * 0.62)) ** 2)
        g *= (1 - 0.45 * np.clip(r - 0.35, 0, 1))[..., None]
        _env_base = Image.fromarray(g.clip(0, 255).astype(np.uint8))
    return _env_base


def environment(t, center=(540, 980), glow=1.0, arcs=1.0, tint=None, tint_a=0.0):
    """Violet studio. tint: optional RGB image (e.g. blurred waterfall) blended in."""
    img = env_base().copy()
    # radial glow behind the subject
    gl = Image.new("L", (W // 4, H // 4), 0)
    d = ImageDraw.Draw(gl)
    cx, cy = center[0] / 4, center[1] / 4
    for r, a in [(170, 40), (120, 60), (80, 80)]:
        d.ellipse([cx - r, cy - r * 1.15, cx + r, cy + r * 1.15], fill=a)
    gl = gl.filter(ImageFilter.GaussianBlur(28)).resize((W, H), Image.BILINEAR)
    gl = gl.point(lambda v: int(v * glow))
    img = Image.composite(Image.new("RGB", (W, H), BRAND), img, gl)
    # rotating concentric arcs (the mark, abstracted)
    if arcs > 0:
        al = Image.new("L", (W // 2, H // 2), 0)
        d = ImageDraw.Draw(al)
        cx, cy = center[0] / 2, center[1] / 2
        specs = [(300, 34, 18, 300, 0.07), (375, 14, 120, 250, -0.05), (440, 22, 220, 200, 0.035),
                 (520, 8, 30, 140, -0.025)]
        for r, wdt, a0, span, spd in specs:
            st = a0 + math.degrees(t * spd * 2 * math.pi)
            d.arc([cx - r, cy - r, cx + r, cy + r], st, st + span, fill=int(46 * arcs), width=wdt)
        al = al.filter(ImageFilter.GaussianBlur(1.2)).resize((W, H), Image.BILINEAR)
        img = Image.composite(Image.new("RGB", (W, H), LILAC), img, al)
    if tint is not None and tint_a > 0:
        img = Image.blend(img, tint, tint_a)
    return img


def add_grain(img, i, amt=0.06):
    g = grain_layer(i).convert("RGB")
    return Image.blend(img, ImageChops.overlay(img, g), amt * 4)


# ------------------------------------------------------------------ device
SW, SH = 886, 1920
SR = 112
BEZ, RIM = 28, 12
DW, DH = SW + 2 * (BEZ + RIM), SH + 2 * (BEZ + RIM)
PAD = 14                     # room for side buttons
SX0, SY0 = PAD + BEZ + RIM, BEZ + RIM
DEV_W = DW + 2 * PAD


def _build_device():
    S = 2
    w, h = DEV_W * S, DH * S
    body = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    # titanium rim with diagonal gradient
    yy, xx = np.mgrid[0:h, 0:w]
    gr = (xx / w * 0.45 + yy / h * 0.55)
    base = np.stack([150 - 70 * gr, 140 - 68 * gr, 160 - 72 * gr], -1)
    rim = Image.fromarray(base.clip(0, 255).astype(np.uint8))
    m = Image.new("L", (w, h), 0)
    R_out = (SR + BEZ + RIM) * S
    ImageDraw.Draw(m).rounded_rectangle([PAD * S, 0, (PAD + DW) * S - 1, h - 1], R_out, fill=255)
    body.paste(rim, (0, 0), m)
    d = ImageDraw.Draw(body)
    # bright chamfer line + dark inner lip
    d.rounded_rectangle([PAD * S + 3, 3, (PAD + DW) * S - 4, h - 4], R_out - 3,
                        outline=(230, 222, 240, 255), width=3)
    d.rounded_rectangle([(PAD + RIM) * S - 4, RIM * S - 4, (PAD + DW - RIM) * S + 4,
                         (DH - RIM) * S + 4], (SR + BEZ) * S + 4, fill=(40, 36, 46, 255))
    d.rounded_rectangle([(PAD + RIM) * S, RIM * S, (PAD + DW - RIM) * S, (DH - RIM) * S],
                        (SR + BEZ) * S, fill=(4, 4, 6, 255))
    # side buttons
    for (y0, y1) in [(300, 380), (450, 590), (620, 760)]:
        d.rounded_rectangle([2 * S, y0 * S, (PAD + 2) * S, y1 * S], 4 * S, fill=(120, 112, 132, 255))
    d.rounded_rectangle([(PAD + DW - 2) * S, 500 * S, (DEV_W - 2) * S, 720 * S], 4 * S,
                        fill=(120, 112, 132, 255))
    # punch screen hole
    hole = Image.new("L", (w, h), 0)
    ImageDraw.Draw(hole).rounded_rectangle([SX0 * S, SY0 * S, (SX0 + SW) * S, (SY0 + SH) * S],
                                           SR * S, fill=255)
    a = np.array(body)
    a[..., 3] = np.minimum(a[..., 3], 255 - np.array(hole))
    body = Image.fromarray(a).resize((DEV_W, DH), Image.LANCZOS)
    smask = Image.new("L", (SW * S, SH * S), 0)
    ImageDraw.Draw(smask).rounded_rectangle([0, 0, SW * S - 1, SH * S - 1], SR * S, fill=255)
    smask = smask.resize((SW, SH), Image.LANCZOS)
    island = Image.new("RGBA", (DEV_W, DH), (0, 0, 0, 0))
    ImageDraw.Draw(island).rounded_rectangle(
        [SX0 + SW // 2 - 122, SY0 + 30, SX0 + SW // 2 + 122, SY0 + 30 + 72], 36, fill=(0, 0, 0, 255))
    return body, smask, island


DEVICE, SMASK, ISLAND = _build_device()
DCX, DCY = DEV_W / 2, DH / 2


def screen_pt(x, y):
    """screen coords (SW x SH) -> device image coords."""
    return SX0 + x, SY0 + y


def device_layer(screen_img, glare=None):
    layer = Image.new("RGBA", (DEV_W, DH), (0, 0, 0, 0))
    layer.paste(screen_img.convert("RGB"), (SX0, SY0), SMASK)
    layer.alpha_composite(DEVICE)
    layer.alpha_composite(ISLAND)
    if glare is not None:   # diagonal light sweep over the frame (entrances only)
        g = Image.new("L", (DEV_W, DH), 0)
        gd = ImageDraw.Draw(g)
        x = lerp(-600, DEV_W + 600, glare)
        gd.polygon([(x, 0), (x + 220, 0), (x - 380, DH), (x - 600, DH)], fill=70)
        g = g.filter(ImageFilter.GaussianBlur(40))
        g = ImageChops.multiply(g, layer.getchannel("A"))
        layer.alpha_composite(Image.merge("RGBA", (Image.new("L", g.size, 255),) * 3 + (g,)))
    return layer


class Cam:
    """Device point (px,py) lands on canvas (qx,qy) at scale s, rolled by rot degrees."""

    def __init__(self, s, px, py, qx, qy, rot=0.0):
        self.s, self.px, self.py, self.qx, self.qy, self.rot = s, px, py, qx, qy, rot

    def mix(self, o, u):
        return Cam(*(lerp(a, b, u) for a, b in zip(self.tup(), o.tup())))

    def tup(self):
        return (self.s, self.px, self.py, self.qx, self.qy, self.rot)

    def affine(self):
        c, s_ = math.cos(math.radians(self.rot)), math.sin(math.radians(self.rot))
        k = 1 / self.s
        # input = R(-rot) * (out - q)/s + p
        a, b = c * k, s_ * k
        d, e = -s_ * k, c * k
        return (a, b, self.px - a * self.qx - b * self.qy, d, e, self.py - d * self.qx - e * self.qy)

    def to_canvas(self, dx, dy):
        c, s_ = math.cos(math.radians(self.rot)), math.sin(math.radians(self.rot))
        x, y = (dx - self.px) * self.s, (dy - self.py) * self.s
        return self.qx + x * c - y * s_, self.qy + x * s_ + y * c

    def screen_to_canvas(self, x, y):
        return self.to_canvas(*screen_pt(x, y))


def cam_wide(qy=930, s=0.585, rot=0.0):
    return Cam(s, DCX, DCY, 540, qy, rot)


def cam_focus(x, y, s=1.35, qx=540, qy=960):
    """Anchored close-up on screen point (x,y)."""
    px, py = screen_pt(x, y)
    return Cam(s, px, py, qx, qy)


def cam_fill_rect(x, y, w, h):
    s = max(W / w, H / h)
    px, py = screen_pt(x + w / 2, y + h / 2)
    return Cam(s, px, py, W / 2, H / 2)


def cam_path(keys, t):
    """keys: [(time, Cam, easing_fn)] ; easing applies on the way INTO that key."""
    if t <= keys[0][0]:
        return keys[0][1]
    for (t0, c0, _), (t1, c1, ef) in zip(keys, keys[1:]):
        if t0 <= t <= t1:
            return c0.mix(c1, (ef or ease_io)((t - t0) / max(1e-6, t1 - t0)))
    return keys[-1][1]


def persp_coeffs(dst, src):
    A, B = [], []
    for (x, y), (u, v) in zip(dst, src):
        A.append([x, y, 1, 0, 0, 0, -u * x, -u * y]); B.append(u)
        A.append([0, 0, 0, x, y, 1, -v * x, -v * y]); B.append(v)
    return np.linalg.solve(np.array(A, float), np.array(B, float)).tolist()


def place_device(canvas, layer, cam, yaw=0.0, pitch=0.0, blur_from=None, reflect=True,
                 shadow=True):
    """Composite device layer on canvas. yaw/pitch in radians for 3D swing.
    blur_from: previous Cam -> motion blur by averaging 3 sub-positions."""
    w, h = layer.size

    def render(c):
        if abs(yaw) < 1e-4 and abs(pitch) < 1e-4:
            return layer.transform((W, H), Image.AFFINE, c.affine(), Image.BICUBIC)
        corners = [(0, 0), (w, 0), (w, h), (0, h)]
        out = []
        for (x, y) in corners:
            X, Y = (x - c.px) * c.s, (y - c.py) * c.s
            z = X * math.sin(yaw) + Y * math.sin(pitch)
            f = 1700 / (1700 + z)
            out.append((c.qx + X * math.cos(yaw) * f, c.qy + Y * math.cos(pitch) * f))
        return layer.transform((W, H), Image.PERSPECTIVE, persp_coeffs(out, corners), Image.BICUBIC)

    if blur_from is not None:
        subs = [render(blur_from.mix(cam, u)) for u in (0.5, 0.625, 0.75, 0.875, 1.0)]
        arr = sum(np.asarray(s_, np.float32) for s_ in subs) / len(subs)
        out = Image.fromarray(arr.clip(0, 255).astype(np.uint8), "RGBA")
    else:
        out = render(cam)
    if shadow:
        a = out.getchannel("A").resize((W // 8, H // 8), Image.BILINEAR)
        a = a.filter(ImageFilter.GaussianBlur(6)).resize((W, H), Image.BILINEAR)
        a = ImageChops.offset(a, 0, int(30 * cam.s)).point(lambda v: int(v * 0.65))
        canvas.alpha_composite(Image.merge("RGBA", (Image.new("L", (W, H), 0),) * 3 + (a,)))
    if reflect:
        bbox = out.getchannel("A").getbbox()
        if bbox and bbox[3] < H - 10:
            y0 = bbox[3]
            rf = out.transpose(Image.FLIP_TOP_BOTTOM)
            rf = ImageChops.offset(rf, 0, 2 * y0 - H + 8)
            g = np.zeros((H, W), np.float32)
            span = 260
            ys = np.arange(H)
            prof = np.clip(1 - (ys - y0) / span, 0, 1) * 0.16
            prof[ys < y0] = 0
            g[:] = prof[:, None]
            al = np.asarray(rf.getchannel("A"), np.float32) * g
            rf.putalpha(Image.fromarray(al.astype(np.uint8)))
            canvas.alpha_composite(rf.filter(ImageFilter.GaussianBlur(2)))
    canvas.alpha_composite(out)
    return out


# ------------------------------------------------------------------ text
def text_size(txt, f):
    return f.getlength(txt), sum(f.getmetrics())


def headline(canvas, lines, t, t0, dur, y, size=78, weight="InterDisplay-ExtraBold.otf",
             hl=None, align="center", x=540, color=WHITE, stagger=0.08, exit_=True):
    """Kinetic headline: each line rises out of an invisible slot.
    lines: list of strings; words wrapped in [ ] get the ClipEasy caption highlight."""
    if not (t0 <= t < t0 + dur):
        return
    f = font(weight, size)
    asc, desc = f.getmetrics()
    lh = int((asc + desc) * 1.08)
    for i, line in enumerate(lines):
        lt = t - t0 - i * stagger
        u_in = ease_expo(lt / 0.45)
        u_out = ease_in((t - (t0 + dur - 0.3)) / 0.3) if exit_ else 0
        if lt < 0:
            continue
        # build line image (words, highlights)
        parts, buf, inhl = [], "", False
        for ch in line:
            if ch in "[]":
                if buf: parts.append((buf, inhl)); buf = ""
                inhl = ch == "["
            else:
                buf += ch
        if buf: parts.append((buf, inhl))
        lw = sum(f.getlength(p) for p, _ in parts)
        img = Image.new("RGBA", (int(lw + 40), lh + 20), (0, 0, 0, 0))
        d = ImageDraw.Draw(img)
        cx = 20
        for p, is_hl in parts:
            pw = f.getlength(p)
            if is_hl:
                hw = pw * clamp((lt - 0.25) / 0.3)   # highlight wipes in after the word lands
                if hw > 0:
                    d.rounded_rectangle([cx - 12, 14, cx - 12 + hw + 24, lh + 8], 18, fill=BRAND + (255,))
            d.text((cx, 10), p, font=f, fill=color)
            cx += pw
        # slot reveal: crop by vertical offset
        off = int((1 - u_in) * lh + u_out * -lh * 0.6)
        a = 1 - u_out
        ly = int(y + i * lh)
        slot = Image.new("RGBA", img.size, (0, 0, 0, 0))
        slot.alpha_composite(img, (0, off)) if off >= 0 else slot.alpha_composite(img.crop((0, -off, img.width, img.height)), (0, 0))
        if a < 1:
            slot.putalpha(slot.getchannel("A").point(lambda v: int(v * a)))
        lx = int(x - img.width / 2) if align == "center" else int(x - 20)
        canvas.alpha_composite(slot, (lx, ly - 10))


def glass_chip(canvas, t, t0, dur, x, y, label, num=None, size=38, anchor="left"):
    """Frosted pill with optional numbered disc (chapter/step marker)."""
    if not (t0 <= t < t0 + dur):
        return
    u = back_out(clamp((t - t0) / 0.4))
    a = min(1, (t - t0) / 0.15, (t0 + dur - t) / 0.2)
    f = font("InterDisplay-Bold.otf", size)
    tw = f.getlength(label)
    hgt = int(size * 1.9)
    nw = hgt if num is not None else 0
    wdt = int(tw + 44 + nw)
    bx = x if anchor == "left" else x - wdt // 2
    region = canvas.crop((bx, y, bx + wdt, y + hgt)).filter(ImageFilter.GaussianBlur(18))
    pill = Image.new("RGBA", (wdt, hgt), (0, 0, 0, 0))
    m = Image.new("L", (wdt, hgt), 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, wdt - 1, hgt - 1], hgt // 2, fill=255)
    pill.paste(region, (0, 0), m)
    tintl = Image.new("RGBA", (wdt, hgt), (255, 255, 255, 0))
    ImageDraw.Draw(tintl).rounded_rectangle([0, 0, wdt - 1, hgt - 1], hgt // 2,
                                             fill=(255, 255, 255, 34), outline=(255, 255, 255, 90), width=2)
    pill.alpha_composite(tintl)
    d = ImageDraw.Draw(pill)
    tx = 22
    if num is not None:
        d.ellipse([7, 7, hgt - 7, hgt - 7], fill=BRAND + (255,))
        nf = font("InterDisplay-Black.otf", size * 0.95)
        nwid = nf.getlength(str(num))
        d.text(((hgt - nwid) / 2, hgt / 2 - size * 0.62), str(num), font=nf, fill=WHITE)
        tx = hgt + 10
    d.text((tx, hgt / 2 - size * 0.62), label, font=f, fill=WHITE)
    sc = 0.6 + 0.4 * u
    pill = pill.resize((max(1, int(wdt * sc)), max(1, int(hgt * sc))), Image.BICUBIC)
    if a < 1:
        pill.putalpha(pill.getchannel("A").point(lambda v: int(v * a)))
    ox = bx + (wdt - pill.width) // (2 if anchor != "left" else 1) if anchor != "left" else bx
    canvas.alpha_composite(pill, (int(ox), int(y + (hgt - pill.height) / 2)))


def tag(canvas, x, y, label, size=40, bg=BRAND, fg=WHITE, a=1.0, scale=1.0):
    f = font("InterDisplay-Bold.otf", size)
    tw = f.getlength(label)
    hgt = int(size * 1.7)
    img = Image.new("RGBA", (int(tw + 40), hgt), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([0, 0, img.width - 1, hgt - 1], 16, fill=tuple(bg) + (255,))
    d.text((20, hgt / 2 - size * 0.62), label, font=f, fill=fg)
    if scale != 1.0:
        img = img.resize((max(1, int(img.width * scale)), max(1, int(img.height * scale))), Image.BICUBIC)
    if a < 1:
        img.putalpha(img.getchannel("A").point(lambda v: int(v * a)))
    canvas.alpha_composite(img, (int(x - img.width / 2), int(y - img.height / 2)))


def top_scrim(canvas, a, h=520):
    """Dark gradient at the top so chips/titles stay readable over close-ups."""
    if a <= 0:
        return
    g = Image.linear_gradient("L").rotate(180).resize((W, h)).point(lambda v: int(v * 0.85 * a))
    full = Image.new("L", (W, H), 0)
    full.paste(g, (0, 0))
    canvas.alpha_composite(Image.merge("RGBA", (Image.new("L", (W, H), NIGHT[0]), Image.new("L", (W, H), NIGHT[1]),
                                                Image.new("L", (W, H), NIGHT[2]), full)))


# ------------------------------------------------------------------ callouts
def arc_ring(d, cx, cy, r, width, rot, color, a, segs=((0, 80), (110, 190), (220, 330))):
    for s0, s1 in segs:
        d.arc([cx - r, cy - r, cx + r, cy + r], s0 + rot, s1 + rot, fill=color + (int(a),), width=int(width))


def tap_burst(canvas, cx, cy, u, scale=1.0):
    """u: -0.25..1 (negative = finger arriving). Ripple + arc segments bursting out."""
    if u < -0.25 or u > 1:
        return
    ov = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    if u < 0:
        r = 26 * scale * (0.6 + 0.4 * (1 + u / 0.25))
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(255, 255, 255, 170))
    else:
        r1 = (26 + 40 * ease_out(u)) * scale
        d.ellipse([cx - r1, cy - r1, cx + r1, cy + r1], fill=(255, 255, 255, int(150 * (1 - u))))
        r2 = (40 + 95 * ease_out(u)) * scale
        arc_ring(d, cx, cy, r2, 9 * scale * (1 - u) + 2, 40 * u, LILAC, 255 * (1 - u))
    canvas.alpha_composite(ov)


def outline_box(canvas, cam, rect, t, t0, dur, radius=24):
    """Animated outline around a real UI element (screen coords)."""
    if not (t0 <= t < t0 + dur):
        return
    x, y, w, h = rect
    x0, y0 = cam.screen_to_canvas(x, y)
    x1, y1 = cam.screen_to_canvas(x + w, y + h)
    u = ease_out((t - t0) / 0.3)
    a = min(1, (t0 + dur - t) / 0.2)
    pad = 14 + 30 * (1 - u)
    ov = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    d.rounded_rectangle([x0 - pad, y0 - pad, x1 + pad, y1 + pad], radius * cam.s + pad,
                        outline=LILAC + (int(255 * a * u),), width=7)
    canvas.alpha_composite(ov)


def dim_except(canvas, cam, rect, amount):
    """Darken everything but a UI rect (spotlight)."""
    if amount <= 0:
        return
    x, y, w, h = rect
    x0, y0 = cam.screen_to_canvas(x, y)
    x1, y1 = cam.screen_to_canvas(x + w, y + h)
    m = Image.new("L", (W, H), int(200 * amount))
    ImageDraw.Draw(m).rounded_rectangle([x0 - 16, y0 - 16, x1 + 16, y1 + 16], 26, fill=0)
    m = m.filter(ImageFilter.GaussianBlur(10))
    canvas.alpha_composite(Image.merge("RGBA", (Image.new("L", (W, H), 8),) * 3 + (m,)))


def loupe(canvas, screen_img, cam, sx, sy, t, t0, dur, pos, radius=250, zoom=2.6):
    """Magnifier: circle at canvas `pos` showing screen region around (sx,sy) zoomed,
    with an arc ring and a leader line to the real spot."""
    if not (t0 <= t < t0 + dur):
        return
    u = back_out(clamp((t - t0) / 0.45), 1.4)
    a = min(1, (t0 + dur - t) / 0.25)
    R = max(4, int(radius * u))
    src_r = radius / (zoom * 1.0)
    crop = screen_img.crop((int(sx - src_r), int(sy - src_r), int(sx + src_r), int(sy + src_r)))
    crop = crop.resize((2 * R, 2 * R), Image.LANCZOS).convert("RGBA")
    m = Image.new("L", (2 * R, 2 * R), 0)
    ImageDraw.Draw(m).ellipse([0, 0, 2 * R - 1, 2 * R - 1], fill=int(255 * a))
    ov = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    tx, ty = cam.screen_to_canvas(sx, sy)
    px, py = pos
    # leader line + anchor dot
    d.line([(tx, ty), (px, py)], fill=LILAC + (int(200 * a * u),), width=5)
    d.ellipse([tx - 12, ty - 12, tx + 12, ty + 12], fill=LILAC + (int(255 * a),))
    # shadow
    sh = Image.new("L", (W, H), 0)
    ImageDraw.Draw(sh).ellipse([px - R, py - R + 24, px + R, py + R + 24], fill=int(150 * a))
    sh = sh.filter(ImageFilter.GaussianBlur(26))
    canvas.alpha_composite(Image.merge("RGBA", (Image.new("L", (W, H), 0),) * 3 + (sh,)))
    canvas.alpha_composite(ov)
    canvas.paste(crop, (int(px - R), int(py - R)), m)
    ov2 = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d2 = ImageDraw.Draw(ov2)
    d2.ellipse([px - R, py - R, px + R, py + R], outline=(255, 255, 255, int(255 * a)), width=8)
    arc_ring(d2, px, py, R + 22, 10, (t - t0) * 60, BRAND, 255 * a)
    canvas.alpha_composite(ov2)


# ------------------------------------------------------------------ transitions
_polar = None


def polar():
    global _polar
    if _polar is None:
        yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
        ang = (np.degrees(np.arctan2(yy - H / 2, xx - W / 2)) + 90) % 360 / 360  # 0 at top, clockwise
        rad = np.sqrt((xx - W / 2) ** 2 + (yy - H / 2) ** 2)
        _polar = (ang, rad)
    return _polar


def arc_wipe(a_img, b_img, u):
    """Sweeps clockwise like the ClipEasy 'C'; leading edge is a violet band with arcs."""
    u = ease_io(u)
    ang, rad = polar()
    edge = 0.06
    k = np.clip((u * (1 + edge) - ang) / edge, 0, 1)            # 1 = show B
    A = np.asarray(a_img.convert("RGB"), np.float32)
    B = np.asarray(b_img.convert("RGB"), np.float32)
    out = A * (1 - k[..., None]) + B * k[..., None]
    band = np.clip(1 - np.abs(ang - (u * (1 + edge) - edge * 0.5)) / (edge * 0.5), 0, 1)
    band *= (u > 0.001) * (u < 0.999)
    ring = (np.sin(rad / 38.0) > 0.2).astype(np.float32) * 0.35 + 0.65
    col = np.array(BRAND, np.float32) * ring[..., None]
    out = out * (1 - band[..., None]) + col * band[..., None]
    return Image.fromarray(out.clip(0, 255).astype(np.uint8))


def iris(a_img, b_img, u, center=(540, 960)):
    """Circle opens from center revealing B (soft edge, lilac rim)."""
    u = ease_io(u)
    ang, rad = polar()
    cx, cy = center
    R = u * 1250
    k = np.clip((R - rad) / 18, 0, 1)
    A = np.asarray(a_img.convert("RGB"), np.float32)
    B = np.asarray(b_img.convert("RGB"), np.float32)
    out = A * (1 - k[..., None]) + B * k[..., None]
    rim = np.clip(1 - np.abs(rad - R) / 10, 0, 1) * (0 < u < 1)
    out = out * (1 - rim[..., None]) + np.array(LILAC, np.float32) * rim[..., None]
    return Image.fromarray(out.clip(0, 255).astype(np.uint8))


# ------------------------------------------------------------------ logo
_icon = None


def icon(size):
    global _icon
    if _icon is None:
        _icon = Image.open(os.environ.get("CLIPEASY_ICON", "icon1024.png")).convert("RGB")
    im = _icon.resize((size, size), Image.LANCZOS).convert("RGBA")
    m = Image.new("L", (size * 2, size * 2), 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, size * 2 - 1, size * 2 - 1], int(size * 0.45), fill=255)
    im.putalpha(m.resize((size, size), Image.LANCZOS))
    return im


def logo_reveal(canvas, t, t0, cx, cy, size=300, wordmark=True, sub=None):
    """Icon pops in through a clockwise arc mask, glows, wordmark slides out."""
    lt = t - t0
    if lt < 0:
        return
    u = clamp(lt / 0.55)
    sc = spring(lt, 1.6, 6.0) if lt < 1.2 else 1.0
    s = max(2, int(size * (0.55 + 0.45 * sc)))
    ic = icon(s)
    # clockwise reveal mask
    m = Image.new("L", (s, s), 0)
    ImageDraw.Draw(m).pieslice([-s * 0.3, -s * 0.3, s * 1.3, s * 1.3], -90, -90 + 360 * ease_out(u), fill=255)
    ic.putalpha(ImageChops.multiply(ic.getchannel("A"), m))
    # glow
    gl = Image.new("L", (W, H), 0)
    ImageDraw.Draw(gl).rounded_rectangle([cx - s / 2 - 30, cy - s / 2 - 30, cx + s / 2 + 30, cy + s / 2 + 30],
                                         int(s * 0.3), fill=int(170 * u))
    gl = gl.filter(ImageFilter.GaussianBlur(50))
    canvas.alpha_composite(Image.merge("RGBA", (Image.new("L", (W, H), BRAND[0]), Image.new("L", (W, H), BRAND[1]),
                                                Image.new("L", (W, H), BRAND[2]), gl)))
    canvas.alpha_composite(ic, (int(cx - s / 2), int(cy - s / 2)))
    if wordmark:
        wu = ease_expo((lt - 0.45) / 0.6)
        if wu > 0:
            f = font("InterDisplay-Bold.otf", 104)
            txt = "ClipEasy"
            tw = f.getlength(txt)
            img = Image.new("RGBA", (int(tw + 20), 140), (0, 0, 0, 0))
            ImageDraw.Draw(img).text((10, 6), txt, font=f, fill=WHITE)
            img.putalpha(img.getchannel("A").point(lambda v: int(v * wu)))
            canvas.alpha_composite(img, (int(cx - img.width / 2), int(cy + size / 2 + 40 + 30 * (1 - wu))))
    if sub:
        su = ease_expo((lt - 0.75) / 0.6)
        if su > 0:
            f = font("InterDisplay-Medium.otf", 44)
            tw = f.getlength(sub)
            img = Image.new("RGBA", (int(tw + 20), 70), (0, 0, 0, 0))
            ImageDraw.Draw(img).text((10, 4), sub, font=f, fill=LILAC)
            img.putalpha(img.getchannel("A").point(lambda v: int(v * su)))
            canvas.alpha_composite(img, (int(cx - img.width / 2), int(cy + size / 2 + 175 + 20 * (1 - su))))


def store_button(canvas, t, t0, cx, cy, label="Baixe na App Store"):
    lt = t - t0
    if lt < 0:
        return
    u = back_out(clamp(lt / 0.5), 1.3)
    f = font("InterDisplay-Bold.otf", 54)
    tw = f.getlength(label)
    w_, h_ = int(tw + 120), 128
    img = Image.new("RGBA", (w_, h_), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([0, 0, w_ - 1, h_ - 1], h_ // 2, fill=WHITE + (255,))
    d.text(((w_ - tw) / 2, h_ / 2 - 36), label, font=f, fill=NIGHT)
    # shine sweep
    sx = (lt - 0.6) % 2.2 / 1.0
    if 0 <= sx <= 1:
        sh = Image.new("L", (w_, h_), 0)
        x = lerp(-200, w_ + 200, sx)
        ImageDraw.Draw(sh).polygon([(x, 0), (x + 70, 0), (x - 30, h_), (x - 100, h_)], fill=120)
        sh = ImageChops.multiply(sh, img.getchannel("A"))
        img.alpha_composite(Image.merge("RGBA", (Image.new("L", (w_, h_), BRAND[0]), Image.new("L", (w_, h_), BRAND[1]),
                                                 Image.new("L", (w_, h_), BRAND[2]), sh)))
    s = max(0.05, u)
    img = img.resize((max(1, int(w_ * s)), max(1, int(h_ * s))), Image.BICUBIC)
    canvas.alpha_composite(img, (int(cx - img.width / 2), int(cy - img.height / 2)))


# ------------------------------------------------------------------ output
class Encoder:
    def __init__(self, path, preview=False):
        self.path = path
        self.p = subprocess.Popen(
            ["ffmpeg", "-y", "-v", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "%dx%d" % (W, H),
             "-r", str(FPS), "-i", "-", "-c:v", "libx264", "-preset", "veryfast" if preview else "slow",
             "-crf", "22" if preview else "15", "-pix_fmt", "yuv420p", "-movflags", "+faststart", path],
            stdin=subprocess.PIPE)

    def write(self, img):
        self.p.stdin.write(img.convert("RGB").tobytes())

    def close(self):
        self.p.stdin.close(); self.p.wait()


def mux(video, audio, out):
    subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", video, "-i", audio, "-map", "0:v", "-map", "1:a",
                    "-c:v", "copy", "-c:a", "aac", "-b:a", "256k", "-ar", "48000", "-shortest",
                    "-movflags", "+faststart", out], check=True)
