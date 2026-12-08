# Audio tools

Scripts that turned raw recordings into the game's sound clips. They need Python with `numpy` and `ffmpeg` on the PATH.

| Script | Makes | Source recordings |
|---|---|---|
| `clean_cut.py` | `addons/vending/data/sounds/` (coin, knob, drop) | Freesound 83189 (CC0), 84713 and 84872 (CC-BY 4.0), see `addons/vending/license.md` |
| `pickup_cut.py` | `addons/base/data/sounds/pickup_01` to `_10` | Freesound 534357 (CC0), see `addons/base/license.md` |

The raw recordings are not in the repository; download them from Freesound into `<dir>/raw/` first.

```powershell
python -I tools\audio\clean_cut.py <dir>     # -> <dir>\clean2\*.wav, <dir>\clips2\*.ogg
python -I tools\audio\pickup_cut.py <dir>    # needs <dir>\raw\pickup.wav, -> <dir>\clips\*.ogg
```

How the cleaning works: a noise profile from the quietest 30 % of the frames, spectral subtraction with extra suppression of tonal lines, then per clip a cut with fades, a high-pass per sound type, a soft gate and peak normalisation to -1 dBFS, written as mono 44.1 kHz Ogg Vorbis q6. Details are in the docstring of `clean_cut.py`.

For new sounds, copy `pickup_cut.py`: import `clean_cut`, list the cut times, adjust the high-pass.
