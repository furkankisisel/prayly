"""Synthesises the notification sounds. Needs numpy and ffmpeg.

    python scripts/make_sounds.py

Every sound is made here from scratch, so there is nothing to license. The
same file goes to assets/ (preview in the app) and res/raw (Android plays
notification sounds from there).
"""
import os
import subprocess
import wave

import numpy as np

SR = 44100
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
OUT = [os.path.join(ROOT, 'assets', 'sounds'),
       os.path.join(ROOT, 'android', 'app', 'src', 'main', 'res', 'raw')]
rng = np.random.default_rng(7)

# A4 = 440. Quarter-tone steps allow the neutral intervals of makam music.
hz = lambda semis: 440.0 * 2 ** (semis / 12)


def t(sec):
    return np.arange(int(sec * SR)) / SR


def place(parts, tail=0.0):
    """Mixes (start seconds, signal) pairs into one track."""
    end = max(int(s * SR) + len(x) for s, x in parts) + int(tail * SR)
    out = np.zeros(end)
    for s, x in parts:
        i = int(s * SR)
        out[i:i + len(x)] += x
    return out


def band(x, lo, hi):
    """Brick-ish band-pass in the frequency domain with soft shoulders."""
    f = np.fft.rfftfreq(len(x), 1 / SR)
    gain = 1 / (1 + (lo / np.maximum(f, 1)) ** 6) / (1 + (f / hi) ** 6)
    return np.fft.irfft(np.fft.rfft(x) * gain, len(x))


def room(x, sec=1.6, wet=.25, bright=5000):
    """Reverb: convolution with decaying, slightly dark noise."""
    n = int(sec * SR)
    ir = rng.standard_normal(n) * np.exp(-6.9 * np.arange(n) / n)
    ir[:int(.012 * SR)] = 0
    ir = band(ir, 180, bright)
    ir /= np.sqrt(np.sum(ir ** 2))
    size = len(x) + n
    tail = np.fft.irfft(np.fft.rfft(x, size) * np.fft.rfft(ir, size), size)
    return np.concatenate([x, np.zeros(n)]) * (1 - wet) + tail * wet


def pluck(f, sec, damp=.996, bright=.5, pos=.18):
    """Karplus-Strong string, picked at [pos] of its length."""
    size = round(SR / f - .5)
    # The loop averages two samples, so it is half a sample longer than the
    # buffer. The small rest of the tuning is done by resampling.
    ratio = f * (size + .5) / SR
    n = int(sec * SR)
    total = int(n * ratio) + 2
    buf = rng.uniform(-1, 1, size)
    for _ in range(int((1 - bright) * 8)):
        buf = (buf + np.roll(buf, 1)) / 2
    buf = buf - np.roll(buf, int(size * pos))
    out = np.empty(total)
    prev = 0.0
    for i in range(total):
        j = i % size
        cur = buf[j]
        out[i] = cur
        buf[j] = damp * .5 * (cur + prev)
        prev = cur
    out = np.interp(np.arange(n) * ratio, np.arange(total), out)
    return out / np.max(np.abs(out))


def bell(f, sec, partials, decay):
    x = t(sec)
    y = sum(a * np.sin(2 * np.pi * f * r * x + p) * np.exp(-x * d * decay)
            for r, a, d, p in partials)
    return y * np.minimum(1, x / .003)


def ney(notes, breath=.16):
    """One breath across [notes]: (semitone, seconds), gliding between them."""
    sec = sum(d for _, d in notes)
    n = int(sec * SR)
    pitch = np.empty(n)
    swell = np.empty(n)
    i = 0
    for k, (s, d) in enumerate(notes):
        m = min(int(d * SR), n - i)
        pitch[i:i + m] = s
        u = np.linspace(0, 1, m)
        swell[i:i + m] = .78 + .22 * np.sin(np.pi * u)
        i += m
    pitch[i:] = notes[-1][0]
    swell[i:] = swell[i - 1] if i else 1
    k = int(.07 * SR)
    win = np.hanning(k) / np.hanning(k).sum()
    pitch = np.convolve(np.pad(pitch, k, mode='edge'), win, 'same')[k:-k]
    swell = np.convolve(np.pad(swell, k, mode='edge'), win, 'same')[k:-k]
    x = np.arange(n) / SR
    vib = .16 * np.sin(2 * np.pi * 5.1 * x) * np.clip((x - .5) / 1.2, 0, 1)
    f = hz(pitch + vib)
    ph = 2 * np.pi * np.cumsum(f) / SR
    tone = (np.sin(ph) + .42 * np.sin(2 * ph + .4) + .2 * np.sin(3 * ph + 1)
            + .07 * np.sin(4 * ph) + .03 * np.sin(5 * ph))
    air = band(rng.standard_normal(n), 900, 5200)
    air /= np.max(np.abs(air))
    # Breath noise follows the tone's cycle, which is what makes it a reed.
    y = tone * .55 + air * breath * (.6 + .4 * np.sin(ph))
    env = np.minimum(1, x / .18) * np.minimum(1, (sec - x) / .45)
    return y * swell * np.clip(env, 0, 1) ** 1.3


