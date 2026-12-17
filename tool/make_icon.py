# -*- coding: utf-8 -*-
"""生成 TrendHub 应用图标：Android mipmap、Windows ico、iOS / macOS AppIcon。

用法（需要 Pillow）：python tool/make_icon.py
设计：靛蓝渐变圆角方块 + 白色火焰（中间镂空露出渐变）。
"""
import json
import os

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
C1 = (47, 107, 255)   # #2F6BFF
C2 = (30, 58, 138)    # #1E3A8A
MASTER = 1024
SS = 2


def cubic(p0, p1, p2, p3, n=28):
    pts = []
    for i in range(n + 1):
        t = i / n
        x = (1 - t) ** 3 * p0[0] + 3 * (1 - t) ** 2 * t * p1[0] + 3 * (1 - t) * t ** 2 * p2[0] + t ** 3 * p3[0]
        y = (1 - t) ** 3 * p0[1] + 3 * (1 - t) ** 2 * t * p1[1] + 3 * (1 - t) * t ** 2 * p2[1] + t ** 3 * p3[1]
        pts.append((x, y))
    return pts


def flame_polygon(scale=1.0, cx=512.0, cy=580.0):
    segs = [
        ((512, 822), (642, 822), (750, 720), (750, 566)),
        ((750, 566), (750, 428), (652, 328), (552, 184)),
        ((552, 184), (536, 266), (478, 322), (450, 374)),
        ((450, 374), (392, 422), (276, 502), (276, 614)),
        ((276, 614), (276, 732), (378, 822), (512, 822)),
    ]
    pts = []
    for s in segs:
        pts += cubic(*s)
    return [((x - cx) * scale + cx, (y - cy) * scale + cy) for x, y in pts]


def gradient_bg(size):
    small = Image.new('RGB', (64, 64))
    px = small.load()
    for y in range(64):
        for x in range(64):
            t = (x + y) / 126.0
            px[x, y] = (
                int(C1[0] + (C2[0] - C1[0]) * t),
                int(C1[1] + (C2[1] - C1[1]) * t),
                int(C1[2] + (C2[2] - C1[2]) * t),
            )
    return small.resize((size, size), Image.BICUBIC)


def build_master(rounded=True):
    big = MASTER * SS
    bg_mask = Image.new('L', (big, big), 0)
    d = ImageDraw.Draw(bg_mask)
    if rounded:
        d.rounded_rectangle([0, 0, big - 1, big - 1], radius=int(232 * SS), fill=255)
    else:
        d.rectangle([0, 0, big - 1, big - 1], fill=255)
    bg_mask = bg_mask.resize((MASTER, MASTER), Image.LANCZOS)

    flame = Image.new('L', (big, big), 0)
    fd = ImageDraw.Draw(flame)
    fd.polygon([(x * SS, y * SS) for x, y in flame_polygon(1.0)], fill=255)
    fd.polygon([(x * SS, y * SS) for x, y in flame_polygon(0.46, cx=516, cy=612)], fill=0)
    flame = flame.resize((MASTER, MASTER), Image.LANCZOS)

    base = gradient_bg(MASTER).convert('RGBA')
    base.putalpha(bg_mask)
    white = Image.new('RGBA', (MASTER, MASTER), (255, 255, 255, 255))
    white.putalpha(flame)
    base.alpha_composite(white)
    return base


def resize(img, size):
    return img.resize((size, size), Image.LANCZOS)


def main():
    rounded = build_master(rounded=True)
    square = build_master(rounded=False)

    # Android legacy mipmaps
    android = {
        'mipmap-mdpi': 48, 'mipmap-hdpi': 72, 'mipmap-xhdpi': 96,
        'mipmap-xxhdpi': 144, 'mipmap-xxxhdpi': 192,
    }
    for folder, sz in android.items():
        out = os.path.join(ROOT, 'android', 'app', 'src', 'main', 'res', folder, 'ic_launcher.png')
        resize(rounded, sz).save(out, 'PNG', optimize=True)
        print('android', folder, sz)

    # Windows ico
    ico = os.path.join(ROOT, 'windows', 'runner', 'resources', 'app_icon.ico')
    rounded.save(ico, format='ICO', sizes=[(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)])
    print('windows ico')

    # iOS AppIcon：按 Contents.json 的 size × scale 生成，不透明全铺（系统自己切圆角）
    ios_dir = os.path.join(ROOT, 'ios', 'Runner', 'Assets.xcassets', 'AppIcon.appiconset')
    with open(os.path.join(ios_dir, 'Contents.json'), encoding='utf-8') as f:
        ios_meta = json.load(f)
    for item in ios_meta.get('images', []):
        name = item.get('filename')
        size = item.get('size')
        scale = item.get('scale')
        if not name or not size or not scale:
            continue
        px = int(round(float(size.split('x')[0]) * float(scale.rstrip('x'))))
        # iOS 图标不能带透明通道
        square.convert('RGB').resize((px, px), Image.LANCZOS).save(os.path.join(ios_dir, name), 'PNG')
        print('ios', name, px)

    # macOS AppIcon：留 9% 边距的圆角方块
    mac_dir = os.path.join(ROOT, 'macos', 'Runner', 'Assets.xcassets', 'AppIcon.appiconset')
    with open(os.path.join(mac_dir, 'Contents.json'), encoding='utf-8') as f:
        mac_meta = json.load(f)
    canvas = Image.new('RGBA', (MASTER, MASTER), (0, 0, 0, 0))
    inner_sz = int(MASTER * 0.82)
    inner = resize(rounded, inner_sz)
    off = (MASTER - inner_sz) // 2
    canvas.alpha_composite(inner, dest=(off, off))
    done = set()
    for item in mac_meta.get('images', []):
        name = item.get('filename')
        size = item.get('size')
        scale = item.get('scale')
        if not name or name in done:
            continue
        done.add(name)
        px = int(round(float(size.split('x')[0]) * float(scale.rstrip('x'))))
        resize(canvas, px).save(os.path.join(mac_dir, name), 'PNG')
        print('macos', name, px)

    preview = os.path.join(ROOT, 'tool', 'preview', 'icon_256.png')
    os.makedirs(os.path.dirname(preview), exist_ok=True)
    resize(rounded, 256).save(preview, 'PNG')
    print('icon done')


if __name__ == '__main__':
    main()
