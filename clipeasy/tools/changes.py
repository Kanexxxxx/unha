#!/usr/bin/env python3
"""List the exact times a screen region changes (to sync callouts with real taps).
Usage: python3 changes.py video.mp4 t0 t1 x y w h [threshold]   (coords in source pixels)"""
import subprocess, sys
import numpy as np

path, t0, t1 = sys.argv[1], float(sys.argv[2]), float(sys.argv[3])
x, y, w, h = map(int, sys.argv[4:8])
thr = float(sys.argv[8]) if len(sys.argv) > 8 else 6.0
fps = 30
cmd = ["ffmpeg", "-v", "error", "-ss", str(t0), "-t", str(t1 - t0), "-i", path, "-vf",
       "fps=%d,crop=%d:%d:%d:%d,format=gray" % (fps, w, h, x, y), "-f", "rawvideo", "-"]
raw = subprocess.run(cmd, capture_output=True).stdout
fr = np.frombuffer(raw, np.uint8).reshape(-1, h, w).astype(np.float32)
prev = fr[0]
for i in range(1, len(fr)):
    d = np.abs(fr[i] - prev).mean()
    if d > thr:
        print("%.3f  diff=%.1f" % (t0 + i / fps, d))
    prev = fr[i]
