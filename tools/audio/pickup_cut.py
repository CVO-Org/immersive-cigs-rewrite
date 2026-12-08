"""Cut pickup sounds from Freesound 534357 (Defaultv, "Pickup_item.mp3", CC0).
    python -I pickup_cut.py <dir with raw/pickup.wav>  ->  <dir>/clips/pickup_XX.ogg|wav
Same cleaning as clean_cut.py (noise-profile spectral subtraction, tonal lines suppressed), then high-pass 150 Hz,
soft gate, peak -1 dBFS, fades, mono 44.1 kHz ogg q6. Only the short pickups (<= ~0.65 s); the long ones with a
scrape before the grab and the two with a table knock (5.5 s, 15.8 s) are left out."""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import clean_cut as cc

D = sys.argv[1]
CLIPS = [(10.10, 10.55), (11.73, 12.20), (16.76, 17.20), (17.91, 18.25), (18.89, 19.28),
         (19.92, 20.44), (21.35, 21.95), (25.71, 26.10), (27.23, 27.70), (28.28, 28.81)]
os.makedirs(os.path.join(D, "clips"), exist_ok=True)
x, sr = cc.load(os.path.join(D, "raw", "pickup.wav"))
y, nt = cc.clean(x, sr)
cc.save(os.path.join(D, "raw", "pickup_clean.wav"), y, sr)
print(f"{nt} tonal bins suppressed")
for n, (s, e) in enumerate(CLIPS, 1):
    name = f"pickup_{n:02d}"; dur = e - s
    tmp = os.path.join(D, "clips", name + "_tmp.wav"); tmp2 = os.path.join(D, "clips", name + "_tmp2.wav")
    cc.ff(["-i", os.path.join(D, "raw", "pickup_clean.wav"), "-af",
           f"atrim={s}:{e},asetpts=PTS-STARTPTS,afade=t=in:d=0.004,afade=t=out:st={dur-0.05:.3f}:d=0.05", tmp])
    peak = float(re.search(r"max_volume: (-?[\d.]+) dB", cc.ff(["-i", tmp, "-af", "volumedetect", "-f", "null", "-"]).stderr).group(1))
    cc.ff(["-i", tmp, "-af", f"volume={-1-peak:.2f}dB,highpass=f=150:poles=2,highpass=f=150:poles=2,"
           "agate=threshold=0.012:ratio=3:range=0.063:attack=1:release=60:knee=4", tmp2])
    peak2 = float(re.search(r"max_volume: (-?[\d.]+) dB", cc.ff(["-i", tmp2, "-af", "volumedetect", "-f", "null", "-"]).stderr).group(1))
    cc.ff(["-i", tmp2, "-af", f"volume={-1-peak2:.2f}dB", os.path.join(D, "clips", name + ".wav")])
    cc.ff(["-i", tmp2, "-af", f"volume={-1-peak2:.2f}dB", "-c:a", "libvorbis", "-q:a", "6", os.path.join(D, "clips", name + ".ogg")])
    os.remove(tmp); os.remove(tmp2)
    print(f"{name}  {s:6.2f}-{e:6.2f}s  {dur*1000:4.0f} ms")
