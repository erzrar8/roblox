"""UI preview, part 2: draws the JSON from tools/ui-preview/build.luau to PNG (an approximation of Roblox's renderer).

Usage: python tools/ui_preview.py <ui.json> <out_dir> [--font Montserrat.ttf] [--bg background.png]
Writes hud.png (HUD + rail over a background) and one PNG per window (FolkToys, FolkUpgrades, FolkRebirth).
Needs Pillow. Images named "file:<path>" are loaded from disk; Roblox asset ids are drawn as grey placeholders.
"""
import json, os, sys, argparse
from PIL import Image, ImageDraw, ImageFont

W, H, INSET = 1920, 1080, 58  # Roblox top bar inset on desktop

ap = argparse.ArgumentParser()
ap.add_argument('json'); ap.add_argument('out')
ap.add_argument('--font', default='/tmp/fonts/Montserrat.ttf')
ap.add_argument('--bg', default=None)
args = ap.parse_args()
screens = json.load(open(args.json))
os.makedirs(args.out, exist_ok=True)

_fonts = {}
def font(size):
    size = max(6, int(round(size)))
    if size not in _fonts:
        f = ImageFont.truetype(args.font, size)
        try: f.set_variation_by_axes([900])
        except Exception: pass
        _fonts[size] = f
    return _fonts[size]

def child(n, cls):
    return [c for c in n.get('children', []) if c['class'] == cls]

def rgb(c, a=255):
    return (int(c[0] * 255), int(c[1] * 255), int(c[2] * 255), a)

def text_w(n):
    f = font(n['textSize'])
    return f.getlength(n.get('text') or '')

def layout(n, px, py, pw, ph):
    s = n['size']; p = n['pos']
    w = s[0] * pw + s[1]; h = s[2] * ph + s[3]
    if n.get('autoX') and n.get('text') is not None:
        w = max(w, text_w(n))
    x = px + p[0] * pw + p[1] - n['anchor'][0] * w
    y = py + p[2] * ph + p[3] - n['anchor'][1] * h
    return x, y, w, h

_img = {}
def load_img(path):
    if path not in _img:
        _img[path] = Image.open(path).convert('RGBA') if os.path.exists(path) else None
    return _img[path]

def gradient(w, h, keys, rot):
    a, b = rgb(keys[0][1]), rgb(keys[-1][1])
    g = Image.new('RGBA', (max(1, w), max(1, h)))
    d = ImageDraw.Draw(g)
    vertical = (rot % 180) != 0
    n = h if vertical else w
    for i in range(max(1, n)):
        t = i / max(1, n - 1)
        c = tuple(int(a[k] + (b[k] - a[k]) * t) for k in range(4))
        if vertical: d.line([(0, i), (w, i)], fill=c)
        else: d.line([(i, 0), (i, h)], fill=c)
    return g

def paste_rounded(canvas, img, x, y, r, clip):
    mask = Image.new('L', img.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, img.size[0] - 1, img.size[1] - 1], radius=r, fill=255)
    if img.mode == 'RGBA':
        mask = Image.composite(img.split()[3], Image.new('L', img.size, 0), mask)
    paste(canvas, img, int(x), int(y), mask, clip)

def paste(canvas, img, x, y, mask, clip):
    if clip:
        cx0, cy0, cx1, cy1 = clip
        l, t = max(x, cx0), max(y, cy0); r, b = min(x + img.size[0], cx1), min(y + img.size[1], cy1)
        if r <= l or b <= t: return
        box = (int(l - x), int(t - y), int(r - x), int(b - y))
        img, mask = img.crop(box), mask.crop(box)
        x, y = l, t
    canvas.alpha_composite(Image.composite(img, Image.new('RGBA', img.size, (0, 0, 0, 0)), mask), (int(x), int(y)))

