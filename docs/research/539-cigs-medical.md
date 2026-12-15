# #539 Cigs Medical: research notes (draft comment)

> Draft for a comment on #539. Research only: nothing is built yet, and nothing here is decided.
> Sources checked on 2026-12-12: this repo at `main` (9747d4e), ACE3 `master` (aeaf6ad, 2026-12-10),
> KAT Advanced Medical (KAM) `master` (e164ae2, 2026-10-27).

## TL;DR

- **We already have half of it.** Every puff a player takes is counted (`recent_puffs`). That number
  already drives a smoker's cough (which can alert nearby enemies) and extra ACE Advanced Fatigue.
  It slowly goes back down when the player stops. "Lung cancer" would be a slower, longer-lasting
  layer on top of the same counter.
- **An ACE "wound type" is the wrong tool.** ACE wounds are holes in body parts that bleed and get
  bandaged. A lung condition fits better as a *status* that changes vitals (oxygen, heart rate, pain)
  and shows up as a line in the medical menu. ACE has hooks for all of that.
- **KAM (KAT Advanced Medical) already has a "lung injury"** with a public function other mods are
  meant to call. If KAM is loaded we can hand the damage to KAM, and its medics get real tools
  (stethoscope, pulse oximeter, oxygen, dexamethasone).
- **Menthol** is a matter of framing. Only two brands are menthol today (Newport, Sosna), and nothing
  in the config marks them as menthol yet. A one-line config flag would do it.
- **Recommendation:** start small (option A: no ACE needed, off by default), then add ACE/KAM
  hooks (option B/C) in a later PR if people like it.

## 1. What the mod tracks today

| What | Where | Notes |
|---|---|---|
| Is the unit consuming, and what (`"SMOKE"` / `"SUCK"`) | `cigs_isConsuming` on the unit, broadcast | Set in `fn_loopStart.sqf` |
| Current item, stage, puffs so far | `cigs_loopData` hashmap on the unit (local) | `fn_loop.sqf`, readable via `cigs_api_fnc_getLoopData` |
| **Recent puffs** (rolling "smoke load") | `cigs_recent_puffs` on the unit (local) | `fn_adv_fatigue_addPuffs.sqf`. Players only. +1 per puff (scaled by smoking intensity), −1 every 90 s after a delay of `adv_fatigue_decrease_delay` minutes (default 5) |
| Smoker's cough | `fn_cough.sqf` | Chance and loudness grow with `recent_puffs`. Strong coughs can alert nearby enemy groups (`fn_cough_server.sqf`) |
| ACE Advanced Fatigue duty factor | `fn_adv_fatigue_dutyFactor.sqf` | 1.0 → 2.0 as `recent_puffs` goes 0 → 250 |
| Vanilla fatigue | `fn_loop.sqf` | +0.01 per puff |
| ACE burn damage for eating a lit cig | `fn_eatCig.sqf` | Already uses `ace_medical_fnc_addDamageToUnit` when ACE Medical is loaded |
| API events | `cigs_api_smoking`, `startsSmoking`, `stopsSmoking`, ... | Local CBA events; a medical module could listen to these instead of touching the loop |

Item config keys on the cig classes: `cigs_totalPuffs`, `cigs_curStage`, `cigs_endStage`,
`cigs_isSmokable` / `cigs_isSuckable`, `cigs_smokeMultiplier`, `cigs_smokeColor`, `cigs_sound`,
`cigs_flavor[]`. Cigars use the same keys (with `smokeMultiplier = 1.5`). Lollipops are "SUCK" and
never add puffs.

**Menthol:** no config flag exists. In `docs/brands.md` only **Newport** (USA) and **Sosna**
(Chernarus) are noted as menthol, and Newport's flavour hints mention it. A flag such as
`cigs_menthol = 1;` (or more general, `cigs_riskFactor = 0.7;`) on the cig base class of those
brands would be needed. It would be read once in `fn_loopStart.sqf` and stored in `loopData`.

## 2. Dependencies: is ACE required?

No. `cigs_main` and `cigs_core` only require CBA. Everything ACE-related is optional and checked
at runtime with `isClass (configFile >> "CfgPatches" >> "ace_xxx")` (advanced fatigue, ACE Fire
combustion, eat-cig burn, `ace_unconscious` handler). There are also config-level compat
subaddons using `skipWhenMissingDependencies = 1` (e.g. `ai_presets_compats/*`, `compat_aceax`).
A medical feature can follow the same pattern: core logic without ACE, extra hooks only when ACE
Medical or KAM is loaded.

