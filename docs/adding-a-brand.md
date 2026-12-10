# Adding a Brand

[Back to the documentation overview](README.md) · [Modders](modders.md)

> [!TIP]
> Working with an AI coding assistant? Point it at the [LLM instructions](../tools/llm/README.md). They cover the steps below and build the texture from your pictures.

> [!TIP]
> This page is about adding a brand **to this repository**. To release a brand as **your own mod**, use the [Immersive Cigs extension template](https://github.com/OverlordZorn/immersion-cigs-extension-template) instead. It comes with its own step-by-step guide.

## How to Contribute

You have basically two options.
1. Make a PR to the main mod here and have your brand merged
2. Make a mod thats dependent on the main mod.

Don't want to make it yourself? [Suggest the brand](https://github.com/CVO-Org/immersive-cigs-rewrite/issues/new?template=brand_suggestion.yml) with the Brand Suggestion issue template.

I would apprechiate if you do not reupload the whole mod just to add some cigs or make some minor changes.
We dont need 10 more messy and buggy cig mods on the workshop.


## 1. Copy an existing addon folder which you want to use as a base for your cig brand
Some Cigarettes have differnt models, be it the Cigarettes or the cigpacks

Keep `data/model.cfg`: it gives the pack model its own CfgModels entry. Without it the model uses the engine's global default, which other mods sometimes break. `tools/check_model_cfg.py` checks this.

## 2. Rename the Folder and replace all needed Strings inside the addon
1. `$PBOPREFIX$`
2. `script_component.hpp`
3. `stringtable.xml` - dont forget to change keys, not only the Strings themselves
4. `config.cpp` - Add yourself to the 'author' and 'authors[]'

## 3. Retexturing
### 3.1 Object Textures
One texture, `addons/~youraddon~/data/texture.paa`, covers both the pack and the cigarettes. The cigarettes are the shared models in `addons/base/data/`, which take your texture through `hiddenSelectionsTextures[]`, so you don't copy any cigarette models.

Pick the cigarette in `cigs_glasses.hpp` and `cigs_hmd.hpp`:
- with a filter (85 mm): `QPATH_BASE_MODEL_CIG0` … `CIG4`, as in `morley`
- without a filter (56 mm): `QPATH_BASE_MODEL_NOFILTER_CIG0` … `CIG4`, as in `eckstein`. The paper ends at the mouth with a tobacco end; the filter part of the texture (u 391–585) isn't used.
- slim (about 100 mm, 5.3 mm thick): `QPATH_BASE_MODEL_SLIM_CIG0` … `CIG4`. The layout is the filter cigarette's, but the paper shows the strip 25 % longer and the strip goes round a thinner cigarette: a logo looks 1.25 times as long and 0.7 times as wide. Draw it about 0.8 times as long and 1.4 times as wide to make up for it.
- papirosa (about 99 mm): `QPATH_BASE_MODEL_PAPIROSA_CIG0` … `CIG4`. The filter part of the strip (u 391–591) is the 60 mm cardboard mouthpiece tube, pinched flat at the mouth, and its end disc (around u 658, v 119) is the tube's open end. Paint both as plain paper and card, not as a filter. Only the 37 mm of paper burns; the strip's true scale applies there.

Either way, print the logo on the paper's end next to the filter (u 330–389): that end stays as the cigarette burns down. See [Gear Icons](gear-icons.md) for the strip's layout.

Turn the logo so it reads from the front of the cigarette: its top points towards the filter (towards the mouth end without a filter), so text runs top to bottom in the strip. Text and a mark go on top of each other along the cigarette, the mark nearer the filter. Morley, Kosmos or Lucky Strike show how it looks.

On a cigarette without a filter, keep the logo a bit away from the mouth end: around u 273–327 instead of right at the end, as on Lucky Strike and Craven.

There is a "template PSD" in `tools/PSD UI Automations` which you can use.

Or build the texture from separate pictures (one per pack face, plus a small logo for the paper) with `tools/gear_icons/texture_compose.py`. `texture_compose.py guide` draws the layout with every face's size and which way is up. See [tools/gear_icons/README.md](../tools/gear_icons/README.md#build-a-texture-from-pictures).

### 3.2 UI Textures
Furthermore, you have to place the UI textures for the Package and each stage of the cigarette.

Those can be found in `addons/~youraddon~/data/UI/`
Render them from your texture with `tools/gear_icons/gear_icons.py`, so they match the other brands. See [Gear Icons](gear-icons.md).


## 4. Fix the copied models' texture paths
The models you copied still point at the textures of the addon you copied: `addons/~youraddon~/data/cigpack.p3d` for a cigarette brand, `addons/~youraddon~/data/cigarbox_5/cigarbox_5.p3d` for a cigar brand. Build them from the base models instead, from the repository root:

```powershell
python tools/gear_icons/pack_models.py ~youraddon~
```

For a pack, the script writes the base pack model (`addons/base/data/cigpack.p3d`) with your `data\texture.paa`. If your addon has its own `data\texture.rvmat` (like Morley), the model uses it; otherwise it uses the base material.

For a cigar box, it writes the base cigar box (`addons/cigars/data/cigarbox_5/cigarbox_5.p3d`) with your `data\cigarbox_5\cigarbox_5_co.paa`, `data\cigarbox_5\cigarbox_5.rvmat` and `data\cigars\cigar_co.paa`.

CI checks every brand's pack and cigar box against the base models (`pack_models.py --check`), so don't edit the copies by hand.

A model of your own that the script doesn't build still needs its paths renamed: `python tools/gear_icons/mlod.py <model> --rename addons\<old>\ addons\~youraddon~\`, or by hand in Object Builder:

### 4.1. Download Arma 3 Tools via Steam

### 4.2. Open Object Builder from Arma 3 Tools

### 4.3. For each such model:

#### 4.3.1 Open p3d
![Opening a p3d in Object Builder](img/objectbuilder-open.png)

#### 4.3.2 Open `Tools / Mass Texture & Material Renaming`
![Tools / Mass Texture & Material Renaming](img/objectbuilder-mass-rename-menu.png)

#### 4.3.3 Mass Rename the Paths
![Mass renaming the texture paths](img/objectbuilder-mass-rename.png)

#### 4.3.4 Save

#### 4.3.5 Repeat


### 4.4 The pickup object
The pack mission makers place on a table (`cigs_~youraddon~_packObject`) comes with the copy: `cigpack.hpp` has one line for it in `CfgVehicles`, and `config.cpp` lists `QGVAR(packObject)` in `units[]`.

```cpp
    PACK_OBJECT(cigpack);
```

It uses the base pack model (`addons/base/data/cigpack.p3d`) with your `data/texture.paa`, so there's no model to change. If your `cigpack.p3d` points at its own `data/texture.rvmat` (like Morley's), use `PACK_OBJECT_RVMAT(cigpack);` instead. A pack with its own model (not the cigarette pack) needs its own child of `cigs_base_pickupObject` with that model; leave the line out and ask in the PR.

