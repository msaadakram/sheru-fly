"""Seeded, non-musical impact effects for structural damage."""
import math
import random
import struct
import wave
from pathlib import Path

rate = 22050
rng = random.Random(74)
for material in ("timber", "ice"):
    samples = [0.0] * (rate // 2)
    glass = material == "ice"
    for j in range(12 if glass else 6):
        start = int(rate * 0.19 * (j / 12) ** 1.4)
        frequency = rng.uniform(1500, 5200) if glass else rng.uniform(105, 430)
        decay = rng.uniform(18, 42) if glass else rng.uniform(35, 80)
        for i in range(start, len(samples)):
            t = (i - start) / rate
            ring = math.sin(math.tau * frequency * t)
            crack = rng.uniform(-1, 1) * math.exp(-t * (180 if glass else 85))
            samples[i] += (0.45 * ring + crack) * math.exp(-t * decay) / (1 + j * 0.16)
    factor = 24576 / max(map(abs, samples))
    with wave.open(str(Path("game") / (material + ".wav")), "wb") as out:
        out.setparams((1, 2, rate, 0, "NONE", "NONE"))
        out.writeframes(struct.pack("<%dh" % len(samples), *(int(v * factor) for v in samples)))
