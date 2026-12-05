#!/usr/bin/env python3
"""Convert a polygon-only SVG (e.g. a rendered 3D plasma surface) to PDF.

LaTeX cannot include SVG directly, and this needs no extra software.
It handles exactly what such renderings contain: <path d="M x,y x,y ... Z">
with fill and stroke colours (#rrggbb), drawn in file order, plus the root
viewBox and the group's stroke-width / stroke-linejoin. Anything else
(curves, transforms, gradients, text) is reported and the script stops.

Usage: svg-polygons-to-pdf.py input.svg output.pdf
"""
import re
import sys
import zlib


def fail(msg):
    sys.exit(f"svg-polygons-to-pdf: {msg}")


def rgb(hexcolour):
    h = hexcolour.lstrip("#")
    if len(h) != 6:
        fail(f"unsupported colour {hexcolour!r}")
    return " ".join(f"{int(h[i:i + 2], 16) / 255:.3f}" for i in (0, 2, 4))


def main(src, dst):
    svg = open(src, encoding="utf-8").read()

    m = re.search(r'<svg[^>]*viewBox="([^"]+)"', svg)
    if not m:
        fail("no viewBox on <svg>")
    vx, vy, vw, vh = (float(v) for v in m.group(1).replace(",", " ").split())

    if re.search(r"<(?!/?(?:svg|g|path|title|sodipodi:namedview)\b|\?xml|!--)[a-zA-Z]", svg):
        fail("SVG contains elements other than <g>/<path>")
    if "transform=" in svg:
        fail("transforms are not supported")

    width = re.search(r'<g[^>]*stroke-width="([\d.]+)"', svg)
    width = float(width.group(1)) if width else 1.0
    join = re.search(r'<g[^>]*stroke-linejoin="(\w+)"', svg)
    join = {"miter": 0, "round": 1, "bevel": 2}.get(join.group(1) if join else "miter", 0)

    # SVG y runs down, PDF y runs up: flip and shift the viewBox to the origin
    ops = [f"1 0 0 -1 {-vx:.3f} {vy + vh:.3f} cm", f"{width} w", f"{join} j"]
    fill = stroke = None
    count = 0
    for path in re.finditer(r"<path\b([^>]*)/>", svg):
        attrs = dict(re.findall(r'([\w-]+)="([^"]*)"', path.group(1)))
        d = attrs.get("d", "").strip()
        if not re.fullmatch(r"M[-\d.,\s]+Z", d):
            fail(f"unsupported path data: {d[:60]!r}")
        nums = re.findall(r"-?\d+(?:\.\d+)?", d)
        if len(nums) % 2 or len(nums) < 6:
            fail(f"bad polygon: {d[:60]!r}")
        pts = list(zip(nums[0::2], nums[1::2]))
        f, s = attrs.get("fill", "none"), attrs.get("stroke", "none")
        if f != "none" and f != fill:
            ops.append(f"{rgb(f)} rg")
            fill = f
        if s != "none" and s != stroke:
            ops.append(f"{rgb(s)} RG")
            stroke = s
        ops.append(f"{pts[0][0]} {pts[0][1]} m " +
                   " ".join(f"{x} {y} l" for x, y in pts[1:]) + " h " +
                   {(True, True): "B", (True, False): "f",
                    (False, True): "S", (False, False): "n"}[(f != "none", s != "none")])
        count += 1

    content = zlib.compress("\n".join(ops).encode("ascii"), 9)
    objects = [
        b"<< /Type /Catalog /Pages 2 0 R >>",
        b"<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
        f"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 {vw:.3f} {vh:.3f}] "
        f"/Resources << >> /Contents 4 0 R >>".encode("ascii"),
        f"<< /Length {len(content)} /Filter /FlateDecode >>\nstream\n".encode("ascii")
        + content + b"\nendstream",
    ]
    out = bytearray(b"%PDF-1.4\n%\xe2\xe3\xcf\xd3\n")
    offsets = []
    for i, body in enumerate(objects, start=1):
        offsets.append(len(out))
        out += f"{i} 0 obj\n".encode("ascii") + body + b"\nendobj\n"
    xref = len(out)
    out += f"xref\n0 {len(objects) + 1}\n0000000000 65535 f \n".encode("ascii")
    out += b"".join(f"{o:010d} 00000 n \n".encode("ascii") for o in offsets)
    out += (f"trailer\n<< /Size {len(objects) + 1} /Root 1 0 R >>\n"
            f"startxref\n{xref}\n%%EOF\n").encode("ascii")
    open(dst, "wb").write(out)
    print(f"{src} -> {dst}: {count} polygons, {vw:.0f} x {vh:.0f} pt, {len(out) // 1024} KB")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        fail("usage: svg-polygons-to-pdf.py input.svg output.pdf")
    main(sys.argv[1], sys.argv[2])