def draw(canvas, n, px, py, pw, ph, clip):
    if not n.get('visible', True): return
    x, y, w, h = layout(n, px, py, pw, ph)
    corner = child(n, 'UICorner'); r = int(corner[0]['radius']) if corner else 0
    strokes = child(n, 'UIStroke'); grads = child(n, 'UIGradient')
    is_text = n['class'] in ('TextLabel', 'TextButton') and n.get('text')
    iw, ih = int(round(w)), int(round(h))
    # border stroke (frames): drawn outside the shape
    if strokes and not (n['class'] == 'TextLabel') and strokes[0].get('transparency', 0) < 1:
        t = strokes[0]['thickness']
        if iw > 0 and ih > 0:
            o = Image.new('RGBA', (iw + int(2 * t), ih + int(2 * t)), rgb(strokes[0]['color']))
            paste_rounded(canvas, o, x - t, y - t, r + t, clip)
    if n['bgT'] < 1 and iw > 0 and ih > 0:
        if grads:
            img = gradient(iw, ih, grads[0]['keys'], grads[0].get('rotation', 0))
        else:
            img = Image.new('RGBA', (iw, ih), rgb(n['bg']))
        if n['bgT'] > 0:
            img.putalpha(int(255 * (1 - n['bgT'])))
        paste_rounded(canvas, img, x, y, r, clip)
    if n['class'] == 'ImageLabel' and iw > 0 and ih > 0:
        im = n.get('image', '')
        if n.get('tile'):
            pass  # stud texture: subtle in Roblox, skipped here
        elif im.startswith('file:'):
            src = load_img(im[5:])
            if src is not None:
                k = min(iw / src.width, ih / src.height)
                fit = src.resize((max(1, int(src.width * k)), max(1, int(src.height * k))), Image.LANCZOS)
                col = n.get('imageColor', [1, 1, 1])
                if col != [1, 1, 1]:
                    tint = Image.new('RGBA', fit.size, rgb(col)); tint.putalpha(fit.split()[3]); fit = tint
                if n.get('imageT', 0) > 0:
                    a = fit.split()[3].point(lambda v: int(v * (1 - n['imageT']))); fit.putalpha(a)
                paste(canvas, fit, int(x + (iw - fit.width) / 2), int(y + (ih - fit.height) / 2), fit.split()[3], clip)
        elif im and 'rays' not in n['name'].lower() and n['name'] not in ('Rays',):
            if n.get('imageT', 0) < 0.5 and n.get('imageColor', [1, 1, 1]) == [1, 1, 1]:
                ph_img = Image.new('RGBA', (iw, ih), (0, 0, 0, 0))
                ImageDraw.Draw(ph_img).ellipse([iw * .15, ih * .15, iw * .85, ih * .85], fill=(200, 200, 200, 255), outline=(0, 0, 0, 255), width=3)
                paste(canvas, ph_img, int(x), int(y), ph_img.split()[3], clip)
    if is_text and n.get('textT', 0) < 1:
        f = font(n['textSize']); tw = f.getlength(n['text'])
        al = n.get('align', 'Center')
        tx = x if al == 'Left' else (x + w - tw if al == 'Right' else x + (w - tw) / 2)
        ty = y + h / 2
        sw = int(round(strokes[0]['thickness'])) if strokes else 0
        layer = Image.new('RGBA', canvas.size, (0, 0, 0, 0))
        ImageDraw.Draw(layer).text((tx, ty), n['text'], font=f, fill=rgb(n['textColor']), anchor='lm',
                                   stroke_width=sw, stroke_fill=rgb(strokes[0]['color']) if strokes else None)
        paste(canvas, layer, 0, 0, layer.split()[3], clip)
    sub_clip = clip
    if n.get('clip') or n['class'] == 'ScrollingFrame':
        box = (x, y, x + w, y + h)
        sub_clip = box if not clip else (max(box[0], clip[0]), max(box[1], clip[1]), min(box[2], clip[2]), min(box[3], clip[3]))
    kids = [c for c in n.get('children', []) if 'pos' in c]
    for c in sorted(kids, key=lambda c: c.get('z', 1)):
        draw(canvas, c, x, y, w, h, sub_clip)

def render(screen, canvas):
    top = 0 if screen.get('ignoreInset') else INSET
    for c in sorted([c for c in screen['children'] if 'pos' in c], key=lambda c: c.get('z', 1)):
        draw(canvas, c, 0, top, W, H - top, None)

def background():
    if args.bg and os.path.exists(args.bg):
        return Image.open(args.bg).convert('RGBA').resize((W, H))
    bg = gradient(W, H, [[0, [0.55, 0.75, 0.95]], [1, [0.93, 0.96, 1.0]]], 90)
    d = ImageDraw.Draw(bg); d.rectangle([0, 0, W, INSET], fill=(30, 30, 30, 160))
    return bg

hud = background()
for s in screens:
    if s['name'] in ('FolkTop', 'FolkMoney', 'FolkActions', 'FolkHud'):
        render(s, hud)
hud.convert('RGB').save(os.path.join(args.out, 'hud.png'))
for s in screens:
    if s['name'] not in ('FolkTop', 'FolkMoney', 'FolkActions', 'FolkHud'):
        c = background()
        for h2 in screens:
            if h2['name'] in ('FolkTop', 'FolkMoney', 'FolkActions', 'FolkHud'):
                render(h2, c)
        dim = Image.new('RGBA', c.size, (0, 0, 0, 90)); c.alpha_composite(dim)
        render(s, c)
        c.convert('RGB').save(os.path.join(args.out, s['name'] + '.png'))
print('PREVIEW_OK', args.out)
