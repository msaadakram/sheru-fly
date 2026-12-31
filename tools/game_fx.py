"""Render original offline game effects. Run from repo root with NumPy."""
from pathlib import Path
import wave
import numpy as np

rate = 32000
rng = np.random.default_rng(811)
t = np.arange(rate) / rate


def sweep(low, high, duration, attack=.005):
    phase = np.cumsum(low + (high-low)*np.minimum(t/duration, 1)) * (2*np.pi/rate)
    return np.sin(phase)*np.minimum(t/attack, 1)*np.exp(-3*t/duration)


def air(duration, width, attack=.01):
    noise = np.convolve(rng.normal(size=rate), np.ones(width)/np.sqrt(width), 'same')
    return noise*np.minimum(t/attack, 1)*np.exp(-4*t/duration)


def delay(x, seconds):
    return np.pad(x, (int(seconds*rate), 0))[:rate]


def ring(freq, duration):
    return sum(sweep(freq*k, freq*k, duration/k**.3, .001)/k for k in (1, 1.49, 2.17, 3.87))


def save(name, signal, length, gain=.78):
    y = signal[:int(length*rate)].copy()
    y[-320:] *= np.linspace(1, 0, 320)
    y *= gain*32767/np.max(np.abs(y))
    with wave.open(str(Path('game')/(name+'.wav')), 'wb') as f:
        f.setparams((1, 2, rate, 0, 'NONE', 'NONE'))
        f.writeframes(y.astype('<i2').tobytes())


for name, pitch, width, tail in [('brick', 490, 4, .37), ('stone', 162, 17, .64)]:
    debris = air(.125, width, .001)+sweep(pitch, 60, .11)
    for j in range(16):
        freq = rng.uniform(.55, 2)*pitch
        chip = air(.065, width, .001)+ring(freq, .08)*.65
        debris += delay(chip, tail*rng.uniform(0, 1)**1.6)*.65
    save(name, debris, tail+.13)
save('steel', ring(513, .68)+ring(876, .35)*.6+air(.075, 2), .74)
save('rubble', air(.77, 64)+air(.49, 7)*.25+sweep(102, 39, .42), .8)
save('draw', sweep(210, 680, .42)*(.7+.3*np.sin(195*t))+air(.39, 8)*.22, .42)
save('release', sweep(600, 80, .16)+air(.35, 9, .055)+.4*ring(247,.19), .43)
save('drop', sweep(840, 170, .36)+delay(air(.09, 10), .25), .38)
save('spring', sweep(340, 86, .41)+.56*sweep(450, 1300, .25), .42)
save('sand', air(.37, 2)*.44+air(.22, 28), .39)
save('pop', sweep(913, 87, .08, .001)+air(.085, 3), .12)
save('wind', air(.65, 26, .18)+air(.62, 4, .16)*.17, .68)
save('pulse', sweep(220, 50, .46)+.4*air(.46, 11)+.38*sweep(677, 110, .28), .51)
save('lift', sweep(240, 1420, .45, .08)+air(.6, 15, .12)*.55, .62)
save('dive', sweep(1210, 109, .4, .11)+air(.48, 6, .085)*.65, .5)
save('magnet', sweep(222, 914, .45)*np.sin(64*t)+sweep(477, 908, .46)*.5, .5)
save('thunder', air(.13, 3, .001)+air(.92, 78)*1.8+delay(air(.6, 37), .18), .95)
save('ring', ring(1319, .43)+.38*sweep(900, 2150, .25), .52)
save('crown', sum(delay(ring(rng.uniform(1420, 3150), .42), rng.uniform(0,.31)) for _ in range(11)), .8)
save('select', sweep(495, 1120, .12)+.26*air(.075, 3), .15, .55)
save('denied', sweep(171, 96, .2)+.33*sweep(346, 197, .17), .22)
save('tick', ring(740, .055)+air(.031, 3), .08, .37)

# A short listening reel, with space between effects. No music.
preview = bytearray()
for name in ('select', 'draw', 'release', 'brick', 'stone', 'steel', 'rubble',
             'spring', 'pop', 'wind', 'pulse', 'lift', 'dive', 'magnet',
             'thunder', 'drop', 'sand', 'denied', 'tick', 'ring', 'crown'):
    with wave.open('game/'+name+'.wav', 'rb') as sample:
        preview.extend(sample.readframes(sample.getnframes()))
        preview.extend(bytes(rate//3))
Path('build').mkdir(exist_ok=True)
with wave.open('build/Effects.wav', 'wb') as output:
    output.setparams((1, 2, rate, 0, 'NONE', 'NONE'))
    output.writeframes(preview)
