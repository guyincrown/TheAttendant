# Higher quality procedural textures (tileable). Run from project root: python3 tools/gen_tex2.py
import numpy as np, os
from PIL import Image
from scipy.ndimage import gaussian_filter, map_coordinates
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'textures') + '/'

def fn(n, beta, seed, ax=1.0, ay=1.0):
    rng = np.random.default_rng(seed)
    fy = np.fft.fftfreq(n)[:, None] * ay; fx = np.fft.fftfreq(n)[None, :] * ax
    f = np.sqrt(fx**2 + fy**2); f[0, 0] = 1
    s = (rng.normal(size=(n, n)) + 1j * rng.normal(size=(n, n))) / (f**beta); s[0, 0] = 0
    a = np.real(np.fft.ifft2(s)); a -= a.min(); a /= a.max(); return a

def sm(x, a, b):
    t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)

def blur(x, s): return gaussian_filter(x, s, mode='wrap')

def save_a(name, rgb):
    Image.fromarray((np.clip(rgb, 0, 1) * 255).astype('uint8')).save(R + name + '_a.png', optimize=True)

def save_n(name, h, k):
    h = blur(h, 1.1)
    gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * k; gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * k
    l = np.sqrt(gx**2 + gy**2 + 1)
    n = np.stack([-gx / l, gy / l, 1 / l], -1) * .5 + .5
    Image.fromarray((n * 255).astype('uint8')).save(R + name + '_n.png', optimize=True)

def grain(n, seed, amt):  # fine film-like grain, keeps surfaces from looking flat/plastic
    return (np.random.default_rng(seed).normal(0, 1, (n, n)) * amt * 0.2)

def cracks(n, seed, thr=0.012, scale=1.0):
    a = blur(fn(n, 2.6, seed), 1.5)
    a = (a - a.min()) / (a.max() - a.min())
    c = np.abs(a - .5)
    return (1 - sm(c, 0, thr * scale * .35)) * sm(fn(n, 2.0, seed + 7), .55, .7)

def plaster(N=1024):
    n1 = fn(N, 2.3, 1); n2 = fn(N, 1.5, 2); n3 = fn(N, 2.1, 3); fine = fn(N, 0.9, 4)
    drip = fn(N, 2.6, 5, ax=.25, ay=5.0)
    base = .74 + .13 * (n1 - .5) + .06 * (fine - .5)
    c = np.stack([base, base * .965, base * .86], -1)
    water = sm(drip, .6, .95) * (.15 + .35 * n3)
    c *= (1 - water * .6)[..., None] * np.array([1, .95, .85])
    mold = sm(n3 * .6 + n2 * .4, .66, .85) * .35
    c = c * (1 - mold[..., None]) + mold[..., None] * np.array([.17, .2, .13])
    peel = sm(n2, .8, .83) * .6; edge = peel - sm(n2, .83, .87)
    c = c * (1 - peel[..., None] * .5) + edge[..., None] * .25
    cr = cracks(N, 7, .008)
    c *= (1 - cr * .7)[..., None]
    c += grain(N, 9, .012)[..., None]
    save_a('plaster', c)
    save_n('plaster', n1 * .3 + fine * .25 + peel * .8 - cr * .5, 7)

def concrete(N=1024):
    n = fn(N, 2.0, 11); m = fn(N, 1.3, 12); p = fn(N, .7, 13); fine = fn(N, .8, 14)
    b = .52 + .16 * (n - .5) + .08 * (m - .5) + .09 * (fine - .5)
    pits = sm(p, .87, .92); b *= 1 - pits * .55
    form = np.zeros((N, N)); k = 4; s = N // k
    for i in range(k): form[i * s:i * s + 3, :] = 1; form[:, i * s:i * s + 3] = 1
    b *= 1 - form * .4
    st = sm(fn(N, 2.5, 15, .3, 4.0), .6, .95) * .22; b *= 1 - st
    cr = cracks(N, 16, .006); b *= 1 - cr * .6
    b += grain(N, 17, .015)
    save_a('concrete', np.stack([b, b, b * 1.02], -1))
    save_n('concrete', n * .5 + fine * .3 + pits * -.6 - form * .6 - cr * .5, 6)

def tile_floor(N=1024):
    k = 8; s = N // k; rng = np.random.default_rng(21)
    h = np.zeros((N, N)); c = np.zeros((N, N, 3))
    dirt = fn(N, 2.0, 22); d2 = fn(N, 1.1, 23); wear = fn(N, 1.6, 24)
    for i in range(k):
        for j in range(k):
            v = .7 + rng.random() * .14 - (.05 if (i + j) % 2 else 0)
            tint = np.array([1, .99 - rng.random() * .03, .92 - rng.random() * .04])
            c[i*s:(i+1)*s, j*s:(j+1)*s] = v * tint
            h[i*s:(i+1)*s, j*s:(j+1)*s] = 1
    g = 5
    gm = np.zeros((N, N))
    for i in range(k): gm[i*s:i*s+g, :] = 1; gm[:, i*s:i*s+g] = 1
    grout = np.array([.2, .19, .16])
    c = c * (1 - gm[..., None]) + gm[..., None] * grout * (1 - sm(dirt, .4, .8) * .3)[..., None]
    h[gm > 0] = 0
    c *= (1 - sm(dirt, .5, 1.0) * .3)[..., None] * (1 - sm(d2, .7, .95) * .2)[..., None]
    c *= (1 - sm(wear, .75, .95) * .15)[..., None]
    scr = cracks(N, 25, .004, 1.0); c *= (1 - scr * .45)[..., None]
    c += grain(N, 26, .01)[..., None]
    save_a('tile_floor', c); save_n('tile_floor', blur(h, 1.2) * .9 + d2 * .1 - scr * .3, 4)