## 3. ACE Medical: what a mod can hook into

Checked against current ACE3 source. A fuller modder's overview is in
[ace-medical-modding.md](ace-medical-modding.md). Two more hooks from there matter here:
`ace_medical_handleUnitVitals` (a per-unit tick after each vitals update) and
`ace_medical_treatment_fullHealLocalMod` (clear our condition on a PAK or Zeus full heal).

| Hook | What it does | Public? |
|---|---|---|
| Wounds (`ACE_Medical_Injuries >> wounds / damageTypes`) | Config-defined wound types, tied to damage types | Config, yes. **But** wounds sit on a body part, bleed and are bandaged. "Lung cancer (torso), bandage it" would feel wrong |
| `ace_medical_vitals_fnc_addSpO2DutyFactor` | Multiplies how well a unit takes up oxygen. ACE simulates SpO2 by default (`ace_medical_vitals_simulateSpO2`, on) | Marked "Public: No", but it is a registry by design: id + factor or code per unit. Low SpO2 in plain ACE raises heart rate and lowers Advanced Fatigue's oxygen, it does **not** knock you out by itself |
| `ace_medical_status_fnc_addMedicationAdjustment` | Adds heart rate / pain / blood flow changes over time (how morphine etc. work) | "Public: No" |
| `ace_medical_fnc_adjustPainLevel` | Adds pain | Public (wrapper) |
| GUI events `ace_medical_gui_updateInjuryListGeneral` / `...Part` / `...Wounds` / `updateBodyImage` | Let a mod add coloured text lines to the medical menu's injury list (e.g. "Wheezing, short of breath") | CBA events, fired every time the list redraws |
| `ace_medicalMenuOpened` | Fires when the menu opens | CBA event |
| `ACE_Medical_Treatment_Actions` config | New treatment / diagnose entries in the menu (e.g. "Listen to lungs" under Examine) | Config, the way KAM adds its own actions |
| Medical log (`ace_medical_treatment_fnc_addToLog`) | Writes a line into the patient's activity log | Used by every treatment |

