# Reindeer: Santa's sleigh reindeer (cute quadruped). Signature traits: chunky stepped antlers, glowing red nose, cream belly,
# red harness collar with a gold bell, small cream tail, dark hooves.
# Units: metres, Z up, front = -Y, left = +X. STUDS 3.2 -> ~6.6 Roblox studs tall to the antler tips.
import math, os
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'Reindeer'
STUDS = 3.2
# brown in 4 tones with fixed jobs (B2 tops, B1 main, B3 sides/lower legs, B4 darkest) + cream, antler tan and saturated accents
PALETTE = dict(B1='b87d45', B2='d9a062', B3='9a6535', B4='6f472a', CR='f1e0c2', AN='dcc48f', AL='f3e6b8',
               RD='e0343b', RN='ff2b2b', GD='ffc933', HV='2a2630', PK='f0a89c',
               EY='1c1a22', WH='ffffff', BK='24222b')
GLOW = {'RN'}
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('body', (0, 0.05, 0.85), (0, 0.05, 1.05), 'root'),
         ('neck', (0, -0.42, 0.95), (0, -0.52, 1.15), 'body'),
         ('head', (0, -0.50, 1.05), (0, -0.70, 1.22), 'neck'),
         ('tail', (0, 0.62, 0.95), (0, 0.74, 0.92), 'body')]
for s, sx in (('L', 1), ('R', -1)):
    BONES += [(f'ear.{s}', (0.12 * sx, -0.56, 1.27), (0.26 * sx, -0.56, 1.24), 'head'),
              (f'antler.{s}', (0.09 * sx, -0.60, 1.32), (0.12 * sx, -0.60, 1.5), 'head'),
              (f'fleg.{s}', (0.175 * sx, -0.30, 0.64), (0.175 * sx, -0.30, 0.34), 'body'),
              (f'fshin.{s}', (0.175 * sx, -0.30, 0.34), (0.175 * sx, -0.30, 0.0), f'fleg.{s}'),
              (f'hleg.{s}', (0.185 * sx, 0.39, 0.66), (0.185 * sx, 0.39, 0.34), 'body'),
              (f'hshin.{s}', (0.185 * sx, 0.39, 0.34), (0.185 * sx, 0.39, 0.0), f'hleg.{s}')]
HEAD = dict(scale=1.4, pivot=(0, -0.50, 1.05), bones=('head', 'ear.L', 'ear.R', 'antler.L', 'antler.R'))