def tile_wall(N=512):
    k = 16; s = N // k; h = np.zeros((N, N)); c = np.zeros((N, N, 3)); rng = np.random.default_rng(31)
    for i in range(k):
        for j in range(k):
            v = .8 + rng.random() * .1; c[i*s:(i+1)*s, j*s:(j+1)*s] = v; h[i*s:(i+1)*s, j*s:(j+1)*s] = 1
    gm = np.zeros((N, N))
    for i in range(k): gm[i*s:i*s+3, :] = 1; gm[:, i*s:i*s+3] = 1
    c = c * (1 - gm[..., None]) + gm[..., None] * .42
    h[gm > 0] = 0
    st = sm(fn(N, 2.4, 32, .3, 4), .45, .85) * .65
    c *= (1 - st)[..., None] * np.array([1, .96, .86])
    cr = cracks(N, 33, .005); c *= (1 - cr * .5)[..., None]
    c += grain(N, 34, .01)[..., None]
    save_a('tile_wall', c); save_n('tile_wall', blur(h, 1) - cr * .3, 3)

def wood(name, seed, base, planks=8, N=1024, vertical=False):
    rng = np.random.default_rng(seed)
    g = fn(N, 1.3, seed, ax=14.0, ay=.05); rings = fn(N, 1.6, seed + 3, ax=22.0, ay=.04)
    g2 = fn(N, 1.4, seed + 1); fine = fn(N, 1.0, seed + 5, ax=8.0, ay=.15)
    c = np.zeros((N, N, 3)); h = np.zeros((N, N)); s = N // planks
    streak = sm(rings, .2, .8)
    for i in range(planks):
        v = .62 + rng.random() * .25; off = rng.random()
        sl = slice(i * s, (i + 1) * s)
        c[sl] = v * (np.roll(streak, int(off * N), 1)[sl, :, None] * .5 + .65)
        h[sl] = 1
    c = c * (.75 + .35 * g[..., None]) * np.array(base)
    fl = fn(N, 0.6, seed + 6, ax=30.0, ay=.03)
    c *= (.8 + .35 * fl[..., None]) * (.92 + .1 * fine[..., None])
    gm = np.zeros((N, N))
    for i in range(planks): gm[i * s:i * s + 4, :] = 1
    c *= (1 - gm[..., None] * .8); h[gm > 0] = 0
    c *= (1 - sm(g2, .7, .95) * .2)[..., None]
    sc = cracks(N, seed + 9, .004) * 0; 
    c += grain(N, seed + 11, .008)[..., None]
    if vertical:
        c = np.transpose(c, (1, 0, 2)); h = h.T; g = g.T
    save_a(name, c); save_n(name, h * .5 + g * .35 + fine * .2 - sc * .3, 3)

def metal(N=512):
    n = fn(N, 2.0, 41); br = fn(N, 1.4, 42, ax=4, ay=.2); rust = sm(fn(N, 2.2, 43) * .7 + fn(N, 1.0, 44) * .3, .48, .68)
    b = .32 + .14 * (br - .5) + .1 * (n - .5)
    c = np.stack([b, b, b * 1.05], -1)
    rc = np.stack([.5 + .22 * n, .25 + .12 * n, .09 * np.ones_like(n)], -1)
    c = c * (1 - rust[..., None]) + rc * rust[..., None]
    rivet = np.zeros((N, N))
    c += grain(N, 45, .015)[..., None]
    save_a('metal_rust', c); save_n('metal_rust', br * .3 + rust * .8 + n * .25, 5)

def ceiling(N=1024):
    k = 4; s = N // k; c = np.ones((N, N, 3)) * .78; h = np.ones((N, N))
    pin = fn(N, .35, 51) > .78; c[pin] *= .5
    fis = cracks(N, 53, .01); c *= (1 - fis * .35)[..., None]
    for i in range(k): c[i*s:i*s+6, :] = .3; c[:, i*s:i*s+6] = .3; h[i*s:i*s+6, :] = 0; h[:, i*s:i*s+6] = 0
    st = sm(fn(N, 2.0, 52), .55, .85) * .75; c *= (1 - st)[..., None] * np.array([1, .92, .76])
    c += grain(N, 54, .01)[..., None]
    save_a('ceiling_tile', c); save_n('ceiling_tile', blur(h, 1) + pin * -.4, 3)

def fabric(N=512):
    y, x = np.mgrid[0:N, 0:N]
    w = (np.sin(x * np.pi / 2) * np.sin(y * np.pi / 2)) * .5 + .5
    n = fn(N, 1.5, 61); b = .6 + .2 * w + .14 * (n - .5)
    b *= 1 - sm(fn(N, 2.0, 62), .55, .9) * .5
    b += grain(N, 63, .02)
    save_a('fabric', np.stack([b, b * .98, b * .94], -1)); save_n('fabric', w * .6 + n * .2, 3)

if __name__ == '__main__':
    os.makedirs(R, exist_ok=True)
    plaster(); concrete(); tile_floor(); tile_wall()
    wood('wood_floor', 91, (1.0, .82, .6)); wood('wood_dark', 101, (.62, .46, .34))
    metal(); ceiling(); fabric()
    print('done')