def square(f, sec, duty=.5):
    x = t(sec)
    # Band-limited, so the 8-bit voice stays soft.
    y = sum(np.sin(2 * np.pi * f * k * x) * np.sin(np.pi * k * duty) / k
            for k in range(1, 9) if f * k < 9000)
    return y * np.minimum(1, x / .004) * np.exp(-x * 5)


def sound_ney():
    return room(ney([(-7, .55), (-6, .4), (-2, .9), (-3.5, .35), (-6, .35), (-7, 1.5)]), 2.2, .34)


def sound_long_ney():
    """About 20 seconds, for people who miss short sounds."""
    a = ney([(-7, 1.2), (-5, .5), (-3.5, .5), (-2, 2.2)])
    b = ney([(0, .8), (-2, .5), (-3.5, .5), (-2, .5), (-5, 1.8)])
    c = ney([(-3.5, .6), (-2, .5), (0, 1.3), (1, .4), (0, .5), (-2, 1.4)])
    d = ney([(-2, .5), (-3.5, .6), (-5, .6), (-7, 2.8)])
    drone = t(19.5)
    low = (np.sin(2 * np.pi * hz(-19) * drone) + .4 * np.sin(2 * np.pi * hz(-12) * drone)) * .1
    low *= np.clip(drone / 2, 0, 1) * np.clip((19.5 - drone) / 3, 0, 1)
    return room(place([(0, low), (.3, a), (5.2, b), (9.8, c), (15, d)]), 2.8, .36)


def sound_kanun():
    notes = [-9, -5, -2, 3, 1.5, 3, 7]
    times = [0, .13, .26, .39, .62, .75, .92]
    parts = []
    for s, at in zip(notes, times):
        for detune in (-.05, 0, .05):  # a kanun has three strings per note
            parts.append((at + abs(detune) * .04, pluck(hz(s + detune), 2.4, .9985, .95, .12) * .4))
    return room(place(parts), 1.5, .2, 8000)


def sound_ud():
    notes = [(-17, 0), (-12, .42), (-11, .68), (-8, .94), (-11, 1.2), (-12, 1.5)]
    return room(place([(at, pluck(hz(s), 2.6, .9975, .35, .22) * (.95 if i == 0 else .75))
                       for i, (s, at) in enumerate(notes)]), 1.3, .2, 4200)


def sound_glass():
    p = [(1, 1, 1, 0), (2.76, .45, 1.9, 1), (5.4, .22, 3.2, 2), (8.9, .08, 5, 0)]
    return room(place([(at, bell(hz(s), 3, p, 1.7) * v)
                       for s, at, v in [(10, 0, .8), (15, .2, .7), (19, .42, .9)]]), 2, .26, 9000)


def sound_bowl():
    # Pairs of close partials beat against each other like a struck bowl.
    p = [(1, 1, .5, 0), (1.004, .8, .5, 1), (2.71, .5, .9, 0), (2.722, .4, .9, 2),
         (5.12, .18, 1.8, 1), (8.1, .06, 3, 0)]
    return room(bell(hz(-17), 6.5, p, 1.1), 2, .2)


def sound_kalimba():
    p = [(1, 1, 1, 0), (2, .12, 1.4, 0), (5.43, .2, 5, 1), (9.1, .06, 9, 0)]
    notes = [(-5, 0), (2, .18), (4, .36), (7, .54), (4, .9), (11, 1.08)]
    return room(place([(at, bell(hz(s), 1.9, p, 3.2) * .8) for s, at in notes]), 1.2, .18, 6000)


def sound_water():
    parts = []
    for at, f, v in [(0, 620, .8), (.34, 830, .6), (.52, 540, .9), (1.05, 980, .5), (1.2, 700, .8)]:
        x = t(.34)
        sweep = f * (1 + .9 * np.exp(-x * 4) * x / .12)
        y = np.sin(2 * np.pi * np.cumsum(sweep) / SR) * np.exp(-x * 17) * np.minimum(1, x / .002)
        parts.append((at, y * v))
    return room(place(parts), 1.9, .34, 6500)


