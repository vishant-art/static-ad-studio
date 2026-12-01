#!/usr/bin/env python3
"""Check a product or person cutout (transparent PNG) before it goes into an ad.

It reports:
  - size of the visible subject, and whether it is big enough for the box it
    will fill in the ad (--target-height, in ad pixels)
  - sliced edges: the subject running into the edge of the source photo, which
    means the product was cut off by the frame (a flat side on a round tube).
    Needs an uncropped cutout, as lift.swift writes by default.
  - fringe: how many half-transparent pixels sit around the subject (halo risk)
It also writes <name>_on_green.png so you can look at every edge yourself.

Usage:
  python3 cutout_check.py product.png
  python3 cutout_check.py product.png --target-height 900

Needs Pillow: pip install pillow
"""
import argparse
import os
import sys


def longest_run(values):
    best = cur = 0
    for v in values:
        cur = cur + 1 if v else 0
        best = max(best, cur)
    return best


def main():
    ap = argparse.ArgumentParser(description="Check a transparent cutout for sliced edges, halo and size.")
    ap.add_argument("png", help="cutout with transparency")
    ap.add_argument("--target-height", type=int, default=0, help="height in pixels the subject will fill in the ad")
    ap.add_argument("--edge-run", type=float, default=0.08, help="flag a straight cut when solid pixels run along this share of an edge (default 0.08)")
    a = ap.parse_args()

    try:
        from PIL import Image
    except ImportError:
        print("Pillow is missing: pip install pillow")
        return 1

    im = Image.open(a.png).convert("RGBA")
    alpha = im.getchannel("A")
    bbox = alpha.getbbox()
    if not bbox:
        print("The image is fully transparent.")
        return 1
    sub = im.crop(bbox)
    sa = sub.getchannel("A")
    w, h = sub.size
    problems = []

    print(f"Subject size: {w} x {h} px (canvas {im.size[0]} x {im.size[1]})")
    if a.target_height:
        ratio = h / a.target_height
        if ratio < 1:
            problems.append(f"subject is {h}px tall but will fill {a.target_height}px: it will be upscaled {1 / ratio:.1f}x and look soft. Cut from a larger photo.")
        else:
            print(f"Size OK for a {a.target_height}px box ({ratio:.1f}x headroom).")

    # A sliced edge shows up as subject pixels touching the edge of the source
    # frame. lift.swift keeps the full frame for this reason.
    if bbox == (0, 0, im.size[0], im.size[1]):
        print("Note: the image is already cropped to the subject, so sliced edges cannot be measured. Check them by eye on the green version.")
    else:
        fa = alpha.load()
        W, H = im.size
        # Vision softens the mask at the frame edge (alpha ~160 in the outer
        # column), so look at the outer 3 pixels and count alpha above 100.
        B, T = 3, 100
        def hit(xs, ys):
            return any(fa[x, y] > T for x in xs for y in ys)
        edges = {
            "top": [hit([x], range(0, B)) for x in range(W)],
            "bottom": [hit([x], range(H - B, H)) for x in range(W)],
            "left": [hit(range(0, B), [y]) for y in range(H)],
            "right": [hit(range(W - B, W), [y]) for y in range(H)],
        }
        for name, vals in edges.items():
            run = longest_run(vals)
            if run > a.edge_run * len(vals):
                problems.append(f"subject runs into the {name} edge of the source photo for {run}px: the product is cut off there. Use a photo where it is whole.")

    hist = sa.histogram()
    solid = sum(hist[200:])
    fringe = sum(hist[16:200])
    share = fringe / max(1, solid)
    print(f"Half-transparent fringe: {share:.1%} of solid pixels")
    if share > 0.12:
        problems.append("wide soft fringe: check for a light or dark halo against the ad background")

    green = Image.new("RGBA", im.size, (0, 200, 0, 255))
    green.alpha_composite(im)
    out = os.path.splitext(a.png)[0] + "_on_green.png"
    green.convert("RGB").save(out)
    print(f"Saved {out}: open it at full size and look at every edge.")

    if problems:
        print("\nProblems:")
        for p in problems:
            print(f"  - {p}")
        return 1
    print("\nNo problems found by the script. Still look at the green version yourself.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
