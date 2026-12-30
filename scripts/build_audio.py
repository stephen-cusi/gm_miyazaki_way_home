import math
import os
import random
import struct
import wave

SR = 44100
OUT_DIR = r"C:\Users\chihaya\.gemini\antigravity\scratch\gm_miyazaki_way_home\build_out\sound\miyazaki_home"
os.makedirs(OUT_DIR, exist_ok=True)

NOTE_MAP = {
    "C": 0, "C#": 1, "Db": 1, "D": 2, "D#": 3, "Eb": 3, "E": 4,
    "F": 5, "F#": 6, "Gb": 6, "G": 7, "G#": 8, "Ab": 8, "A": 9,
    "A#": 10, "Bb": 10, "B": 11,
}

def freq(name: str) -> float:
    if name in ("R", "-"):
        return 0.0
    if len(name) >= 3 and name[1] in ("#", "b"):
        pitch, octave = name[:2], int(name[2:])
    else:
        pitch, octave = name[:1], int(name[1:])
    midi = (octave + 1) * 12 + NOTE_MAP[pitch]
    return 440.0 * (2.0 ** ((midi - 69) / 12.0))

def make_buffers(seconds: float):
    n = int(round(seconds * SR))
    return [0.0] * n, [0.0] * n

def add_note_stereo(L, R, start_s, dur_s, fn, amp=0.25, pan=0.0, wrap=False):
    n = len(L)
    i0 = int(start_s * SR)
    length = int(dur_s * SR)
    gl = amp * math.cos((pan + 1.0) * math.pi * 0.25)
    gr = amp * math.sin((pan + 1.0) * math.pi * 0.25)
    for k in range(length):
        t = k / SR
        v = fn(t, dur_s)
        idx = i0 + k
        if wrap:
            idx %= n
        elif idx >= n or idx < 0:
            continue
        L[idx] += v * gl
        R[idx] += v * gr

def apply_lowpass(L, R, alpha=0.42):
    # Gentle warm one-pole lowpass to smooth harsh high harmonics
    yl = yr = 0.0
    inv = 1.0 - alpha
    for i in range(len(L)):
        yl = yl * inv + L[i] * alpha
        yr = yr * inv + R[i] * alpha
        L[i] = yl
        R[i] = yr
    return L, R

def apply_reverb(L, R, delays_ms=(53, 97, 163, 271), decay=0.40, wet=0.30):
    n = len(L)
    outL = list(L)
    outR = list(R)
    for d_idx, ms in enumerate(delays_ms):
        d = int(ms * SR / 1000)
        g = decay * (0.84 ** d_idx)
        bufL = [0.0] * d
        bufR = [0.0] * d
        lpL = lpR = 0.0
        p = 0
        for i in range(n):
            yl = bufL[p]
            yr = bufR[p]
            # Damped reverb feedback tail (sounds like warm stone cathedral, zero metallic ring!)
            lpL = lpL * 0.45 + yl * 0.55
            lpR = lpR * 0.45 + yr * 0.55
            bufL[p] = L[i] + lpR * g * 0.72 + lpL * g * 0.28
            bufR[p] = R[i] + lpL * g * 0.72 + lpR * g * 0.28
            outL[i] += lpL * wet
            outR[i] += lpR * wet
            p += 1
            if p >= d:
                p = 0
    return outL, outR