Keep the weapon holder class (`GVAR(cigpackItem)`) at `scope = 1`: it's only there for packs dropped from the inventory.

### 4.5 The butt
What's left of a finished cigarette (`cigs_~youraddon~_butt`) is an inventory item with your texture on a butt model of your shape. On the ground it is one of four ground objects of that shape (bent, kinked, stubbed out), again with your texture: you only bring the texture. `cigs_hmd.hpp` has one line for it at the end of `CfgWeapons`, and `config.cpp` lists `QGVAR(butt)` in `weapons[]`:

```cpp
    BUTT(QPATH_BASE_MODEL_BUTT_FILTER,filter);
```

Pick the butt model and type that match your `cig4`:

| Your `cig4` model | Butt line |
|---|---|
| `QPATH_BASE_MODEL_CIG4` | `BUTT(QPATH_BASE_MODEL_BUTT_FILTER,filter);` |
| `QPATH_BASE_MODEL_SLIM_CIG4` | `BUTT(QPATH_BASE_MODEL_BUTT_SLIM,filter);` |
| `QPATH_BASE_MODEL_NOFILTER_CIG4` | `BUTT(QPATH_BASE_MODEL_BUTT_FILTERLESS,filterless);` |
| `QPATH_BASE_MODEL_PAPIROSA_CIG4` | `BUTT(QPATH_BASE_MODEL_BUTT_PAPIROSA,papirosa);` |

