# Modders

[Back to the documentation overview](README.md)

Everything in Immersive Cigs is driven by config. You can add brands, lighters or default packs in your own mod without touching this one. Please do that instead of re-uploading the whole mod with small changes.

- [Adding a brand](#adding-a-brand)
- [Config properties](#config-properties)
- [Faction presets](#faction-presets)
- [Compat presets](#compat-presets) (Antistasi)
- [Terrain presets](#terrain-presets)
- [Default pack presets](#default-pack-presets)
- Scripting: see the [Scripting API](api.md)

## Adding a brand

**Want to release your own cigarette brand?** Start from the [Immersive Cigs extension template](https://github.com/OverlordZorn/immersion-cigs-extension-template). It is a ready-to-build mod with one brand addon, placeholders to replace, Photoshop templates for the textures and a step-by-step guide. Your mod then has Immersive Cigs as a dependency.

Want your brand to become part of Immersive Cigs itself? See [Adding a Brand](adding-a-brand.md) for how to add it to this repository and send it as a pull request.

## Config properties

All properties start with `cigs_`. The easiest way is to inherit from the base classes in `addons/base` and only change what you need.

### Packs (`CfgMagazines`)

A pack is a magazine; its ammo count is the number of cigarettes.

| Property | Type | Description |
| -------- | ---- | ----------- |
| `cigs_isPack` | `1` | Marks the magazine as a pack. Packs with `scope = 2` show up in the AI Cigs lists, Zeus modules and settings. |
| `cigs_item_glasses` | class | `CfgGlasses` class put into the facewear slot when taking one out. |
| `cigs_item_hmd` | class | `CfgWeapons` class put into the NVG slot when taking one out. |
| `cigs_unpackSound` | class | `CfgSounds` class played when taking one out. |
| `count` | number | Cigarettes per pack. |

### Smokables and suckables (`CfgGlasses` + `CfgWeapons`)

Each cigarette exists twice: as facewear (`CfgGlasses`, base `cigs_base_cigBase`) and as NVG item (`CfgWeapons`, base `cigs_base_cigBase_nv`). Each burn stage is its own class (`_cig0` … `_cig4`), so the model can get shorter.

| Property | Type | Description |
| -------- | ---- | ----------- |
| `cigs_isSmokable` | `1` | Can be lit and smoked. |
| `cigs_isSuckable` | `1` | Can be sucked (lollipops, crayons). |
| `cigs_totalPuffs` | number | Puffs in a full cigarette (smokables). |
| `cigs_totalSucks` | number | Sucks in a full lollipop (suckables). |
| `cigs_curStage` | number | Stage of this class, starting at `0`. |
| `cigs_endStage` | number | Last stage. When it's used up, the item is gone. |
| `cigs_smokeColor[]` | `{r, g, b}` | Colour of the smoke. Default `{0.2, 0.2, 0.2}`. |
| `cigs_smokeMultiplier` | number | Amount of smoke. Default `1`. |
| `cigs_sound[]` | classes | `CfgSounds` classes for a puff (smokables). |
| `cigs_sounds[]` | classes | `CfgSounds` classes for a suck (suckables). |
| `cigs_flavor[]` | strings | Random flavour told to the player after lighting up/starting. Optional. |

### Headgear and facewear that cover the mouth (`CfgWeapons` + `CfgGlasses`)

A full-face helmet, an oxygen mask or a visor over the mouth leaves no room for a cigarette (#429). With it on, a cigarette from the pack goes into the inventory instead of the mouth, nothing can be lit or sucked, and smoking stops when it goes on. AI with it don't start smoking.

| Property | Type | Description |
| -------- | ---- | ----------- |
| `cigs_coversMouth` | `1` | Covers the mouth. On a headgear class (`CfgWeapons`) or a facewear class (`CfgGlasses`). |

Classes inherit the property, so set `cigs_coversMouth = 0` on a child whose model leaves the mouth free. The included classes are in the `headgear` addon, one subaddon per mod or CDLC, each loaded only with its mod. [`tools/headgear-faces.ps1`](../tools/headgear/README.md) finds them from in-game pictures and writes the config.

`[_unit] call cigs_core_fnc_isMouthCovered` checks a unit.

### Lighters (`CfgMagazines`)

A lighter is a magazine as well; its ammo count is the number of uses (matches).

| Property | Type | Description |
| -------- | ---- | ----------- |
| `cigs_isLighter` | `1` | Marks the magazine as a lighter. |
| `cigs_LighterSound[]` | classes | `CfgSounds` classes played when lighting up. |

### Objects to light a cigarette at (`CfgVehicles`)

Burning fireplaces (`simulation = "fire"`, e.g. `Land_Campfire_F`) work automatically. For other objects that are always burning (barrels, stoves, ...):

| Property | Type | Description |
| -------- | ---- | ----------- |
| `cigs_isFireSource` | `1` | Players can light their cigarette at this object (ACE interaction). |

### Objects that can cause combustion (`CfgVehicles`)

| Property | Type | Description |
| -------- | ---- | ----------- |
| `cigs_canCauseCombustion` | `1` | Using a lighter within 7 m of this object can set the user on fire (needs ACE Fire). Fuel sources (ACE Refuel) count automatically. |

### Vending machines

What the machines sell and accept is in the root class `cigs_vending`. Add to it from your own `config.cpp` with `cigs_vending` in `requiredAddons[]`:

```cpp
class cigs_vending {
    class payItems {
        class my_money_coin {               // the CBA setting "Payment item" offers it
            value = 1;                      // credit per insert: 1.00 (default 1; a cent is 0.01)
            group = "my_money";             // one currency: a machine that takes one of the group takes all
            kind = "coin";                  // "coin" (default) or "note": machines give change in coins unless set otherwise
            changeObject = "my_money_coinObject";   // shows it in a machine's coin return cup (default: the cigs coin)
        };
        class my_money_note: my_money_coin { value = 10; kind = "note"; };
    };
    class names {
        my_brand_cigpack = "My Brand";      // the name on the tag below the window
    };
};
```

**Prices** sit on the item itself, `cigs_vending_price` in currency units, inherited: `cigs_base_cigpack` has 5 (5.00), so a pack without its own price costs that. Matches and simple lighters cost 1.00 (`cigs_lighterBase`), the Zippo-style lighter 20.00.

```cpp
class CfgMagazines {
    class cigs_base_cigpack;
    class my_brand_cigpack: cigs_base_cigpack {
        cigs_vending_price = 6.5;           // 6.50 at the machines
    };
};
```

| Entry | Description |
| ----- | ----------- |
| `packs[]` | The global list: what machines on *Terrain + global* pick from, with the terrain's packs. Replace it in your mod only if it really should change for everybody. |
| `class payItems` | One class per item (`CfgMagazines` or `CfgWeapons`) machines can take as payment. `value`: the credit one insert gives (default 1 = 1.00, a cent is 0.01). `kind`: `"coin"` (default) or `"note"`; a machine whose `cigs_vending_changeMode` is 0 (the default) pays change in coins only. `changeObject`: the `CfgVehicles` class that shows the item in a machine's coin return cup (default `cigs_vending_coinObject`). `group`: items of one group are one currency, a machine that asks for one takes all of them; without a group only the item itself. The cigs coin is `value = 1; group = "cigs_vending_coin"; kind = "coin";`. |
| `class prices` | Only for items whose config you can't change: `other_mod_cigpack = 6.5;`. The entry of the item or of its closest parent class counts. Normally the price sits on the item: `cigs_vending_price` (see above). |
| `class names` | Brand name per pack class, for the tags and tooltips. Or put `cigs_vending_name = "My Brand";` on the pack magazine itself. Without either, the pack's `displayName`. |

A pack can be sold when it has a pickup object (`PACK_OBJECT(cigpack);`, see [Adding a Brand](adding-a-brand.md#44-the-pickup-object)): the window shows that object's texture, which uses the shared pack layout.

On the machine classes (`cigs_vending_machine_base` and children):

| Property | Description |
| -------- | ----------- |
| `soundInsert[]`, `soundButton[]`, `soundDrop[]`, `soundRefused[]`, `soundKnock[]`, `soundChange[]` | `CfgSounds` classes, one played at random (say3D, as far as the class's distance) when a coin goes in, a knob is pulled, a pack drops, a knob is pulled without enough credit or on a sold-out column, a hand slaps the side (the raven easter egg), change drops into the coin return cup. Empty = no sound. |
| `cigs_vending_changeMode` | What the credit left after a purchase, or from the return knob, comes back as (#546): `0` coins only (default; notes stay in the machine), `1` coins and notes, `2` none (the credit stays for the next purchase). |
| `cigs_vending_changePool` | The coins for change a machine starts with, of each coin, when the mission doesn't say (default 20; `-1` = as many as needed). |
| `cigs_vending_priceFont`, `cigs_vending_priceSize`, `cigs_vending_priceColors[]` | The price stickers above the knobs (selections `price_1` to `price_8`, a `#(rgb,512,512,3)text(...)` texture, the sticker shows its middle band): font, text size, `{background, text}` colours (default a yellow sticker with red text). |
| `cigs_vending_returnShown` | How many pieces in the coin return cup show as objects (default 8). |
| `cigs_vending_randomColours[]`, `cigs_vending_randomWeatherings[]`, `cigs_vending_randomStickers[]` | The random look of a new machine: pairs of value and weight (`{"red", 1, "cream", 1, ...}`). |
| `cigs_vending_cvoPack`, `cigs_vending_cvoSound` | The raven easter egg: the free pack and the `CfgSounds` class it plays. |
| `cigs_vending_columns` | Number of columns: selections `pack_N`, `name_N` and memory points `button_N`, `tray_N` (and `tag_cvo` at the raven). |
| `cigs_vending_signTexture` | Format of the sign's procedural text texture (font, colours); `%1` is the text. |

## Faction presets

A faction can say which packs and lighters its AI carry. Add the arrays to its class in `CfgFactionClasses`. [Brands](brands.md) lists every brand with its era and where it may be used.

| Property | Type | Description |
| -------- | ---- | ----------- |
| `cigs_packs[]` | classes | Packs AI of this faction can get. An empty array means the faction gets no packs. |
| `cigs_lighters[]` | classes or `{ class, weight }` | Lighters (or matches) those AI get with the packs. Missing or empty: the [lighter pool](#lighter-pools). |
| `cigs_era` | text | Lighter era of these AI: picks the [lighter pool](#lighter-pools) when `cigs_lighters[]` is missing, e.g. `"ww2"` for matches only. |
| `cigs_keepButts` | `1` | AI of this faction put what's left of a cigarette (the butt, or a half-smoked one) into their pocket instead of dropping it, e.g. special forces that leave no trace. Full pocket: on the ground. Players decide this in their own settings. |

```cpp
class CfgFactionClasses {
    class MyMod_Partisans {
        // ... the faction's own entries
        cigs_packs[]    = { "cigs_eckstein_cigpack", "cigs_kosmos_cigpack" };
        cigs_lighters[] = { "cigs_matches_standard" };
    };
};
```

- **No dependency needed.** These are plain strings, so a faction mod can add them to its own factions without requiring Immersive Cigs.
- **Classnames that aren't loaded are dropped.** A faction can list packs of optional brands. If none of them are loaded, the faction gets no packs.
- **Where it ranks.** Faction presets come after the scripts, the module, the pack selection and the [compat presets](#compat-presets), and before the terrain and default presets below. See [Mission Makers](mission-makers.md#which-packs-a-side-gets). Server admins can turn them off with *Use Config Presets*. A [unit class preset](#unit-class-presets) ranks above them.
- **Related factions don't share entries.** `BLU_F` and `BLU_T_F` each need their own entry. The exception is config inheritance: a faction class that inherits from another one (e.g. Global Mobilization's `gm_fc_gc_civ: gm_fc_gc`) also inherits its `cigs_packs[]`. Give the child class its own entry if it should get something else.

To add presets to **another mod's** factions, use a compat addon that loads after that mod and is skipped when it's missing:

```cpp
class CfgPatches {
    class MyMod_cigs_compat_theirMod {
        requiredAddons[] = { "their_mod_factions" };   // the CfgPatches class that defines the factions
        skipWhenMissingDependencies = 1;
        units[] = {};
        weapons[] = {};
    };
};
class CfgFactionClasses {
    class their_faction {
        cigs_packs[] = { "cigs_lucky_strike_cigpack" };
    };
};
```

If the faction class has a parent class, declare it with the same parent, or the inheritance breaks.

### Unit class presets

A single unit class can have its own presets, e.g. officers or the civilians of one map. Add the same arrays to its class in `CfgVehicles`. Child classes inherit them through config, like any other property.

| Property | Type | Description |
| -------- | ---- | ----------- |
| `cigs_packs[]` | classes | Packs this unit can get. Replaces the faction's list. An empty array means the unit gets no packs. |
| `cigs_lighters[]` | classes or `{ class, weight }` | Replaces the faction's lighters. Missing or empty: the faction's lighters, or the [lighter pool](#lighter-pools). |
| `cigs_era` | text | Replaces the faction's lighter era, see [lighter pools](#lighter-pools). |
| `cigs_packsExtra[]` | classes | Packs added to the list the unit would get otherwise: its own `cigs_packs[]`, its faction's, or the default presets. |
| `cigs_keepButts` | `1` or `0` | Like the faction's `cigs_keepButts`. When the unit class sets it, it replaces the faction's, so `0` opts a unit out. |
| `cigs_noCigs` | `1` | A non-smoker (snipers, divers): no packs and no lighter, without the "No Cigs enabled" error an empty `cigs_packs[]` logs. Scripts, the module, the pack selection and compat presets still decide over it, as over `cigs_packs[]`. |

```cpp
class CfgVehicles {
    class MyMod_Soldier_base;
    class MyMod_Officer: MyMod_Soldier_base {
        cigs_packsExtra[] = { "cigs_cigars_cigarbox_5" };   // cigars on top of the faction's cigarettes
    };
};
```

- **Where it ranks.** Unit class presets come right before the faction presets and are switched with the same setting, *Use Config Presets*. `cigs_packsExtra[]` is only added on these levels, the terrain presets and the default presets. When a script, the module, the pack selection or a [compat preset](#compat-presets) decides, it is ignored.
- **Non-smokers.** The included presets set `cigs_noCigs = 1` on the snipers, spotters, ghillies and divers of vanilla, RHS, 3CB Factions, 3CB BAF and the CDLCs (on their base class where every unit below it is one). Medics and marksmen still smoke.
- **Special forces.** The included presets give the special forces their own packs (`cigs_packs[]`), usually one premium or foreign brand on top of the regional one:
  - **Vanilla:** NATO recon (Camel, NIL), CSAT recon (Alborz, Parliament). CTRG (Sobranie, Lambert & Butler) and Viper (Sobranie) are set on the faction.
  - **Keeping their butts** (`cigs_keepButts = 1`): CTRG, Viper and Spetsnaz. Factions of other mods don't have it yet.
  - **RHS:** USMC recon (Camel, Marlboro), VDV recon (Parliament, Apollo Soyuz), Serbian paratroopers (Drina, Parliament). SOCOM (Camel, Newport) is set on the faction.
  - **3CB Factions:** SF and commando units get their faction's regional brand plus Marlboro. CSAT SF get Alborz and Parliament, ANA commandos Jaffudi and Marlboro.
  - **3CB BAF:** the recce (BPT, REC) get Lambert & Butler and Sobranie; in Woodland Cold War, Embassy and Sobranie.
  - **CDLCs:**
    - Global Mobilization: the West German Fernspäher get Ernte 23 and Prince.
    - CSLA Iron Curtain: US '85 SF get Camel, the paratroopers Sparta and Kosmos.
    - Spearhead 1944: the US Rangers get Lucky Strike and Camel.

  Special forces officers, demolition men, snipers, divers and drivers keep their other preset: officers and demolition men their faction's packs plus the cigars, snipers and divers no cigarettes, drivers their lighter.
- **Unloaded classnames are dropped**, as with factions.
- For another mod's units, use a compat addon as shown above, and declare the unit class with its real parent class.

### Included faction presets

Immersive Cigs brings entries for the vanilla factions (subaddon `ai_presets_factions/vanilla`). Units pick 1–3 packs at random from the list. A pack listed twice is picked twice as often, so a list can weight a brand on purpose; `cigs_packsExtra[]` keeps that weighting.

| Faction | Packs |
| ------- | ----- |
| NATO `BLU_F` | Morley, Marlboro, Camel, Crayons |
| NATO (Pacific) `BLU_T_F` | Morley, Marlboro, Matelot, Crayons |
| NATO (Woodland) `BLU_W_F` | Morley, Marlboro, Lipa, Crayons |
| CTRG `BLU_CTRG_F` | Marlboro, Morley, NIL |
| Gendarmerie `BLU_GEN_F`, `OPF_GEN_F` | Matelot, Morley, NIL |
| Syndikat `IND_C_F` | Matelot, Black Devil, Baja Blast |
| AAF `IND_F` | Almyra, Morley, NIL |
| FIA `BLU_G_F`, `OPF_G_F`, `IND_G_F` | Almyra, Morley, Black Devil, NIL |
| CSAT `OPF_F` | Alborz, Apollo Soyuz, Kosmos |
| CSAT (Pacific) `OPF_T_F` | Shanhai, Alborz, Apollo Soyuz |
| Viper `OPF_V_F` | Shanhai, Alborz, NIL |
| Spetsnaz `OPF_R_F` | Kosmos, Apollo Soyuz, Parliament, Voron |
| LDF `IND_E_F` | Lipa Dzwonek, Lipa, Voron, NIL |
| Looters `IND_L_F` | Lipa, Voron, Black Devil, NIL |
| IDAP `CIV_IDAP_F` | Lollipops, Morley, NIL |

Civilians (`CIV_F`) have no entry, as they cover several maps at once; they get the [terrain presets](#terrain-presets) of the map instead. The Contact DLC's own factions (EMP variants, extraterrestrials) have none either.

The vanilla officers have a [unit class preset](#unit-class-presets): `cigs_packsExtra[]` adds a box of cigars to their faction's packs. It is set on `B_officer_F`, `O_officer_F`, `I_officer_F`, `I_E_Officer_F` and `I_G_officer_F`, so their Pacific, Woodland, parade and FIA variants inherit it.

The explosive specialists and sappers get the same box of cigars: `B_soldier_exp_F`, `B_recon_exp_F`, `B_CTRG_Soldier_Exp_tna_F`, `O_soldier_exp_F`, `O_recon_exp_F`, `O_soldierU_exp_F`, `O_V_Soldier_Exp_hex_F`, `O_R_soldier_exp_F`, `O_R_recon_exp_F`, `I_Soldier_exp_F`, `I_E_Soldier_Exp_F`, `I_G_Soldier_exp_F` (FIA of all sides) and the Syndikat sappers `I_C_Soldier_Bandit_8_F`, `I_C_Soldier_Para_8_F`. Divers and engineers get none.

Vehicle crews and pilots get a lighter instead of their faction's lighters (`cigs_lighters[]`): `B_crew_F`, `B_Helipilot_F` (and the heli and deck crews), `B_Pilot_F`, `O_crew_F`, `O_helipilot_F` (and the CSAT jet pilots and heli crews), `I_crew_F`, `I_helipilot_F`, `I_pilot_F`, the LDF `I_E_Crew_F`, `I_E_Helipilot_F`, `I_E_Helicrew_F` and the Syndikat `I_C_Helipilot_F`, `I_C_Pilot_F`.

Snipers, spotters and divers are non-smokers (`cigs_noCigs = 1` on `B_`/`O_`/`I_Soldier_sniper_base_F` and `_diver_base_F`): they carry no packs and no lighter.

The irregulars, FIA (`BLU_G_F`, `OPF_G_F`, `IND_G_F`), Syndikat (`IND_C_F`) and Looters (`IND_L_F`), get matches (`cigs_lighters[]` on the faction); everyone else gets the [lighter pool](#lighter-pools).

#### Global Mobilization

Subaddon `ai_presets_factions/gm`, active when the CDLC is loaded. Border guards and civilians (`_bgs`, `_civ`) inherit their country's entry. The other GM countries have no units and no entry.

| Faction | Packs |
| ------- | ----- |
| West Germany `gm_fc_ge` | Ernte 23, FDGO Ultras (Flecktarn), Marlboro, Morley |
| Denmark `gm_fc_dk` | Prince, Morley, Marlboro, Camel |
| East Germany `gm_fc_gc` | f6, Kosmos, Apollo Soyuz |
| Poland `gm_fc_pl` | Popularne, Kosmos, Apollo Soyuz |
| Revolutionaries `gm_fc_xx` | Popularne, f6, Kosmos |

The demolition men (32 classes, special forces included, West and East Germany, Denmark, Poland, the border guards and the Revolutionaries) get the box of cigars as a [unit class preset](#unit-class-presets); the crews and pilots a lighter instead of their faction's lighters. The Revolutionaries (`gm_fc_xx`) get matches.

The West German 1990s units (Flecktarn, winter, rolled sleeves, T-shirt, all with the G36A1) lead with FDGO Ultras (Flecktarn), then Ernte 23 and Marlboro, as a unit class preset (`cigs_packs[]` on `gm_ge_army_rifleman_90_base` and `gm_ge_army_rifleman_90_win_base`). Their Tropentarn units (`_90_trp`) get FDGO Ultras (Tropentarn) first.

#### S.O.G. Prairie Fire

Subaddon `ai_presets_factions/sog`, active when the CDLC is loaded.

| Faction | Packs |
| ------- | ----- |
| MACV `B_MACV`, US CIA `B_CIA`, US MEDT `B_MEDT` | Marlboro, Camel, Savage, Morley |
| Australia `B_AUS`, New Zealand `B_NZ` | Camel, Marlboro, Savage, Morley |
| Republic Of Korea `B_ROK` | Hwarang, Marlboro, Savage |
| ARVN `I_ARVN` | Ruby Queen, Marlboro, Savage |
| Royal Lao Army `I_LAO`, FANK `I_CAM`, Vietnamese `C_VIET` | Ruby Queen, Savage, Morley |
| PAVN `O_PAVN`, Viet Cong `O_VC`, Pathet Lao `O_PL`, Khmer Rouge `O_CAM` | Ruby Queen, Kosmos, Savage |

The sappers and demolitions men (59 classes: MACV, SEALs, LRRP, CIDG, Australians, PAVN, VC and the others) get the box of cigars as a [unit class preset](#unit-class-presets). Crews and irregulars get no lighter preset here: S.O.G. units keep S.O.G.'s own lighter.

#### CSLA Iron Curtain

Subaddon `ai_presets_factions/csla`, active when the CDLC is loaded.

| Faction | Packs |
| ------- | ----- |
| CSLA `CSLA`, `CSLA_DES`, Civilians `CSLA_CIV` | Sparta, Kosmos, Apollo Soyuz |
| FIA `FIA`, `FIA_DES` | Sparta, Kosmos, Marlboro |
| Armed Forces of the Midland Coalition `AFMC` | Gudok, Zamok, Sosna, Marlboro, Camel |
| US '85 `US85`, `US85_DES` | Marlboro, Morley, Camel |

The saboteurs of AFMC, US '85 and the FIA get the box of cigars as a [unit class preset](#unit-class-presets); crews, drivers and pilots (39 classes) a lighter instead of their faction's lighters. CSLA's own sappers are engineers and get none. The FIA (`FIA`, `FIA_DES`) get matches.

#### Western Sahara

Subaddon `ai_presets_factions/ws`, active when the CDLC is loaded. The SFIA and Tura classes of the other sides inherit the GUER entry.

| Faction | Packs |
| ------- | ----- |
| SFIA `IND_SFIA_lxWS` (+ `OPF_SFIA_lxWS`) | Casa Sports, Cleopatra, Black Devil, Morley |
| Tura `IND_TURA_lxWS` (+ `BLU_TURA_lxWS`, `OPF_TURA_lxWS`) | Casa Sports, Cleopatra, Black Devil, Mtn Dew Baja Blast |
| ION Services `BLU_ION_lxWS` | Camel, Morley, Marlboro, Newport |
| UNA `BLU_UN_lxWS` | Camel, Morley, Prince |
| NATO (Desert) `BLU_NATO_lxWS` | Morley, Marlboro, Camel, Crayons |

Its explosive specialists, crews and pilots derive from the vanilla classes, so they inherit the vanilla [unit class presets](#unit-class-presets) (cigars, the lighter). SFIA and Tura get matches.

#### Spearhead 1944

Subaddon `ai_presets_factions/spe`, active when the CDLC is loaded.

| Faction | Packs |
| ------- | ----- |
| Wehrmacht `SPE_WEHRMACHT`, Sturmtroopers `SPE_STURM` | Eckstein, Juno |
| La Milice `SPE_MILICE` | Troupes, Eckstein, Juno |
| French Interior Forces `SPE_FFI` | Troupes, Matelot, Lucky Strike |
| French Liberation Army `SPE_FR_ARMY` | Troupes, Lucky Strike, Camel, Craven "A" |
| 40s Civilians `SPE_CIV` | Troupes, Matelot, Eckstein |
| US Army `SPE_US_ARMY` | Lucky Strike, Camel, Morley, Craven "A" |

The sappers and saboteurs (Wehrmacht, paratroopers, Sturmtroopers, FFI) get the box of cigars as a [unit class preset](#unit-class-presets); tank crews, drivers, gun crews and pilots a lighter instead of their faction's lighters. The French Interior Forces (`SPE_FFI`) get matches.

#### Expeditionary Forces

Subaddon `ai_presets_factions/ef`, active when the CDLC is loaded.

| Faction | Packs |
| ------- | ----- |
| MJTF (Desert) `EF_B_MJTF_Des`, MJTF (Woodland) `EF_B_MJTF_Wdl` | Matelot, Morley, Marlboro, Crayons |
| MJTF (Navy) `EF_B_MJTF_Navy` | Matelot, Morley, Marlboro |

The Marine explosive and recon demo specialists get the box of cigars as a [unit class preset](#unit-class-presets); the Marine crews, boat crews and the urban CSAT crewman a lighter. The flight deck crew inherits the lighter from `B_Helipilot_F`.

#### RHS

Subaddons `ai_presets_factions/rhs_afrf`, `ai_presets_factions/rhs_usaf`, `ai_presets_factions/rhs_gref` and `ai_presets_factions/rhs_saf`, one per RHS mod, each active when its mod is loaded. Entries sit on the base classes; the other factions and side variants inherit them.

| Faction | Packs |
| ------- | ----- |
| Russia `rhs_faction_msv` (+ VDV, VDV 1945, VMF, VV, TV, VPVO, VVS, RVA) | Belomorkanal, Parliament, Kosmos, Apollo Soyuz, Marlboro |
| Eastern Militia `rhs_faction_insurgents` | Gudok, Belomorkanal, Zamok, Kosmos |
| US Army `rhs_faction_usarmy` (+ USMC, USAF, USN, SOCOM, woodland and desert variants) | Marlboro, Camel, Newport, Morley |
| CDF Ground Forces, Air Forces, National Guard `rhsgref_faction_cdf_ground`, `_air`, `_ng` (+ `_b`) | Zamok, Sosna, Gudok, Marlboro |
| NAPA `rhsgref_faction_nationalist` | Sosna, Gudok, Marlboro |
| ChDKZ `rhsgref_faction_chdkz` (+ `_g`) | Gudok, Belomorkanal, Kosmos |
| United Nations `rhsgref_faction_un` | Camel, Morley, Prince |
| Horizon Islands Defence Force `rhsgref_faction_hidf` | Matelot, Marlboro, Morley |
| Tanoan Liberation Army `rhsgref_faction_tla` (+ `_g`) | Matelot, Black Devil Pink, Mtn Dew Baja Blast |
| Serbian Army, Air Force `rhssaf_faction_army`, `_airforce` (+ `_opfor`) | Drina, Marlboro, Camel |
| Serbian UN contingent `rhssaf_faction_un` | Drina, Camel, Prince |

The officers have a [unit class preset](#unit-class-presets): a box of cigars on top of their faction's packs. It is set on the first officer class of each line, and the variants below it inherit it:

- AFRF: `rhs_msv_officer_armored`, `rhs_vdv_officer_armored`, `rhs_vdv_recon_officer_armored` (VDV of all camos and the VMF), `rhs_rva_crew_officer`
- USAF: `rhsusf_army_ocp_officer` (+ UCP), `rhsusf_usmc_marpat_wd_officer`, `rhsusf_usmc_recon_marpat_wd_officer` (+ desert), `rhsusf_socom_swcc_officer`
- GREF: the CDF officers `rhsgref_cdf_reg_officer`, `_para_officer`, `_ngd_officer` (+ BLUFOR and UN), the ChDKZ `rhsgref_ins_commander` and `rhsgref_ins_squadleader` (+ Green Star), the NAPA field commanders `rhsgref_nat_commander` and `rhsgref_nat_pmil_commander`
- SAF: the army officers `rhssaf_army_m10_digital_officer`, `_m10_para_officer`, `_m93_oakleaf_summer_officer` (+ OPFOR), the UN officers `rhssaf_un_m10_digital_officer` and `_m10_digital_desert_officer`

Crew commanders get none.

The explosive specialists and saboteurs get the same box of cigars: USAF `rhsusf_army_ocp_explosives` (+ UCP), `rhsusf_usmc_marpat_wd_explosives` (+ desert), `rhsusf_socom_marsoc_cso_eod`; SAF the five `_exp` classes (+ OPFOR); GREF the saboteurs `rhsgref_ins_saboteur` (+ Green Star), `rhsgref_nat_saboteur`, `rhsgref_nat_pmil_saboteur`, `rhsgref_tla_saboteur` (+ `_g_`). AFRF has no explosive specialist, only engineers, and engineers get none.

Vehicle crews and pilots get a lighter instead of their faction's lighters (`cigs_lighters[]`): AFRF `rhs_msv_crew`, `rhs_vdv_crew`, `rhs_rva_crew` (all camos) and `rhs_pilot_base` (every AFRF pilot and the Serbian air force pilots); USAF the Army and USMC crewmen, LAR crews, heli pilots and crews, `rhsusf_airforce_jetpilot` and the SWCC boat crew; GREF the CDF, HIDF, ChDKZ, NAPA and TLA crews and pilots; SAF the army and UN crews.

The irregulars get matches on the faction: the Eastern Militia (`rhs_faction_insurgents`), NAPA (`rhsgref_faction_nationalist`), ChDKZ (`rhsgref_faction_chdkz`, + `_g`) and TLA (`rhsgref_faction_tla`, + `_g`).

#### 3CB Factions and 3CB BAF

Subaddons `ai_presets_factions/3cb` (3CB Factions) and `ai_presets_factions/3cb_baf` (3CB BAF), each active when its mod is loaded. `ai_presets_factions/3cb_baf_cw` covers the Woodland Cold War factions and officer, which come from an optional 3CB BAF PBO (`Optionals\Addons\uk3cb_baf_units_woodland_cw.pbo`), and is active only when that PBO is loaded. 3CB has no inheritance between its faction classes, so every side class (`UK3CB_<X>_O`, `_B`, `_I`, civilians also `_C`) has its own entry; all sides of a faction get the same packs unless noted.

| Faction | Packs |
| ------- | ----- |
| AAF `AAF`, Altis Police `APD` | Almyra, Morley, NIL |
| FIA `FIA` | Almyra, Morley, Black Devil Pink, NIL |
| Malden Defence Force `MDF` | Matelot, Marlboro, Morley |
| Tanoa Nationalist Militia `TNM` | Matelot, Black Devil Pink, Mtn Dew Baja Blast |
| Horizon Islands Gendarmerie `TPD` | Matelot, Morley, NIL |
| Livonia Defence Force `LDF` | Lipa Dzwonek, Lipa, Voron, NIL |
| Livonia Forest Rangers `LFR` | Lipa, Lipa Dzwonek, NIL |
| Livonian Nationalist Militia `LNM` | Lipa, Popularne, NIL |
| Livonia Separatist Militia `LSM` | Belomorkanal, Parliament, Lipa, Kosmos |
| Chernarus Civilians `CHC` | Gudok, Zamok, Sosna, Belomorkanal, Marlboro |
| Chernarus Police `CPD` | Zamok, Gudok, Marlboro |
| NAPA `NAP` | Sosna, Gudok, Marlboro |
| Chernarus Communist Militia `CCM_O`, ChDKZ Red Star `CHD_O`, `CHD_W_O` | Gudok, Belomorkanal, Kosmos |
| Chernarus Local Defence Volunteers `CCM_B`, ChDSZ Blue Star `CHD_B`, `CHD_W_B` | Zamok, Sosna, Marlboro |
| Chernarus Nationalist Militia `CCM_I` | Sosna, Gudok, Marlboro |
| ChDZZ Green Star `CHD_I`, `CHD_W_I` | Sosna, Gudok, Zamok |
| Grozovia Armed Forces `GAF` | Zamok, Belomorkanal, Marlboro |
| Nogovan Freedom Alliance `NFA` | Sparta, Belomorkanal, Marlboro |
| Nogova Police `NPD` | Sparta, Marlboro, Morley |
| Kolgujev Defence Force `KDF` | Belomorkanal, Parliament, Kosmos, Marlboro |
| Takistan National Army `TKA` | Zargabad, Jaffudi, Sharig, Marlboro |
| Takistan Civilians `TKC` | Zargabad, Sharig, Jaffudi, Kosmos, Marlboro |
| Takistan National Police `TKP` | Zargabad, Jaffudi, Marlboro |
| Takistan Insurgents `TKM_O`, Tribal Fighters `TKM_I` | Zargabad, Sharig, Kosmos |
| Takistan Pro-Government Militia `TKM_B` | Zargabad, Sharig, Marlboro |
| Afghan National Army `ANA_B`, Afghan National Police `ANP_B` | Zargabad, Sharig, Marlboro |
| Ardistan Army `ARD` | Sharig, Zargabad, Belomorkanal |
| Karzeghistan Royal Guard `KRG` | Jaffudi, Sharig, Marlboro |
| Middle East Civilians `MEC` | Zargabad, Cleopatra, Jaffudi, Alborz, Marlboro |
| Middle East Insurgents `MEI` | Zargabad, Cleopatra, Sharig, Alborz |
| Middle East Extremists `MEE` | Sharig, Cleopatra, Alborz, Zargabad |
| African Desert Army `ADA` | Sportsman, Casa Sports, Cleopatra, Marlboro, Camel |
| African Desert Army Paramilitary `ADR` | Sportsman, Casa Sports, Cleopatra, Marlboro |
| African Desert National Police `ADP` | Sportsman, Casa Sports, Cleopatra, Camel |
| African Desert Civilians `ADC` | Sportsman, Casa Sports, Cleopatra, Camel, Marlboro |
| African Desert Civilian Militia `ADG`, Militia `ADM` | Sportsman, Casa Sports, Cleopatra, Black Devil Pink |
| African Desert Extremists `ADE` | Casa Sports, Sportsman, Cleopatra, Camel |
| PLM `PLM` | Camel, Marlboro, Black Devil Pink |
| Western European Insurgents `WEI` | Matelot, Ducados, Lambert & Butler, Marlboro, Camel, Black Devil Pink, NIL |
| UN Peacekeepers `UN` | Camel, Morley, Prince |
| ION Services, all camos and sides `ION_<side>_<camo>` | Camel, Morley, Marlboro, Newport |
| CSAT Europe, Middle East, Mediterranean, Navy, Winter, Urban `CSAT_<W/B/M/F/S/U>_O` | Alborz, Apollo Soyuz, Kosmos |
| CSAT Pacific, Navy (Pacific) `CSAT_G_O`, `CSAT_N_O` | Shanhai, Alborz, Apollo Soyuz |
| CSAT Africa `CSAT_A_O` | Alborz, Apollo Soyuz, Sportsman |
| Cold War USSR Early `CW_SOV_O_EARLY` | Kosmos, Belomorkanal |
| Cold War USSR Late `CW_SOV_O_LATE` | Kosmos, Apollo Soyuz, Belomorkanal |
| Cold War US Early, Late `CW_US_B_EARLY`, `_LATE` | Marlboro, Camel, Morley |
| British Armed Forces (3CB BAF), all services and camos `UK3CB_BAF_Faction_<Army/Navy/Airforce>_<MTP/Desert/Temperate/Woodland/Tropical/Arctic>` | Lambert & Butler, Marlboro, Morley |
| British Armed Forces (3CB BAF), Woodland Cold War `UK3CB_BAF_Faction_<Army/Navy/Airforce>_Woodland_CW` | Embassy, Marlboro, Morley |

The officers have a [unit class preset](#unit-class-presets): a box of cigars on top of their faction's packs.

- **3CB Factions:** 3CB has no shared officer class, so every faction and side has its own entry, `UK3CB_<X>_<side>_OFF`, plus the AAF SF officers, the CSAT and Cold War field officers, the Cold War VDV field officers and the PLM political officers (109 classes). Police factions (`APD`, `TPD`, `ADP`, `ANP` / `ABP`, `TKP`) get none, as their officers are constables. Junior officers and crew commanders get none either.
- **3CB BAF:** set on the Royal Marines officer of each camo (`UK3CB_BAF_Officer_<camo>_RM`, MTP: `UK3CB_BAF_Officer_MTP_RM_H`). 3CB derives the Army officers from them, so all BAF officers carry it.

In 3CB Factions the demolition experts (`UK3CB_<X>_<side>_DEM`, the SF, Cold War, VDV and other `_DEM` variants; no divers) get the same box of cigars, and the crews and pilots a lighter instead of their faction's lighters: the `_CREW`, `_TANK_CREW`, `_HELI_PILOT`, `_JET_PILOT` and other crew and pilot classes, set on their `_Crew_base` / `_Pilot_base` class where every unit below it is a crewman or pilot. That is 168 demolition and 143 crew and pilot entries, generated from the 3CB configs. Civilian factions get none. In 3CB BAF the crews and pilots get the lighter per camo, Woodland Cold War included: the Royal Marines crewman (and the Army crewman and helicopter crew derived from it), the RTR crew and the helicopter pilots (Royal Navy, Army, RAF). The 3CB BAF explosive specialists get the box of cigars, per camo on the Royal Marines one (`UK3CB_BAF_Explosive_<camo>_RM`, MTP: `_RM_H`), from which the Army, recce and BPT variants derive.

The guerrillas, insurgents and militias get matches on the faction, all sides: FIA, TNM, LNM, LSM, NAP, NFA, TKM, MEI, MEE, ADG, ADM, ADE, PLM, WEI, CCM, CHD and CHD_W.

## Compat presets

A compat can answer for a unit before the [unit class](#unit-class-presets) and [faction presets](#faction-presets) are read: for gamemodes whose units don't carry their real faction, like Antistasi. Register a function in `cigs_ai_compats`, in your mod's config or in a mission's `description.ext`:

```cpp
class cigs_ai_compats {
    class MyMod_Gamemode {
        priority = 0;                                   // Optional - a higher one is asked first
        condition = "!isNil 'MyMod_gamemodeActive'";    // Optional - SQF, needs to return a BOOL
        function = "MyMod_fnc_cigPresets";              // Name of the function
    };
};
```

The function runs on the server, gets `[_unit]` and returns:

| Return | Effect |
| ------ | ------ |
| `nil` | Not its unit. The next compat is asked, then the unit class and faction presets. |
| Hashmap with `"packs"`, `"lighters"` and / or `"packsExtra"` (arrays of classnames) | The unit's presets, in place of its unit class and faction presets. An empty `"packs"` array means no packs. |
| Hashmap without `"packs"`, e.g. an empty one | Its unit, but no packs to give: it skips the unit class and faction presets and gets the terrain presets, then the default presets. |

```sqf
// MyMod_fnc_cigPresets
params ["_unit"];
switch (_unit getVariable ["MyMod_faction", ""]) do {
    case "occupants": { createHashMapFromArray [["packs", ["cigs_eckstein_cigpack"]]] };
    case "partisans": { createHashMap };     // local people: the terrain presets
    default { nil };                         // not a gamemode unit: the normal presets
};
```

- **Where it ranks.** Compat presets come after the scripts, the module and the pack selection, and before the unit class and faction presets. They are switched with them by *Use Config Presets*. See [Mission Makers](mission-makers.md#which-packs-a-side-gets).
- **Resolved once per mission.** The entries and their conditions are read on the first unit of the mission, so a condition can check the mission but must already be true by then (e.g. set in preInit). A mission entry replaces a mod entry of the same name.
- **Keep the function quick.** It runs for every unit that gets cigarettes, and can run more than once for the same unit. Cache config lookups (e.g. per faction) and return copies, not your cached hashmap.
- **Drop unloaded classnames yourself** if your lists can contain optional brands: the compat's lists are used as they are.

### Antistasi template presets

[Antistasi](https://steamcommunity.com/sharedfiles/filedetails/?id=2867537125) spawns its AI as generic classes of the FIA factions (`a3a_unit_west`, `a3a_unit_east`, `a3a_unit_reb*`, `a3a_unit_civ`) and dresses them with loadouts. The unit class and faction presets would give all of them FIA packs. Their real faction is the Antistasi template loaded for their role (Occupants, Invaders, Rebels, Civilians), a class in `configFile >> "A3A" >> "Templates"`, and that's where their presets go:

| Property | Type | Description |
| -------- | ---- | ----------- |
| `cigs_packs_<tier>[]` | classes | Packs for one tier of the template's units: `militia`, `military`, `sf`, `police` or `other`. Replaces `cigs_packs[]` for that tier. |
| `cigs_packs[]` | classes | Packs for every unit of the template without a tier preset, except the police. An empty array means they get no packs. |
| `cigs_lighters[]` | classes or `{ class, weight }` | Lighters for every unit of the template. Missing or empty: the [lighter pool](#lighter-pools). |
| `cigs_era` | text | Lighter era of the template's units, see [lighter pools](#lighter-pools). The included IFA, SPEX and EAW templates are `"ww2"`, 3CB Cold War US and USSR `"coldwar"`. |

```cpp
class A3A {
    class Templates {
        class MyMod_Base;
        class MyMod_Army_Arid : MyMod_Base {
            cigs_packs[]         = { "cigs_marlboro_cigpack", "cigs_camel_cigpack" };
            cigs_packs_militia[] = { "cigs_almyra_cigpack" };
        };
    };
};
```

- **For Antistasi units, the template replaces the unit class and faction presets.** It is a [compat preset](#compat-presets), active in Antistasi missions only (`missionConfigFile >> "A3A"`). `cigs_packsExtra[]` of the generic unit classes doesn't apply.
- **A template without an entry** leaves its units to the terrain presets and then the default presets, not to the FIA presets.
- **The tier** comes from the unit's Antistasi loadout (`unitType`, e.g. `loadouts_occ_military_Rifleman`). Civilians have no tier.
- **Police are local.** A template plays on many maps, and its police are the local force. Without `cigs_packs_police[]` they get the terrain preset of the map being played, not the template's `cigs_packs[]`.
- **Templates inherit from each other.** A preset on a parent template reaches its children, e.g. the climate variants. Declare each template class with its real parent from Antistasi's `Templates.hpp`.
- **Mods with their own Antistasi templates** can add these properties to them, no dependency needed.
- Immersive Cigs brings its template presets in the subaddon `ai_presets_compats/a3a`, which only loads with Antistasi. Only the Antistasi Community version is supported.

#### Included Antistasi template presets

Occupants and Invaders smoke what the same army smokes in its [faction preset](#included-faction-presets). Rebels and civilians have no entry: Antistasi plays them on any map, so they get the map's [terrain preset](#terrain-presets), like the police. The exception are era templates such as EAW (1930s China), whose rebels and civilians would otherwise get modern brands.

A dash means that tier gets the template's packs.

| Template | Packs | Militia (`militia`) | Special forces (`sf`) |
| -------- | ----- | ------------------- | --------------------- |
| A3 NATO Arid, NATO Temperate | Morley, Marlboro, Newport, Camel, Crayons | – | Lambert & Butler, Marlboro, Morley, NIL (CTRG) |
| A3 NATO Tropical, NATO Apex | Morley, Marlboro, Matelot, Crayons | – | as NATO Arid |
| A3 NATO/UK Tropical, Temperate, Arid | Lambert & Butler, Marlboro, Morley, NIL | – | as NATO Arid |
| A3 CSAT Arid, CSAT Temperate | Alborz, Apollo Soyuz, Kosmos | – | – |
| A3 CSAT Apex | Shanhai, Alborz, Apollo Soyuz | – | Shanhai, Alborz, NIL (Viper) |
| A3 CSAT Enoch | as CSAT Arid | – | Kosmos, Apollo Soyuz, Parliament, Voron (Spetsnaz) |
| A3 AAF | Almyra, Morley, NIL | – | – |
| A3 LDF | Lipa Dzwonek, Lipa, Voron, NIL | – | – |
| A3 ION | Camel, Morley, Marlboro | – | – |
| RHS AFRF Arid, Temperate; RHS VDV Temperate, Arid | Belomorkanal, Parliament, Kosmos, Apollo Soyuz, Marlboro | Belomorkanal, Kosmos, Apollo Soyuz | Parliament, Kosmos, Marlboro |
| RHS ChDKZ | Gudok, Belomorkanal, Kosmos | – | – |
| RHS CDF | Zamok, Sosna, Gudok, Marlboro | Gudok, Sosna | – |
| RHS US Army Arid, Temperate; RHS USMC Arid, Temperate | Marlboro, Camel, Newport, Morley | – | – |
| RHS SAF | Drina, Marlboro, Camel | – | – |
| RHS HIDF | Matelot, Marlboro, Morley | – | – |
| RHS TLA | Matelot, Black Devil Pink, Mtn Dew Baja Blast | – | – |
| 3CB CSAT BEAR, CSAT GRYPHON | Alborz, Apollo Soyuz, Kosmos | – | – |
| 3CB CSAT VIPER | Shanhai, Alborz, Apollo Soyuz | – | – |
| 3CB CSAT SCIMITAR | Alborz, Apollo Soyuz, Sportsman | – | – |
| 3CB AAF, AAF Brown | Almyra, Morley, NIL | – | – |
| 3CB MDF | Matelot, Marlboro, Morley | – | – |
| 3CB HIDF | Matelot, Marlboro, Morley | – | – |
| 3CB Cold War TLA, Cold War TNM | Matelot, Black Devil Pink, Mtn Dew Baja Blast | – | – |
| 3CB Cold War PLM | Kosmos, Marlboro, Black Devil Pink | – | – |
| 3CB LDF | Lipa Dzwonek, Lipa, Voron, NIL | Lipa, Popularne, NIL | – |
| 3CB GAF Temperate (Grozovia) | Zamok, Belomorkanal, Marlboro | – | – |
| 3CB TKA East, TKA West, TKA Mix | Zargabad, Jaffudi, Sharig, Marlboro | – | – |
| 3CB ANA | Zargabad, Sharig, Marlboro | – | – |
| 3CB KRG | Jaffudi, Sharig, Marlboro | – | – |
| 3CB ADA | Sportsman, Casa Sports, Cleopatra, Marlboro, Camel | – | – |
| 3CB Cold War US | Marlboro, Camel, Morley | – | – |
| 3CB Marines Temperate | Marlboro, Camel, Newport, Morley | – | – |
| 3CB Cold War USSR | Kosmos, Apollo Soyuz, Belomorkanal | Kosmos, Belomorkanal | – |
| 3CB ION Arid, Temperate, Arctic | Camel, Morley, Marlboro, Newport | – | – |
| 3CB BAF Arid, Arctic, Temperate, Tropical | Lambert & Butler, Marlboro, Morley | – | – |
| IFA UK ARMY | Player's Navy Cut, Craven "A" | – | – |
| IFA ALLIES | Player's Navy Cut, Lucky Strike, Craven "A", Camel | – | – |
| SPEX Commonwealth, SPEX CW NAC | Player's Navy Cut, Craven "A" | – | – |
| CUP SLA | Bagango, Kosmos, Apollo Soyuz | – | – |
| PRACS SLA Arid, SLA Temperate | Bagango, Kosmos, Apollo Soyuz | – | – |
| PRACS SLA Guards Arid, SLA Guards Temperate | Bagango, Apollo Soyuz, Kosmos | – | – |
| TMT Turkish Army | Samsun, Marlboro, Camel | – | – |
| EAW IJA | Golden Bat | – | – |
| EAW NRA | Hatamen, Lucky Strike | – | – |
| EAW PLA, EAW Rebel, EAW Civilians | Hatamen, Golden Bat | – | – |

## Terrain presets

Units whose unit class and faction have no preset get the packs that are locally available on the current terrain, whatever their side. This is mainly for civilians: vanilla `CIV_F` is one faction for Altis, Tanoa and Livonia, so only the terrain can say which brands are local. Add a class named after the terrain's `worldName` to `cigs_terrainPacks`:

```cpp
class cigs_terrainPacks {
    class MyTerrain {                                       // worldName
        packs[] = { "cigs_gudok_cigpack", "cigs_zamok_cigpack", "cigs_sosna_cigpack" };
        era = "coldwar";                                    // optional: the lighter era, see Lighter pools
    };
};
```

- **No dependency needed.** It is a plain root class, so a terrain mod can add its own entry without requiring Immersive Cigs, and nothing in `CfgWorlds` is touched.
- **The same for all sides.** Every unit without a faction preset gets these packs, civilians and soldiers alike. An empty array means those units get no packs. Terrains without an entry leave them to the default presets.
- **Classnames that aren't loaded are dropped**, as with faction presets.
- **`era`** (optional) is the [lighter era](#lighter-pools) of the terrain, for units whose presets set none. The included entries: `"ww2"` for Normandy and Mortain, `"coldwar"` for Weferlingen and Stožec, `"vietnam"` for the S.O.G. and the mod Vietnam War terrains. Terrains without one are modern.
- **Where it ranks.** After the unit class and faction presets, before the default presets. A unit class's `cigs_packsExtra[]` is added to them. Server admins can turn them off with *Use Terrain Presets*.

### Included terrain presets

They are in the addon `ai_presets_terrains` (`terrainPacks.hpp`). Each terrain lists what a local shop would sell: the regional brand first, then other brands of the region and era, then international brands that fit the era. Units pick 1–3 at random. No gag brands and no Voron, as these reach civilians and soldiers alike; only the science fiction terrains get Baja Blast and Black Devil Pink. The WW2-era looks (Craven "A", Eckstein, Juno, Lucky Strike, Troupes) only appear on the 1940s terrains.

Every vanilla military and guerrilla faction has its own faction preset, so these reach the civilians and mod factions without a preset. VR has no entry.

| Terrain | Packs |
| ------- | ----- |
| Altis `Altis`, Stratis `Stratis` | Almyra, Morley, Marlboro, Camel, NIL |
| Malden `Malden` | Matelot, Morley, Marlboro, Camel, NIL |
| Tanoa `Tanoa` | Matelot, Morley, Shanhai, Marlboro, Camel, NIL |
| Livonia `Enoch` | Lipa, Lipa Dzwonek, Popularne, Marlboro, Camel, NIL |
| Weferlingen (Global Mobilization) `gm_weferlingen_summer`, `gm_weferlingen_winter` | f6, Ernte 23, FDGO Ultras (Flecktarn), Kosmos, Apollo Soyuz, Marlboro |
| Cam Lao Nam, Khe Sanh, The Bra (S.O.G. Prairie Fire) `Cam_Lao_Nam`, `vn_khe_sanh`, `vn_the_bra` | Ruby Queen, Savage, Marlboro, Camel, Kosmos |
| Stožec (CSLA Iron Curtain) `Stozec` | Sparta, Kosmos, Apollo Soyuz, Popularne, f6 |
| Sefrou-Ramal (Western Sahara) `SefrouRamal` | Casa Sports, Cleopatra, Camel, Marlboro, Morley |
| Normandy, Mortain (Spearhead 1944) `SPE_Normandy`, `SPE_Mortain` | Troupes, Matelot, Eckstein, Juno, Lucky Strike, Craven "A", Camel |

The CDLC entries need no dependency: they only apply while that terrain is loaded. The CDLC factions keep their own faction presets, so these reach the other factions on the terrain. Expeditionary Forces and Reaction Forces bring no terrain.

Mod terrains, also without a dependency. The modern ones leave out Kosmos and the WW2 looks, the Vietnam War ones get the S.O.G. packs, and the science fiction ones the global filler plus the gag brands Baja Blast and Black Devil Pink, as no real era applies there. Empty test maps (VEU Expanses) get no entry:

| Terrain | Packs |
| ------- | ----- |
| Chernarus, Chernarus (Summer), Chernarus (Winter), Utes (CUP) `chernarus`, `chernarus_summer`, `Chernarus_Winter`, `utes`<br>Namalsk `namalsk` | Gudok, Zamok, Sosna, Belomorkanal, Apollo Soyuz, Marlboro, Camel |
| Chernarus 2020 (CUP Maps 2.0) `cup_chernarus_A3` | Gudok, Zamok, Sosna, Belomorkanal, Parliament, Apollo Soyuz, Marlboro, Camel |
| Ivanivkova `Ivanivokova`, Korsac `VTF_Korsac`, `VTF_Korsac_Winter`, Lesser Swamp `ST_Swamp`, Project Raid `RaidMap`, Vereskovo `Vereskovo` | Gudok, Zamok, Sosna, Pryluky Osoblyvi, Prima, Belomorkanal, Parliament, Apollo Soyuz, Marlboro, Camel |
| Takistan, Takistan Mountains, Desert, Shapur, Proving Grounds (CUP) `takistan`, `Mountains_ACR`, `Desert_E`, `Shapur_BAF`, `ProvingGrounds_PMC`<br>Lythium `lythium`, Kunduz River `kunduz_valley`, Kunduz `Kunduz`, Anizay `tem_anizay`, Uzbin Valley `uzbin`, North Takistan `NorthTakistan` | Jaffudi, Zargabad, Sharig, Marlboro, Camel |
| Zargabad (CUP) `zargabad`, Zargabad 2025 (CUP Maps 2.0) `cup_Zargabad_a3` | Zargabad, Jaffudi, Sharig, Marlboro, Camel |
| Sahrani, United Sahrani (CUP) `sara`, `sara_dbe1` | Ducados, Bagango, Morley, Marlboro, Camel, NIL |
| Southern Sahrani, Porto, Rahmadi (CUP) `saralite`, `porto`, `intro`<br>Sehreno `Sehreno` | Ducados, Morley, Marlboro, Camel, NIL |
| Bystrica, Bukovina (CUP) `Woodland_ACR`, `Bootcamp_ACR`<br>Šumava `brf_sumava` | Sparta, Marlboro, Camel, Morley, NIL |
| Ruha `ruha`, Virolahti `vt7`, Maksniemi `Maksniemi` | Klubi, John Silver, Marlboro, Camel, Morley, NIL |
| Stubbhult `stubbhult`, Archie (Winter) `archie_w`, Mehland `mehland`, Tria `jns_tria` | John Silver, Prince, Marlboro, Camel, Morley, NIL |
| Kujari `tem_kujari` | Sportsman, Casa Sports, Marlboro, Camel, Morley, NIL |
| Niakala `juju_kalahari` | Sportsman, Casa Sports, Cleopatra, Marlboro, Camel, Morley, NIL |
| Isla Duala `isladuala3` | Sportsman, Cleopatra, Marlboro, Camel, Morley, NIL |
| Green Valley `green_valley` | Casa Sports, Cleopatra, Marlboro, Camel, Morley, NIL |
| Rosche `WL_Rosche` | Ernte 23, FDGO Ultras (Flecktarn), Marlboro, Camel, NIL, Morley |
| Napf `Napf`, `NapfWinter` | Parisienne, NIL, Marlboro, Camel, Morley |
| Pulau `pulau`, Tembelan `Tembelan`, Prei Khmaoch Luong `rhspkl` | Gudang Garam, Marlboro, Camel, Morley, NIL |
| Lingor `lingor3`, Dingor `dingor`, Colombia `UMB_Colombia` | Pielroja, Marlboro, Camel, Morley, NIL |
| Regero `regero` | Pielroja, Ducados, Marlboro, Camel, Morley |
| Mull of Kintyre `rof_mok`, Djalka `K9S_Djalka` | Lambert & Butler, Marlboro, Camel, Morley, NIL |
| Drakovac `drakovac` | Drina, Marlboro, Camel, Morley, NIL |
| Kaska `kaska` | Belomorkanal, Parliament, Kosmos, Apollo Soyuz, Marlboro |
| Yulakia `yulakia`, Lybor `VTF_Lybor`, `VTF_Lybor_Winter` | Apollo Soyuz, Gudok, Zamok, Sosna, Prima, Belomorkanal, Parliament, Marlboro, Camel, NIL |
| G.O.S Leskovets `pja314` | BT, Apollo Soyuz, Gudok, Zamok, Sosna, Belomorkanal, Marlboro, Camel, NIL |
| G.O.S Al Rayak `pja310` | Alborz, Cleopatra, Jaffudi, Zargabad, Sharig, Marlboro, Camel |
| Sa'hatra `juju_sahatra` | Sumer, Cleopatra, Jaffudi, Zargabad, Sharig, Marlboro, Camel |
| Hue `Hue`, Tien Giang `rtbf_tien_giang`, November-Seven `rtbf_november_seven`, Fox Hutan `fox_hutan`, Pamai `fox_pamai`, Vanam `fox_vanam`<br>S.O.G. Nickel Steel `dong_giang`, `vnx_rssz`<br>UNSUNG `csj_lowlands`, `DaKrong`, `RungSat`, `song_bin_tanh`, `urx_jnd_balong`, `urx_jnd_dakpek` | Ruby Queen, Savage, Marlboro, Camel, Kosmos |
| OPTRE (Operation TREBUCHET, First Contact) `OPTRE_Arcadia`, `OPTRE_Archipelago`, `Glassed`, `OPTRE_Installation04`, `OPTRE_Snowlands`, `OPTRE_Wetlands`, `Blood_OPTRE`, `OPTRE_EridanusSecundus`, `OPTRE_Gridlock`, `OPTRE_Harvest`, `OPTRE_iberius`, `OPTRE_Kholo`, `OPTRE_Madrigal`, `OPTRE_Phobos`, `OPTRE_Roost`, `OPTRE_Sandstorm`<br>The Kuiper Engagements `TKE_Ext_Europa`, `TKE_Ext_Ganymede` | Morley, NIL, Marlboro, Camel, Mtn Dew Baja Blast, Black Devil Pink |

## Default pack presets

The packs AI get when the mission has no *Configure AI Cigs* module come from presets in `class cigs_ai_defaultPacks`. A newly placed module also starts with these packs ticked. See [Mission Makers](mission-makers.md#which-packs-a-side-gets) for how the sources are prioritised.

How they're resolved:

- A preset is **active** when all its `requiredAddons[]` are loaded (CfgPatches) and its `condition` returns `true`. Both are optional.
- **Per side**, the active preset with the highest `priority` that defines that side wins.
- A preset only needs to list the sides it changes. The others fall through to lower priorities.

| Preset | Priority | Active when | Sides |
| ------ | -------- | ----------- | ----- |
| `Vanilla` | 0 | always | all four |

### Adding your own preset

Add a class to `cigs_ai_defaultPacks` in your mod's `config.cpp`. Make your `CfgPatches` require `cigs_ai`, so your preset loads after the base class.

```cpp
class cigs_ai_defaultPacks {
    class MyMod_Desert {
        priority = 20;                                  // Higher wins. Vanilla is 0.
        requiredAddons[] = { "my_desert_units" };       // Optional - all need to be loaded
        condition = "true";                             // Optional - SQF, needs to return a BOOL
        WEST[] = { "cigs_lucky_strike_cigpack" };       // Optional per side: WEST, EAST, GUER, CIV
        GUER[] = { "cigs_black_devil_cigpack" };
    };
};
```

Here, WEST and GUER come from `MyMod_Desert`, while EAST and CIV fall through to `Vanilla`.

> [!TIP]
> Prefer `requiredAddons[]` over `condition` to check for a mod.
> Presets are resolved early (in preInit and in 3DEN), and only once per game session. Variables set later (e.g. in postInit) don't exist yet when `condition` is checked.

## Lighter pools

AI Cigs gives a unit lighters or matches for part of its smokable cigarettes. It picks a random 10-85% of them and uses at most 2 items, each filled with the lights still needed. This also applies to units that came with their own packs, as long as they carry nothing to light them with.

The items come from the unit's `cigs_lighters[]` ([compat](#compat-presets), [unit class](#unit-class-presets) or [faction](#faction-presets) presets). Without one, they come from the pool of the unit's **era** in `class cigs_ai_lighterPools`:

| Pool | Items (weight) |
| ---- | -------------- |
| `ww2` | Matches (80), Matchbook (15), Storm Matches (5). No lighters. |
| `coldwar` | Matches (45), Cricket Lighter (35), Matchbook (15), Storm Matches (4), Lighter (1) |
| `vietnam` | S.O.G. lighter (35), Matches (40), Cricket Lighter (25). The S.O.G. lighter only with S.O.G. Prairie Fire loaded. |
| `modern` | Disposable Lighter (45), Cricket Lighter (30), Matches (14), Matchbook (9), Storm Matches (1), Lighter (1) |

The era comes from the first of these that sets one:

| Priority | Source | Set by |
| -------- | ------ | ------ |
| 1 | `cigs_aiCigs_era`: one era for everyone, or one per side | a script, see [Scripting API](api.md#ai-cigs-lighter-era) |
| 2 | *AI Lighter Era* CBA setting, unless *Auto* | the server admin, see [Server Admins](server-admins.md#immersive-cigs---ai) |
| 3 | `cigs_era` of the [compat](#compat-presets), else the [unit class](#unit-class-presets), else the [faction](#faction-presets) preset, while *Use Config Presets* is on | the mod, unit and faction mods |
| 4 | `era` of the [terrain preset](#terrain-presets), while *Use Terrain Presets* is on | the mod and terrain mods |
| 5 | `vietnam` while S.O.G. Prairie Fire is loaded, otherwise `modern` | |

An era without a pool class is skipped with a warning in the RPT. The included faction presets set `ww2` for Spearhead 1944, `coldwar` for Global Mobilization, CSLA Iron Curtain and the 3CB Cold War factions, and `vietnam` for S.O.G. Prairie Fire.

Both the pools and `cigs_lighters[]` take a classname (weight 1) or a `{ classname, weight }` pair. Classnames that aren't a loaded lighter are dropped. The refillable Lighter (50 uses) is meant for players, so AI only get it now and then. Vehicle crews and pilots get Cricket (50), Disposable (40) or the refillable Lighter (10); in Spearhead 1944 they get Matches (60) or Storm Matches (40) instead.

```cpp
class cigs_ai_lighterPools {
    class modern {
        lighters[] = { { "cigs_lighter_disposable", 50 }, { "my_lighter", 10 } };
    };
    class scifi {                                           // an era of your own: cigs_era = "scifi";
        lighters[] = { { "my_plasma_lighter", 1 } };
    };
};
```