So in plain ACE, "lung cancer" would be:
- a **SpO2 duty factor** (smoker's lungs take up less oxygen, so heart rate climbs and the player tires sooner), and
- a **status line** in the medical menu (via `updateInjuryListGeneral`), only shown after a
  "Listen to lungs" diagnosis so that medics have something to do.

Nothing in ACE can "treat" it: there is no medicine for it in plain ACE. Rest (not smoking) would be the cure.

### KAM (KAT Advanced Medical), if loaded

KAM's breathing module has a **diffuse lung injury** model with a public entry point:

```sqf
[_unit, _severity, _cause, _progression, _progressiveMin] call kat_breathing_fnc_setLungInjury;
```

- Severity 0..1 raises a *target*; the injury ramps in (default 100 s) and recovers by itself
  (default 900 s) unless it is set to progress. Worst source wins, so we can't fight other mods.
- It lowers SpO2 through KAM's own breathing model. KAM medics already have stethoscope, pulse
  oximeter, oxygen and dexamethasone to diagnose and treat it.
- It runs local to the unit and forwards itself if called elsewhere.
- Opt-out per unit: `KAT_LungInjury_Exclusion`.
- Caveat: the `_cause` string is stored (`kat_breathing_lungInjuryCause`) but nothing in KAM reads
  it yet, so medics won't see "smoker" as the cause. This function is also new (it's on `master`;
  check that it's in the KAM release players actually run before relying on it).

## 4. Gameplay: what it would do in a 2-4 hour mission

Realistically nobody gets cancer in one op, so the honest version is **"smoker's lungs"**: a
reversible, short-term effect of heavy chain-smoking. Calling it "lung cancer" is a joke the
owner can keep or drop (see question 1).

**How the load builds and decays**
- New per-unit value, `cigs_lungLoad` (0..1), next to `recent_puffs`. Each puff adds a little,
  scaled by item type (cigarette 1.0, cigar 0.5 since cigars aren't inhaled, lollipop 0) and by
  brand (menthol, see below).
- Decays slowly (e.g. half-life 30-60 min of not smoking) so that one cig per hour does nothing,
  but a pack in an hour does.
- Stages, for example: 0.3 = occasional cough, 0.6 = shortness of breath, 0.85 = "something is wrong".

**Effects (all opt-in, each with a multiplier like the existing ones)**
- More frequent coughs at the lowest stage (reuse `fn_cough`, including the "enemies hear you" part).
- Less stamina: raise the ACE Advanced Fatigue duty factor further, or vanilla `setFatigue` /
  `setStamina` without ACE.
- Aim sway: `setCustomAimCoef` in vanilla. With ACE Advanced Fatigue on, ACE sets that value
  itself every frame, so there we'd only feed ACE (duty factor) and let it turn fatigue into sway.
- ACE: SpO2 duty factor (higher heart rate, less endurance). KAM: `setLungInjury` with a small severity.
- Not recommended: damage, unconsciousness or death from smoking alone. That would be no fun for
  the medic or the player.

**Persistence:** none. Resets on respawn and mission start. Missions that want persistence (e.g.
Antistasi saves) can read and write the variable through the API later.

**Multiplayer locality**
- The smoking loop already runs where the unit is local (it hands itself over if not), so the load
  lives on the unit's owner, like `recent_puffs`. Effects (fatigue, sway, SpO2) must run there anyway.
- Broadcast only the stage (not every change) so that medics on other machines can see it in the
  menu.
- Players only, like Advanced Fatigue today: dynamically smoking AI shouldn't cost server time.

**Settings:** a master checkbox "Smoking affects health" (**off by default**, server-wide), then
sliders for build-up speed, decay time, and per-effect strength. The existing
`adv_fatigue_*` settings show the pattern (`cba_settings_common.inc.sqf`).

## 5. Menthol

Options for "menthols reduce the risk":
1. **Lower load per puff** (e.g. ×0.7). Simple, matches the issue.
2. **Fewer coughs** only: menthol cools the throat, so you cough less. This is closer to what
   menthol actually does, and gives the brands a felt difference without a health claim.
3. A short **"cool breath" moment** while smoking a menthol (a flavour hint like the existing ones,
   a quieter puff sound, maybe slight stamina recovery). This covers the issue's "special effects
   while a menthol is being consumed" box.

**Honest note for the owner:** in real life menthol does **not** lower cancer risk. Health
agencies (e.g. US FDA, WHO) say menthol makes smoke feel smoother, so people inhale deeper and find
it harder to quit; the EU banned menthol cigarettes in 2020 for that reason. Option 2 ("fewer coughs,
same damage") is both truer and arguably funnier. If the mod keeps "menthol protects you", a
tongue-in-cheek line in the setting tooltip or flavour text would make clear it's a joke.

## 6. Implementation options

| | A: Minimal, no ACE | B: ACE Medical hooks | C: KAM integration |
|---|---|---|---|
| What | `lungLoad` value, coughs, stamina, aim sway, menthol flag | A + SpO2 duty factor, status line in the medical menu, "Listen to lungs" examine action | B + call `kat_breathing_fnc_setLungInjury` at high load, KAM tools diagnose/treat |
| Works without ACE | yes | core yes, extras only with ACE | core yes, extras only with KAM |
| Rough size | ~6-8 new functions, 4-5 settings, config flag on 2 brands, stringtable. Small-medium PR | +3-4 functions, one treatment action config, stringtable. Medium | +1-2 functions, a few lines; needs a KAM test setup |
| Testing | autotest suite for build-up/decay (no ACE needed) | autotest with ACE Medical; menu text needs one in-game look | Needs KAM in a launch profile (not in the current modsets) |
| Risks | Balancing; doubling up with the existing cough/fatigue | Uses two ACE functions marked "not public", so they could change; GUI event fires on every redraw (keep it cheap) | KAM's API is new; the `cause` isn't shown to medics; KAM lung injury can make players unconscious at high severity |

Suggested order: **A first** (it also answers "special effects for menthol"), then **B** in a follow-up
PR, **C** only if KAM users ask for it. The existing cough/fatigue settings could later move under
the same "Health" settings category.

## Open questions for the owner

1. **Name and tone:** keep "lung cancer" as the joke name, or call it "smoker's lungs" /
   "smoker's cough" in-game?
2. **Menthol framing:** "menthol lowers the risk" (as suggested), "menthol hides the cough but not
   the damage" (realistic), or just a flavour effect?
3. **How harsh at the top end?** Only stamina/sway/cough, or also SpO2 drops (ACE) / KAM lung
   injury that a medic has to deal with? Never death, right?
4. **Default:** off by default (recommended), or on with mild values?
5. **Cigars:** half the load (not inhaled), the same, or none?
6. **Scope of the first PR:** option A alone, or A + B together?