A cigar brand uses `BUTT_CIGAR;` in `cigar_hmd.hpp`. The name comes from your stringtable: add `STR_cigs_~youraddon~_butt` ("~Brand~ Cigarette Butt", "~Brand~ Cigar Stub").

A cigarette finds its butt by its class name (`cigs_~youraddon~_cig4` → `cigs_~youraddon~_butt`). A brand from another mod with other class names can point its smokables at a butt with `cigs_butt = "<butt class>";`. Without a butt, a finished cigarette drops as its stage-4 item, as before.

A cigar brand's box: `CIGARBOX_OBJECT(cigarbox_5);` in `cigarpack.hpp`, with `QGVAR(boxObject)` in `units[]`. It takes your `data/cigarbox_5/cigarbox_5_co.paa`, `data/cigars/cigar_co.paa` and `data/cigarbox_5/cigarbox_5.rvmat`, like Papa Schultz.

## 5. ACE Arsenal Extended
With [ACE Arsenal Extended](https://steamcommunity.com/sharedfiles/filedetails/?id=2522638637) loaded, the arsenal groups all cigarettes into one entry with a brand and a stage selector. Your brand needs three things to show up there:
1. `compat_aceax/config.cpp` and `aceax.hpp` in your addon folder (both come with the copy). They use `COMPONENT`, so there's nothing to rename. Your stage 0 cigarette (`cig0`, `cig0_nv`) is `scope = 1`, hidden from the arsenal and the Eden lists; the sub-config only loads with ACE Arsenal Extended, sets it back to `scope = 2` and includes `aceax.hpp`.
2. Your brand in `addons/base/aceax.hpp` (cigars: `addons/cigars/aceax.hpp`): its name in `values[]`, and a value class like the others, with `label = ""`, `image` pointing at your `data\ui\aceax_logo_ca.paa` and `description = ECSTRING(~youraddon~,cigarette)`.
3. The logo, the flat pack front for the button:

```powershell
python tools/gear_icons/aceax_logos.py --only ~youraddon~ --apply
```

`hemtt launch aceax` starts the game with it. Without ACE Arsenal Extended the sub-config is dropped (`skipWhenMissingDependencies`), so your addon doesn't depend on it.

## 6. Check and PR
- `hemtt check` must pass. It also bumps the build number in `addons/main/script_version.hpp`; leave that out of your commit.
- Test it in game without playing:
  - `.\tools\autotest.ps1 default` checks every pack's classes and files, and your pickup object's texture and item. Add your brand to `LIVE_BRANDS` in `.hemtt\missions\autotest.VR\tests\fn_brands.sqf` and it also takes a cigarette from your pack, lights it and burns it through every stage.
  - `hemtt launch default brandshots` takes pictures of the face in every burn stage, from the side, lit, and the pack on the ground, next to Morley, into `<profile>\Screenshots\cigs_brands`. Put your brand in `BRANDS` in `.hemtt\missions\brandshots.VR\init.sqf` first.
- Add your pack to [classnames.md](classnames.md) and your folder to the root `license.md`.
- Add your pack's brand name to `addons/vending/names.hpp` (alphabetical), for the tag below the vending machine window. The autotest's vending suite fails without it.
- One PR per brand, titled `Brand - New: <Brand> cigarettes (<region>)`, label `pr/new`.
- Should AI units of a faction smoke your brand? The faction presets (`addons/ai_presets_factions/*`, see [Modders](modders.md)) are a separate PR.
