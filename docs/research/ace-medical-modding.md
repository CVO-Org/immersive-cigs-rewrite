# ACE Medical for modders: how it works and where to hook in

> Checked against ACE3 `master` (aeaf6ad, 2026-12-10) and ACE's own docs in that repo:
> `docs/wiki/framework/medical-framework.md` and `medical-treatment-framework.md`.
> Written as background for #539 (see [539-cigs-medical.md](539-cigs-medical.md)).

## The addons and how data flows

| Addon | Job |
|---|---|
| `medical_engine` | Catches the game's `HandleDamage` and maps hits to 6 body parts. Holds all variable names and constants in `script_macros_medical.hpp` |
| `medical_damage` | Turns damage into wounds, driven by config (`ACE_Medical_Injuries`) |
| `medical_vitals` | The vitals loop: blood volume, heart rate, blood pressure, pain, SpO2 |
| `medical_status` | Helpers for status: medications in the system, bleeding, unconscious and cardiac arrest switches |
| `medical_statemachine` | A CBA state machine built from config `ACE_Medical_StateMachine` (Default, Injured, Unconscious, CardiacArrest, ...) |
| `medical_treatment` | Treatment actions, medications and IVs, all defined in config |
| `medical_gui` | The medical menu, triage card and log |
| `medical_feedback` | Screen effects (pain, blood loss, unconscious) |

The flow is:
1. A hit comes in and `medical_engine` splits it per body part.
2. The `woundReceived` handler runs the **wound handler chain**, which creates wounds stored on the unit.
3. Every few seconds the state machine runs `handleUnitVitals`, which recalculates the vitals from wounds,
   medications and IVs.
4. The state machine then checks the vitals to decide on transitions such as unconscious, wake up or death.

**Locality:** all of this runs on the machine where the unit is **local**. Treatments are sent there with a
targeted CBA event (`*Local` functions such as `ace_medical_treatment_medicationLocal`). Your own code
should follow the same rule.

**State lives in unit variables**, such as `ace_medical_bloodVolume`, `ace_medical_heartRate`,
`ace_medical_spo2`, `ace_medical_pain`, `ace_medical_openWounds`, `ace_medical_fractures` and
`ace_medical_medications`. You can read them. Don't write to them directly unless you know what keeps them
in sync; use the functions below instead.

## Extension points, from safest to riskiest

### 1. Config: officially supported, documented

- **New ammo:** set `ACE_damageType = "bullet";` (or another type) on your `CfgAmmo` class.
- **New wound types:** add classes under `ACE_Medical_Injuries >> wounds`, each with its own bleeding,
  pain and fracture behaviour.
- **New damage types:** add classes under `ACE_Medical_Injuries >> damageTypes`:
  - `thresholds[]` sets how many wounds a given amount of damage creates.
  - `weighting[]` per wound type sets which wound is picked.
  - `selectionSpecific` and `noBlood` are also set here.
- **Wound handlers:** a chain of functions per damage type
  (`class woundHandlers { my_handler = "my_fnc_x"; };`). They run in reverse order.
  - Each one gets `[unit, damages, damageType, ammo]` and returns the same array to pass it on, or `[]` to stop.
  - ACE recommends changing `_this` with `set` and returning it, so new parameters added later still pass through.
  - This is how you intercept or change damage. ACE itself uses it for armour penetration, burning and
    vehicle crashes. KAM uses it for lung hits.
- **New treatment actions:** add a class to `ACE_Medical_Treatment_Actions` and it appears in the medical
  menu. The fields are:
  - `category`: one of bandage, medication, examine, ...
  - `items[]` and `consumeItem`.
  - `condition`, `treatmentTime`, `allowedSelections[]` (which body parts).
  - `medicRequired`, `treatmentLocations`, `allowSelfTreatment`.
  - `callbackStart`, `callbackProgress`, `callbackSuccess` and `callbackFailure`.
  - Animations, `sounds[]` and `litter[]`.
- **New medication:** add a class to `ACE_Medical_Treatment >> Medication` with:
  - `painReduce`.
  - `hrIncreaseLow/Normal/High[]`, the heart rate change depending on the patient's current rate.
  - `timeInSystem` and `timeTillMaxEffect`.
  - `maxDose`, `maxDoseDeviation` and `onOverDose`.
  - `viscosityChange` and incompatible medications.
  - Then add a treatment action with `callbackSuccess = "ace_medical_treatment_fnc_medication";` and ACE
    handles the rest.
- **Medical items in ACE Arsenal:** `ACE_isMedicalItem = 1;` on the CfgWeapons item.
- **State machine:** `ACE_Medical_StateMachine` is a CBA state-machine config. It can be patched, for
  example to change a transition condition, but that is a heavy change.

