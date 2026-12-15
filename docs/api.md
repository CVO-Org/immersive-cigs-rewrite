# Scripting API

[Back to the documentation overview](README.md)

For mission makers and modders who write SQF.

- [Functions](#functions)
- [Unit variables](#unit-variables)
- [AI Cigs: packs per side](#ai-cigs-packs-per-side)
- [AI Cigs: lighter era](#ai-cigs-lighter-era)
- [Events](#events)
- [Vending machines](#vending-machines)

## Functions

### Make a unit smoke

`cigs_api_fnc_makeUnitSmoke` makes a unit, AI or player, smoke right away: it gives the unit a pack (and a lighter), puts a cigarette from it into the facewear or NVG slot and lights it up. No lighter needed. Call it on any machine: a `"SIDE"` pack is resolved on the server, the rest runs where the unit is local. The Zeus module *Make Unit Smoke* uses it too.

```sqf
[_unit] call cigs_api_fnc_makeUnitSmoke;     // a pack of its side, as AI Cigs would give it
[_unit, "cigs_morley_cigpack", "cigs_matches_standard", "HMD", true] call cigs_api_fnc_makeUnitSmoke;
```

| # | Argument | Default |
| - | -------- | ------- |
| 0 | Unit | |
| 1 | Pack classname, `"SIDE"` (a pack [AI Cigs](mission-makers.md#which-packs-a-side-gets) would give the unit, the NIL pack when its side gets none) or `"RANDOM"` | `"SIDE"` |
| 2 | Lighter classname to add, `"RANDOM"`, or `""` for none | `""` |
| 3 | Slot to clear when facewear and NVG are both taken: `"GOGGLES"`, `"HMD"` or `"RANDOM"` | `"GOGGLES"` |
| 4 | Add the unit to Dynamic AI Smoking afterwards (AI only) | `false` |

- A free facewear slot is used first, then a free NVG slot. When both are taken, the item in the given slot goes into the inventory and back into the slot once the unit stops smoking.
- A cigarette or lollipop already in the facewear/NVG slot is lit; no new one is taken from the pack.
- No room for the pack: the cigarette goes straight into the slot, without the pack. No room for the lighter: it goes on the ground.
- Returns `false` for a null unit, a dead one, one that smokes/sucks already, a covered mouth or an unknown pack class. Where the unit is local and the pack is known, it returns whether the unit is smoking/sucking now; otherwise `true` means the request was sent on and the result isn't known yet.

### State queries

| Function | Where | Returns |
| -------- | ----- | ------- |
| `[_unit] call cigs_api_fnc_isConsuming` | any | `"SMOKE"`, `"SUCK"`, or `false`. |
| `[_unit] call cigs_api_fnc_getLoopData` | unit local | The [`_loopData`](#_loopdata) of the current cigarette or lollipop, an empty hashmap when there is none. Read it, don't change it. |
| `[_unit] call cigs_api_fnc_canSmoke` | unit local | `true` when the unit could start smoking or sucking now: alive and conscious, mouth free, not consuming already, and a cigarette/lollipop in the facewear/NVG slot or a pack in the inventory. A lighter is not needed. |
| `[_unit] call cigs_api_fnc_canTakeFromPack` | unit local | `true` when the unit carries a pack. |
| `[_unit] call cigs_api_fnc_hasLighter` | unit local | `true` when the unit carries a lighter or matches. |
| `[_unit] call cigs_api_fnc_getLighter` | unit local | Classname of the lighter or matches the unit would use, `""` when it has none. |

### Light with a specific source

`cigs_api_fnc_getLightSources` lists what a unit could light the cigarette in its facewear/NVG slot with right now; `cigs_api_fnc_lightWith` lights it with one of them, like the children of *Light up* in the ACE menu: with animation and sound, using up matches, with the risk of catching fire at a fire or hot barrel.

```sqf
private _sources = [player] call cigs_api_fnc_getLightSources;
// [["LIGHTER", "cigs_matches_standard", "With Matches", "..."], ["CIGARETTE", _buddy, "Miller", "..."]]
[player, _sources select 0] call cigs_api_fnc_lightWith;
[player, ["LIGHTER", "cigs_matches_standard"]] call cigs_api_fnc_lightWith;     // [kind, data] is enough
```

Each source is `[kind, data, display name, icon]`, in the order *Light up* picks them:

| Kind | Data | Source |
| ---- | ---- | ------ |
| `"LIGHTER"` | lighter class | A lighter or matches in the inventory, one entry per class. |
| `"FIRE"` | object | A fire within reach, or a burning unit. |
| `"BARREL"` | `""` | The unit's own hot barrel. |
| `"CIGARETTE"` | unit | Another unit within 3 m that smokes. |
| `"CHAIN"` | the unit itself | Only while the unit smokes, and then the only entry: the next cigarette (a loose one, else one from a pack) lit from the current one, which is put out. |

- `getLightSources` returns `[]` when there is nothing to light or nothing to light it with. Call it where the unit is local.
- `lightWith` can be called on any machine. Where the unit is local it returns `true` when the unit smokes now; elsewhere `true` means the request was sent on. `false`: an unknown kind, or the source can't be used any more (not carried, out of reach, the other unit stopped smoking).

### Dynamic AI Smoking

| Function | Where | What it does |
| -------- | ----- | ------------ |
| `[_unit] call cigs_api_fnc_addToDynamicSmoking` | any | Adds an AI unit: it lights up on its own now and then, while it has a pack and is not in combat (CBA settings *Dynamic AI Smoking*). What the Zeus module and the 3DEN attribute do. `false` for a null, dead or player unit. |
| `[_unit] call cigs_api_fnc_removeFromDynamicSmoking` | any | Takes the unit out again. A cigarette it smokes now burns on (stop it with `cigs_core_fnc_stop_cig`). |
| `[_unit] call cigs_api_fnc_isInDynamicSmoking` | any | `true` while the unit is in. Set by the server, so it lags a moment behind add/remove on other machines. Dead units, units without a pack and units with `cigs_api_blockDynamicSmoking` drop out at the framework's next round. |

`cigs_api_blockDynamicSmoking` (see [Unit variables](#unit-variables)) keeps a unit from smoking on its own whether it is in or not.

### Eat it

`[_unit] call cigs_api_fnc_eatCig` eats the cigarette or lollipop in the facewear/NVG slot, like *Eat* in the inventory: the item is gone, the smoking or sucking stops when it was the one being consumed, and a burning cigarette burns (ACE Medical). `[_unit, "HMD"]` picks the slot; without one it takes the one being consumed, else facewear before NVG. Call it on any machine. Returns `false` when there is nothing to eat. Raises `cigs_api_eatCig`.

### Smoking and sucking

Call these where the unit is local.

| Function | What it does |
| -------- | ------------ |
| `[_unit] call cigs_core_fnc_start_cig` | Lights the cigarette in the unit's facewear/NVG slot, with lighter animation and sound. Needs a lighter or matches in the inventory. |
| `[_unit, true] call cigs_core_fnc_start_cig` | Same, but without the need for a lighter. |
| `[_unit] call cigs_core_fnc_smoking_start` | Starts smoking right away: no lighter, no animation. Needs a smokable item in the facewear/NVG slot. |
| `[_unit] call cigs_core_fnc_stop_cig` | Puts the cigarette out. |
| `[_unit] call cigs_core_fnc_start_suck` | Starts sucking the lollipop/crayon in the facewear/NVG slot. |
| `[_unit] call cigs_core_fnc_stop_suck` | Stops sucking. |
| `[_unit] call cigs_core_fnc_isMouthCovered` | `true` when the unit's headgear or facewear covers the mouth ([`cigs_coversMouth`](modders.md#headgear-and-facewear-that-cover-the-mouth-cfgweapons--cfgglasses)). Nothing can be smoked or sucked then. |
| `["PACKAGES"] call cigs_core_fnc_getAllItems` | Classnames of all packs. |
| `["LIGHTERS"] call cigs_core_fnc_getAllItems` | Classnames of all lighters and matches. |
| `["ALL"] call cigs_core_fnc_getAllItems` | Both. |
| `[] call cigs_ai_fnc_getDefaultPacks` | The [default packs](modders.md#default-pack-presets) per side, as a hashmap. `["WEST"] call cigs_ai_fnc_getDefaultPacks` returns the array of one side. |

### Litter

What's left after smoking: butts, half-smoked cigarettes, and what field-stripping a butt leaves.

| Function | Where | What it does |
| -------- | ----- | ------------ |
| `"cigs_marlboro_cig4" call cigs_litter_fnc_getButt` | any | The butt item a smokable leaves (`"cigs_marlboro_butt"`), `""` when there is none. |
| `_unit call cigs_litter_fnc_keepsButts` | any | `true` when an AI unit keeps its butts in the pocket instead of dropping them (`cigs_keepButts` on its unit class or faction, see [Modders](modders.md)). |
| `"cigs_marlboro_butt" call cigs_litter_fnc_getLeftover` | any | What field-stripping the butt leaves: `[canStrip, leftover]`, e.g. `[true, "cigs_litter_strippedFilter"]`; `[true, ""]` for a filterless one, `[false, ""]` for a cigar butt or no butt. |
| `[_unit, "cigs_marlboro_butt"] call cigs_litter_fnc_fieldStripOne` | unit local | Field-strips one butt from the inventory at once, no progress bar. The leftover goes into the inventory, or on the ground when there's no room. Raises `cigs_litter_fieldStripped`. Returns `true` when stripped. |

## Unit variables

Set these with `setVariable` and broadcast them (`true` as third argument), as the checks run on different machines.

```sqf
_unit setVariable ["cigs_api_blockAnimations", true, true];
```

| Variable | Value | What it does |
| -------- | ----- | ------------ |
| `cigs_api_blockAnimations` | `true` | The unit plays no Immersive Cigs animations. |
| `cigs_api_blockDynamicSmoking` | `true` | The unit never smokes on its own. |
| `cigs_api_blockAiCigs` | `true` | The unit gets no cigarettes from AI Cigs. Must be set before the unit is processed, i.e. in its init. |

In 3DEN, these are the checkboxes in the unit's attributes, see [Mission Makers](mission-makers.md#unit-attributes-in-3den).

## AI Cigs: packs per side

To set the packs per side from a script, define `cigs_aiCigs_api` **on the server**, before the AI are processed (e.g. in `initServer.sqf`). It overrides the module, the pack selection CBA settings, the compat presets, the unit class and faction presets, the terrain presets and the default presets.

```sqf
// initServer.sqf
cigs_aiCigs_api = createHashMapFromArray [
    ["WEST", ["cigs_morley_cigpack", "cigs_lucky_strike_cigpack"]],
    ["EAST", ["cigs_kosmos_cigpack"]],
    ["GUER", []],                       // GUER gets nothing
    ["CIV",  ["cigs_pops_poppack"]]
];
```

- Keys: `"WEST"`, `"EAST"`, `"GUER"`, `"CIV"`. Values: arrays of pack classnames, see [Classnames](classnames.md).
- A side that is missing or empty gets nothing.
- An empty hashmap turns AI Cigs off for all sides.

### Defaults the server admin can override: compat presets

`cigs_aiCigs_api` wins over everything, including the server admin's choice. A gamemode or mission that only wants to bring **its own defaults** registers a [compat preset](modders.md#compat-presets) instead: a function in `cigs_ai_compats`, in its mod's config or in the mission's `description.ext`. It runs per unit and ranks below the module and the pack selection CBA settings, and above the unit class, faction, terrain and default presets. See [Mission Makers](mission-makers.md#which-packs-a-side-gets) for the full order.

## AI Cigs: lighter era

Which lighters and matches AI get, for units whose presets list none (see [lighter pools](modders.md#lighter-pools)), can be set from a script too. Define `cigs_aiCigs_era` **on the server**, before the AI are processed. It overrides the *AI Lighter Era* CBA setting, the presets and the terrain.

```sqf
// initServer.sqf - one era for everyone
cigs_aiCigs_era = "ww2";

// or one per side
cigs_aiCigs_era = createHashMapFromArray [
    ["WEST", "modern"],
    ["EAST", "coldwar"]
];
```

- Eras: `"ww2"`, `"coldwar"`, `"vietnam"`, `"modern"`, or any other pool class in `cigs_ai_lighterPools`.
- A side missing from the hashmap, or an era without a pool, goes on to the CBA setting and the presets. Unlike `cigs_aiCigs_api`, this never leaves a unit without a lighter.
- A unit's own `cigs_lighters[]` still wins.

## Events

The mod raises these [CBA events](https://cbateam.github.io/CBA_A3/docs/files/events/fnc_addEventHandler-sqf.html). They are local events: they fire on the machine where the unit is local. Listen to them with `CBA_fnc_addEventHandler`:

```sqf
["cigs_api_startsSmoking", {
    params ["_unit", "_loopData"];
    systemChat format ["%1 lights up a %2", name _unit, _loopData get "itemClass"];
}] call CBA_fnc_addEventHandler;
```

| Event | Parameters | When |
| ----- | ---------- | ---- |
| `cigs_api_takeFromPack` | `_unit, _packClass, _itemGlasses, _itemHMD` | A cigarette/lollipop is taken from a pack. |
| `cigs_api_lighterUsed` | `_unit, _lighterClass, _lighterType, _mode` | A lighter or matches are used. `_mode`: `"NORMAL"`, `"GIVING"` (lighting someone else's) or `"RECEIVING"` (someone else lights `_unit`'s; only raised when `_unit` carries a lighter itself, which isn't used up - `cigs_api_litFrom` is the reliable event for this). |
| `cigs_api_litFrom` | `_unit, _source, _how` | A unit's cigarette is lit by something other than its own lighter. `_how`: `"LIGHTER"` (`_source` held a lighter to it), `"CIGARETTE"` (from `_source`'s burning cigarette, whether `_unit` leant in or `_source` gave fire), `"CHAIN"` (from its own previous cigarette, `_source` = `_unit`), `"FIRE"` (`_source`: the fire or burning unit) or `"BARREL"` (its own hot barrel, `_source` = `_unit`). Raised after `cigs_api_startsSmoking`. |
| `cigs_api_startsSmoking` | `_unit, _loopData` | A unit starts smoking. |
| `cigs_api_startsSucking` | `_unit, _loopData` | A unit starts sucking. |
| `cigs_api_smoking` | `_unit, _loopData` | Every puff **and** every suck. Check `_loopData get "consumeType"`. |
| `cigs_api_stopsSmoking` | `_unit, _loopData` | A unit stops smoking. |
| `cigs_api_stopsSucking` | `_unit, _loopData` | A unit stops sucking. |
| `cigs_litter_smokingEnded` | `_unit, _item, _where, _isFinished` | What's left after smoking has been placed. `_item`: the butt (`_isFinished` true) or the half-smoked cigarette; `_where`: `"GROUND"`, `"POCKET"`, or `"SLOT"` when the unit was on fire and `_item` is the burned-up one left in its slot. Not raised when nothing is left (underwater, paying respect). |
| `cigs_litter_fieldStripped` | `_unit, _butt, _leftover` | A butt was field-stripped. `_leftover`: `cigs_litter_strippedFilter`, `cigs_litter_strippedTube`, or `""` (filterless). It went into the inventory, or on the ground when there was no room. |
| `cigs_api_eatCig` | `_unit, _item, _slot` | A unit eats its cigarette/lollipop. |
| `cigs_api_respectPaid` | `_player, _target` | Respect is paid to a fallen unit. The target gets `cigs_respectPaid` (public, `true`): nobody can pay respect to it again. |

### `_loopData`

A hashmap with the state of the current cigarette or lollipop:

| Key | Content |
| --- | ------- |
| `"consumeType"` | `"SMOKE"` or `"SUCK"` |
| `"itemType"` | Slot of the item: `"GOGGLES"` or `"HMD"` |
| `"itemClass"` / `"currentConfig"` | Classname / config of the item |
| `"curStage"` / `"endStage"` | Current and last stage (the item model changes per stage) |
| `"curConsumes"` / `"totalConsumes"` | Puffs/sucks used so far / in total |
| `"stages"` | Hashmap: stage → puffs needed to reach it |

> [!NOTE]
> Up to v3.0.6, the events were named `cigs_core_api_*` instead of `cigs_api_*`.

#### Deprecated names

Still raised and set for existing scripts, next to the new ones. Use the new names in new scripts.

| Deprecated | Use instead |
| ---------- | ----------- |
| `cigs_api_useLighter` (reports `_mode` `"RECIEVING"`) | `cigs_api_lighterUsed` (reports `"RECEIVING"`) |
| `cigs_api_respectPayed` | `cigs_api_respectPaid` |
| unit variable `cigs_respectPayed` | `cigs_respectPaid` (setting either one still blocks paying respect) |

## Vending machines

How players use the machines and what the 3DEN attributes do: [Mission Makers](mission-makers.md#vending-machines).

### Functions

| Function | Where | What it does |
| -------- | ----- | ------------ |
| `[_machine, ["cigs_matelot_cigpack", ...]] call cigs_vending_fnc_setSlots` | server | Sets what each column sells, from the viewer's left: the slots, the packs behind the windows and the names on the tags, for everyone (JIP too). `""`, unknown classes and missing entries leave a column empty; extra entries are ignored. Instead of a class an entry can be `"#default"` (the [global default](mission-makers.md#global-default) for the column, `cigs_vending_fnc_getDefaultSlots`), `"#regional"` (a random brand of the terrain, `"#international"` on a terrain without), `"#international"` (a random brand of the global list), `"#random"` (a random brand of all) or `"#keep"` (what the column has now). The random ones pick a brand no other column has, while there are some. A machine whose entries are all `"#default"` is on the global default (`cigs_vending_globalDefault`, the *Global Default* box in 3DEN and Zeus). Stock, credit and packs in the tray stay. Returns the slots set. |
| `[["cigs_matelot_cigpack", "#regional", "", "#default", "#random"]] call cigs_vending_fnc_setDefaultSlots` | any (runs on the server) | Sets the [global default](mission-makers.md#global-default), its top level: entry N is what column N sells on every machine on Global Default, with the values of `setSlots` (`"#regional"`, `"#international"`, `"#random"`, `""` = empty, or a pack class). `"#builtin"` is the built-in default whatever the levels below say. `"#default"`, `nil` or a missing entry leaves the column to the *Global Defaults* module, the CBA settings and the built-in default. `[[]]` clears it. `[_slots, true]` overwrites: every column is set, `"#default"` and missing ones to `"#builtin"` (the Zeus module *Global Defaults* does this). Every machine on Global Default rolls its columns again. |
| `[_columns] call cigs_vending_fnc_getDefaultSlots` | any | What the global default says for each column, after the whole chain (script, module, CBA settings), lower case: `"#default"` where it leaves the column to the built-in default (the terrain's packs and the global list). Without `_columns`: as many as the machine with the most columns has. |
| `[_machine, "brands"] call cigs_vending_zeus_fnc_openWindow` | local Zeus | Opens a machine's Zeus window, the same as its module, on the tab `"configure"`, `"brands"` or `"stock"`. Only while the Zeus interface is open. Returns `true` if it opened. |
| `[_machine, _count] call cigs_vending_fnc_restock` | server | Sets the packs left in every column to `_count` (`-1` = unlimited). `[_machine, _count, _column]` restocks one column (1 = leftmost). |
| `[_machine, _text] call cigs_vending_fnc_setSignText` | any | Sets the sign for everyone. `""` = the localized word for cigarettes. |
| `[_machine, _setting, _value] call cigs_vending_fnc_setSetting` | any (runs on the server) | Changes one of the 3DEN attribute settings while the mission runs, for everyone (JIP too): `"bodyColour"`, `"bodyWeathering"`, `"stickers"`, `"plateText"`, `"signText"`, `"payItem"`, `"freeLighter"` take a string; `"payment"`, `"price"`, `"changePool"` (-1 as many as needed, else that many of each coin; the machine's coin pool starts again from it) a number. What the columns sell: `cigs_vending_fnc_setSlots`. The Zeus Configure window uses it. `false` for an unknown setting, a wrong value type or a `"payItem"` that isn't a magazine or an item. |
| `[_machine, _column] call cigs_vending_fnc_getPrice` | any | `[item, price]` the column costs: the machine's fixed *Price* when above 0, else the column's pack's `getItemPrice`. `["", 0]` on a free machine. Without a column: the fixed price, or 1 (says only whether the machine wants payment). |
| `"cigs_matelot_cigpack" call cigs_vending_fnc_getItemPrice` | any | An item's price on a machine with *Price* 0: `cigs_vending_prices` (mission hashmap, lower-case class → price), else the item's config `cigs_vending_price` (inherited), else the closest class in `cigs_vending >> prices`, else 1. In currency units (5 = 5.00), rounded to cents. |
| `_machine call cigs_vending_fnc_getPayItems` | any | `[[item, value], ...]` the coin slot takes, smallest value first, values in currency units (the coin: 1): the machine's accepted item and the registered items of its group. `[]` on a free machine. |
| `_machine call cigs_vending_fnc_getCurrency` | any | The currency name shown with credit and prices: `cigs_vending_currency`, the CBA setting *Currency name*, else the accepted item's name. |
| `3.5 call cigs_vending_fnc_formatMoney` | any | A sum in currency units as the machines show it, with the currency's decimals (`cigs_vending_currencyDecimals`, else the CBA setting, default 2): `"3.50"`. |
| `[_machine] call cigs_vending_fnc_randomLook` | server (or 3DEN) | Rolls a random colour, weathering and sticker amount and applies it for everyone (JIP too). Done automatically for machines placed in 3DEN and created while the mission runs (Zeus, scripts); call it for machines a script creates at mission start. Keeps what a script already set (`cigs_vending_bodyColour`, `cigs_vending_bodyWeathering`, `cigs_vending_stickers`, public, right after `createVehicle`); `[_machine, false]` rolls all three. Returns `[colour, weathering, stickers]`. |
| `[_machine, "green", "new", "few"] call cigs_vending_fnc_setBody` | local | Paints one machine where it runs (`""` keeps a part). |
| `[_unit, _machine, _item] call cigs_vending_fnc_insertCoin` | unit local | Step 1: pays (item or hook) and adds its value to the credit. Without `_item`: the accepted item of the smallest value the unit carries. |
| `[_unit, _machine, _column] call cigs_vending_fnc_pressButton` | unit local | Step 2: drops the column's pack into the tray if `canPress` allows it; tells the player why not otherwise. |
| `[] call cigs_vending_fnc_refresh` | local | Rewrites the local textures of every machine (`_machine call ...` for one): the names on the tags, the price stickers above the knobs, the sign. Needed after a script changes `cigs_vending_prices` or `cigs_vending_currencyDecimals`; run it everywhere (`remoteExec` with JIP). Slots and settings changed through the functions above refresh by themselves. |
| `[_unit, _machine] call cigs_vending_fnc_returnCoins` | unit local | The return knob: the credit comes back as change into the coin return cup. `false` (the knob only clunks) without credit or on a machine set to give no change. |
| `[_unit, _machine] call cigs_vending_fnc_takeChange` | unit local | Takes the change out of the cup, as much as fits into the inventory, and tells the player what it got. |
| `[5, [["coin_2", 2, -1], ["coin_1", 1, 3]]] call cigs_vending_fnc_getChange` | any | Works out change: `[item, value, count]` per piece (`-1` = as many as needed), returns `[[item, value], ...]` largest first, as few pieces as possible, the most it can pay when the counts don't reach. |
| `[_unit, _machine, _column] call cigs_vending_fnc_canPress` | any | `[bool, reason]`; reason `"empty"`, `"soldOut"`, `"tray"` (a pack lies in that tray spot), `"credit"` or `"condition"` (the hook said no). |
| `"cigs_matelot_cigpack" call cigs_vending_fnc_getPackInfo` | any | `[pack object class, window texture, brand name]`, `[]` when the pack can't be sold. |

Step 3 is the pack object's *Take*: `[_packObject, _unit] call cigs_core_fnc_pickup_take`.

### State on the machine

Public variables, set by the server. Read them, but change them through the functions above.

| Variable | Value |
| -------- | ----- |
| `cigs_vending_slots` | Pack class per column, `""` = empty. |
| `cigs_vending_stock` | Packs left per column, `-1` = unlimited. |
| `cigs_vending_credit` | Credit not spent yet, in whole cents (the coin adds 100). Prices and values elsewhere are in currency units; the credit counts cents so sums stay exact. |
| `cigs_vending_tray` | The pack object lying in each tray spot, `objNull` = free. |
| `cigs_vending_returnCup` | The change in the coin return cup, `[[item, value], ...]`, until someone takes it. |

What change a machine gives is a setting of its model, `cigs_vending_changeMode` in its config (0 coins only, 1 coins and notes, 2 none: the credit stays). A script can override it per machine with the public machine variable of the same name.
| `cigs_vending_cvoNext` | Raven cooldowns (easter egg, CVO members only): `[UID, CBA_missionTime it ends]` per player who had a free Voron pack from this machine. The length is the machine config's `cigs_vending_cvoCooldown` (600 s). |

The global default set by `cigs_vending_fnc_setDefaultSlots` is the mission variable `cigs_vending_defaultSlots` (public); the *Global Defaults* module's is `cigs_vending_moduleSlots`, the CBA settings' `cigs_vending_set_defaultColumn_1` to `_8`. Change the top level through the function: setting the variable directly doesn't roll the machines again.

The 3DEN attributes are machine variables too (`cigs_vending_payment` 0/1/2, `cigs_vending_payItem`, `cigs_vending_price` (0 = each item's price), `cigs_vending_changePool` (-1 = unlimited, default 20), `cigs_vending_stockStart`, `cigs_vending_globalDefault` true/false, `cigs_vending_column_1` to `_8` with the values of `cigs_vending_fnc_setSlots`). For a machine spawned by script, set them right after `createVehicle`: the server sets the machine up one frame later.

### Hooks

Mission or mod code in a global variable, on every machine where players use the machines.

| Variable | Parameters | Return | What it does |
| -------- | ---------- | ------ | ------------ |
| `cigs_vending_onPayment` | `_unit, _machine, _item` | `true` = paid, or a number | Replaces taking the item at the coin slot, for money systems. Runs where the unit is local. `true` adds the item's value to the credit, a number adds that much; anything else does nothing (tell the player why from the hook). |
| `cigs_vending_onChange` | `_machine, _unit, _amount` | ignored | Replaces the coins of the change, for money systems. Runs on the server with the credit left in currency units (the credit is 0 by then); pay the unit from it. |
| `cigs_vending_condition` | `_unit, _machine, _pack` | `true` = may buy | Checked when the unit pulls a knob. `false` stops the purchase with a message. |

```sqf
cigs_vending_onPayment = {
    params ["_unit", "_machine", "_item"];
    private _money = _unit getVariable ["myMoney", 0];
    if (_money < 5) exitWith { hint "Not enough money"; false };
    _unit setVariable ["myMoney", _money - 5, true];
    true
};
```

### Event

| Event | Parameters | When |
| ----- | ---------- | ---- |
| `cigs_vending_bought` | `_unit, _machine, _pack` | Server only: a pack dropped into the tray. `_pack` is the magazine class. |
| `cigs_vending_change` | `_unit, _machine, _change` | Server only: change dropped into the coin return cup, `[[item, value], ...]`. |
