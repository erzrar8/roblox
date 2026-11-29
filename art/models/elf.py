# Elf: Santa's workshop elf (chibi biped). Signature traits: oversized head, pointy green hat with white fur band and
# gold bell, big pointy side ears, rosy cheeks, green tunic + black belt + gold buckle, red/white striped legs,
# curled-toe shoes, tiny hands, little hammer in the right hand.
# Units: metres, Z up, front = -Y, left = +X. Built at 1.2 m so STUDS 3.2 -> ~3.9 Roblox studs tall.
import math
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)
CL = lambda x: max(0.0, min(1.0, x))

NAME = 'Elf'
STUDS = 3.2
# green in 4 tones (G2 tops, G1 main, G3 sides, G4 dark) + saturated accents
PALETTE = dict(G1='2fa24a', G2='6ad77f', G3='248a3c', G4='17632b',
               RD='e8383d', FR='f6f8fb', GD='ffc933', BK='24222b',
               SK='ffd2a6', SK2='eeab82', PK='ff8c9a', HR='b4601c',
               EY='1c1a22', WH='ffffff', MO='7a2a12',
               BR='9b6a3a', GY='8d98a5', GL='c5cdd7')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('body', (0, 0, 0.32), (0, 0, 0.6), 'root'),
         ('head', (0, 0, 0.62), (0, 0, 0.85), 'body'),
         ('hat', (0, 0, 0.86), (0, 0.10, 1.03), 'head'),
         ('tip', (0, 0.10, 1.03), (0, 0.26, 0.88), 'hat')]
for s, sx in (('L', 1), ('R', -1)):
    BONES += [(f'ear.{s}', (0.14 * sx, 0, 0.74), (0.40 * sx, 0, 0.86), 'head'),
              (f'arm.{s}', (0.2075 * sx, 0, 0.575), (0.2075 * sx, 0, 0.46), 'body'),
              (f'fore.{s}', (0.2075 * sx, 0, 0.46), (0.2075 * sx, -0.16, 0.46), f'arm.{s}'),
              (f'leg.{s}', (0.07 * sx, 0, 0.31), (0.07 * sx, 0, 0.05), 'root')]
HEAD = dict(scale=1.3, pivot=(0, 0, 0.62), bones=('head', 'hat', 'tip', 'ear.L', 'ear.R'))
HAMMER = True   # right hand holds a little hammer (set False for empty hands)


