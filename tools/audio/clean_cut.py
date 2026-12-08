"""Clean and cut the vending machine sounds (v2: spectral noise removal).

    python -I clean_cut.py <dir with raw/>   ->  <dir>/clean2/*.wav, <dir>/clips2/*.ogg|wav

Per source file:
  1. mono, STFT (4096 / hop 512, Hann)
  2. noise profile = mean power per bin over the quietest 30 % of frames
  3. tonal lines (bins > 6 dB over their neighbourhood in the profile) get extra suppression
  4. spectral subtraction with over-subtraction 2.5, gain floor -30 dB, gain smoothed over time and frequency
     (avoids "musical noise"), high-pass below 140 Hz (rumble; none of the events need it)
  5. overlap-add back
Then each clip: cut with pre-roll, fade in 4 ms / out 60 ms, peak-normalize to -1 dBFS, mono 44.1 kHz ogg q6.
"""
import os, re, subprocess, sys, wave
import numpy as np

D = sys.argv[1] if __name__ == "__main__" else ""
RAW = {
    "a": "83189__ah107825__vending-refund-1.wav",       # CC0, ah107825
    "b": "84713__cmusounddesign__vending.wav",          # CC-BY 4.0, cmusounddesign
    "c": "84872__cmusounddesign__vending-machine.wav",  # CC-BY 4.0, cmusounddesign
}
CLIPS = {
    "coin_insert_01": ("a", 2.24, 3.62),
    "coin_insert_02": ("a", 7.68, 9.08),
    "coin_insert_03": ("a", 10.47, 11.68),
    "coin_insert_04": ("c", 2.05, 2.97),
    "coin_insert_05": ("c", 9.65, 10.82),
    "knob_01": ("b", 8.34, 8.88),
    "knob_02": ("c", 15.04, 15.88),
    "knob_short_01": ("a", 17.28, 17.47),
    "drop_01": ("b", 8.93, 10.12),
    "drop_02": ("c", 15.88, 16.97),
    "coin_return_01": ("a", 18.02, 20.40),
}
# high-pass per sound type (Hz): coin clinks and clicks live above ~1 kHz, knobs need some body, drops keep the thud
HIGHPASS = [("coin_", 500), ("knob_short", 500), ("knob_", 150), ("drop_", 90)]
N, HOP = 4096, 512
OVERSUB, FLOOR_DB, HP = 2.5, -30.0, 140.0

def load(p):
    w = wave.open(p); n = w.getnframes(); sr = w.getframerate(); ch = w.getnchannels()
    a = np.frombuffer(w.readframes(n), dtype='<i2').astype(np.float64) / 32768
    return a.reshape(-1, ch).mean(1), sr

def save(p, x, sr):
    y = np.clip(x, -1, 1); w = wave.open(p, "wb"); w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr)
    w.writeframes((y * 32767).astype('<i2').tobytes()); w.close()

def smooth(a, k, axis):
    ker = np.ones(k) / k
    return np.apply_along_axis(lambda v: np.convolve(v, ker, mode="same"), axis, a)

def clean(x, sr):
    win = np.hanning(N); pad = np.concatenate([np.zeros(N), x, np.zeros(N)])
    idx = range(0, len(pad) - N, HOP)
    X = np.array([np.fft.rfft(pad[i:i+N] * win) for i in idx])          # frames x bins
    P = np.abs(X) ** 2; f = np.fft.rfftfreq(N, 1 / sr)
    e = P.sum(1); live = e > 1e-12
    quiet = live & (e <= np.percentile(e[live], 30))
    noise = P[quiet].mean(0)
    # tonal lines: extra weight on bins that stand out from their neighbourhood
    loc = np.array([np.median(noise[max(0, i-25):i+26]) for i in range(len(noise))])
    tonal = 10 * np.log10(noise / (loc + 1e-20) + 1e-20) > 6
    tonal = np.convolve(tonal.astype(float), np.ones(5), mode="same") > 0   # widen by +-2 bins
    weight = np.where(tonal, 4.0, 1.0)
    G = 1 - OVERSUB * weight * noise / (P + 1e-20)
    G = np.maximum(G, 10 ** (FLOOR_DB / 20))
    G = smooth(smooth(G, 3, 1), 3, 0)                                   # freq, then time
    G[:, f < HP] *= 10 ** (FLOOR_DB / 20)
    G[~live] = 0
    Y = X * G
    out = np.zeros(len(pad)); norm = np.zeros(len(pad))
    for k, i in enumerate(idx):
        out[i:i+N] += np.fft.irfft(Y[k], N) * win; norm[i:i+N] += win ** 2
    out /= np.maximum(norm, 1e-8)
    return out[N:N+len(x)], int(tonal.sum())

def ff(args):
    return subprocess.run(["ffmpeg", "-hide_banner", "-v", "info", "-y", *args], capture_output=True, text=True)

def main():
    for sub in ("clean2", "clips2"):
        os.makedirs(os.path.join(D, sub), exist_ok=True)
    for k, name in RAW.items():
        x, sr = load(os.path.join(D, "raw", name))
        y, nt = clean(x, sr)
        save(os.path.join(D, "clean2", k + ".wav"), y, sr)
        print(f"{k}: {nt} tonal bins suppressed")

    for name, (k, s, e) in CLIPS.items():
        dur = e - s
        tmp = os.path.join(D, "clips2", name + "_tmp.wav")
        ff(["-i", os.path.join(D, "clean2", k + ".wav"), "-af",
            f"atrim={s}:{e},asetpts=PTS-STARTPTS,afade=t=in:d=0.004,afade=t=out:st={dur-0.06:.3f}:d=0.06", tmp])
        peak = float(re.search(r"max_volume: (-?[\d.]+) dB", ff(["-i", tmp, "-af", "volumedetect", "-f", "null", "-"]).stderr).group(1))
        gain = -1.0 - peak
        hp = next(v for prefix, v in HIGHPASS if name.startswith(prefix))
        # normalize first so the gate threshold means the same on every clip, then high-pass per sound type,
        # then a soft gate (range -24 dB, fast attack, 80 ms release) for the background between the hits
        post = (f"volume={gain:.2f}dB,highpass=f={hp}:poles=2,highpass=f={hp}:poles=2,"
                f"agate=threshold=0.012:ratio=3:range=0.063:attack=1:release=80:knee=4,")
        tmp2 = os.path.join(D, "clips2", name + "_tmp2.wav")
        ff(["-i", tmp, "-af", post.rstrip(","), tmp2])
        peak2 = float(re.search(r"max_volume: (-?[\d.]+) dB", ff(["-i", tmp2, "-af", "volumedetect", "-f", "null", "-"]).stderr).group(1))
        g2 = f"volume={-1.0 - peak2:.2f}dB"
        ff(["-i", tmp2, "-af", g2, os.path.join(D, "clips2", name + ".wav")])
        ff(["-i", tmp2, "-af", g2, "-c:a", "libvorbis", "-q:a", "6", os.path.join(D, "clips2", name + ".ogg")])
        os.remove(tmp); os.remove(tmp2)
        print(f"{name:16s} gain {gain:+5.1f} dB")


if __name__ == "__main__":
    main()
