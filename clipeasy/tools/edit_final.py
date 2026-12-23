#!/usr/bin/env python3
"""ClipEasy TikTok ad - final edit ('Corte em arcos').

Sources (passed by env or defaults):
  REC_A  ScreenRecording 23-18-05 (588x1280)  import flow
  REC_B  ScreenRecording 23-19-52 (588x1280)  cut, export, extra panels
  FALL   Cachoeira-4K-vertical (720x1280)     the clip that was edited
All source timecodes below were verified frame by frame (see ROTEIRO.md).
Excluded on purpose: Photos picker/gallery, permission dialogs, Instagram,
share sheet contacts, App Library, Photos library, Account screen.

Usage: python3 edit_final.py OUT_DIR [--preview] [--frames t1,t2,...] [--tag V1]
"""
import os, sys, json, subprocess
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import motion as M
from PIL import Image, ImageDraw

REC_A = os.environ["REC_A"]; REC_B = os.environ["REC_B"]; FALL = os.environ["FALL"]
OUT = sys.argv[1]; os.makedirs(OUT, exist_ok=True)
PREVIEW = "--preview" in sys.argv
TAG = sys.argv[sys.argv.index("--tag") + 1] if "--tag" in sys.argv else "V1"
FRAMES = None
if "--frames" in sys.argv:
    FRAMES = sorted(set(round(float(x) * M.FPS) for x in sys.argv[sys.argv.index("--frames") + 1].split(",")))

K = M.SW / 588.0                      # source px -> screen px (cover scale)
YOFF = (1280 * K - M.SH) / 2


def P(x, y):
    return x * K, y * K - YOFF


def R(x, y, w, h):
    return (x * K, y * K - YOFF, w * K, h * K)


SRC = lambda path, t_in, dur, speed=1.0: (lambda: M.Source(path, t_in, dur, (M.SW, M.SH), speed))
FULL = lambda path, t_in, dur, speed=1.0: (lambda: M.Source(path, t_in, dur, (M.W, M.H), speed))

# ------------------------------------------------------------------ helpers
def label(c, t, t0, dur, x, y, text, size=40, bg=M.BRAND, fg=M.WHITE):
    if not (t0 <= t < t0 + dur):
        return
    lt = t - t0
    s = M.back_out(M.clamp(lt / 0.35), 2.0)
    a = min(1.0, (t0 + dur - t) / 0.2)
    M.tag(c, x, y, text, size=size, bg=bg, fg=fg, a=a, scale=max(0.05, s))


def moving(cam, prev):
    return abs(cam.s - prev.s) > 0.003 or abs(cam.qx - prev.qx) > 5 or abs(cam.qy - prev.qy) > 5 \
        or abs(cam.px - prev.px) > 5 or abs(cam.py - prev.py) > 5


def device_shot(c, t, screen, keys, env_center=(540, 960), glare=None, yaw=0.0, env_kw=None):
    cam = M.cam_path(keys, t)
    prev = M.cam_path(keys, max(0.0, t - 1.0 / M.FPS))
    layer = M.device_layer(screen, glare=glare)
    M.place_device(c, layer, cam, yaw=yaw, blur_from=prev if moving(cam, prev) else None)
    return cam


WIDE = M.cam_wide(qy=1050, s=0.55)


def focus(x, y, s=1.15, qy=1000, qx=540):
    sx, sy = P(x, y)
    return M.cam_focus(sx, sy, s=s, qx=qx, qy=qy)


# ------------------------------------------------------------------ scenes
class Scene:
    def __init__(self, t0, t1, fn, sources=None):
        self.t0, self.t1, self.fn, self.src_fns, self.src = t0, t1, fn, sources or {}, {}

    def get(self, name):
        if name not in self.src:
            self.src[name] = self.src_fns[name]()
        return self.src[name]

    def render(self, T):
        return self.fn(self, T - self.t0)

    def close(self):
        for s in self.src.values():
            s.close()


def bg(t, **kw):
    return M.environment(t, **kw).convert("RGBA")


