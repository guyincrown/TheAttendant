import numpy as np, wave
SR = 22050
R = '/home/claude/TheAttendant/audio/'
rng = np.random.default_rng(5)

def T(d): return np.linspace(0, d, int(SR * d), endpoint=False)
def noise(d): return rng.normal(size=int(SR * d))
def filt(x, lo=None, hi=None):
    s = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / SR)
    if lo: s[f < lo] = 0
    if hi: s[f > hi] = 0
    return np.fft.irfft(s, len(x))
def norm(x, p=.8): return x / (np.abs(x).max() + 1e-9) * p
def save(name, x):
    x = np.clip(x, -1, 1)
    with wave.open(R + name + '.wav', 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype('<i2').tobytes())
def loop(x, fade=1.0):
    f = int(fade * SR); o = x[:-f].copy()
    o[:f] = o[:f] * np.linspace(0, 1, f) + x[-f:] * np.linspace(1, 0, f); return o
def sine(f, t): return np.sin(2 * np.pi * f * t)

t = T(7); save('amb_hum', norm(loop(sine(50, t) * .5 + sine(100, t) * .25 + sine(150, t) * .08 + filt(noise(7), 40, 400) * .05), .35))
t = T(9); w = filt(noise(9), 150, 900) * (.6 + .4 * sine(.13, t)); save('amb_wind', norm(loop(w, 1.5), .5))
t = T(13)
d = sum(sine(f, t) * a for f, a in [(55, .5), (58.3, .4), (82.4, .25), (116.5, .2), (233, .05)]) * (.7 + .3 * sine(.17, t))
save('amb_drone', norm(loop(d, 2), .55))
t = T(.35); save('drip', norm(sine(1500 - 600 * t * 3, t) * np.exp(-t * 18) + sine(2800, t) * np.exp(-t * 30) * .3, .5))
for i in (1, 2):
    t = T(.3); x = filt(noise(.3), None, 260 + 60 * i) * np.exp(-t * 16) + sine(60 + 8 * i, t) * np.exp(-t * 20); save('step%d' % i, norm(x, .7))
t = T(1.5); fr = 180 + 90 * np.sin(2 * np.pi * .9 * t) + 60 * t
x = (2 * ((np.cumsum(fr) / SR) % 1) - 1) * .3 + filt(noise(1.5), 300, 1800) * .12
save('door_open', norm(filt(x, 80, 2500) * np.sin(np.pi * t / 1.5)**.7, .6))
t = T(.9); save('door_slam', norm(filt(noise(.9), None, 500) * np.exp(-t * 7) + sine(48, t) * np.exp(-t * 6) * 2, .95))
t = T(.5); save('door_locked', norm(filt(noise(.5), 600, 3000) * (np.exp(-(t % .12) * 60) * (t < .25)) + sine(220, t) * np.exp(-t * 20) * .3, .5))
t = T(.5); save('pickup', norm((sine(880, t) + sine(1320, t) * .6 + sine(1760, t) * .3) * np.exp(-t * 7), .5))
t = T(.08); save('click', norm(filt(noise(.08), 1500, 5000) * np.exp(-t * 60), .4))
t = T(.9); b = lambda t0: np.where(t > t0, np.exp(-(t - t0) * 22), 0) * sine(55, t)
save('heartbeat', norm(b(0) + .7 * b(.22), .9))
t = T(6); dr = (2 * ((np.cumsum(38 + 2 * sine(.4, t)) / SR) % 1) - 1) * .35 + sine(1800, t) * .03 * sine(7, t) + sine(1843, t) * .03 * sine(5.5, t) + filt(noise(6), 100, 500) * .1
save('entity_drone', norm(loop(filt(dr, None, 3000), 1.0), .6))
t = T(3.2); br = filt(noise(3.2), 300, 1500) * np.sin(np.pi * (t / 3.2))**2 * (.5 + .5 * sine(.6, t)); save('entity_breath', norm(br, .5))
t = T(2.2); s = sum(sine(f * (1 + .02 * t), t) for f in (220, 233, 311, 466, 1760)) * (np.sin(np.pi * t / 2.2)**2) + filt(noise(2.2), 200, 4000) * .5 * np.sin(np.pi * t / 2.2)
save('sting', norm(s, .95))
t = T(.4); save('flicker', norm(filt(noise(.4), 200, 4000) * ((np.sin(t * 90) > 0) * np.exp(-t * 5)) + sine(100, t) * .3, .6))
t = T(8); pulse = np.where((t * 2.2) % 1 < .12, 1, 0) * np.exp(-((t * 2.2) % 1) * 12)
cm = (sine(55, t) * 1.0 + sine(55 * 1.06, t) * .6) * (.25 + pulse) + filt(noise(8), 2000, 6000) * pulse * .05
save('chase', norm(loop(cm, 1.0), .7))
t = T(5); bl = sum(sine(f, t) * a for f, a in [(98, 1), (196, .6), (294, .4), (392, .25), (588, .1)]) * np.exp(-t * .8); save('bell', norm(bl, .8))
t = T(12); pad = sum(sine(f, t) * a for f, a in [(65.4, .5), (98, .3), (155.6, .2), (233, .1)]) * (.6 + .4 * sine(.1, t)); save('music_end', norm(loop(pad, 2), .5))
t = T(.3); save('ui_hover', norm(sine(440, t) * np.exp(-t * 30), .25))
t = T(1.2); sw = filt(noise(1.2), 100, 600) * np.exp(-t * 3) + sine(35, t) * np.exp(-t * 2); save('power_on', norm(sw, .9))
t = T(1.5); st_ = filt(noise(1.5), 1500, 8000) * np.exp(-t * 2.5); save('steam', norm(st_, .6))
print('done')