def apply_loop_crossfade(L, R, fade_s=0.45):
    n = len(L)
    m = min(int(fade_s * SR), n // 8)
    for i in range(m):
        a = i / m
        L[i] = L[i] * a + L[n - m + i] * (1.0 - a)
        R[i] = R[i] * a + R[n - m + i] * (1.0 - a)
    return L[:n - m], R[:n - m]

def save_wav(path, L, R, peak=0.80):
    n = len(L)
    mx = 1e-6
    for i in range(n):
        a = abs(L[i])
        b = abs(R[i])
        if a > mx:
            mx = a
        if b > mx:
            mx = b
    scale = (peak * 32767.0) / mx
    frames = bytearray(n * 4)
    sq_sum = 0.0
    max_s = 0
    pack_into = struct.pack_into
    for i in range(n):
        sl = int(max(-32767, min(32767, round(L[i] * scale))))
        sr_ = int(max(-32767, min(32767, round(R[i] * scale))))
        pack_into("<hh", frames, i * 4, sl, sr_)
        sq_sum += sl * sl + sr_ * sr_
        if abs(sl) > max_s:
            max_s = abs(sl)
        if abs(sr_) > max_s:
            max_s = abs(sr_)
    with wave.open(path, "wb") as wf:
        wf.setnchannels(2)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        wf.writeframes(frames)
    rms = math.sqrt(sq_sum / (2.0 * max(1, n))) / 32767.0
    print(f"OK WAV: {os.path.basename(path)} ({n / SR:.2f}s, rms={rms:.3f}, max={max_s})")

# Track 1: 《三百六十五里受苦路》 V2 - warmer acoustic folk strings + smooth breathy woodwind lead
def build_bgm_365():
    bpm = 94.0
    beat = 60.0 / bpm
    total_beats = 64
    dur = total_beats * beat
    tail = 0.45
    L, R = make_buffers(dur + tail)
    rng = random.Random(365)
    tau = 2.0 * math.pi

    chords = [
        ("D3", ["D4", "F4", "A4"]), ("Bb2", ["D4", "F4", "Bb4"]),
        ("C3", ["E4", "G4", "C5"]), ("F3", ["F4", "A4", "C5"]),
        ("G2", ["D4", "G4", "Bb4"]), ("D3", ["D4", "F4", "A4"]),
        ("A2", ["C#4", "E4", "A4"]), ("D3", ["D4", "F4", "A4"]),
        ("F3", ["F4", "A4", "C5"]), ("C3", ["E4", "G4", "C5"]),
        ("D3", ["D4", "F4", "A4"]), ("Bb2", ["D4", "F4", "Bb4"]),
        ("G2", ["D4", "G4", "Bb4"]), ("D3", ["D4", "F4", "A4"]),
        ("A2", ["E4", "G4", "A4"]), ("D3", ["D4", "F4", "A4"]),
    ]
    melody = [
        (0, 1.5, "A4"), (1.5, 0.5, "G4"), (2, 1, "F4"), (3, 1, "D4"),
        (4, 1.5, "F4"), (5.5, 0.5, "G4"), (6, 2, "A4"),
        (8, 1.5, "C5"), (9.5, 0.5, "A4"), (10, 1, "G4"), (11, 1, "F4"),
        (12, 3, "A4"), (15, 1, "G4"),
        (16, 1.5, "Bb4"), (17.5, 0.5, "A4"), (18, 1, "G4"), (19, 1, "F4"),
        (20, 1.5, "D4"), (21.5, 0.5, "F4"), (22, 2, "G4"),
        (24, 1.5, "A4"), (25.5, 0.5, "G4"), (26, 1, "E4"), (27, 1, "C#4"),
        (28, 3.5, "D4"),
        (32, 1, "C5"), (33, 1, "D5"), (34, 1.5, "F5"), (35.5, 0.5, "D5"),
        (36, 1.5, "C5"), (37.5, 0.5, "A4"), (38, 2, "G4"),
        (40, 1, "A4"), (41, 1, "C5"), (42, 1.5, "D5"), (43.5, 0.5, "C5"),
        (44, 1.5, "Bb4"), (45.5, 0.5, "A4"), (46, 2, "F4"),
        (48, 1.5, "G4"), (49.5, 0.5, "F4"), (50, 1, "D4"), (51, 1, "F4"),
        (52, 1.5, "A4"), (53.5, 0.5, "G4"), (54, 2, "F4"),
        (56, 1, "E4"), (57, 1, "G4"), (58, 1.5, "A4"), (59.5, 0.5, "G4"),
        (60, 3.8, "D4"),
    ]

    for bar, (bass_n, triad) in enumerate(chords):
        t0 = bar * 4.0 * beat
        bf = freq(bass_n)
        # Warm cello/acoustic bass pad
        for idx, pn in enumerate([bass_n] + triad[:1]):
            pf = freq(pn)
            add_note_stereo(
                L, R, t0, 4.2 * beat,
                lambda t, d, f=pf: (math.sin(tau * f * t) + 0.16 * math.sin(tau * f * 1.0025 * t) + 0.10 * math.sin(tau * 2 * f * t))
                * min(1.0, t / 0.35) * min(1.0, max(0.0, (d - t) / 0.5)),
                amp=0.075, pan=-0.18 + idx * 0.36, wrap=True,
            )
        # Trudging bass pluck
        for off in (0.0, 2.0):
            f_use = bf if off == 0.0 else bf * 1.498
            add_note_stereo(
                L, R, t0 + off * beat, beat * 1.9,
                lambda t, d, f=f_use: (math.sin(tau * f * t) + 0.28 * math.sin(tau * 2 * f * t) * math.exp(-t * 2.5))
                * min(1.0, t / 0.018) * math.exp(-t * 2.0),
                amp=0.19, pan=-0.08, wrap=True,
            )
        # Warm nylon guitar arpeggio
        arp = [triad[0], triad[1], triad[2], triad[1], triad[0], triad[2], triad[1], triad[2]]
        for idx, gn in enumerate(arp):
            gf = freq(gn)
            pan = -0.38 if idx % 2 == 0 else 0.38
            add_note_stereo(
                L, R, t0 + idx * 0.5 * beat, beat * 1.55,
                lambda t, d, f=gf: (
                    math.sin(tau * f * t)
                    + 0.36 * math.sin(tau * 2 * f * t) * math.exp(-t * 2.6)
                    + 0.14 * math.sin(tau * 3 * f * t) * math.exp(-t * 4.5)
                ) * min(1.0, t / 0.010) * math.exp(-t * 2.4),
                amp=0.10, pan=pan, wrap=True,
            )
        # Gentle muffled frame drum
        add_note_stereo(
            L, R, t0, 0.26,
            lambda t, d: math.sin(tau * (90.0 * math.exp(-t * 14.0) + 42.0) * t) * math.exp(-t * 13.0),
            amp=0.19, pan=0.0, wrap=True,
        )
        add_note_stereo(
            L, R, t0 + 2.0 * beat, 0.22,
            lambda t, d: math.sin(tau * (82.0 * math.exp(-t * 16.0) + 44.0) * t) * math.exp(-t * 15.0),
            amp=0.13, pan=0.0, wrap=True,
        )
        for off in (1.0, 3.0):
            s = rng.random()
            add_note_stereo(
                L, R, t0 + off * beat, 0.09,
                lambda t, d, sd=s: (math.sin(t * 16100.0 + sd * 30.0) * 0.4 + math.sin(t * 9200.0 + sd * 14.0) * 0.3)
                * min(1.0, t / 0.008) * math.exp(-t * 32.0),
                amp=0.045, pan=0.12, wrap=True,
            )

    # Smooth expressive flute/erhu hybrid lead
    for start_b, dur_b, note in melody:
        nf = freq(note)
        dur_s = dur_b * beat
        def lead_fn(t, d, f=nf):
            vib = 1.0 + 0.0065 * math.sin(tau * 5.1 * t) * min(1.0, t / 0.22)
            ph = tau * f * vib * t
            sig = (
                0.76 * math.sin(ph)
                + 0.20 * math.sin(2.0 * ph) * math.exp(-t * 0.8)
                + 0.07 * math.sin(3.0 * ph) * math.exp(-t * 1.8)
            )
            env = min(1.0, t / 0.07) * min(1.0, max(0.0, (d - t) / 0.12)) * math.exp(-t * 0.45)
            return sig * env
        add_note_stereo(L, R, start_b * beat, dur_s + 0.12, lead_fn, amp=0.22, pan=0.04, wrap=True)

    L, R = apply_lowpass(L, R, alpha=0.38)
    L, R = apply_reverb(L, R, delays_ms=(71, 127, 211), decay=0.36, wet=0.28)
    L, R = apply_loop_crossfade(L, R, fade_s=tail)
    save_wav(os.path.join(OUT_DIR, "bgm_365_journey.wav"), L, R, peak=0.80)

# Track 2: 《薪王下班路 · 圣咏钢琴》 V2 - warm concert felt piano + choir pad + cathedral bell
def build_bgm_souls_piano():
    dur = 40.0
    tail = 0.55
    L, R = make_buffers(dur + tail)
    tau = 2.0 * math.pi

    prog = [
        ("A2", ["A3", "C4", "E4", "A4"]), ("F2", ["F3", "A3", "C4", "E4"]),
        ("D2", ["D3", "F3", "A3", "D4"]), ("E2", ["E3", "G#3", "B3", "E4"]),
        ("A2", ["A3", "C4", "E4", "B4"]), ("C3", ["C4", "E4", "G4", "B4"]),
        ("G2", ["G3", "B3", "D4", "G4"]), ("E2", ["E3", "G#3", "B3", "D4"]),
    ]
    seg = dur / len(prog)

    def piano_fn(t, d, f):
        sig = (
            math.sin(tau * f * t)
            + 0.34 * math.sin(tau * 2.0 * f * t) * math.exp(-t * 1.6)
            + 0.11 * math.sin(tau * 3.0 * f * t) * math.exp(-t * 3.0)
            + 0.04 * math.sin(tau * 4.0 * f * t) * math.exp(-t * 4.2)
        )
        return sig * min(1.0, t / 0.014) * math.exp(-t * 0.85)

    for idx, (bass, notes) in enumerate(prog):
        t0 = idx * seg
        for p_idx, pn in enumerate([bass] + notes[:2]):
            pf = freq(pn)
            add_note_stereo(
                L, R, t0, seg + 0.8,
                lambda t, d, f=pf: (math.sin(tau * f * t) + 0.18 * math.sin(tau * f * 1.003 * t) + 0.08 * math.sin(tau * 2 * f * t))
                * min(1.0, t / 1.0) * min(1.0, max(0.0, (d - t) / 1.2)),
                amp=0.072, pan=-0.3 + p_idx * 0.3, wrap=True,
            )
        pattern = [notes[0], notes[2], notes[3], notes[1], notes[2], notes[0]]
        for k, kn in enumerate(pattern):
            kf = freq(kn)
            pan = -0.35 + (k % 3) * 0.35
            add_note_stereo(
                L, R, t0 + k * (seg / 6.0), 3.6,
                lambda t, d, f=kf: piano_fn(t, d, f),
                amp=0.19 if k in (0, 2) else 0.14, pan=pan, wrap=True,
            )
        if idx % 2 == 0:
            bf = freq(notes[3]) * 0.5
            add_note_stereo(
                L, R, t0 + 0.1, 4.8,
                lambda t, d, f=bf: (
                    math.sin(tau * f * t)
                    + 0.40 * math.sin(tau * 2.0 * f * t) * math.exp(-t * 1.4)
                    + 0.24 * math.sin(tau * 2.756 * f * t) * math.exp(-t * 2.0)
                ) * min(1.0, t / 0.02) * math.exp(-t * 0.68),
                amp=0.095, pan=0.28 if idx % 4 == 0 else -0.28, wrap=True,
            )

    L, R = apply_lowpass(L, R, alpha=0.34)
    L, R = apply_reverb(L, R, delays_ms=(103, 181, 293, 431), decay=0.46, wet=0.38)
    L, R = apply_loop_crossfade(L, R, fade_s=tail)
    save_wav(os.path.join(OUT_DIR, "bgm_souls_piano.wav"), L, R, peak=0.80)

# Track 3: 《毒沼泽史诗 Boss 战》 V2 - grand gothic pipe organ + dark cello + timpani
def build_bgm_boss():
    bpm = 128.0
    beat = 60.0 / bpm
    total_beats = 64
    dur = total_beats * beat
    tail = 0.4
    L, R = make_buffers(dur + tail)
    tau = 2.0 * math.pi

    chords = [
        ("D2", ["D3", "F3", "A3", "D4"]), ("D2", ["D3", "F3", "A3", "Bb3"]),
        ("Bb1", ["Bb2", "D3", "F3", "Bb3"]), ("A1", ["A2", "C#3", "E3", "A3"]),
        ("G1", ["G2", "Bb2", "D3", "G3"]), ("F1", ["F2", "A2", "C3", "F3"]),
        ("E1", ["E2", "G#2", "B2", "E3"]), ("A1", ["A2", "C#3", "E3", "G3"]),
    ]

    for bar_pair, (bass, notes) in enumerate(chords):
        t0 = bar_pair * 8.0 * beat
        for idx, cn in enumerate(notes):
            cf = freq(cn)
            add_note_stereo(
                L, R, t0, 8.0 * beat + 0.08,
                lambda t, d, f=cf: (0.55 * math.sin(tau * f * t) + 0.34 * math.sin(tau * 2 * f * t)
                + 0.18 * math.sin(tau * 3 * f * t) + 0.10 * math.sin(tau * f * 1.004 * t))
                * min(1.0, t / 0.06) * min(1.0, max(0.0, (d - t) / 0.1)),
                amp=0.088, pan=-0.5 + idx * 0.33, wrap=True,
            )
        ost = [notes[0], notes[2], notes[1], notes[3], notes[0], notes[2], notes[3], notes[2]] * 2
        for k, on in enumerate(ost):
            of = freq(on) * 2.0
            add_note_stereo(
                L, R, t0 + k * 0.5 * beat, 0.46 * beat,
                lambda t, d, f=of: (math.sin(tau * f * t) + 0.42 * math.sin(tau * 2 * f * t) + 0.22 * math.sin(tau * 3 * f * t))
                * min(1.0, t / 0.02) * math.exp(-t * 5.2),
                amp=0.068, pan=-0.28 if k % 2 == 0 else 0.28, wrap=True,
            )
        for tb, a in ((0, 0.30), (1.5, 0.19), (3, 0.26), (4, 0.30), (6, 0.25), (7, 0.20)):
            bf = freq(bass) * 1.15
            add_note_stereo(
                L, R, t0 + tb * beat, 0.58,
                lambda t, d, f=bf: (math.sin(tau * (f * 1.45 * math.exp(-t * 9.0) + f) * t) + 0.24 * math.sin(tau * 2 * f * t) * math.exp(-t * 8.0))
                * math.exp(-t * 5.0),
                amp=a, pan=0.0, wrap=True,
            )

    L, R = apply_lowpass(L, R, alpha=0.40)
    L, R = apply_reverb(L, R, delays_ms=(67, 137, 239), decay=0.42, wet=0.33)
    L, R = apply_loop_crossfade(L, R, fade_s=tail)
    save_wav(os.path.join(OUT_DIR, "bgm_boss_epic.wav"), L, R, peak=0.82)

if __name__ == "__main__":
    build_bgm_365()
    build_bgm_souls_piano()
    build_bgm_boss()
    print("V2 BGM SYNTHESIS COMPLETE")