def build(K):
    span, sym = K.span, K.sym
    # body: stepped barrel, cream belly + lower flanks, lighter back, cream chest bib and rump patch
    span(-0.38, 0.48, -0.17, 0.17, 0.58, 0.64, 'CR', 'body')
    span(-0.46, 0.58, -0.25, 0.25, 0.64, 1.02, 'B1', 'body')
    sym(-0.40, 0.52, 0.25, 0.285, 0.70, 0.98, 'B3', 'body')
    sym(-0.40, 0.52, 0.25, 0.285, 0.62, 0.70, 'CR', 'body')
    span(-0.40, 0.54, -0.21, 0.21, 1.02, 1.08, 'B2', 'body')
    span(-0.30, 0.44, -0.14, 0.14, 1.08, 1.12, 'B2', 'body')
    span(-0.52, -0.46, -0.22, 0.22, 0.68, 1.0, 'B1', 'body')
    span(-0.54, -0.52, -0.14, 0.14, 0.70, 0.94, 'CR', 'body')
    span(0.58, 0.64, -0.20, 0.20, 0.70, 1.0, 'B1', 'body')
    span(0.64, 0.66, -0.12, 0.12, 0.78, 0.98, 'CR', 'body')
    # harness: red girth strap behind the shoulders with a gold ring on each side
    span(-0.17, -0.09, -0.295, 0.295, 0.60, 1.10, 'RD', 'body')
    sym(-0.16, -0.10, 0.295, 0.31, 0.82, 0.90, 'GD', 'body')
    # neck, red collar, gold bell
    span(-0.58, -0.36, -0.17, 0.17, 0.82, 1.02, 'B1', 'neck')
    span(-0.64, -0.44, -0.155, 0.155, 1.02, 1.14, 'B1', 'neck')
    span(-0.605, -0.355, -0.19, 0.19, 0.90, 0.98, 'RD', 'neck')
    span(-0.605, -0.59, -0.05, 0.05, 0.84, 0.90, 'RD', 'neck')
    span(-0.66, -0.595, -0.04, 0.04, 0.78, 0.86, 'GD', 'neck')
    span(-0.665, -0.66, -0.012, 0.012, 0.795, 0.82, 'BK', 'neck')
    # head (x1.25): skull, cream muzzle, red nose, big eyes, blush
    span(-0.74, -0.50, -0.14, 0.14, 1.06, 1.32, 'B1', 'head')
    span(-0.72, -0.52, -0.12, 0.12, 1.32, 1.36, 'B2', 'head')
    sym(-0.70, -0.54, 0.14, 0.165, 1.08, 1.22, 'B3', 'head')
    span(-0.90, -0.74, -0.10, 0.10, 1.04, 1.18, 'CR', 'head')
    span(-0.86, -0.74, -0.08, 0.08, 1.00, 1.04, 'CR', 'head')
    span(-0.95, -0.90, -0.07, 0.07, 1.07, 1.17, 'RN', 'head')
    for sx in (1, -1):
        span(-0.745, -0.74, 0.045 * sx, 0.115 * sx, 1.20, 1.285, 'EY', 'head')
        span(-0.748, -0.745, 0.08 * sx, 0.105 * sx, 1.235, 1.27, 'WH', 'head')
        span(-0.748, -0.745, 0.05 * sx, 0.062 * sx, 1.205, 1.22, 'WH', 'head')
        span(-0.745, -0.74, 0.04 * sx, 0.125 * sx, 1.29, 1.305, 'B4', 'head')
        span(-0.745, -0.74, 0.105 * sx, 0.14 * sx, 1.08, 1.14, 'PK', 'head')
    # ears: leaf plates out to the sides, drooping a little, pink inside
    for sx, s in K.sides():
        b = f'ear.{s}'
        for x0, x1, z0, z1 in ((0.13, 0.20, 1.22, 1.33), (0.20, 0.26, 1.21, 1.31), (0.26, 0.32, 1.18, 1.27)):
            span(-0.60, -0.54, x0 * sx, x1 * sx, z0, z1, 'B3', b)
        for x0, x1, z0, z1 in ((0.15, 0.20, 1.24, 1.30), (0.20, 0.26, 1.23, 1.29), (0.26, 0.30, 1.20, 1.25)):
            span(-0.605, -0.60, x0 * sx, x1 * sx, z0, z1, 'PK', b)
    # antlers: chunky stepped beam that sweeps up and out, a forward brow tine and two side tines
    for sx, s in K.sides():
        b = f'antler.{s}'
        for i, (x0, x1, z0, z1, k) in enumerate(((0.06, 0.12, 1.32, 1.42, 'AN'), (0.09, 0.15, 1.40, 1.50, 'AN'), (0.12, 0.19, 1.48, 1.60, 'AN'),
                                                 (0.15, 0.22, 1.58, 1.70, 'AN'), (0.17, 0.24, 1.68, 1.78, 'AL'))):
            span(-0.64 + 0.025 * i, -0.56 + 0.025 * i, x0 * sx, x1 * sx, z0, z1, k, b)   # beam sweeps back as it rises
        span(-0.73, -0.59, 0.09 * sx, 0.15 * sx, 1.41, 1.47, 'AN', b)      # brow tine
        span(-0.77, -0.73, 0.095 * sx, 0.145 * sx, 1.42, 1.48, 'AL', b)
        span(-0.59, -0.51, 0.18 * sx, 0.30 * sx, 1.50, 1.56, 'AN', b)      # mid tine
        span(-0.59, -0.51, 0.26 * sx, 0.32 * sx, 1.56, 1.66, 'AL', b)
        span(-0.565, -0.485, 0.21 * sx, 0.31 * sx, 1.62, 1.68, 'AN', b)    # upper tine
        span(-0.565, -0.485, 0.27 * sx, 0.33 * sx, 1.68, 1.76, 'AL', b)
    # legs: chunky upper leg, darker lower leg with a cream sock, dark hoof; hind legs get a haunch
    for sx, s in K.sides():
        span(-0.38, -0.22, 0.10 * sx, 0.255 * sx, 0.34, 0.66, 'B1', f'fleg.{s}')
        span(-0.37, -0.23, 0.11 * sx, 0.245 * sx, 0.16, 0.34, 'B3', f'fshin.{s}')
        span(-0.37, -0.23, 0.11 * sx, 0.245 * sx, 0.08, 0.16, 'CR', f'fshin.{s}')
        span(-0.40, -0.20, 0.095 * sx, 0.26 * sx, 0.0, 0.08, 'HV', f'fshin.{s}')
        span(0.29, 0.49, 0.105 * sx, 0.27 * sx, 0.38, 0.70, 'B1', f'hleg.{s}')
        span(0.27, 0.51, 0.26 * sx, 0.305 * sx, 0.50, 0.74, 'B3', f'hleg.{s}')
        span(0.30, 0.48, 0.115 * sx, 0.26 * sx, 0.16, 0.38, 'B3', f'hshin.{s}')
        span(0.30, 0.48, 0.115 * sx, 0.26 * sx, 0.08, 0.16, 'CR', f'hshin.{s}')
        span(0.27, 0.51, 0.10 * sx, 0.275 * sx, 0.0, 0.08, 'HV', f'hshin.{s}')
    # tail: small cream tuft
    span(0.66, 0.74, -0.07, 0.07, 0.86, 0.98, 'CR', 'tail')
    span(0.74, 0.80, -0.05, 0.05, 0.90, 1.00, 'CR', 'tail')


