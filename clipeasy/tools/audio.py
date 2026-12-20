#!/usr/bin/env python3
"""Original soundtrack + SFX, synthesised from scratch (no samples, no licensed music).

Reads the same timeline JSON as render.py:
  "music": {"bpm": 104, "drop": 26.5, "end": 40.0}
  "sfx":   [{"t": 3.1, "type": "tap"}, {"t": 8.0, "type": "whoosh"}, ...]
Writes stems (music.wav, sfx.wav) and a loudness-normalised mix (-14 LUFS, -1 dBTP).

Usage: python3 audio.py timeline.json outdir
"""
import json, os, subprocess, sys, wave
import numpy as np

SR = 48000
rng = np.random.default_rng(7)


def write_wav(path, x):
    x = np.clip(x, -1, 1)
    st = np.stack([x, x], 1) if x.ndim == 1 else x
    with wave.open(path, "wb") as w:
        w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((st * 32767).astype(np.int16).tobytes())


def env(n, a, r):
    e = np.ones(n)
    na, nr = min(n, int(a * SR)), min(n, int(r * SR))
    if na: e[:na] = np.linspace(0, 1, na)
    if nr: e[-nr:] *= np.linspace(1, 0, nr) ** 2
    return e


def onepole_lp_fast(x, fc):
    # vectorised approximation via FFT brick-ish rolloff (fine for pads/noise)
    X = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1 / SR)
    X *= 1 / np.sqrt(1 + (f / fc) ** 4)
    return np.fft.irfft(X, len(x))


def bandpass(x, lo, hi):
    X = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1 / SR)
    X *= (1 / np.sqrt(1 + (lo / np.maximum(f, 1)) ** 4)) * (1 / np.sqrt(1 + (f / hi) ** 4))
    return np.fft.irfft(X, len(x))


def note(m):
    return 440 * 2 ** ((m - 69) / 12)


# --------------------------------------------------------------- music
def music(total, bpm, drop, end_hit):
    n = int(total * SR)
    out = np.zeros(n)
    beat = 60 / bpm
    t = np.arange(n) / SR
    # chord loop: Am9 - Fmaj7 - C - G6 (one bar each, 4 beats)
    chords = [[57, 60, 64, 67, 71], [53, 57, 60, 64], [48, 55, 60, 64], [55, 59, 62, 64]]
    bar = 4 * beat
    pad = np.zeros(n)
    for b in range(int(total / bar) + 1):
        s0 = int(b * bar * SR); s1 = min(n, int((b + 1) * bar * SR) + int(0.3 * SR))
        if s0 >= n: break
        tt = np.arange(s1 - s0) / SR
        seg = np.zeros(s1 - s0)
        for m in chords[b % 4]:
            for det in (-0.07, 0.07):
                seg += np.sin(2 * np.pi * note(m) * (1 + det / 100) * tt +
                              0.6 * np.sin(2 * np.pi * 0.3 * tt))
        seg *= env(len(seg), 0.25, 0.4) / 12
        pad[s0:s1] += seg
    pad = onepole_lp_fast(pad, 1800)
    # plucked arpeggio (eighths) - "water droplets"
    arp = np.zeros(n)
    k = 0
    while k * beat / 2 < total:
        tb = k * beat / 2
        ch = chords[int(tb / bar) % 4]
        m = ch[[0, 2, 4 % len(ch), 1, 3 % len(ch), 2, 4 % len(ch), 3 % len(ch)][k % 8]] + 12
        s0 = int(tb * SR); L = int(0.35 * SR)
        if s0 + L > n: L = n - s0
        tt = np.arange(L) / SR
        arp[s0:s0 + L] += np.sin(2 * np.pi * note(m) * tt) * np.exp(-tt * 11) * 0.10
        k += 1
    # drums start after the hook settles, build to the drop
    drums = np.zeros(n)
    k = 0
    while k * beat < total:
        tb = k * beat; s0 = int(tb * SR)
        if tb >= 1.0:
            L = min(int(0.4 * SR), n - s0); tt = np.arange(L) / SR
            f = 48 + 90 * np.exp(-tt * 30)
            kick = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-tt * 9) * 0.55
            if tb < drop: kick *= 0.55
            drums[s0:s0 + L] += kick
        if tb >= 3.0:   # off-beat hats
            s1 = int((tb + beat / 2) * SR); L = min(int(0.05 * SR), n - s1)
            if L > 0:
                h = rng.standard_normal(L) * np.exp(-np.arange(L) / SR * 90) * 0.07
                drums[s1:s1 + L] += h
        if tb >= 8.0 and k % 2 == 1:  # soft clap on 2 & 4
            L = min(int(0.18 * SR), n - s0)
            c = bandpass(rng.standard_normal(L), 900, 4000) * np.exp(-np.arange(L) / SR * 22) * 0.22
            drums[s0:s0 + L] += c
        k += 1
    # sub bass following chord roots
    bass = np.zeros(n)
    for b in range(int(total / bar) + 1):
        root = chords[b % 4][0] - 12
        for q in range(4):
            tb = b * bar + q * beat
            if tb < 3.0 or tb >= total: continue
            s0 = int(tb * SR); L = min(int(beat * 0.9 * SR), n - s0); tt = np.arange(L) / SR
            bass[s0:s0 + L] += np.sin(2 * np.pi * note(root) * tt) * env(L, 0.01, 0.1) * 0.22
    mix = pad * 0.9 + arp + drums + bass
    # gentle fade-out after end hit
    if end_hit < total:
        e0 = int(end_hit * SR)
        mix[e0:] *= np.linspace(1, 0, n - e0) ** 1.5
    return mix


