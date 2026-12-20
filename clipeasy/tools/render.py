#!/usr/bin/env python3
"""ClipEasy TikTok ad renderer.

Reads a timeline JSON (see project/timeline.json) and renders a 9:16 H.264 MP4.
Layers, bottom to top:
  1. background   - heavily blurred, darkened frames of the waterfall clip
  2. device       - own-design smartphone frame (not Apple artwork)
  3. screen       - the real screen recording, privacy masks applied BEFORE it
                    is placed in the device
  4. callouts     - tap rings / highlight outlines, at source coordinates
  5. text         - captions, labels, disclosure tag, CTA
Audio is built separately by audio.py and muxed at the end.

Usage: python3 render.py timeline.json out.mp4 [--preview] [--frames t1,t2,...]
"""
import json, math, os, subprocess, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

FPS = 30
W, H = 1080, 1920
FONT_DIR = "/usr/share/fonts/opentype/inter/"

# ---------------------------------------------------------------- palette
INK = (11, 20, 22)
MIST = (244, 247, 245)
ACCENT = (200, 245, 96)       # "spray lime": tap rings, labels
MOSS = (46, 74, 64)

# ---------------------------------------------------------------- device
SW, SH = 886, 1920            # screen = native iPhone screen-recording size
SR = 110                      # screen corner radius
BEZ, RIM = 30, 9
DW, DH = SW + 2 * (BEZ + RIM), SH + 2 * (BEZ + RIM)
SX0, SY0 = BEZ + RIM, BEZ + RIM


def ease(t, kind="inout"):
    t = max(0.0, min(1.0, t))
    if kind == "out":
        return 1 - (1 - t) ** 3
    if kind == "in":
        return t ** 3
    return 4 * t ** 3 if t < 0.5 else 1 - (-2 * t + 2) ** 3 / 2


def font(name, size):
    return ImageFont.truetype(FONT_DIR + name, size)


