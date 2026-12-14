# Mission Makers

[Back to the documentation overview](README.md)

- [Cigarettes on AI](#cigarettes-on-ai)
- [Dynamic AI smoking](#dynamic-ai-smoking)
- [Unit attributes in 3DEN](#unit-attributes-in-3den)
- [Zeus modules](#zeus-modules)
- [Packs to place: pickup objects](#packs-to-place-pickup-objects)
- [Vending machines](#vending-machines)
- [Single cigarettes in the arsenal and Eden](#single-cigarettes-in-the-arsenal-and-eden)
- [Legacy classnames in mission loadouts](#legacy-classnames-in-mission-loadouts)
- Scripting: see the [Scripting API](api.md)

## Cigarettes on AI

AI units can get cigarette packs (plus matches or a lighter) added to their uniform. This covers units placed in the editor and units spawned later by Zeus or scripts. Players never get items this way.

For every new AI unit, the server checks in this order:

1. **Is AI Cigs enabled for the unit's side?** (CBA setting, see [Server Admins](server-admins.md#immersive-cigs---ai))
2. **Is the unit blocked?** See [*Block Ai Cigs*](#unit-attributes-in-3den).
3. **Does the unit already carry a pack** (and *Check Unit for compatible Items* is on)? Then it gets no packs, only a lighter or matches if it has none (and maybe [coins](#coins-on-ai)), and joins [dynamic smoking](#dynamic-ai-smoking).
4. **Is AI Cigs enabled, and does the probability roll pass?** (CBA settings *Enable* and *Probability*, default 33%)
5. **Does its side have any packs?** A side without packs gets nothing.
6. After the *Delay* (default 5 s), the unit gets 1-3 random packs from its side's list, plus matches or a lighter for some of the cigarettes (1-2 items, see [lighter pools](modders.md#lighter-pools)). Which ones depends on the era of the faction or terrain: WW2 units only get matches. To set the era yourself, use the *AI Lighter Era* setting or `cigs_aiCigs_era` ([Scripting API](api.md#ai-cigs-lighter-era)). A pack listed twice is picked twice as often.
7. Some of these units also get a few [coins](#coins-on-ai) for the vending machines.

### Which packs a side gets

The packs per side come from the first of these that exists:

| Priority | Source | Set by |
| -------- | ------ | ------ |
| 1 | `cigs_aiCigs_api` | a script, see [Scripting API](api.md#ai-cigs-packs-per-side) |
| 2 | *Configure AI Cigs* module | you, in 3DEN |
| 3 | Pack selection CBA settings, while *Use Pack Selection* is on | the server admin (or you, as mission settings), see [Server Admins](server-admins.md#immersive-cigs---ai) |
| 4 | Compat presets: a function in `cigs_ai_compats`, per unit, while *Use Config Presets* is on | gamemodes and compat mods (e.g. Antistasi), or you in `description.ext`, see [Modders](modders.md#compat-presets) |
| 5 | Unit class presets: `cigs_packs[]` of the unit's class, while *Use Config Presets* is on | the mod and unit mods, see [Modders](modders.md#unit-class-presets) |
| 6 | Faction presets: `cigs_packs[]` of the unit's faction, while *Use Config Presets* is on | the mod and faction mods, see [Modders](modders.md#faction-presets) |
| 7 | Terrain presets: the packs that are locally available on the current terrain, for all sides, while *Use Terrain Presets* is on | the mod and terrain mods, see [Modders](modders.md#terrain-presets) |
| 8 | Default presets | the mod (and other mods), see below |

The first one that exists is used for **all** sides. If you place the module, sides you leave empty in it get nothing. They do not fall back to the pack selection or the defaults. The same goes for the pack selection: a side with nothing ticked gets nothing.

There are four exceptions, because they work per unit, not per side:
- A compat preset can return `nil` for a single unit, which then goes on to the unit class and faction presets. It can also send a unit on to the terrain presets.
- Unit class and faction presets only apply to units whose class or faction has an entry. All other units go on to the terrain presets.
- Terrain presets only apply on terrains that have an entry. Elsewhere those units get the default presets.
- A unit class can add packs with `cigs_packsExtra[]` (e.g. cigars for officers). They are added on levels 5 to 8 only.

In an Antistasi game, the Antistasi units get level 4 from the faction template loaded for their role, per tier (militia, military, special forces, police), see [Modders](modders.md#antistasi-template-presets).

### The *Configure AI Cigs* module

**3DEN:** *Systems (F5) → Modules → Immersive Cigs - AI → Configure AI Cigs*

Place one in the mission and open its attributes. Each side (WEST, EAST, GUER, CIV) has a list with a checkbox for every pack that is loaded:

- **Ticked** packs can be handed out to AI of that side. Each pack an AI gets is picked at random from the ticked ones.
- **Nothing ticked:** that side gets no packs at all.
- **Select all / Deselect all** change the whole list of that side.
- A newly placed module starts with the [default packs](#default-packs) of each side ticked.
- Packs from mods that aren't loaded in the editor stay saved, even though you can't see them in the list.

Missions made with older versions, where the module had text fields with classnames, open with those packs already ticked.

### Default packs

Without a module (and without the script variable), these defaults are used:

| Side | Packs |
| ---- | ----- |
| WEST | Morley, Crayons |
| EAST | Apollo Soyuz, Kosmos |
| GUER | Mtn Dew Baja Blast, Black Devil |
| CIV | Morley, Lollipops, NIL, Apollo Soyuz, Kosmos, Mtn Dew Baja Blast, Black Devil, Crayons |

The S.O.G. Prairie Fire factions get their packs from faction presets instead (Savage, Ruby Queen and others). See [Modders](modders.md#included-faction-presets).

The defaults are presets in config, so other mods can add their own. See [Modders](modders.md#default-pack-presets). To check what's active in your setup, run `[] call cigs_ai_fnc_getDefaultPacks` in the debug console.

## Dynamic AI smoking

AI units with cigarettes (handed out by AI Cigs, or already in their loadout) smoke them on their own, roughly every *Average Time between Cigs* (default 15 min). They put the cigarette in their facewear or NVG slot first. See the [CBA settings](server-admins.md#immersive-cigs---ai) for slot handling.

A unit only lights up when it:
- is on foot (not in a vehicle),
- is not in combat mode (behaviour *Careless*, *Safe* or *Aware*),
- is conscious and its simulation is enabled,
- still has a pack left.

## Unit attributes in 3DEN

Open a unit's attributes in 3DEN. The category **Immersive Cigs: API** has three checkboxes:

| Attribute | What it does |
| --------- | ------------ |
| Block Animations | The unit plays no Immersive Cigs animations. Useful for decorative units with their own animation loop. |
| Block Dynamic Smoking | The unit never smokes on its own. |
| Block Ai Cigs | The unit gets no cigarettes from AI Cigs, and isn't added to dynamic smoking. |

The same switches exist as unit variables for scripts, see [Scripting API](api.md#unit-variables).

## Zeus modules

With [ZEN](https://steamcommunity.com/sharedfiles/filedetails/?id=1779063631) loaded, Zeus gets two modules under **Immersive Cigs**. Place them on an AI unit. The vending machine modules are in [Vending machines: In Zeus](#in-zeus).

### Unit Start Smoking

Makes an AI unit light up right away.

| Option | Choices |
| ------ | ------- |
| Type Cigarette Brand | **Based on Side** (picked from the side's packs, see [Which packs a side gets](#which-packs-a-side-gets)), **Random** (any loaded pack), or a specific pack |
| Type Lighter | **Random**, or a specific lighter |
| Preferred Slot | Goggles/Facewear, Nightvision or Random: the slot that gets freed up if both are taken |
| Automate Smoking | Adds the unit to dynamic smoking, so it keeps smoking afterwards. |

If *Based on Side* finds no packs for the unit's side, the unit gets a NIL pack.

### Unit Stop Smoking

The unit puts out its cigarette, or stops sucking.

## Packs to place: pickup objects

To put a pack on a table, a shelf or a dead man's desk, place its pickup object. In 3DEN they're under **Props (F1) → Immersive Cigs → Cigarette Packs**, one per brand (`cigs_<brand>_packObject`) and one per cigar box (`cigs_cigars_boxObject`, `cigs_papa_schultz_boxObject`), and the matches and lighters under **Lighters** (`cigs_matches_standardObject`, `cigs_lighter_zippoObject`, ...); Zeus has them in the same place.

- **They stay where you put them.** They're static objects without physics: nothing knocks them off the table, and they don't fall either, so place them on the surface.
- **Players take them.** With ACE the interaction on the object says *Take Marlboro Pack*; without ACE it's a scroll-wheel action. The server removes the object and the item goes into the player's inventory. If the player has no room for it, the object stays and the player gets a message.
- **Two players at once** get one pack: the first request wins.
- Don't tick **Simple Object** in the object's attributes: a simple object has no actions.
- Packs dropped from the inventory still land as a normal ground holder (the old `…Item` classes). Those are hidden from the 3DEN and Zeus lists now but still exist, so missions that placed them keep working.

Not every item has one yet: Savage (S.O.G.'s own pack model) keeps its `…Item` holder in the lists. The classnames are in [Classnames](classnames.md#pickup-objects).

To spawn one from a script, create it like any object; the action comes with it on every machine:

```sqf
private _pack = createVehicle ["cigs_marlboro_packObject", getPosATL _table, [], 0, "CAN_COLLIDE"];
```

## Vending machines

A cigarette vending machine players can buy packs from. In 3DEN it's under **Props (F1) → Immersive Cigs → Vending Machines**: `cigs_vending_machine_wall` to hang on a wall (its back is at the object's origin, so put it against the wall) and `cigs_vending_machine_pole` on its own pole. Zeus has both in the same place. It can't be damaged.

**Using it.** *Use vending machine* (ACE interaction, or scroll wheel without ACE) moves the player's view to a close-up of the machine. The mouse shows what each part does (*Matelot, 4 left*), a click does it. Esc, walking away or taking damage ends the view.

With ACE, the machine instead has an ACE interaction node on the coin slot and on each knob (*Matelot, 4 left*), and you use them directly. Each player can switch to the close-up view in the CBA settings (*Immersive Cigs - Vending Machines*, *ACE nodes on the machine*). Without ACE there is only the close-up view.

1. **Insert a coin:** click the coin slot. One payment item leaves the inventory, the machine's credit goes up by its value (1.00 for the coin; see [Prices and money](#prices-and-money)).
2. **Pull a knob:** works while the credit covers that column's price, which the yellow sticker above the knob and the knob's tooltip show (*Matelot, 4 left · 5.00 Coin*). The pack drops into the tray below that column. Without enough credit the knob just clunks.
3. **Take it:** click it in the view, or use its *Take* action like any [pickup object](#packs-to-place-pickup-objects).
4. **Take the change:** what credit is left after the purchase drops into the coin return cup below the coin slot. Click the cup, or use its ACE node (*Take change (2.00 + 1.00 Coin)*). The **return knob** above the cup pays the credit back the same way without buying anything. See [Change](#change).

Each step can be done by a different player: the credit belongs to the machine, not to the player who paid. A pack lying in the tray blocks its column's knob until someone takes it. On a free machine there is no coin slot step. Credit, stock and what the machine sells are kept by the server, so everybody (JIP players too) sees the same machine.

### Attributes

The attributes come in three sections, the same as the Zeus windows ([In Zeus](#in-zeus)).

**Appearance**: colour, weathering, stickers, title plate and sign.

| Attribute | Default | What it does |
| --- | --- | --- |
| Sign | empty | Text on the sign at the top. Empty: the word for cigarettes in each player's own language. |

**Payment**

| Attribute | Default | What it does |
| --- | --- | --- |
| Payment | Default | **Default**: as the CBA settings say (see below). **Free**: no coin. **Requires item**: the accepted item below. |
| Accepted item | `cigs_vending_coin` | Classname of the item one insert takes, a magazine or an item. |
| Price | 0 | **0**: each column costs its brand's price (see [Prices and money](#prices-and-money)). **Above 0**: every column costs this, a fixed price: 5 = 5.00, 0.5 = 0.50. |
| Coins for change | 20 | **-1**: as many coins as the change needs. **0 and up**: the machine starts with that many of each coin and keeps the inserted ones for change; when they run short the customer gets less. See [Change](#change). |
| Complimentary item | Default | Matches (matchbook, matches, Storm Matches) or a lighter (disposable, Cricket, Zippo-style) lying on every pack the machine drops. *Take* on the pack takes it along (it has no *Take* of its own while it lies on the pack; with no room for it, it's laid down and can be taken then). **Default**: as the CBA settings say (default: a matchbook). |
| Stock per column | 10 | Packs in each column at the start. -1 = unlimited. A sold-out column shows an empty window. |

**Brands**: what the machine sells.

| Attribute | Default | What it does |
| --- | --- | --- |
| Global Default | on | The machine sells the [global default](#global-default), which is the same for every machine on it. Unless you set one, that's the terrain's packs (see [Terrain presets](modders.md#terrain-presets)) and a short global list, at random; every pack once before one repeats. The columns below are ignored while it's on. |
| Column 1-8 | Regional, International, alternating | What each column sells, from the left as you face the machine: **Regional** (a random brand of the terrain; on a terrain without its own brands, International), **International** (a random brand of the global list), **Random** (a random brand of all), **Empty**, or any brand, with its pack's picture and description. The random entries are rolled at mission start, a brand no other column has while there are enough. A machine uses as many columns as it has. |

Packs from brands that aren't loaded are left out. Missions made before the Brands section had *Packs* and *Custom packs*: they still work. Opening such a mission in 3DEN moves a *Custom* list into the columns (Global Default off) and anything else onto Global Default, with a message; save the mission to keep it.

**A newly placed machine gets a random colour, weathering and sticker amount**, written into these attributes: you see it at once, can change it, and it's saved with the mission, the same for every player. Machines placed before keep theirs. Machines placed by Zeus or created by a script while the mission runs get a random look from the server too.

### Prices and money

Prices and coin values are given in currency units: the coin is worth 1 (1.00), a cent would be 0.01. The machines count the credit in whole cents, so sums come out exact.

**What a column costs.** A machine whose *Price* is above 0 asks that for every column. At 0 (the default) each column costs its brand's price, the first of these that sets it:

1. the mission: `cigs_vending_prices = createHashMapFromArray [["cigs_matelot_cigpack", 6.5]]; publicVariable "cigs_vending_prices";`
2. the item's config (`cigs_vending_price`, see [Modders](modders.md#vending-machines)). The mod's own items:

| What | Price |
| ---- | ----- |
| Cigarettes | 5.00 |
| Premium cigarettes: Marlboro, Virginia Slims, Black Devil Pink 6.00; Parliament, American Spirit (both) 7.00; Sobranie Black Russian 8.00 | 6.00-8.00 |
| Cigars (box of 5): Vulcano 12.00, Papa Schultz 15.00 | 10.00 and up |
| Matches, matchbook, disposable and Cricket lighters | 1.00 |
| Zippo-style lighter | 20.00 |
| Lollipops 1.00, Crayons 2.00 | |
| Anything else | 1.00 |

**What a coin is worth.** The coin slot takes the machine's accepted item and every item a mod registered in the same currency group as it, each worth its own value: a mod can add a 5-coin piece or a banknote next to the coin ([Modders](modders.md#vending-machines)). A click on the slot inserts the smallest one the player carries. An item no mod registered is worth 1 (1.00) and is the only one taken.

<a id="change"></a>**Change.** After every purchase the machine pays the credit that's left back into its coin return cup, in as few pieces as it can (a 10 note for a 5.00 pack with 2 and 1 coins: 2 + 2 + 1). The pull of the return knob does the same without a purchase. The change waits in the cup, as coins you can see, until someone takes it; taking it says what came out, piece by piece (*Change: 2.00 + 2.00 + 1.00 Coin*). Both machines give change in coins only: notes a mod added stay in the machine (a setting of the model, `cigs_vending_changeMode` in its config, see [Modders](modders.md#vending-machines)). A machine pays what its *Coins for change* allow and keeps the rest without saying so: a customer who doesn't count loses it. A money system can pay the change itself with the hook `cigs_vending_onChange` ([API](api.md#hooks)).

**Price stickers.** Each knob has a yellow sticker with its column's price (*5.00*), the same for every column on a fixed *Price*. A free machine and an empty column have none. They follow the brands, *Price* and the payment settings by themselves; after a script changes `cigs_vending_prices` or `cigs_vending_currencyDecimals`, call `[] call cigs_vending_fnc_refresh` on every machine (`remoteExec` with JIP) to rewrite them.

**Currency name and decimals.** The CBA settings *Currency name* (e.g. *Euro*; empty: the accepted item's name) and *Currency decimals* (default 2) change how credit and prices read: a price of 3.5 reads *3.50*. A mission can override both with `cigs_vending_currency` (a string) and `cigs_vending_currencyDecimals` (a number). The default is 2.

### Global default

What machines with *Global Default* ticked sell, column by column. Column numbers are the same on every machine: column 3 is the third from the left everywhere, and a machine with fewer columns leaves the last ones out. For each column, the first of these that sets it wins:

| Priority | Source | Set by |
| -------- | ------ | ------ |
| 1 | `cigs_vending_fnc_setDefaultSlots` | a script or Zeus (the *Global Defaults* module), see [Scripting API](api.md#vending-machines) |
| 2 | *Global Defaults* module | you, in 3DEN |
| 3 | CBA settings *Global default: column 1* to *8* | you (as mission settings) or the server admin |
| 4 | Built-in | the terrain's packs and the global list, at random |

Each level offers, per column, the same choices as a machine's columns: **Regional**, **International**, **Random**, **Empty** or a brand, plus **Not set**, which leaves the column to the next level. So a mission can set columns 1 and 2 to its own brand and leave the rest to the built-in default. A brand that isn't loaded also counts as not set.

**The *Global Defaults* module.** In 3DEN under *Systems (F5) → Modules → Immersive Cigs - Vending Machines → Global Defaults*. Place one anywhere, no syncing needed: its attributes have a field per column. A mission has one at most: 3DEN removes a second one, with a message.

**The CBA settings** are in *Immersive Cigs - Vending Machines*, subcategory *Global Default*: one list per column. Set them as mission settings, or the server admin sets them for every mission on the server.

When the global default changes while the mission runs (Zeus, a script, an admin changing a CBA setting), every machine on Global Default rolls its columns again. Stock, inserted coins and packs in the tray stay.

### In Zeus

Zeus changes a machine while the mission runs through its window, which has three tabs. OK applies all three at once, for every player (JIP too).

- **Configure**: *Appearance* (colour, weathering, stickers, title plate, sign) and *Payment* (payment, accepted item, price as a slider from 0 to 30.00 in steps of 0.50, 0 being each brand's own price, complimentary item, coins for change), showing the machine's current values. The accepted item is a classname, as in 3DEN; one that isn't a magazine or an item is turned down with a message.
- **Brands**: what each column sells.
  - **Global Default** (as set in 3DEN; on for a new machine): the machine sells the global default (see [Attributes](#attributes)). The rest of the window is off then. Ticking it again refills every column from it.
  - The buttons fill every column at once: **Regional** (a random brand of the terrain; on a terrain without its own brands, International), **International** (a random brand of the global list), **Mixed** (both, column by column), **Random** (a random brand of all) or **Reset** (back to what the machine sells now).
  - Below, one field per column, from the left as you face the machine: the same Regional, International and Random, **Empty**, or any brand, with its pack's picture and description. There are as many rows as the machine with the most columns has; rows a machine doesn't have are greyed out.
  - The random entries are rolled on OK, a brand no other column has while there are enough. Columns you left as they were keep their brand. Stock, inserted coins and packs in the tray stay.
- **Stock**: the packs left in each column. The buttons set every column at once: **Unlimited**, **10**, **5**, **1** or **Sold out**. Below, one row per column with its brand and a slider from 0 (sold out) to 20; its far right end is unlimited. On OK only the columns you changed are restocked.

The module **Global Defaults** (placed anywhere) opens a window with a field per column, the same as in 3DEN, plus buttons that fill every column with *Not set*, *Regional*, *International*, *Mixed* or *Random*. It opens on the [global default](#global-default) in effect. On OK the window overwrites it: every column as the window says, *Not set* being the built-in default (the mission's module and CBA settings no longer count), and every machine on Global Default rolls its columns again. The module deletes itself when the window closes.

The machine window opens from:

- the Zeus module **Configure Vending Machine** (under **Immersive Cigs - Vending Machines**): place it on a machine. It works with and without ZEN. The module deletes itself when the window closes; placed next to a machine it says so and goes away.
- double-clicking a machine, with and without ZEN.
- with [ZEN](https://steamcommunity.com/sharedfiles/filedetails/?id=1779063631): right-click a machine, **Cigarette Vending Machine** → *Configure*, *Brands* or *Stock* (the window on that tab), or *Restock* → *Unlimited*, *10 / 5 / 1 per column* or *Sold out*, which acts on every selected machine at once.

The machines only show up in Zeus when its module offers them: set the Zeus module's *Addons* to *All addons (including unofficial ones)*, or place a machine in the mission. The default, *All active*, only offers addons the mission already uses.

**The coin**, `cigs_vending_coin`, is a plain coin in the arsenal (misc items). Hand it out in loadouts or put it in crates.

<a id="coins-on-ai"></a>**Coins on AI.** AI units that carry cigarette packs (from AI Cigs, or their own) get 1-3 coins in their uniform 25% of the time, so players can loot coins for the machines. They get the item the CBA setting *Pay item* names (default the coin), nothing when the vending addon isn't loaded. Tune or turn it off with the AI Cigs CBA settings *Coin Probability* (0 = never) and *Max Coins* (see [Server Admins](server-admins.md#immersive-cigs---ai)).

**CBA settings** (*Immersive Cigs - Vending Machines*, server): whether machines on Payment *Default* require an item (default on), and which one (the coin, or an item another mod registered); the [currency name and decimals](#prices-and-money); what lies on every pack of machines on *Complimentary item* *Default* (default: a matchbook); and the [global default](#global-default) per column (default: not set).

From a script (server):

```sqf
[_machine, ["cigs_matelot_cigpack", "cigs_camel_cigpack", "", "cigs_nil_cigpack"]] call cigs_vending_fnc_setSlots; // columns from the left, "" = empty
[_machine, 5] call cigs_vending_fnc_restock;                                                                       // 5 packs in every column
[_machine] call cigs_vending_fnc_randomLook;                                                                       // a random look, for a machine created at mission start
[["cigs_matelot_cigpack", "#regional"]] call cigs_vending_fnc_setDefaultSlots;                                         // global default: column 1 Matelot, column 2 Regional, the rest not set
```

More in the [Scripting API](api.md#vending-machines).

## Single cigarettes in the arsenal and Eden

The packs, cigar boxes, lighters and matches are always in the arsenal and the Eden lists. The single items (a cigarette, a cigar, a crayon) only show up there with [ACE3 Arsenal Extended](https://steamcommunity.com/sharedfiles/filedetails/?id=2522638637), grouped into one entry per kind with a brand or colour selector. Without it they're hidden (`scope = 1`), because with every brand twice (facewear and NVG slot) the lists got too long. Players take cigarettes out of a pack anyway.

Hidden items still exist: loadouts, `addGoggles`, `addItem` and the AI Cigs modules work with their classnames (see [Classnames](classnames.md)) as before.

## Legacy classnames in mission loadouts

If your mission defines ACE default loadouts with classnames from the original mod (e.g. `murshun_cigs_cigpack`), you can update them once. Run this in the 3DEN debug console:

```sqf
[] call cigs_legacy_fnc_update_defaultLoadouts;
```

Then save the mission. The new classnames are now stored in the mission. Server admins can also do this automatically at mission start, see [Legacy classnames](server-admins.md#legacy-classnames).
