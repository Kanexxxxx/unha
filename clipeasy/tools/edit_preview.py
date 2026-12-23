#!/usr/bin/env python3
"""Look-dev preview of the 'Corte em arcos' direction (NOT the ad).
The phone screen is a clearly-labelled provisional card; the real recording
replaces it in the final edit.  Usage: python3 edit_preview.py out_dir [--frames]"""
import sys, os, json, subprocess
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import motion as M
from PIL import Image, ImageDraw

OUT = sys.argv[1]
os.makedirs(OUT, exist_ok=True)


def provisional_screen():
    im = Image.new("RGB", (M.SW, M.SH), (246, 244, 249))
    d = ImageDraw.Draw(im)
    f = M.font("Inter-SemiBold.otf", 40)
    fb = M.font("InterDisplay-Bold.otf", 58)
    d.text((60, 150), "TELA PROVISÓRIA", font=f, fill=(150, 140, 160))
    d.text((60, 210), "sua gravação entra aqui", font=fb, fill=(40, 30, 50))
    # video area
    box = Image.new("RGB", (620, 900))
    bd = ImageDraw.Draw(box)
    for y in range(900):
        k = y / 900
        bd.line([(0, y), (620, y)], fill=(int(40 + 60 * k), int(70 + 80 * k), int(60 + 70 * k)))
    m = Image.new("L", (620, 900), 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, 619, 899], 40, fill=255)
    im.paste(box, (133, 360), m)
    d.text((300, 760), "vídeo", font=f, fill=(230, 240, 235))
    # timeline strip
    for i in range(9):
        d.rounded_rectangle([60 + i * 86, 1360, 60 + i * 86 + 80, 1480], 10, fill=(70 + i * 8, 110, 100))
    d.rectangle([440, 1340, 446, 1500], fill=(152, 64, 204))
    d.rounded_rectangle([60, 1600, 400, 1700], 50, fill=(232, 228, 236))
    d.text((150, 1626), "Editar", font=f, fill=(40, 30, 50))
    d.rounded_rectangle([480, 1600, 826, 1700], 50, fill=(152, 64, 204))
    d.text((585, 1626), "Export", font=f, fill=(255, 255, 255))
    return im


SCREEN = provisional_screen()
BTN = (480, 1600, 346, 100)              # x,y,w,h of the demo button (screen coords)
BTN_C = (BTN[0] + BTN[2] / 2, BTN[1] + BTN[3] / 2)

T1, T2, TOTAL = 7.0, 7.6, 12.0
frames = None
if "--frames" in sys.argv:
    frames = set(round(float(x) * M.FPS) for x in sys.argv[sys.argv.index("--frames") + 1].split(","))


def scene_demo(t, gi):
    env = M.environment(t, center=(540, 930))
    c = env.convert("RGBA")
    wide_lo = M.cam_wide(qy=1090, s=0.48)
    wide = M.cam_wide(qy=1050, s=0.55)
    focus = M.cam_focus(*BTN_C, s=1.25, qx=540, qy=1250)
    keys = [(0.0, wide_lo, None), (1.1, wide, M.ease_expo), (3.3, wide, None), (4.1, focus, M.ease_io),
            (T1, focus, None)]
    cam = M.cam_path(keys, t)
    prev = M.cam_path(keys, max(0, t - 1 / M.FPS))
    moving = abs(cam.s - prev.s) > 0.004 or abs(cam.qy - prev.qy) > 6
    ent = M.clamp(t / 1.1)
    yaw = (1 - M.ease_out(ent)) * 0.55
    pitch = (1 - M.ease_out(ent)) * -0.12
    layer = M.device_layer(SCREEN, glare=M.clamp((t - 0.2) / 1.4) if t < 1.7 else None)
    M.place_device(c, layer, cam, yaw=yaw, pitch=pitch, blur_from=prev if moving else None)
    # proof beats on the button
    M.dim_except(c, cam, BTN, M.clamp((t - 4.1) / 0.3) * (1 - M.clamp((t - 6.6) / 0.3)))
    M.outline_box(c, cam, BTN, t, 4.2, 0.9, radius=50)
    bx, by = cam.screen_to_canvas(*BTN_C)
    M.tap_burst(c, bx, by, (t - 5.05) / 0.6, scale=1.3)
    M.loupe(c, SCREEN, cam, BTN_C[0], BTN_C[1], t, 5.5, 1.5, pos=(540, 640), radius=230, zoom=1.6)
    # text
    M.headline(c, ["Editei essa cachoeira", "sem sair do [iPhone]"], t, 0.35, 2.9, y=196, size=78)
    M.top_scrim(c, M.clamp((t - 3.6) / 0.4) * (1 - M.clamp((t - 6.7) / 0.3)))
    M.glass_chip(c, t, 3.4, 3.5, 60, 230, "Exporta o vídeo", num=3, size=44)
    return c


def scene_cta(t):
    env = M.environment(t + 20, center=(540, 800), glow=1.3, arcs=1.4)
    c = env.convert("RGBA")
    M.logo_reveal(c, t, 0.15, 540, 760, size=300, sub="AI Video Editor")
    M.store_button(c, t, 1.3, 540, 1240)
    return c


enc = None if frames is not None else M.Encoder(os.path.join(OUT, "preview_video.mp4"), preview=True)
n = int(TOTAL * M.FPS)
for gi in range(n):
    t = gi / M.FPS
    if frames is not None and gi not in frames:
        continue
    if t < T1:
        img = scene_demo(t, gi)
    elif t < T2:
        a = scene_demo(t, gi).convert("RGB")
        b = scene_cta(t - T1).convert("RGB")
        img = M.arc_wipe(a, b, (t - T1) / (T2 - T1)).convert("RGBA")
    else:
        img = scene_cta(t - T1)
    M.tag(img, 120, 150, "Publi", size=28, bg=(255, 255, 255), fg=M.NIGHT, a=0.92)
    M.tag(img, 860, 1820, "PRÉVIA DE ESTILO", size=26, bg=(0, 0, 0), fg=(255, 255, 255), a=0.6)
    out = M.add_grain(img.convert("RGB"), gi, 0.035)
    if frames is not None:
        out.save(os.path.join(OUT, "f_%05.2f.png" % t))
    else:
        enc.write(out)
if enc:
    enc.close()
    # audio for the preview: original synth stems, cues on the edit beats
    tl = {"segments": [{"d": TOTAL}], "music": {"bpm": 104, "drop": 7.0, "end": 11.0},
          "sfx": [{"t": 0.3, "type": "whoosh", "d": 0.7}, {"t": 4.0, "type": "whoosh", "d": 0.5, "gain": 0.7},
                  {"t": 5.05, "type": "tap"}, {"t": 5.5, "type": "tick"}, {"t": 7.3, "type": "whoosh", "d": 0.6},
                  {"t": 7.85, "type": "reveal"}, {"t": 8.3, "type": "tick"}, {"t": 8.6, "type": "tap", "gain": 0.6}]}
    json.dump(tl, open(os.path.join(OUT, "audio_tl.json"), "w"))
    here = os.path.dirname(os.path.abspath(__file__))
    subprocess.run([sys.executable, os.path.join(here, "audio.py"), os.path.join(OUT, "audio_tl.json"),
                    os.path.join(OUT, "audio")], check=True)
    M.mux(os.path.join(OUT, "preview_video.mp4"), os.path.join(OUT, "audio", "mix.wav"),
          os.path.join(OUT, "previa_estilo.mp4"))