# ---- clips: fn(frame) -> {bone: (rx, ry, rz) world degrees, 'root_loc': (x, y, z) metres} ----
def idle(f):
    ph = TAU * f / 90
    tw = max(0, S(TAU * f / 45) - 0.8) * 5            # quick ear twitch now and then
    return {'body': (1.2 * S(ph), 0, 0), 'neck': (2 * S(ph - 0.4), 0, 0), 'head': (-3 * S(ph + 0.6), 0, 9 * S(ph)),
            'ear.L': (0, 3 * S(2 * ph) + 14 * tw, 0), 'ear.R': (0, -3 * S(2 * ph), 0), 'tail': (0, 0, 10 * S(2 * ph - 0.5)),
            'antler.L': (0, 0, 2 * S(ph - 1)), 'antler.R': (0, 0, 2 * S(ph - 1)), 'root_loc': (0, 0, 0.006 * S(ph))}


def walk(f):   # trot: diagonal pairs, knees fold while the leg swings forward, body bob, antlers lag
    ph = TAU * f / 24; c = math.cos(ph)
    a = 26 * S(ph)
    fl = lambda p: 42 * max(0, math.cos(p))
    return {'fleg.L': (-a, 0, 0), 'hleg.R': (-a, 0, 0), 'fleg.R': (a, 0, 0), 'hleg.L': (a, 0, 0),
            'fshin.L': (fl(ph), 0, 0), 'hshin.R': (fl(ph), 0, 0), 'fshin.R': (fl(ph + math.pi), 0, 0), 'hshin.L': (fl(ph + math.pi), 0, 0),
            'body': (0, 2 * c, 2 * S(ph)), 'neck': (2 * abs(S(ph)), 0, 0), 'head': (-4 * abs(S(ph)), -2 * c, -3 * S(ph)),
            'ear.L': (0, 6 * abs(c), 0), 'ear.R': (0, -6 * abs(c), 0), 'tail': (0, 0, 14 * S(ph - 0.8)),
            'antler.L': (0, 0, 3 * S(ph - 1)), 'antler.R': (0, 0, 3 * S(ph - 1)), 'root_loc': (0, 0, 0.035 * abs(S(ph)))}


def prance(f):   # happy double hop: front hooves tuck, hind legs kick, head tosses, tail wags
    x = (f % 16) / 16
    if x < 0.75: air, cr = S(math.pi * x / 0.75), 0
    else: air, cr = 0, 0.6 * S(math.pi * (x - 0.75) / 0.25)
    ph = TAU * f / 32
    return {'body': (-9 * air + 6 * cr, 0, 0), 'neck': (-6 * air + 4 * cr, 0, 0), 'head': (-8 * air, 0, 9 * S(ph)),
            'fleg.L': (-52 * air + 8 * cr, 0, 0), 'fleg.R': (-52 * air + 8 * cr, 0, 0),
            'fshin.L': (88 * air, 0, 0), 'fshin.R': (88 * air, 0, 0),
            'hleg.L': (24 * air - 8 * cr, 0, 0), 'hleg.R': (24 * air - 8 * cr, 0, 0),
            'hshin.L': (34 * air, 0, 0), 'hshin.R': (34 * air, 0, 0),
            'ear.L': (0, 16 * air, 0), 'ear.R': (0, -16 * air, 0), 'tail': (-25 * air, 0, 26 * S(TAU * f / 8)),
            'antler.L': (0, 0, 4 * S(ph * 2 - 0.5)), 'antler.R': (0, 0, 4 * S(ph * 2 - 0.5)),
            'root_loc': (0, 0, 0.26 * air - 0.07 * cr)}


CLIPS = {'Idle': (90, idle), 'Walk': (24, walk), 'Prance': (32, prance)}
PREVIEW = dict(target=(0, -0.1, 0.98), ortho=3.0, shots=[('Prance', 6), ('Walk', 4)],
               loop=None if os.environ.get('FAST') else 'Prance')