# --------------------------------------------------------------- sfx
def sfx_tap():
    L = int(0.09 * SR); tt = np.arange(L) / SR
    click = np.sin(2 * np.pi * 1900 * tt) * np.exp(-tt * 140) * 0.5
    click += bandpass(rng.standard_normal(L), 2500, 9000) * np.exp(-tt * 260) * 0.35
    return click


def sfx_whoosh(d=0.45):
    L = int(d * SR); tt = np.arange(L) / SR
    x = rng.standard_normal(L)
    out = np.zeros(L)
    # sweep by blending two bands
    lo, hi = bandpass(x, 300, 1500), bandpass(x, 1500, 7000)
    u = tt / d
    out = lo * (1 - u) + hi * u
    return out * np.sin(np.pi * u) ** 2 * 0.35


def sfx_reveal():
    L = int(1.0 * SR); tt = np.arange(L) / SR
    riser = bandpass(rng.standard_normal(L), 800, 8000) * (tt / 1.0) ** 3 * 0.25
    hitL = int(0.9 * SR); ht = np.arange(hitL) / SR
    hit = (np.sin(2 * np.pi * 55 * ht) * np.exp(-ht * 5) * 0.6 +
           bandpass(rng.standard_normal(hitL), 200, 5000) * np.exp(-ht * 9) * 0.25)
    return riser, hit


def sfx_tick():
    L = int(0.04 * SR); tt = np.arange(L) / SR
    return np.sin(2 * np.pi * 3200 * tt) * np.exp(-tt * 200) * 0.25


def sfx_track(total, cues):
    n = int(total * SR)
    out = np.zeros(n)

    def add(x, t):
        s0 = int(t * SR)
        if s0 < 0: x = x[-s0:]; s0 = 0
        L = min(len(x), n - s0)
        if L > 0: out[s0:s0 + L] += x[:L]

    for c in cues:
        ty, t = c["type"], c["t"]
        g = c.get("gain", 1.0)
        if ty == "tap": add(sfx_tap() * g, t)
        elif ty == "whoosh": d = c.get("d", 0.45); add(sfx_whoosh(d) * g, t - d / 2)
        elif ty == "tick": add(sfx_tick() * g, t)
        elif ty == "reveal":
            r, h = sfx_reveal(); add(r * g, t - 1.0); add(h * g, t)
    return out


def main():
    tl = json.load(open(sys.argv[1]))
    od = sys.argv[2]; os.makedirs(od, exist_ok=True)
    total = sum(s["d"] for s in tl["segments"])
    m = tl.get("music", {})
    mus = music(total, m.get("bpm", 104), m.get("drop", total * 0.65), m.get("end", total - 1.5))
    sfx = sfx_track(total, tl.get("sfx", []))
    write_wav(os.path.join(od, "music.wav"), mus / max(1e-6, np.abs(mus).max()) * 0.8)
    write_wav(os.path.join(od, "sfx.wav"), sfx / max(1e-6, np.abs(sfx).max()) * 0.8)
    mix = mus / np.abs(mus).max() * 0.55 + sfx / max(1e-6, np.abs(sfx).max()) * 0.5
    raw = os.path.join(od, "mix_raw.wav")
    write_wav(raw, mix * 0.8)
    subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", raw, "-af",
                    "loudnorm=I=-14:TP=-1.0:LRA=9", "-ar", "48000",
                    os.path.join(od, "mix.wav")], check=True)
    os.remove(raw)
    print("audio %.2fs -> %s" % (total, od))


if __name__ == "__main__":
    main()
