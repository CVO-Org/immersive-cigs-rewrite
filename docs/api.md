# Scripting API

[Back to the documentation overview](README.md)

For mission makers and modders who write SQF.

- [Functions](#functions)
- [Unit variables](#unit-variables)
- [AI Cigs: packs per side](#ai-cigs-packs-per-side)
- [Events](#events)
- [Vending machines](#vending-machines)

## Functions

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
| `cigs_api_useLighter` | `_unit, _lighterClass, _lighterType, _mode` | A lighter or matches are used. `_mode`: `"NORMAL"`, `"GIVING"` (lighting someone else's) or `"RECIEVING"`. |
| `cigs_api_startsSmoking` | `_unit, _loopData` | A unit starts smoking. |
| `cigs_api_startsSucking` | `_unit, _loopData` | A unit starts sucking. |
| `cigs_api_smoking` | `_unit, _loopData` | Every puff **and** every suck. Check `_loopData get "consumeType"`. |
| `cigs_api_stopsSmoking` | `_unit, _loopData` | A unit stops smoking. |
| `cigs_api_stopsSucking` | `_unit, _loopData` | A unit stops sucking. |
| `cigs_litter_smokingEnded` | `_unit, _item, _where, _isFinished` | What's left after smoking has been placed. `_item`: the butt (`_isFinished` true) or the half-smoked cigarette; `_where`: `"GROUND"`, `"POCKET"`, or `"SLOT"` when the unit was on fire and `_item` is the burned-up one left in its slot. Not raised when nothing is left (underwater, paying respect). |
| `cigs_litter_fieldStripped` | `_unit, _butt, _leftover` | A butt was field-stripped. `_leftover`: `cigs_litter_strippedFilter`, `cigs_litter_strippedTube`, or `""` (filterless). It went into the inventory, or on the ground when there was no room. |
| `cigs_api_eatCig` | `_unit, _item, _slot` | A unit eats its cigarette/lollipop. |
| `cigs_api_respectPayed` | `_player, _target` | Respect is paid to a fallen unit. |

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

## Vending machines

How players use the machines and what the 3DEN attributes do: [Mission Makers](mission-makers.md#vending-machines).

### Functions

| Function | Where | What it does |
| -------- | ----- | ------------ |
| `[_machine, ["cigs_matelot_cigpack", ...]] call cigs_vending_fnc_setSlots` | server | Sets what each column sells, from the viewer's left: the slots, the packs behind the windows and the names on the tags, for everyone (JIP too). `""`, unknown classes and missing entries leave a column empty; extra entries are ignored. Stock, credit and packs in the tray stay. Returns the slots set. |
| `[_machine, _count] call cigs_vending_fnc_restock` | server | Sets the packs left in every column to `_count` (`-1` = unlimited). `[_machine, _count, _column]` restocks one column (1 = leftmost). |
| `[_machine, _text] call cigs_vending_fnc_setSignText` | any | Sets the sign for everyone. `""` = the localized word for cigarettes. |
| `_machine call cigs_vending_fnc_getPrice` | any | `[item, amount]` a pack costs, `["", 0]` on a free machine. |
| `[_machine] call cigs_vending_fnc_randomLook` | server (or 3DEN) | Rolls a random colour, weathering and sticker amount and applies it for everyone (JIP too). Done automatically for machines placed in 3DEN and created while the mission runs (Zeus, scripts); call it for machines a script creates at mission start. Keeps what a script already set (`cigs_vending_bodyColour`, `cigs_vending_bodyWeathering`, `cigs_vending_stickers`, public, right after `createVehicle`); `[_machine, false]` rolls all three. Returns `[colour, weathering, stickers]`. |
| `[_machine, "green", "new", "few"] call cigs_vending_fnc_setBody` | local | Paints one machine where it runs (`""` keeps a part). |
| `[_unit, _machine] call cigs_vending_fnc_insertCoin` | unit local | Step 1: pays (item or hook) and adds 1 to the credit. |
| `[_unit, _machine, _column] call cigs_vending_fnc_pressButton` | unit local | Step 2: drops the column's pack into the tray if `canPress` allows it; tells the player why not otherwise. |
| `[_unit, _machine, _column] call cigs_vending_fnc_canPress` | any | `[bool, reason]`; reason `"empty"`, `"soldOut"`, `"tray"` (a pack lies in that tray spot), `"credit"` or `"condition"` (the hook said no). |
| `"cigs_matelot_cigpack" call cigs_vending_fnc_getPackInfo` | any | `[pack object class, window texture, brand name]`, `[]` when the pack can't be sold. |

Step 3 is the pack object's *Take*: `[_packObject, _unit] call cigs_core_fnc_pickup_take`.

### State on the machine

Public variables, set by the server. Read them, but change them through the functions above.

| Variable | Value |
| -------- | ----- |
| `cigs_vending_slots` | Pack class per column, `""` = empty. |
| `cigs_vending_stock` | Packs left per column, `-1` = unlimited. |
| `cigs_vending_credit` | Inserts not spent yet. |
| `cigs_vending_tray` | The pack object lying in each tray spot, `objNull` = free. |
| `cigs_vending_cvoNext` | Raven cooldowns (easter egg, CVO members only): `[UID, CBA_missionTime it ends]` per player who had a free Voron pack from this machine. The length is the machine config's `cigs_vending_cvoCooldown` (600 s). |

The 3DEN attributes are machine variables too (`cigs_vending_payment` 0/1/2, `cigs_vending_payItem`, `cigs_vending_price`, `cigs_vending_stockStart`, `cigs_vending_packSource` 0/1/2, `cigs_vending_customPacks`). For a machine spawned by script, set them right after `createVehicle`: the server sets the machine up one frame later.

### Hooks

Mission or mod code in a global variable, on every machine where players use the machines.

| Variable | Parameters | Return | What it does |
| -------- | ---------- | ------ | ------------ |
| `cigs_vending_onPayment` | `_unit, _machine, _item` | `true` = paid | Replaces taking the item at the coin slot, for money systems. Runs where the unit is local. `true` adds 1 to the credit; anything else does nothing (tell the player why from the hook). |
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