def build(K):
    span, sym = K.span, K.sym
    # tunic: white fur hem, green core, lighter shoulders, black belt + gold buckle, fur collar
    span(-0.135, 0.135, -0.175, 0.175, 0.31, 0.35, 'FR', 'body')
    span(-0.12, 0.12, -0.16, 0.16, 0.35, 0.43, 'G1', 'body')
    span(-0.11, 0.11, -0.15, 0.15, 0.48, 0.60, 'G1', 'body')
    sym(-0.10, 0.10, 0.15, 0.168, 0.36, 0.42, 'G3', 'body')
    sym(-0.09, 0.09, 0.15, 0.162, 0.49, 0.58, 'G3', 'body')
    span(-0.10, 0.10, -0.14, 0.14, 0.60, 0.62, 'G2', 'body')
    span(-0.12, 0.12, -0.165, 0.165, 0.43, 0.48, 'BK', 'body')
    span(-0.13, -0.12, -0.04, 0.04, 0.435, 0.475, 'GD', 'body')
    span(-0.132, -0.13, -0.02, 0.02, 0.445, 0.465, 'BK', 'body')
    span(-0.115, 0.115, -0.13, 0.13, 0.60, 0.65, 'FR', 'body')
    # legs: red/white candy stripes, curled-toe shoes with a gold bobble
    for sx, s in K.sides():
        b = f'leg.{s}'
        for i in range(4):
            span(-0.045, 0.045, 0.025 * sx, 0.115 * sx, 0.06 + 0.0625 * i, 0.1225 + 0.0625 * i, 'RD' if i % 2 == 0 else 'FR', b)
        span(-0.10, 0.055, 0.015 * sx, 0.125 * sx, 0.0, 0.06, 'G4', b)
        span(-0.125, -0.10, 0.02 * sx, 0.12 * sx, 0.025, 0.085, 'G4', b)
        span(-0.145, -0.125, 0.03 * sx, 0.11 * sx, 0.05, 0.11, 'G4', b)
        span(-0.165, -0.145, 0.055 * sx, 0.085 * sx, 0.085, 0.135, 'GD', b)
    # arms: sleeve, white cuff, tiny hand
    for sx, s in K.sides():
        a, f = f'arm.{s}', f'fore.{s}'
        span(-0.04, 0.04, 0.17 * sx, 0.245 * sx, 0.46, 0.595, 'G1', a)
        span(-0.04, 0.04, 0.165 * sx, 0.248 * sx, 0.595, 0.62, 'G2', a)
        span(-0.105, 0.04, 0.17 * sx, 0.245 * sx, 0.42, 0.495, 'G1', f)
        span(-0.125, -0.105, 0.165 * sx, 0.25 * sx, 0.415, 0.50, 'FR', f)
        span(-0.165, -0.125, 0.185 * sx, 0.235 * sx, 0.425, 0.485, 'SK', f)
    if HAMMER:
        span(-0.30, -0.165, -0.222, -0.198, 0.443, 0.467, 'BR', 'fore.R')
        span(-0.35, -0.30, -0.255, -0.165, 0.395, 0.515, 'GY', 'fore.R')
        span(-0.35, -0.30, -0.255, -0.165, 0.385, 0.395, 'GL', 'fore.R')
        span(-0.35, -0.30, -0.255, -0.165, 0.515, 0.525, 'GL', 'fore.R')
    # head (x1.3 chibi): skin skull, fringe, big eyes, rosy cheeks, button nose, smile
    span(-0.12, 0.12, -0.14, 0.14, 0.64, 0.80, 'SK', 'head')
    span(-0.115, 0.115, -0.135, 0.135, 0.80, 0.86, 'HR', 'head')
    span(-0.13, -0.12, -0.14, 0.14, 0.775, 0.80, 'HR', 'head')
    span(0.12, 0.14, -0.13, 0.13, 0.68, 0.80, 'HR', 'head')
    span(-0.13, -0.12, -0.10, -0.05, 0.755, 0.775, 'HR', 'head')
    span(-0.13, -0.12, 0.02, 0.07, 0.755, 0.775, 'HR', 'head')
    for sx in (1, -1):
        span(-0.125, -0.12, 0.045 * sx, 0.095 * sx, 0.705, 0.76, 'EY', 'head')
        span(-0.128, -0.125, 0.07 * sx, 0.092 * sx, 0.735, 0.755, 'WH', 'head')
        span(-0.128, -0.125, 0.048 * sx, 0.058 * sx, 0.71, 0.72, 'WH', 'head')
        span(-0.125, -0.12, 0.10 * sx, 0.135 * sx, 0.665, 0.705, 'PK', 'head')
    span(-0.14, -0.12, -0.02, 0.02, 0.675, 0.705, 'SK2', 'head')
    span(-0.125, -0.12, -0.035, 0.035, 0.648, 0.662, 'MO', 'head')
    for sx in (1, -1):
        span(-0.125, -0.12, 0.035 * sx, 0.05 * sx, 0.662, 0.676, 'MO', 'head')
    # ears: big pointy plates sticking out sideways and up, pink inside
    for sx, s in K.sides():
        b = f'ear.{s}'
        for x0, x1, z0, z1 in ((0.13, 0.19, 0.69, 0.78), (0.19, 0.25, 0.72, 0.81), (0.25, 0.31, 0.75, 0.84), (0.31, 0.37, 0.79, 0.88), (0.37, 0.41, 0.84, 0.92)):
            span(-0.02, 0.02, x0 * sx, x1 * sx, z0, z1, 'SK', b)
        for x0, x1, z0, z1 in ((0.15, 0.19, 0.71, 0.77), (0.19, 0.245, 0.74, 0.80), (0.25, 0.30, 0.77, 0.82), (0.32, 0.36, 0.80, 0.86)):
            span(-0.0225, -0.02, x0 * sx, x1 * sx, z0, z1, 'PK', b)
    # hat: white fur band, stepped cone leaning back, floppy tip with gold bell
    span(-0.14, 0.14, -0.158, 0.158, 0.795, 0.855, 'FR', 'hat')
    span(-0.115, 0.125, -0.13, 0.13, 0.855, 0.925, 'G1', 'hat')
    sym(-0.10, 0.11, 0.13, 0.14, 0.87, 0.91, 'G3', 'hat')
    span(-0.08, 0.14, -0.10, 0.10, 0.925, 0.99, 'G1', 'hat')
    sym(-0.06, 0.12, 0.10, 0.108, 0.935, 0.98, 'G3', 'hat')
    span(-0.03, 0.16, -0.075, 0.075, 0.99, 1.05, 'G1', 'hat')
    span(-0.03, 0.16, -0.06, 0.06, 1.05, 1.058, 'G2', 'hat')
    span(0.10, 0.20, -0.055, 0.055, 1.02, 1.08, 'G1', 'tip')
    span(0.18, 0.26, -0.045, 0.045, 0.96, 1.05, 'G1', 'tip')
    span(0.23, 0.29, -0.035, 0.035, 0.89, 0.97, 'G2', 'tip')
    span(0.22, 0.30, -0.04, 0.04, 0.82, 0.90, 'GD', 'tip')
    span(0.215, 0.22, -0.012, 0.012, 0.835, 0.865, 'BK', 'tip')


# ---- clips: fn(frame) -> {bone: (rx, ry, rz) world degrees, 'root_loc': (x, y, z) metres} ----
def arms(l, r, lean=0.0):
    """l / r = (upper-arm swing, forearm direction). Swing: 0 hangs, - raises forward, + goes back. Forearm direction is
    absolute: 0 = forward, -90 = up, +90 = down (so hammer / hands keep their aim whatever the shoulder does)."""
    o = {}
    for s, (u, phi) in (('L', l), ('R', r)):
        o[f'arm.{s}'] = (u, 0, 0)
        o[f'fore.{s}'] = (phi - u - lean, 0, 0)
    return o