### 2. Public functions (`Public: Yes`, stable API)

- `ace_medical_fnc_addDamageToUnit [unit, damage, bodyPart, damageType, instigator]`: real damage that goes
  through the wound system. Immersive Cigs already uses this for eating a lit cigarette (`fn_eatCig.sqf`).
- `ace_medical_fnc_addWound`, which adds one wound directly.
- `ace_medical_fnc_adjustPainLevel`.
- `ace_medical_fnc_setUnconscious`.
- `ace_medical_fnc_fullHeal`.
- Getters: `getOpenWounds`, `getBandagedWounds`, `getStitchedWounds`, `getBloodLoss`, `getIVs`,
  `isInjured`, `isInStableCondition`, `ace_medical_status_fnc_getAllMedicationCount`.
- `ace_medical_fnc_serializeState` and `ace_medical_fnc_deserializeState`, which save and load a unit's
  medical state as JSON.

### 3. Events (CBA, listen with `CBA_fnc_addEventHandler`)

- **Damage:** `ace_medical_woundReceived`, `ace_medical_injured`.
- **State:** `ace_unconscious`, `ace_medical_WakeUp`, `ace_medical_CriticalVitals`,
  `ace_medical_LoweredVitals`, `ace_medical_FatalVitals`, `ace_medical_CPRSucceeded`,
  `ace_medical_overdose`, `ace_killed`.
- **`ace_medical_handleUnitVitals [unit, deltaT]`:** fires after each vitals update on the local machine.
  This is the natural tick for your own slow conditions.
- **`ace_medical_treatment_fullHealLocalMod [patient]`:** fires on a full heal. Use it to clear your own
  condition, so a PAK or Zeus heal also cures it.
- **GUI:**
  - `ace_medicalMenuOpened`.
  - `ace_medical_gui_updateInjuryListGeneral`, `...Part` and `...Wounds`: they pass the `_entries` array,
    and you `pushBack [text, colour]` to add lines.
  - `ace_medical_gui_updateBodyImage`, which lets you recolour the body diagram.
  - `ace_medical_gui_logListAppended`.
- **Persistence:** `ace_medical_serializeState` and `ace_medical_deserializeState`, which let you save your
  own data alongside ACE's.

### 4. Internal but designed as registries (`Public: No`, so they may change)

- `ace_medical_vitals_fnc_addSpO2DutyFactor [id, factorOrCode]`: scales how well units take up oxygen.
  Low SpO2 then raises heart rate and feeds into Advanced Fatigue. SpO2 is simulated by default
  (`ace_medical_vitals_simulateSpO2`); low SpO2 alone does not knock a unit out in plain ACE.
- `ace_medical_status_fnc_addMedicationAdjustment`: adds a heart rate, pain or blood-flow effect over time
  without a medication class. This is how you fake "something in the bloodstream".
- `ace_medical_treatment_fnc_addToLog` and `addToTriageCard`.
- `ace_medical_const_*` tuning values. ACE says to expect minimal support for changing these.

### 5. Replacing ACE functions

Big medical mods such as KAM override ACE functions outright (for example the vitals update) by redefining
them via CfgFunctions or `PREP`. That gives full control, but it breaks with every ACE update and clashes
with any other mod doing the same. Avoid it unless you are building a whole medical system.

## How KAM does it (a good pattern to copy)

KAM adds its own variables on the unit and its own vitals tick. It feeds results back into ACE through the
hooks above: SpO2, heart rate, the GUI events, treatment action config and wound handlers. It also exposes
its own public API, for example `kat_breathing_fnc_setLungInjury`.

## Rules of thumb

- Keep your state in **your own unit variables**, run it where the unit is local, and broadcast only what
  other machines' medical menus need to show.
- **Prefer config and events** over calling internal functions; mark every `Public: No` call in your code
  as "may break".
- **Hook `fullHealLocalMod`**, or your condition will survive a PAK or Zeus heal.
- If your mod must also run without ACE, guard every call with
  `isClass (configFile >> "CfgPatches" >> "ace_medical")`, as Immersive Cigs already does, or put the config
  parts in a compat subaddon with `skipWhenMissingDependencies = 1`.

## What this means for #539

A "smoker's lungs" condition needs only four of these hooks:
- the `handleUnitVitals` tick, to build up and decay the condition;
- the SpO2 duty factor, for the effect;
- the GUI injury list event, so medics can see it;
- the `fullHealLocalMod` event, to clear it on a full heal.

Optionally, a new action in `ACE_Medical_Treatment_Actions` could add "Listen to lungs" to the medical
menu. None of this needs a new wound type.