# 0 - HOOK: the exported waterfall, full screen ---------------------------------
def s_hook(S, t):
    fr = S.get("fall").frame(t * 1.0)
    z = 1.14 - 0.14 * M.ease_expo(t / 0.9) + 0.04 * M.ease_io(t / 3.0)
    w, h = int(M.W / z), int(M.H / z)
    fr = fr.crop(((M.W - w) // 2, (M.H - h) // 2, (M.W - w) // 2 + w, (M.H - h) // 2 + h)).resize((M.W, M.H), Image.BICUBIC)
    c = fr.convert("RGBA")
    M.top_scrim(c, 0.9, h=640)
    M.headline(c, ["Editei essa cachoeira", "[no iPhone]"], t, -0.6, 3.6, y=200, size=92, exit_=False)
    return c


# 1 - REVEAL: pull back from full screen into ClipEasy's preview -----------------
PREV_RECT = R(100, 168, 390, 694)


def s_reveal(S, t):
    c = bg(t)
    scr = S.get("b").frame(0)
    keys = [(0.0, M.cam_fill_rect(*PREV_RECT), None), (0.3, M.cam_fill_rect(*PREV_RECT), None),
            (1.3, WIDE, M.ease_expo), (2.4, WIDE, None)]
    device_shot(c, t, scr, keys, glare=M.clamp((t - 0.6) / 1.2) if t < 1.9 else None)
    M.headline(c, ["Olha como foi:"], t, 0.75, 1.6, y=230, size=84)
    label(c, t, 1.0, 1.4, 540, 1690, "dentro do ClipEasy", size=36, bg=(255, 255, 255), fg=M.NIGHT)
    return c


# 2 - IMPORT ---------------------------------------------------------------------------
def s_import(S, t):
    c = bg(t + 3)
    # sub-shots: home (A 5.60-7.45) | importing (A 10.0-10.8) | preview + tap (A 34.2-37.0)
    if t < 1.85:
        lt = t
        scr = S.get("home").frame(min(max(0.0, lt - 0.6), 0.7))
        keys = [(0.0, WIDE, None), (0.6, focus(148, 326, s=1.05, qy=900), M.ease_io), (1.85, focus(148, 326, s=1.05, qy=900), None)]
        cam = device_shot(c, lt, scr, keys)
        M.dim_except(c, cam, R(60, 300, 176, 52), M.clamp((lt - 0.6) / 0.25))
        M.outline_box(c, cam, R(60, 300, 176, 52), lt, 0.65, 0.8, radius=26)
        bx, by = cam.screen_to_canvas(*P(148, 326))
        M.tap_burst(c, bx, by, (lt - 1.45) / 0.55, 1.2)
        label(c, lt, 0.75, 1.1, bx, by - 130, "Escolhe o vídeo")
    elif t < 2.65:
        lt = t - 1.85
        scr = S.get("importing").frame(lt)
        cam = device_shot(c, lt, scr, [(0.0, M.cam_wide(qy=1050, s=0.6), None), (0.8, WIDE, M.ease_out)])
        label(c, lt, 0.1, 0.7, 540, 1690, "importando…", size=36, bg=(255, 255, 255), fg=M.NIGHT)
    else:
        lt = t - 2.65
        scr = S.get("preview").frame(min(lt, 1.88))
        btn = R(24, 1032, 540, 80)
        keys = [(0.0, WIDE, None), (0.8, focus(294, 1000, s=0.9, qy=1000), M.ease_io), (2.8, focus(294, 1000, s=0.9, qy=1000), None)]
        cam = device_shot(c, lt, scr, keys)
        M.outline_box(c, cam, btn, lt, 1.0, 0.85, radius=40)
        bx, by = cam.screen_to_canvas(*P(294, 1072))
        M.tap_burst(c, bx, by, (lt - 1.87) / 0.55, 1.2)
        label(c, lt, 1.05, 0.9, bx, by - 140, "Abre no editor")
    M.top_scrim(c, 0.8)
    M.glass_chip(c, t, 0.15, 5.4, 60, 230, "Importa o vídeo", num=1, size=44)
    return c


# 3 - CUT ------------------------------------------------------------------------------
SEG = R(137, 1030, 133, 90); TRASH = (242, 1175); HEADER = (279, 126)


def s_cut(S, t):
    c = bg(t + 7)
    # freeze B 5.90 (1.0 s) -> play B 5.90-7.90 at 0.8x (2.5 s) -> hold
    if t < 1.0:
        scr = S.get("cut").frame(0)
    else:
        scr = S.get("cut").frame((t - 1.0))
    tl_focus = focus(215, 1090, s=1.2, qy=1020)
    hd_focus = focus(279, 300, s=1.1, qy=900)
    keys = [(0.0, WIDE, None), (0.9, tl_focus, M.ease_io), (3.55, tl_focus, None), (4.25, hd_focus, M.ease_io),
            (5.4, hd_focus, None)]
    cam = device_shot(c, t, scr, keys)
    # beats (source taps: select 6.15 -> t=1.31 ; delete 6.93 -> t=2.29)
    M.outline_box(c, cam, SEG, t, 0.75, 0.55, radius=12)
    sx, sy = cam.screen_to_canvas(*P(203, 1075))
    M.tap_burst(c, sx, sy, (t - 1.31) / 0.55, 1.1)
    label(c, t, 0.85, 0.8, sx, sy - 150, "Seleciona o trecho")
    M.outline_box(c, cam, R(218, 1150, 48, 52), t, 1.6, 0.68, radius=14)
    tx, ty = cam.screen_to_canvas(*P(*TRASH))
    M.tap_burst(c, tx, ty, (t - 2.29) / 0.55, 1.1)
    label(c, t, 1.7, 0.75, tx, ty - 150, "Apaga")
    if t > 3.9:
        hx, hy = P(*HEADER)
        M.loupe(c, scr, cam, hx, hy, t, 4.15, 1.3, pos=(540, 560), radius=200, zoom=1.6)
        label(c, t, 4.45, 1.0, 540, 820, "11 s  →  9 s", size=48, bg=(255, 255, 255), fg=M.NIGHT)
    M.top_scrim(c, 0.8)
    M.glass_chip(c, t, 0.15, 5.4, 60, 230, "Corta o trecho", num=2, size=44)
    return c


# 4 - EXPORT -----------------------------------------------------------------------------
def pct_at(src_t):          # real on-screen progress: 11% @48 ... 100% @~63.4
    return M.clamp((src_t - 46.3) / (63.4 - 46.3))


THUMB = R(30, 785, 80, 115)


def s_export(S, t):
    c = bg(t + 12)
    if t < 1.3:                                   # B 31.40-32.70 : tap Export, sheet rises
        lt = t
        scr = S.get("exA").frame(lt)
        f = focus(470, 300, s=1.0, qy=820)
        keys = [(0.0, WIDE, None), (0.45, f, M.ease_io), (1.3, f, None)]
        cam = device_shot(c, lt, scr, keys)
        ex, ey = cam.screen_to_canvas(*P(527, 126))
        M.outline_box(c, cam, R(494, 112, 66, 30), lt, 0.0, 0.17, radius=10)
        M.tap_burst(c, ex, ey, (lt - 0.17) / 0.55, 1.1)
        label(c, lt, 0.0, 0.8, ex - 60, ey + 120, "Export")
    elif t < 4.53:                                # B 44.20-46.14 at 0.6x : settings 4K, save
        lt = t - 1.3
        scr = S.get("exB").frame(lt)
        f1 = focus(300, 600, s=0.95, qy=980)
        f2 = focus(294, 1050, s=0.95, qy=980)
        keys = [(0.0, f1, None), (2.2, f1, None), (2.7, f2, M.ease_io), (3.3, f2, None)]
        cam = device_shot(c, lt, scr, keys)
        rx, ry = P(504, 532)
        M.loupe(c, scr, cam, rx - 60, ry, lt, 0.25, 1.95, pos=(540, 540), radius=180, zoom=1.7)
        label(c, lt, 0.5, 1.6, 540, 790, "Resolução 4K", size=46, bg=(255, 255, 255), fg=M.NIGHT)
        M.outline_box(c, cam, R(30, 1068, 528, 80), lt, 2.65, 0.6, radius=40)
        bx, by = cam.screen_to_canvas(*P(294, 1108))
        M.tap_burst(c, bx, by, (lt - 3.23) / 0.55, 1.2)
        label(c, lt, 2.75, 0.5, bx, by - 130, "Salva no iPhone")
    elif t < 7.2:                                 # B 47.70-63.70 at 6x : exporting %
        lt = t - 4.53
        src_t = 47.7 + lt * 6.0
        scr = S.get("exC").frame(lt)
        keys = [(0.0, M.cam_wide(qy=1030, s=0.6), None), (2.67, M.cam_wide(qy=1010, s=0.64), M.ease_io)]
        cam = device_shot(c, lt, scr, keys)
        # arc ring around the device, filling with the REAL on-screen percentage
        ov = Image.new("RGBA", (M.W, M.H), (0, 0, 0, 0))
        d = ImageDraw.Draw(ov)
        cx, cy = 540, 1010
        r = 470
        d.arc([cx - r, cy - r, cx + r, cy + r], 0, 360, fill=(255, 255, 255, 40), width=14)
        d.arc([cx - r, cy - r, cx + r, cy + r], -90, -90 + 360 * pct_at(src_t), fill=M.LILAC + (255,), width=14)
        c.alpha_composite(ov)
        label(c, lt, 0.1, 2.6, 540, 400, "acelerado 6x", size=30, bg=(0, 0, 0), fg=M.WHITE)
    else:                                         # B 65.10-67.70 : cut ready -> dive into thumbnail
        lt = t - 7.2
        scr = S.get("exD").frame(lt)
        f = focus(294, 845, s=1.0, qy=960)
        keys = [(0.0, M.cam_wide(qy=1010, s=0.64), None), (0.5, f, M.ease_io), (1.75, f, None),
                (2.6, focus(294, 845, s=1.25, qy=960), M.ease_in)]
        cam = device_shot(c, lt, scr, keys)
        M.outline_box(c, cam, R(30, 785, 528, 115), lt, 0.55, 1.1, radius=18)
        label(c, lt, 0.65, 1.0, 540, 700, "Salvo na galeria", size=46, bg=(255, 255, 255), fg=M.NIGHT)
    M.top_scrim(c, 0.8 if t < 9.0 else 0.0)
    M.glass_chip(c, t, 0.15, 9.0, 60, 230, "Exporta em 4K", num=3, size=44)
    return c


# 5 - RESULT -----------------------------------------------------------------------------
def s_result(S, t):
    fr = S.get("fall").frame(t)
    z = 1.08 - 0.08 * M.ease_out(t / 4.5)
    w, h = int(M.W / z), int(M.H / z)
    fr = fr.crop(((M.W - w) // 2, (M.H - h) // 2, (M.W - w) // 2 + w, (M.H - h) // 2 + h)).resize((M.W, M.H), Image.BICUBIC)
    c = fr.convert("RGBA")
    M.top_scrim(c, 0.9, h=640)
    M.headline(c, ["Pronto: cortado", "e salvo em [4K]"], t, 0.35, 4.2, y=200, size=88)
    label(c, t, 1.4, 2.9, 540, 1380, "resultado exportado", size=34, bg=(0, 0, 0), fg=M.WHITE)
    return c


# 6 - EXTRAS (real panels only) -------------------------------------------------------
def s_extras(S, t):
    c = bg(t + 30, arcs=1.2)
    items = [("text", 0.0, "Texto animado", (294, 1090), (144 * 2, 1090)),
             ("caps", 2.2, "7 estilos de legenda", (294, 1040), None),
             ("tele", 4.4, "Teleprompter", (294, 500), None)]
    idx = 0 if t < 2.2 else (1 if t < 4.4 else 2)
    name, t0, title, fpt, _ = items[idx]
    lt = t - t0
    scr = S.get(name).frame(min(lt, {"text": 2.2, "caps": 2.0, "tele": 1.6}[name]))
    s_in = M.ease_expo(lt / 0.45)
    cam_a = M.cam_wide(qy=1180, s=0.5, rot=-6 if idx % 2 == 0 else 6)
    cam_b = focus(*fpt, s=0.8, qy=1180 if name == "tele" else 1330)
    cam = cam_a.mix(cam_b, s_in)
    prev_cam = cam_a.mix(cam_b, M.ease_expo(max(0, lt - 1 / M.FPS) / 0.45))
    M.place_device(c, M.device_layer(scr), cam, blur_from=prev_cam if lt < 0.45 else None)
    M.top_scrim(c, 1.0, h=600)
    M.headline(c, ["E ainda tem:"], t, 0.05, 6.6, y=196, size=72, exit_=False)
    M.glass_chip(c, lt, 0.15, 2.0, 540, 310, title, size=46, anchor="center")
    return c


# 7 - CTA -----------------------------------------------------------------------------------
def s_cta(S, t):
    c = bg(t + 40, center=(540, 820), glow=1.35, arcs=1.5)
    M.logo_reveal(c, t, 0.25, 540, 760, size=310, sub="AI Video Editor")
    M.store_button(c, t, 1.25, 540, 1250)
    return c


A, B = REC_A, REC_B
SCENES = [
    Scene(0.00, 2.65, s_hook, {"fall": FULL(FALL, 2.0, 2.8)}),
    Scene(2.35, 4.75, s_reveal, {"b": SRC(B, 7.6, 0.2)}),
    Scene(4.60, 10.10, s_import, {"home": SRC(A, 6.30, 0.8), "importing": SRC(A, 10.0, 0.85),
                                   "preview": SRC(A, 34.2, 2.9)}),
    Scene(9.90, 15.40, s_cut, {"cut": SRC(B, 5.9, 2.6, 0.8)}),
    Scene(15.20, 25.10, s_export, {"exA": SRC(B, 31.4, 1.35), "exB": SRC(B, 44.2, 1.94 / 0.6 + 0.1, 0.6),
                                    "exC": SRC(B, 47.7, 2.7, 6.0), "exD": SRC(B, 65.1, 2.6)}),
    Scene(24.75, 29.90, s_result, {"fall": FULL(FALL, 2.0, 5.2)}),
    Scene(29.70, 36.40, s_extras, {"text": SRC(B, 157.95, 2.3), "caps": SRC(B, 170.3, 2.1),
                                    "tele": SRC(B, 93.3, 1.7)}),
    Scene(36.20, 41.50, s_cta, {}),
]
TOTAL = 41.5
# transitions in the overlaps: kind per pair
TRANS = {(0, 1): "fade", (1, 2): "arc_ccw", (2, 3): "arc", (3, 4): "arc", (4, 5): "iris", (5, 6): "iris",
         (6, 7): "arc"}


def frame_at(T):
    act = [i for i, s in enumerate(SCENES) if s.t0 <= T < s.t1]
    if len(act) == 1:
        return SCENES[act[0]].render(T).convert("RGB")
    i, j = act[0], act[-1]
    a = SCENES[i].render(T).convert("RGB")
    b = SCENES[j].render(T).convert("RGB")
    u = (T - SCENES[j].t0) / (SCENES[i].t1 - SCENES[j].t0)
    kind = TRANS.get((i, j), "fade")
    if kind == "arc":
        return M.arc_wipe(a, b, u)
    if kind == "arc_ccw":
        return M.arc_wipe(a.transpose(Image.FLIP_LEFT_RIGHT), b.transpose(Image.FLIP_LEFT_RIGHT), u).transpose(Image.FLIP_LEFT_RIGHT)
    if kind == "iris":
        return M.iris(a, b, u)
    return Image.blend(a, b, M.ease_io(u))


def main():
    n = int(round(TOTAL * M.FPS))
    enc = None if FRAMES else M.Encoder(os.path.join(OUT, "video_%s.mp4" % TAG), preview=PREVIEW)
    for gi in range(n):
        T = gi / M.FPS
        if FRAMES and gi not in FRAMES:
            # keep sequential readers in sync only for active scenes that need it (cheap skip)
            continue
        img = frame_at(T).convert("RGBA")
        M.tag(img, 112, 150, "Publi", size=28, bg=(255, 255, 255), fg=M.NIGHT, a=0.92)
        out = M.add_grain(img.convert("RGB"), gi, 0.03)
        if FRAMES:
            out.save(os.path.join(OUT, "%s_%05.2fs.png" % (TAG, T)))
        else:
            enc.write(out)
        for s in SCENES:
            if s.src and T >= s.t1:
                s.close(); s.src = {}
    if enc:
        enc.close()


if __name__ == "__main__":
    main()