def idle(f):
    ph = TAU * f / 90
    o = {'body': (1.2 * S(ph), 0, 0), 'head': (-1.5 * S(ph + 0.6), 0, 7 * S(ph)), 'hat': (1.5 * S(ph - 0.3), 0, 0),
         'tip': (7 * S(ph - 1.0), 0, 4 * S(ph - 0.5)), 'ear.L': (0, 4 * S(2 * ph), 0), 'ear.R': (0, -4 * S(2 * ph), 0),
         'root_loc': (0, 0, 0.008 * S(ph))}
    o.update(arms((3 + 2 * S(ph), -10 + 3 * S(ph)), (4 - 2 * S(ph), -45 + 5 * S(ph + 0.5)), 1.2 * S(ph)))
    return o


def walk(f):
    ph = TAU * f / 24; c = math.cos(ph)
    o = {'root': (0, 0, 0), 'body': (4, 4 * c, 4 * S(ph)), 'head': (-3, -3 * c, -4 * S(ph)), 'hat': (0, 0, 3 * S(ph - 0.5)),
         'tip': (10 * S(2 * ph - 1.0), 0, 6 * S(ph - 1.0)), 'leg.L': (-32 * S(ph), 0, 0), 'leg.R': (32 * S(ph), 0, 0),
         'ear.L': (0, 5 + 7 * S(2 * ph), 0), 'ear.R': (0, -5 - 7 * S(2 * ph), 0),
         'root_loc': (0, 0, 0.03 * abs(S(ph)))}
    o.update(arms((26 * S(ph), 12 + 12 * S(ph)), (-26 * S(ph), -35 + 6 * S(2 * ph)), 4))
    return o


def _seq(f, keys):
    """piecewise ease between (frame, value) keys, stored values may be tuples"""
    for (f0, v0, e0), (f1, v1, _) in zip(keys, keys[1:]):
        if f <= f1:
            u = CL((f - f0) / (f1 - f0)); u = e0(u)
            return tuple(a + (b - a) * u for a, b in zip(v0, v1))
    return keys[-1][1]


def work(f):   # hammer on a bench in front: wind up, strike at frame 12, rebound, reset
    ease, acc = EASE, (lambda u: u * u)
    # (frame, (shoulder swing, hammer direction, body lean, head nod, tip kick)); contact ~ frame 12
    K_ = [(0, (-45, -55, 2, 0, 0), ease), (8, (-125, -115, -6, 3, -8), acc), (12, (-70, 14, 10, -4, 22), ease),
          (14, (-80, -14, 7, -3, 10), ease), (24, (-45, -55, 2, 0, 0), ease)]
    u, phi, lean, nod, kick = _seq(f, K_)
    hit = max(0.0, 1 - abs(f - 12) / 5)
    o = {'body': (lean, 0, 0), 'head': (nod, 0, 3 * S(TAU * f / 24)), 'hat': (-3 * hit, 0, 0), 'tip': (kick, 0, 0),
         'ear.L': (0, -10 * hit, 0), 'ear.R': (0, 10 * hit, 0), 'root_loc': (0, 0, -0.02 * hit)}
    o.update(arms((-58 + 4 * hit, -12 + 6 * hit), (u, phi), lean))
    return o


def cheer(f):  # crouch -> jump with both arms up -> land
    if f < 5: cr, up = EASE(f / 5), 0
    elif f < 22: x = (f - 5) / 17; cr, up = 1 - EASE(min(x * 3, 1)), S(math.pi * x)
    else: cr, up = 0.6 * S(math.pi * (f - 22) / 8), 0
    ar = CL(up * 1.8)
    o = {'body': (6 * cr - 4 * up, 0, 0), 'head': (-10 * up + 4 * cr, 0, 6 * S(TAU * f / 30)), 'hat': (0, 0, 0),
         'tip': (-25 * up + 10 * cr, 0, 0), 'ear.L': (0, 18 * up, 0), 'ear.R': (0, -18 * up, 0),
         'leg.L': (-22 * up, 0, 0), 'leg.R': (14 * up, 0, 0), 'root_loc': (0, 0, 0.26 * up - 0.05 * cr)}
    o.update(arms((22 * cr - 168 * ar + 8 * S(TAU * f / 10) * ar, -(12 * (1 - ar)) - 90 * ar),
                  (22 * cr - 172 * ar - 8 * S(TAU * f / 10) * ar, -(12 * (1 - ar)) - 90 * ar), o['body'][0]))
    return o


CLIPS = {'Idle': (90, idle), 'Work': (24, work), 'Walk': (24, walk), 'Cheer': (30, cheer)}
import os
PREVIEW = dict(target=(0, 0, 0.62), ortho=1.75, shots=[('Work', 8), ('Work', 12), ('Cheer', 14)],
               loop=None if os.environ.get('FAST') else 'Work')
