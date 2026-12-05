import numpy as np
from PIL import Image, ImageDraw, ImageFilter
R = '/home/claude/TheAttendant/'
N = 512

def fn(n, beta, seed, ax=1.0, ay=1.0):
    rng = np.random.default_rng(seed)
    fy = np.fft.fftfreq(n)[:, None] * ay
    fx = np.fft.fftfreq(n)[None, :] * ax
    f = np.sqrt(fx**2 + fy**2); f[0, 0] = 1
    s = (rng.normal(size=(n, n)) + 1j * rng.normal(size=(n, n))) / (f**beta)
    s[0, 0] = 0
    a = np.real(np.fft.ifft2(s)); a -= a.min(); a /= a.max()
    return a

def smooth(x, a, b):
    t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)

def save_a(name, rgb):
    Image.fromarray((np.clip(rgb, 0, 1) * 255).astype('uint8')).save(R + 'textures/%s_a.png' % name)

def save_n(name, h, strength):
    gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * strength
    gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * strength
    l = np.sqrt(gx**2 + gy**2 + 1)
    n = np.stack([-gx / l, gy / l, 1 / l], -1) * 0.5 + 0.5
    Image.fromarray((n * 255).astype('uint8')).save(R + 'textures/%s_n.png' % name)

def col(c, shape): return np.ones(shape + (3,)) * np.array(c)

def plaster():
    n1 = fn(N, 2.2, 1); n2 = fn(N, 1.6, 2); n3 = fn(N, 2.0, 3)
    st = fn(N, 2.4, 4, ax=0.3, ay=4.0)
    base = 0.78 + 0.14 * (n1 - .5)
    c = np.stack([base, base * .97, base * .88], -1)
    stain = smooth(st, .5, .8) * 0.5
    c *= (1 - stain)[..., None] * np.array([1, .96, .9])
    mold = smooth(n3, .68, .8) * 0.55
    c = c * (1 - mold[..., None]) + mold[..., None] * np.array([.22, .26, .18])
    peel = smooth(n2, .76, .79)
    edge = peel - smooth(n2, .79, .83)
    c = c * (1 - peel[..., None] * .55) + (edge[..., None] * 0.25)
    save_a('plaster', c); save_n('plaster', n1 * .4 + peel * .7 + fn(N, 1.0, 9) * .15, 5)

def concrete():
    n = fn(N, 2.0, 11); m = fn(N, 1.3, 12); p = fn(N, 0.8, 13)
    b = 0.5 + 0.28 * (n - .5) + 0.1 * (m - .5)
    b *= 1 - smooth(p, .86, .9) * .5
    st = smooth(fn(N, 2.4, 14, 0.3, 4.0), .55, .85) * .4
    b *= 1 - st
    save_a('concrete', np.stack([b, b, b * 1.02], -1)); save_n('concrete', n + p * .5, 4)

def tile_floor():
    h = np.zeros((N, N)); c = np.zeros((N, N, 3)); rng = np.random.default_rng(21)
    k = 8; s = N // k
    dirt = fn(N, 2.0, 22); d2 = fn(N, 1.2, 23)
    for i in range(k):
        for j in range(k):
            v = 0.72 + rng.random() * .2 - (0.06 if (i + j) % 2 else 0)
            c[i*s:(i+1)*s, j*s:(j+1)*s] = v * np.array([1, .99, .93])
            h[i*s:(i+1)*s, j*s:(j+1)*s] = 1
    g = 3
    for i in range(k):
        c[i*s:i*s+g, :] = .2; c[:, i*s:i*s+g] = .2
        h[i*s:i*s+g, :] = 0; h[:, i*s:i*s+g] = 0
    c *= (1 - smooth(dirt, .45, .9) * .55)[..., None] * (1 - smooth(d2, .7, .9) * .3)[..., None]
    save_a('tile_floor', c); save_n('tile_floor', h * .8 + d2 * .1, 3)

def tile_wall():
    k = 16; s = N // k; h = np.zeros((N, N)); c = np.zeros((N, N, 3)); rng = np.random.default_rng(31)
    for i in range(k):
        for j in range(k):
            v = .82 + rng.random() * .1
            c[i*s:(i+1)*s, j*s:(j+1)*s] = v; h[i*s:(i+1)*s, j*s:(j+1)*s] = 1
    for i in range(k):
        c[i*s:i*s+2, :] = .45; c[:, i*s:i*s+2] = .45; h[i*s:i*s+2, :] = 0; h[:, i*s:i*s+2] = 0
    st = smooth(fn(N, 2.4, 32, .3, 4), .5, .85) * .6
    c *= (1 - st)[..., None] * np.array([1, .97, .88])
    save_a('tile_wall', c); save_n('tile_wall', h, 2.5)

def wood(name, seed, base, planks=8, vertical=False):
    g = fn(N, 2.0, seed, ax=3.0 if not vertical else .2, ay=.15 if not vertical else 3.0)
    g2 = fn(N, 1.5, seed + 1)
    c = np.zeros((N, N, 3)); h = np.zeros((N, N)); rng = np.random.default_rng(seed)
    s = N // planks
    for i in range(planks):
        v = .8 + rng.random() * .35
        sl = (slice(i*s, (i+1)*s), slice(None)) if not vertical else (slice(None), slice(i*s, (i+1)*s))
        c[sl] = v; h[sl] = 1
    c = c * (.7 + .5 * g[..., None]) * np.array(base)
    for i in range(planks):
        if not vertical: c[i*s:i*s+3, :] *= .25; h[i*s:i*s+3, :] = 0
        else: c[:, i*s:i*s+3] *= .25; h[:, i*s:i*s+3] = 0
    c *= (1 - smooth(g2, .6, .9) * .4)[..., None]
    save_a(name, c); save_n(name, h * .5 + g * .5, 3)