def build_device():
    """Returns (frame RGBA with transparent screen hole, screen mask L, shadow L)."""
    S = 2  # supersample for clean edges
    big = Image.new("RGBA", (DW * S, DH * S), (0, 0, 0, 0))
    d = ImageDraw.Draw(big)
    R_out = (SR + BEZ + RIM) * S
    # rim (satin graphite)
    d.rounded_rectangle([0, 0, DW * S - 1, DH * S - 1], R_out, fill=(78, 84, 86, 255))
    d.rounded_rectangle([3 * S, 3 * S, DW * S - 3 * S, DH * S - 3 * S], R_out - 3 * S,
                        fill=(120, 126, 128, 255))
    d.rounded_rectangle([RIM * S, RIM * S, (DW - RIM) * S, (DH - RIM) * S],
                        (SR + BEZ) * S, fill=(6, 7, 8, 255))
    # screen hole
    hole = Image.new("L", big.size, 0)
    ImageDraw.Draw(hole).rounded_rectangle(
        [SX0 * S, SY0 * S, (SX0 + SW) * S, (SY0 + SH) * S], SR * S, fill=255)
    a = np.array(big)
    a[..., 3] = np.where(np.array(hole) > 0, 255 - np.array(hole), a[..., 3])
    big = Image.fromarray(a)
    frame = big.resize((DW, DH), Image.LANCZOS)
    # side buttons drawn on a wider canvas so they stick out
    full = Image.new("RGBA", (DW + 16, DH), (0, 0, 0, 0))
    fd = ImageDraw.Draw(full)
    for (y0, y1) in [(330, 420), (470, 620), (650, 800)]:
        fd.rounded_rectangle([0, y0, 12, y1], 5, fill=(70, 76, 78, 255))
    fd.rounded_rectangle([DW + 4, 520, DW + 15, 740], 5, fill=(70, 76, 78, 255))
    full.alpha_composite(frame, (8, 0))
    mask = Image.new("L", (SW * S, SH * S), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, SW * S - 1, SH * S - 1], SR * S, fill=255)
    mask = mask.resize((SW, SH), Image.LANCZOS)
    # island (drawn over the screen, as on the real device)
    island = Image.new("RGBA", (DW + 16, DH), (0, 0, 0, 0))
    ImageDraw.Draw(island).rounded_rectangle(
        [8 + SX0 + SW // 2 - 125, SY0 + 34, 8 + SX0 + SW // 2 + 125, SY0 + 34 + 74], 37,
        fill=(0, 0, 0, 255))
    shadow = Image.new("L", (DW + 16 + 240, DH + 240), 0)
    ImageDraw.Draw(shadow).rounded_rectangle([128, 150, 128 + DW, 150 + DH], R_out // S,
                                             fill=150)
    shadow = shadow.filter(ImageFilter.GaussianBlur(48))
    return full, mask, island, shadow


DEVICE, SMASK, ISLAND, SHADOW = build_device()
DOX = 8  # x offset of device body inside DEVICE image


# ---------------------------------------------------------------- video io
class Reader:
    """Sequential frame reader for one segment of a source clip."""

    def __init__(self, path, t_in, dur, size, speed=1.0, mode="fit", crop=None):
        w, h = size
        vf = []
        if crop:  # x,y,w,h in source pixels
            vf.append("crop=%d:%d:%d:%d" % (crop[2], crop[3], crop[0], crop[1]))
        if speed != 1.0:
            vf.append("setpts=PTS/%f" % speed)
        vf.append("fps=%d" % FPS)
        if mode == "cover":
            vf.append("scale=%d:%d:force_original_aspect_ratio=increase:flags=lanczos" % (w, h))
            vf.append("crop=%d:%d" % (w, h))
        else:
            vf.append("scale=%d:%d:flags=lanczos" % (w, h))
        cmd = ["ffmpeg", "-v", "error", "-ss", "%.3f" % t_in, "-t", "%.3f" % (dur * speed + 0.2),
               "-i", path, "-vf", ",".join(vf), "-f", "rawvideo", "-pix_fmt", "rgb24", "-"]
        self.p = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
        self.size, self.n, self.last = (w, h), w * h * 3, None

    def next(self):
        buf = self.p.stdout.read(self.n)
        if len(buf) == self.n:
            self.last = Image.frombuffer("RGB", self.size, buf, "raw", "RGB", 0, 1)
        if self.last is None:
            self.last = Image.new("RGB", self.size, INK)
        return self.last

    def close(self):
        self.p.stdout.close()
        self.p.kill()


# ---------------------------------------------------------------- geometry
def affine_for(cam):
    """cam = (scale, px, py, qx, qy): device point (px,py) lands on canvas (qx,qy)."""
    s, px, py, qx, qy = cam
    return (1 / s, 0, px - qx / s, 0, 1 / s, py - qy / s)


def lerp(a, b, t):
    return a + (b - a) * t


def cam_at(keys, t):
    """keys: list of [time, scale, px, py, qx, qy, ease]."""
    if t <= keys[0][0]:
        return tuple(keys[0][1:6])
    for k0, k1 in zip(keys, keys[1:]):
        if k0[0] <= t <= k1[0]:
            u = ease((t - k0[0]) / max(1e-6, k1[0] - k0[0]), k1[6] if len(k1) > 6 else "inout")
            return tuple(lerp(a, b, u) for a, b in zip(k0[1:6], k1[1:6]))
    return tuple(keys[-1][1:6])


# named camera presets (device coordinates are DEVICE image coords)
DCX, DCY = DOX + DW / 2, DH / 2


def preset(name):
    if isinstance(name, dict) and "fill_rect" in name:
        # scale so that a SCREEN-space rect (e.g. the in-app video preview) fills the canvas
        x, y, w, h = name["fill_rect"]
        s = max(W / w, H / h)
        return [s, DOX + SX0 + x + w / 2, SY0 + y + h / 2, W / 2, H / 2]
    if name == "phone":      # whole device, centred, clear of TikTok UI
        return [0.60, DCX, DCY, 520, 975]
    if name == "phone_low":
        return [0.60, DCX, DCY, 520, 1010]
    if name == "fill":       # screen fills the canvas (for match cut)
        s = max(W / SW, H / SH)
        return [s, DOX + SX0 + SW / 2, SY0 + SH / 2, W / 2, H / 2]
    raise KeyError(name)


def screen_to_canvas(cam, x, y):
    s, px, py, qx, qy = cam
    dx, dy = DOX + SX0 + x, SY0 + y
    return qx + (dx - px) * s, qy + (dy - py) * s


# ---------------------------------------------------------------- text
_txt_cache = {}


def text_block(lines, size=64, weight="InterDisplay-Bold.otf", fg=MIST, pill=None,
               pad=(34, 22), align="center", line_gap=8, maxw=900):
    key = (json.dumps(lines), size, weight, fg, pill)
    if key in _txt_cache:
        return _txt_cache[key]
    f = font(weight, size)
    spans = [l if isinstance(l, list) else [[l, fg]] for l in lines]
    widths = [sum(f.getlength(t) for t, _ in sp) for sp in spans]
    asc, desc = f.getmetrics()
    lh = asc + desc + line_gap
    bw = int(max(widths) + pad[0] * 2)
    bh = int(lh * len(spans) - line_gap + pad[1] * 2)
    img = Image.new("RGBA", (bw, bh), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if pill:
        d.rounded_rectangle([0, 0, bw - 1, bh - 1], min(36, bh // 2), fill=pill)
    y = pad[1]
    for sp, wdt in zip(spans, widths):
        x = pad[0] + ((bw - 2 * pad[0] - wdt) / 2 if align == "center" else 0)
        for t, c in sp:
            d.text((x, y), t, font=f, fill=tuple(c))
            x += f.getlength(t)
        y += lh
    _txt_cache[key] = img
    return img


def paste_text(canvas, ov, t):
    t0, t1 = ov["t"], ov["t"] + ov["d"]
    if not (t0 <= t < t1):
        return
    img = text_block(ov["lines"], ov.get("size", 64), ov.get("font", "InterDisplay-Bold.otf"),
                     tuple(ov.get("fg", MIST)), tuple(ov["pill"]) if ov.get("pill") else None)
    fin, fout = 0.22, 0.18
    a = min(1, (t - t0) / fin, (t1 - t) / fout) if ov.get("fade", True) else 1
    a = max(0, a)
    dy = (1 - ease(min(1, (t - t0) / 0.3), "out")) * 26 if ov.get("rise", True) else 0
    x = int(ov.get("x", W / 2) - img.width / 2)
    y = int(ov["y"] + dy)
    if a < 1:
        img = img.copy()
        img.putalpha(img.getchannel("A").point(lambda v: int(v * a)))
    canvas.alpha_composite(img, (x, y))


# ---------------------------------------------------------------- callouts
def draw_callouts(canvas, seg, local_t, cam):
    d = ImageDraw.Draw(canvas)
    for c in seg.get("callouts", []):
        cx, cy = screen_to_canvas(cam, c["x"], c["y"])
        s = cam[0]
        if c["kind"] == "outline":   # highlight a real button before it is tapped
            t0, t1 = c["t"], c["t"] + c.get("d", 0.8)
            if not (t0 <= local_t < t1):
                continue
            a = min(1, (local_t - t0) / 0.15, (t1 - local_t) / 0.15)
            w2, h2 = c["w"] * s / 2 + 10, c["h"] * s / 2 + 10
            ov = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
            ImageDraw.Draw(ov).rounded_rectangle(
                [cx - w2, cy - h2, cx + w2, cy + h2], c.get("r", 22) * s + 8,
                outline=ACCENT + (int(255 * a),), width=7)
            canvas.alpha_composite(ov)
        elif c["kind"] == "tap":     # ring at the moment the real tap happens
            t0 = c["t"]
            u = (local_t - t0) / 0.55
            if not (-0.18 <= u * 0.55 <= 0.55):
                continue
            ov = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
            od = ImageDraw.Draw(ov)
            if u < 0:   # finger "arriving": small solid dot
                r = 22
                od.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(255, 255, 255, 150))
            else:
                r = 24 + 70 * ease(u, "out")
                al = int(255 * (1 - u))
                od.ellipse([cx - r, cy - r, cx + r, cy + r], outline=ACCENT + (al,), width=8)
                r2 = 22 * (1 - 0.4 * u)
                od.ellipse([cx - r2, cy - r2, cx + r2, cy + r2],
                           fill=(255, 255, 255, int(170 * (1 - u))))
            canvas.alpha_composite(ov)
        elif c["kind"] == "label":   # short label pinned next to a UI element
            t0, t1 = c["t"], c["t"] + c.get("d", 1.2)
            if not (t0 <= local_t < t1):
                continue
            paste_text(canvas, {"t": t0, "d": t1 - t0, "lines": [c["text"]], "size": 40,
                                "fg": INK, "pill": ACCENT + (255,), "x": cx + c.get("dx", 0),
                                "y": cy + c.get("dy", -90)}, local_t)


# ---------------------------------------------------------------- privacy
def apply_masks(frame, masks, local_t):
    """Opaque masks in SCREEN coordinates (886x1920), applied before the device."""
    if not masks:
        return frame
    frame = frame.copy()
    d = ImageDraw.Draw(frame)
    for m in masks:
        if m.get("t0", -1e9) <= local_t < m.get("t1", 1e9):
            x, y, w, h = m["rect"]
            if m.get("fill") == "sample":   # colour sampled just outside the box
                sx = min(SW - 1, max(0, x + w // 2))
                sy = min(SH - 1, y + h + 4) if y + h + 4 < SH else max(0, y - 4)
                col = frame.getpixel((sx, sy))
            else:
                col = tuple(m.get("fill", INK))
            d.rounded_rectangle([x, y, x + w, y + h], m.get("r", 0), fill=col)
    return frame


# ---------------------------------------------------------------- background
class Background:
    def __init__(self, spec, total):
        self.spec, self.reader = spec, None
        if spec and spec.get("src") and os.path.exists(spec["src"]):
            self.reader = Reader(spec["src"], spec.get("in", 0), total, (216, 384),
                                 speed=spec.get("speed", 0.5), mode="cover")
        g = np.linspace(0, 1, H)[:, None]
        base = (np.array(INK)[None, None, :] * (1 - g[..., None]) +
                np.array(MOSS)[None, None, :] * g[..., None] * 0.6)
        self.grad = Image.fromarray(np.repeat(base, W, axis=1).astype(np.uint8))

    def frame(self):
        if not self.reader:
            return self.grad.copy()
        f = self.reader.next().filter(ImageFilter.GaussianBlur(9)).resize((W, H), Image.BILINEAR)
        arr = np.asarray(f).astype(np.float32) * 0.42 + np.array(INK, np.float32) * 0.35
        return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8))


# ---------------------------------------------------------------- compositing
def composite_device(canvas, screen_img, cam, persp=None, screen_alpha=1.0):
    layer = Image.new("RGBA", (DEVICE.width, DEVICE.height), (0, 0, 0, 0))
    scr = screen_img.convert("RGBA")
    layer.paste(scr, (DOX + SX0, SY0), SMASK)
    layer.alpha_composite(DEVICE)
    layer.alpha_composite(ISLAND)
    # shadow
    sh = Image.new("RGBA", SHADOW.size, (0, 0, 0, 0))
    sh.putalpha(SHADOW)
    s, px, py, qx, qy = cam
    shcam = (s, px + 120, py + 120 - 0, qx, qy + 26 * s)
    canvas.alpha_composite(sh.transform((W, H), Image.AFFINE, affine_for(shcam), Image.BILINEAR))
    if persp is not None:
        out = layer.transform((W, H), Image.PERSPECTIVE, persp, Image.BICUBIC)
    else:
        out = layer.transform((W, H), Image.AFFINE, affine_for(cam), Image.BICUBIC)
    canvas.alpha_composite(out)


def persp_coeffs(dst, src):
    """Coefficients mapping output (dst quad) -> input (src quad) for PIL PERSPECTIVE."""
    A, B = [], []
    for (x, y), (u, v) in zip(dst, src):
        A.append([x, y, 1, 0, 0, 0, -u * x, -u * y]); B.append(u)
        A.append([0, 0, 0, x, y, 1, -v * x, -v * y]); B.append(v)
    return np.linalg.solve(np.array(A, float), np.array(B, float)).tolist()


def entrance_persp(cam, u):
    """Device swings in from a slight Y-rotation and settles frontal (u: 0->1)."""
    s, px, py, qx, qy = cam
    w, h = DEVICE.width, DEVICE.height
    corners = [(0, 0), (w, 0), (w, h), (0, h)]
    ang = (1 - ease(u, "out")) * 0.42         # radians of yaw
    lift = (1 - ease(u, "out")) * 220
    out = []
    for (x, y) in corners:
        X = (x - px) * s
        Y = (y - py) * s
        z = X * math.sin(ang)
        f = 1600 / (1600 + z)
        out.append((qx + X * math.cos(ang) * f, qy + lift + Y * f))
    return persp_coeffs(out, corners)


def render(tl, out_path, only_times=None, preview=False):
    segs = tl["segments"]
    total = sum(s["d"] for s in segs)
    bg = Background(tl.get("background"), total)
    overlays = tl.get("text", [])
    tmp = out_path + ".video.mp4"
    enc = None
    if only_times is None:
        enc = subprocess.Popen(
            ["ffmpeg", "-y", "-v", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s",
             "%dx%d" % (W, H), "-r", str(FPS), "-i", "-", "-c:v", "libx264", "-preset",
             "veryfast" if preview else "slow", "-crf", "23" if preview else "16",
             "-pix_fmt", "yuv420p", "-movflags", "+faststart", tmp], stdin=subprocess.PIPE)
    want = set(round(t * FPS) for t in (only_times or []))
    gframe, t_start = 0, 0.0
    for si, seg in enumerate(segs):
        n = int(round(seg["d"] * FPS))
        mode = seg.get("mode", "device")
        rd = None
        if seg.get("src"):
            size = (W, H) if mode == "full" else (SW, SH)
            rd = Reader(seg["src"], seg.get("in", 0), seg["d"], size, seg.get("speed", 1.0),
                        "cover" if mode == "full" else "fit", seg.get("crop"))
        for i in range(n):
            lt = i / FPS
            T = t_start + lt
            bgf = bg.frame()
            if only_times is not None and gframe not in want:
                if rd: rd.next()
                gframe += 1
                continue
            canvas = bgf.convert("RGBA")
            src = rd.next() if rd else Image.new("RGB", (SW, SH), INK)
            if mode == "full":
                src = apply_masks(src, seg.get("masks"), lt)
                canvas.paste(src.convert("RGBA"), (0, 0))
                if seg.get("dim"):
                    canvas.alpha_composite(Image.new("RGBA", (W, H), (0, 0, 0, int(seg["dim"]))))
            else:
                src = apply_masks(src, seg.get("masks"), lt)
                keys = seg.get("cam") or [[0] + preset(seg.get("preset", "phone"))]
                keys = [[k[0]] + (preset(k[1]) if isinstance(k[1], (str, dict)) else k[1:6]) +
                        ([k[-1]] if isinstance(k[-1], str) and len(k) > 2 else [])
                        for k in keys]
                cam = cam_at(keys, lt)
                persp = None
                if seg.get("entrance") and lt < seg["entrance"]:
                    persp = entrance_persp(cam, lt / seg["entrance"])
                composite_device(canvas, src, cam, persp)
                if persp is None:
                    draw_callouts(canvas, seg, lt, cam)
                # cross-dissolve to full-screen footage at end of a match-cut segment
                if seg.get("fill_to") and lt > seg["d"] - seg["fill_to"]["d"]:
                    u = (lt - (seg["d"] - seg["fill_to"]["d"])) / seg["fill_to"]["d"]
                    fr = seg["_fill_reader"].next() if "_fill_reader" in seg else None
                    if fr is not None:
                        f2 = fr.convert("RGBA")
                        f2.putalpha(int(255 * ease(u)))
                        canvas.alpha_composite(f2)
            for ov in overlays:
                paste_text(canvas, ov, T)
            if seg.get("fade_in") and lt < seg["fade_in"]:
                k = 1 - lt / seg["fade_in"]
                canvas.alpha_composite(Image.new("RGBA", (W, H), INK + (int(255 * k),)))
            frame = canvas.convert("RGB")
            if only_times is not None:
                frame.save(os.path.join(out_path, "f_%06.2fs.png" % (gframe / FPS)))
            else:
                enc.stdin.write(frame.tobytes())
            gframe += 1
        if rd: rd.close()
        t_start += seg["d"]
    if enc:
        enc.stdin.close(); enc.wait()
        audio = tl.get("audio_mix")
        if audio and os.path.exists(audio):
            subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", tmp, "-i", audio, "-map", "0:v",
                            "-map", "1:a", "-c:v", "copy", "-c:a", "aac", "-b:a", "256k",
                            "-ar", "48000", "-shortest", "-movflags", "+faststart", out_path],
                           check=True)
            os.remove(tmp)
        else:
            os.replace(tmp, out_path)
    return total


def prepare_fill_readers(tl):
    for seg in tl["segments"]:
        f = seg.get("fill_to")
        if f:
            seg["_fill_reader"] = Reader(f["src"], f.get("in", 0), f["d"], (W, H), 1.0, "cover")


if __name__ == "__main__":
    tl = json.load(open(sys.argv[1]))
    base = os.path.dirname(os.path.abspath(sys.argv[1]))
    out = sys.argv[2]
    frames = None
    if "--frames" in sys.argv:
        frames = [float(x) for x in sys.argv[sys.argv.index("--frames") + 1].split(",")]
        os.makedirs(out, exist_ok=True)
    prepare_fill_readers(tl)
    total = render(tl, out, frames, "--preview" in sys.argv)
    print("rendered %.2fs" % total)