def sound_birds():
    def chirp(f0, f1, sec, trill=0):
        x = t(sec)
        u = x / sec
        f = f0 + (f1 - f0) * u + trill * np.sin(2 * np.pi * 27 * x)
        ph = 2 * np.pi * np.cumsum(f) / SR
        return (np.sin(ph) + .15 * np.sin(2 * ph)) * np.sin(np.pi * u) ** .7

    parts = []
    for at, *c in [(0, 2900, 3700, .13), (.18, 3600, 2800, .16), (.4, 2900, 3700, .13),
                   (.58, 3600, 2700, .18), (1.15, 3300, 3350, .42, 330),
                   (1.85, 2500, 3300, .12), (2.0, 3400, 2900, .2)]:
        parts.append((at, chirp(*c) * .6))
    for at, *c in [(.8, 2100, 2350, .2), (1.6, 2350, 2050, .24)]:  # further away
        parts.append((at, chirp(*c) * .22))
    return room(place(parts), 1.8, .3, 7000)


def sound_chimes():
    p = [(1, 1, 1, 0), (2.76, .35, 1.6, 1), (5.4, .15, 2.6, 0)]
    scale = [7, 9, 12, 14, 16, 19, 21]
    parts, at = [], 0.0
    for k in range(11):
        s = scale[int(rng.integers(len(scale)))]
        parts.append((at, bell(hz(s), 2.6, p, 2) * rng.uniform(.3, .7)))
        at += rng.uniform(.06, .3)
    return room(place(parts), 2.2, .28, 9000)


def sound_pixel():
    tune = [(-2, .14), (2, .14), (5, .14), (10, .3), (9, .14), (5, .14), (10, .55)]
    parts, at = [], 0.0
    for s, d in tune:
        parts += [(at, square(hz(s), d + .35, .5) * .6), (at + .16, square(hz(s), d + .3, .25) * .16)]
        at += d
    for s, b in [(-26 + 12, 0), (-19 + 12, .42), (-26 + 12, 1.0)]:
        x = t(.5)
        parts.append((b, np.arcsin(np.sin(2 * np.pi * hz(s) * x)) * .45 * np.exp(-x * 4)))
    return room(place(parts), .8, .1, 7000)


def sound_drum():
    """The Ramadan drummer: dum, dum, dum-te-ke dum."""
    def dum(v):
        x = t(.7)
        f = 62 + 70 * np.exp(-x * 26)
        body = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-x * 6.5)
        # Small speakers cannot play 62 Hz; the overtones carry the beat.
        upper = np.sin(2 * np.pi * np.cumsum(f * 2.9) / SR) * np.exp(-x * 13) * .55
        skin = band(rng.standard_normal(len(x)), 250, 1800) * np.exp(-x * 55) * .5
        return (body + upper + skin) * v

    def te(v):
        x = t(.16)
        return band(rng.standard_normal(len(x)), 900, 5000) * np.exp(-x * 60) * v

    beat = .3
    parts = []
    for bar in (0, 4):
        for b, hit in [(0, dum(1)), (1, dum(.8)), (2, dum(1)), (2.5, te(.9)), (2.75, te(.7)), (3, dum(.9))]:
            parts.append(((bar + b) * beat, hit))
    return room(place(parts), .9, .16, 4000)


def save(name, x):
    x = np.trim_zeros(x)
    loud = np.abs(x) > 10 ** (-60 / 20) * np.max(np.abs(x))
    x = x[:len(loud) - int(np.argmax(loud[::-1]))]
    x = band(x - x.mean(), 45, 15000)
    # Even out loudness, then keep peaks below full scale.
    frames = x[:len(x) // 2205 * 2205].reshape(-1, 2205)
    rms = np.sqrt((frames ** 2).mean(1))
    x = x / np.sqrt(np.mean(np.sort(rms)[-max(4, len(rms) // 4):] ** 2)) * .2
    x = np.tanh(x * 1.1)
    x *= min(1, .86 / np.max(np.abs(x)))
    fade = int(.04 * SR)
    x[-fade:] *= np.linspace(1, 0, fade)
    tmp = os.path.join(ROOT, 'build', name + '.wav')
    os.makedirs(os.path.dirname(tmp), exist_ok=True)
    with wave.open(tmp, 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((x * 32767).astype('<i2').tobytes())
    for d in OUT:
        subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', tmp, '-c:a', 'libvorbis',
                        '-q:a', '5', os.path.join(d, name + '.ogg')], check=True)
    print(f'{name:18} {len(x) / SR:5.1f} s  peak {np.max(np.abs(x)):.2f}  rms {np.sqrt(np.mean(x ** 2)):.3f}')
    os.remove(tmp)
    return x


if __name__ == '__main__':
    for key, make in list(globals().items()):
        if key.startswith('sound_'):
            save(key, make())