def metal():
    n = fn(N, 2.0, 41); br = fn(N, 1.5, 42, ax=4, ay=.2); rust = smooth(fn(N, 2.2, 43), .5, .7)
    b = .32 + .15 * (br - .5) + .1 * (n - .5)
    c = np.stack([b, b, b * 1.05], -1)
    rc = np.stack([.5 + .2 * n, .25 + .12 * n, .09 * np.ones_like(n)], -1)
    c = c * (1 - rust[..., None]) + rc * rust[..., None]
    save_a('metal_rust', c); save_n('metal_rust', br * .3 + rust * .7 + n * .2, 4)

def ceiling():
    k = 4; s = N // k; c = np.ones((N, N, 3)) * .8; h = np.ones((N, N))
    pin = fn(N, .4, 51) > .8
    c[pin] *= .55
    for i in range(k):
        c[i*s:i*s+4, :] = .35; c[:, i*s:i*s+4] = .35; h[i*s:i*s+4, :] = 0; h[:, i*s:i*s+4] = 0
    st = smooth(fn(N, 2.0, 52), .6, .85) * .7
    c *= (1 - st)[..., None] * np.array([1, .93, .78])
    save_a('ceiling_tile', c); save_n('ceiling_tile', h + pin * -.3, 2)

def fabric():
    y, x = np.mgrid[0:N, 0:N]
    w = (np.sin(x * np.pi / 2) * np.sin(y * np.pi / 2)) * .5 + .5
    n = fn(N, 1.5, 61)
    b = .62 + .18 * w + .15 * (n - .5)
    st = smooth(fn(N, 2.0, 62), .6, .9) * .5
    b *= 1 - st
    save_a('fabric', np.stack([b, b * .98, b * .94], -1)); save_n('fabric', w * .6 + n * .2, 3)

def paper():
    n = fn(N, 1.2, 71); c = np.ones((N, N, 3)) * np.array([.9, .86, .74]) * (.9 + .1 * n)[..., None]
    img = Image.fromarray((c * 255).astype('uint8')); d = ImageDraw.Draw(img); rng = np.random.default_rng(72)
    for yy in range(40, N - 20, 22):
        x = 36
        while x < N - 40:
            l = int(rng.integers(10, 60))
            d.line([(x, yy), (x + l, yy + int(rng.integers(-1, 2)))], fill=(40, 35, 30), width=2); x += l + int(rng.integers(8, 18))
    img.save(R + 'textures/paper_a.png')

def stains():
    for i in range(3):
        n = fn(256, 2.0, 80 + i); yy, xx = np.mgrid[0:256, 0:256]
        r = np.sqrt((xx - 128)**2 + (yy - 128)**2) / 128
        a = smooth(n, .45, .7) * smooth(1 - r, 0, .5)
        rgba = np.zeros((256, 256, 4)); rgba[..., 0] = .07; rgba[..., 1] = .05; rgba[..., 2] = .04; rgba[..., 3] = a * .9
        Image.fromarray((rgba * 255).astype('uint8'), 'RGBA').save(R + 'textures/stain%d.png' % (i + 1))

def face():
    W, H = 256, 320; S = 4
    img = Image.new('RGBA', (W * S, H * S), (0, 0, 0, 0)); d = ImageDraw.Draw(img)
    d.ellipse([20*S, 6*S, 236*S, 314*S], fill=(176, 172, 160, 255))
    for i in range(6):
        d.ellipse([(20 + i*3)*S, (6 + i*3)*S, (236 - i*3)*S, (314 - i*3)*S], outline=(150 - i*6, 146 - i*6, 136 - i*6, 255), width=S*3)
    d.ellipse([34*S, 120*S, 108*S, 190*S], fill=(12, 10, 10, 255))
    d.ellipse([150*S, 108*S, 226*S, 186*S], fill=(10, 8, 8, 255))
    d.ellipse([60*S, 148*S, 70*S, 156*S], fill=(205, 200, 190, 255))
    d.ellipse([186*S, 140*S, 194*S, 146*S], fill=(205, 200, 190, 255))
    d.polygon([(122*S, 200*S), (130*S, 230*S), (140*S, 232*S), (136*S, 200*S)], fill=(140, 136, 126, 255))
    d.line([(52*S, 262*S), (110*S, 270*S), (176*S, 258*S), (208*S, 262*S)], fill=(40, 22, 22, 255), width=S*4)
    img = img.resize((W, H), Image.LANCZOS).filter(ImageFilter.GaussianBlur(.6))
    img.save(R + 'textures/face_a.png')

for f in (plaster, concrete, tile_floor, tile_wall, ceiling, fabric, paper, stains, face, metal):
    f()
wood('wood_floor', 91, (.72, .52, .34), 8)
wood('wood_dark', 95, (.42, .27, .17), 6, True)

L = Image.open('../THE_ATTENDANT_EPISODE_1_LOGO.png').convert('RGB')
L.crop((0, 140, 940, 660)).save(R + 'ui/title_logo.png')
L.crop((930, 0, 1536, 860)).save(R + 'ui/menu_bg.png')
ic = L.crop((900, 120, 1460, 680)).resize((432, 432), Image.LANCZOS)
ic.save(R + 'icons/icon_fg_432.png')
Image.new('RGB', (432, 432), (6, 4, 4)).save(R + 'icons/icon_bg_432.png')
ic.resize((192, 192), Image.LANCZOS).save(R + 'icons/icon_192.png')
ic.resize((256, 256), Image.LANCZOS).save(R + 'icon.png')
print('ok')
