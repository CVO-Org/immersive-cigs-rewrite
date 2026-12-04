# Headgear face shots

Finds the headgear that covers the mouth, so a cigarette, cigar or lollipop can't be put on with it ([#429](https://github.com/CVO-Org/immersive-cigs-rewrite/issues/429)).

The game takes a close-up of a face for every headgear model, with and without a cigarette. A script compares the pictures with a baseline without headgear, and you confirm the result on a review page.

## Run it

```powershell
.\tools\headgear-faces.ps1            # default profile: vanilla + ACE
.\tools\headgear-faces.ps1 all        # the all modset: RHS, 3CB, the CDLCs, Antistasi
.\tools\headgear-faces.ps1 rhs -Quick # skip the build
```

Close Arma 3 first. The script builds the mod and starts `hemtt launch <profiles> headgear`. The `headgear.VR` mission starts on its own, shoots every model and quits the game. Expect about 3 seconds per model, plus loading.

Each run gets its own folder, `tools\headgear\<date>_<profiles>\` (git ignores these folders):

| File | What |
| ---- | ---- |
| `index.html` | The review page |
| `results.csv` | One row per headgear class: model, scores, status |
| `shots\`, `thumbs\` | The pictures |
| `log.txt` | The mission's lines from the RPT |

To sort the pictures of a run again, for example with other thresholds, run this. The game doesn't start.

```powershell
.\tools\headgear-faces.ps1 -Analyze tools\headgear\<run> -CoveredAbove 0.35 -CheckAbove 0.12
```

The script opens `index.html` in your default browser at the end (`-NoOpen` turns that off). It needs a real browser: a file preview in an editor or the Claude app runs no scripts and shows no cards.

## How it decides

- **The mouth** is where the cigarette is in the two baseline pictures. They show no headgear, one with the cigarette and one without. The yellow square on the thumbnails is that area.
- **Mouth change** is the share of that square the headgear changes, from 0 to 1. It sets the status:
  - **covered** at 0.35 or more: a mask, a visor or a full-face helmet.
  - **check** from 0.12 to 0.35, or when the headgear did not go on: mics, chin straps, a scarf.
  - **free** below 0.12.
- **Cig visible** is how much of the cigarette still shows. It is only a hint: the cigarette draws through most masks and visors, so it rarely drops.

Only one class per model is shot. Colour variants share their model, and the card lists every class that uses it.

First run, vanilla and ACE, 57 models:

| Mouth change | What |
| ------------ | ---- |
| 0.39 – 0.74 | Pilot, racing, Viper, stealth and heli-visor helmets, shemags |
| 0.33 | Crew helmet with a mic |
| 0.15 – 0.29 | Chin straps |
| 0.09 or less | Caps, hats, open helmets |

## Review

The covered cards start ticked. Untick what doesn't block the mouth, and tick the check cards that do. Your ticks are kept in the browser per run.

The box at the bottom is the compat config for the ticked classes, ready for a subaddon of `addons/headgear`:

- `CfgWeapons` with `cigs_coversMouth = 1` on each ticked class, under the parent the game reports. A wrong parent would make the engine rebase the class.
- Parents come before their children. A parent that isn't flagged is only declared (`class H_HelmetB;`).
- A class that inherits from a flagged class but wasn't ticked gets `cigs_coversMouth = 0`, so it doesn't take the flag from its parent.
- A comment line lists the addons the classes come from, for the subaddon's `requiredAddons[]`.

In the addon, write `PVAR(coversMouth)` instead of `cigs_coversMouth`, as in `addons/headgear/vanilla/CfgWeapons.hpp`.

## Notes

- The game saves screenshots to `<profile>\Screenshots\` and stops at 250 MB. While the game runs, the script moves each picture out as it is saved, so a large modset still fits.
- A screenshot fails silently with the HDR quality below 16 (medium), or with the `-profiles` start parameter. The script stops if it finds no pictures.
- `screenshot` saves the next frame drawn. The mission waits for that frame before it changes anything on the unit.
- The camera is fixed. In a very wide game window the head is small, but the thumbnails are cut to 3:2 around it.
