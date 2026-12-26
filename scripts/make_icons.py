"""Draws the launcher and status-bar icons pixel by pixel. Needs Pillow.

    python scripts/make_icons.py

Writes vector drawables (adaptive icon layers and ic_stat_mosque) and the
square PNGs that Android 7 and older use.
"""
import math
import os

from PIL import Image

RES = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..',
                   'android', 'app', 'src', 'main', 'res')

NIGHT, NIGHT_LOW = '#131C4B', '#2A3A82'
WALL, WALL_SHADE = '#FFF3D9', '#DCC9A2'
GOLD, GOLD_SHADE = '#FFC24A', '#D98E1F'
DOOR, GROUND = '#1B2763', '#0B1233'


def grid(n):
    return [[None] * n for _ in range(n)]


def rect(g, x, y, w, h, c):
    for j in range(y, y + h):
        for i in range(x, x + w):
            if 0 <= j < len(g) and 0 <= i < len(g):
                g[j][i] = c


def dome(g, cx, base, r, c, shade=None):
    """Half disc on an even width, its flat side on row [base]."""
    for y in range(r):
        half = round(math.sqrt(r * r - (y + .5) ** 2))
        rect(g, cx - half, base - y, half * 2, 1, c)
        if shade:
            rect(g, cx, base - y, half, 1, shade)


def mosque(g, cx, ground, wall, wall_shade, gold, gold_shade, door):
    """26 cells wide, 18 high, without the crescent."""
    for x in (cx - 13, cx + 10):  # minarets
        rect(g, x, ground - 13, 3, 14, wall)
        rect(g, x + 2, ground - 13, 1, 14, wall_shade)
        rect(g, x, ground - 15, 3, 2, gold)
        rect(g, x + 1, ground - 17, 1, 2, gold)
    rect(g, cx - 9, ground - 6, 18, 7, wall)
    rect(g, cx + 4, ground - 6, 5, 7, wall_shade)
    dome(g, cx, ground - 8, 8, gold, gold_shade)
    # An arched door and two windows.
    rect(g, cx - 2, ground - 4, 4, 5, door)
    rect(g, cx - 1, ground - 5, 2, 1, door)
    for x in (cx - 6, cx + 4):
        rect(g, x, ground - 4, 2, 2, door)


def crescent(g, cx, cy, c):
    for y in range(-4, 5):
        for x in range(-4, 5):
            if x * x + y * y <= 17 and (x - 2) ** 2 + (y + 1) ** 2 > 11:
                g[cy + y][cx + x] = c


def layers():
    n = 54  # 2 dp cells on the 108 dp canvas; the safe circle is 33 cells
    back = grid(n)
    rect(back, 0, 0, n, 27, NIGHT)
    rect(back, 0, 27, n, 27, NIGHT_LOW)
    for x in range(0, n, 4):  # a dithered step, as in the app's sky
        rect(back, x, 26, 2, 1, NIGHT_LOW)
    for x, y in ((16, 18), (37, 16), (41, 22), (20, 13), (34, 12)):
        back[y][x] = GOLD
    front = grid(n)
    mosque(front, 27, 37, WALL, WALL_SHADE, GOLD, GOLD_SHADE, DOOR)
    crescent(front, 27, 16, GOLD)
    rect(front, 0, 38, n, 16, GROUND)
    mono = grid(n)
    w = '#FFFFFF'
    mosque(mono, 27, 37, w, w, w, w, None)
    crescent(mono, 27, 16, w)
    return back, front, mono


def status():
    """24 cells. Only big shapes: it is shown about 4 mm wide."""
    g = grid(24)
    w = '#FFFFFF'
    for x in (1, 20):
        rect(g, x, 8, 3, 14, w)
        rect(g, x + 1, 5, 1, 3, w)
    rect(g, 5, 15, 14, 7, w)
    dome(g, 12, 13, 6, w)
    rect(g, 11, 5, 2, 3, w)
    rect(g, 10, 17, 4, 5, None)
    rect(g, 11, 16, 2, 1, None)
    return g


def vector(g, path, dp):
    runs = {}
    n = len(g)
    done = [[False] * n for _ in range(n)]
    for y in range(n):
        for x in range(n):
            c = g[y][x]
            if c is None or done[y][x]:
                continue
            w = 1
            while x + w < n and g[y][x + w] == c and not done[y][x + w]:
                w += 1
            h = 1
            while y + h < n and all(g[y + h][i] == c and not done[y + h][i] for i in range(x, x + w)):
                h += 1
            for j in range(y, y + h):
                for i in range(x, x + w):
                    done[j][i] = True
            runs.setdefault(c, []).append(f'M{x},{y}h{w}v{h}h-{w}z')
    paths = '\n'.join(f'    <path android:fillColor="{c}" android:pathData="{"".join(r)}" />'
                      for c, r in runs.items())
    with open(os.path.join(RES, path), 'w', encoding='utf8', newline='\n') as f:
        f.write(f'''<!-- Made by scripts/make_icons.py. -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="{dp}dp" android:height="{dp}dp"
    android:viewportWidth="{n}" android:viewportHeight="{n}">
{paths}
</vector>
''')


def image(*gs):
    n = len(gs[0])
    im = Image.new('RGBA', (n, n))
    for g in gs:
        for y in range(n):
            for x in range(n):
                if g[y][x]:
                    c = g[y][x].lstrip('#')
                    im.putpixel((x, y), tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) + (255,))
    return im


if __name__ == '__main__':
    back, front, mono = layers()
    vector(back, 'drawable/ic_launcher_back.xml', 108)
    vector(front, 'drawable/ic_launcher_front.xml', 108)
    vector(mono, 'drawable/ic_launcher_mono.xml', 108)
    vector(status(), 'drawable/ic_stat_mosque.xml', 24)
    os.makedirs(os.path.join(RES, 'mipmap-anydpi-v26'), exist_ok=True)
    with open(os.path.join(RES, 'mipmap-anydpi-v26', 'ic_launcher.xml'), 'w', newline='\n') as f:
        f.write('''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@drawable/ic_launcher_back" />
    <foreground android:drawable="@drawable/ic_launcher_front" />
    <monochrome android:drawable="@drawable/ic_launcher_mono" />
</adaptive-icon>
''')
    # The visible middle of the canvas, without the part launchers crop.
    flat = image(back, front).crop((9, 9, 45, 45))
    for name, size in (('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)):
        flat.resize((size, size), Image.NEAREST).convert('RGB').save(
            os.path.join(RES, f'mipmap-{name}', 'ic_launcher.png'))
