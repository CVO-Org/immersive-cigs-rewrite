# Vending machines

[Back to the documentation overview](README.md)

Cigarette vending machines players buy packs from with coins: brands per column, prices, change, stock, Zeus control and hooks for money systems.

- [Using a machine](#using-a-machine)
- [Placing one](#placing-one)
  - [Attributes](#attributes)
  - [Prices and money](#prices-and-money)
  - [Global default](#global-default)
  - [In Zeus](#in-zeus)
  - [Coins](#coins)
  - [CBA settings](#cba-settings)
- [Scripting](#scripting)
- [Config](#config) (modders)

## Using a machine

*Use vending machine* (ACE interaction, or scroll wheel without ACE) moves the player's view to a close-up of the machine. The mouse shows what each part does (*Matelot, 4 left*), a click does it. Esc, walking away or taking damage ends the view.

With ACE, the machine instead has an ACE interaction node on the coin slot and on each knob (*Matelot, 4 left*), and you use them directly. Each player can switch to the close-up view in the CBA settings (*Immersive Cigs - Vending Machines*, *ACE nodes on the machine*). Without ACE there is only the close-up view.

1. **Insert a coin:** click the coin slot. One payment item leaves the inventory, the machine's credit goes up by its value (1.00 for the coin; see [Prices and money](#prices-and-money)).
2. **Pull a knob:** works while the credit covers that column's price, which the yellow sticker above the knob and the knob's tooltip show (*Matelot, 4 left · 5.00 Coin*). The pack drops into the tray below that column. Without enough credit the knob just clunks.
3. **Take it:** click it in the view, or use its *Take* action like any [pickup object](mission-makers.md#packs-to-place-pickup-objects).
4. **Take the change:** what credit is left after the purchase drops into the coin return cup below the coin slot. Click the cup, or use its ACE node (*Take change (2.00 + 1.00 Coin)*). The **return knob** above the cup pays the credit back the same way without buying anything. See [Change](#change).

Each step can be done by a different player: the credit belongs to the machine, not to the player who paid. A pack lying in the tray blocks its column's knob until someone takes it. On a free machine there is no coin slot step. Credit, stock and what the machine sells are kept by the server, so everybody (JIP players too) sees the same machine.

## Placing one

In 3DEN the machines are under **Props (F1) → Immersive Cigs → Vending Machines**: `cigs_vending_machine_wall` to hang on a wall (its back is at the object's origin, so put it against the wall) and `cigs_vending_machine_pole` on its own pole. Zeus has both in the same place. They can't be damaged.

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
2. the item's config (`cigs_vending_price`, see [Modders](#config)). The mod's own items:

| What | Price |
| ---- | ----- |
| Cigarettes | 5.00 |
| Premium cigarettes: Marlboro, Virginia Slims, Black Devil Pink 6.00; Parliament, American Spirit (both) 7.00; Sobranie Black Russian 8.00 | 6.00-8.00 |
| Cigars (box of 5): Vulcano 12.00, Papa Schultz 15.00 | 10.00 and up |
| Matches, matchbook, disposable and Cricket lighters | 1.00 |
| Zippo-style lighter | 20.00 |
| Lollipops 1.00, Crayons 2.00 | |
| Anything else | 1.00 |

**What a coin is worth.** The coin slot takes the machine's accepted item and every item a mod registered in the same currency group as it, each worth its own value: a mod can add a 5-coin piece or a banknote next to the coin ([Modders](#config)). A click on the slot inserts the smallest one the player carries. An item no mod registered is worth 1 (1.00) and is the only one taken.

<a id="change"></a>**Change.** After every purchase the machine pays the credit that's left back into its coin return cup, in as few pieces as it can (a 10 note for a 5.00 pack with 2 and 1 coins: 2 + 2 + 1). The pull of the return knob does the same without a purchase. The change waits in the cup, as coins you can see, until someone takes it; taking it says what came out, piece by piece (*Change: 2.00 + 2.00 + 1.00 Coin*). Both machines give change in coins only: notes a mod added stay in the machine (a setting of the model, `cigs_vending_changeMode` in its config, see [Modders](#config)). A machine pays what its *Coins for change* allow and keeps the rest without saying so: a customer who doesn't count loses it. A money system can pay the change itself with the hook `cigs_vending_onChange` ([API](#hooks)).

**Price stickers.** Each knob has a yellow sticker with its column's price (*5.00*), the same for every column on a fixed *Price*. A free machine and an empty column have none. They follow the brands, *Price* and the payment settings by themselves; after a script changes `cigs_vending_prices` or `cigs_vending_currencyDecimals`, call `[] call cigs_vending_fnc_refresh` on every machine (`remoteExec` with JIP) to rewrite them.

**Currency name and decimals.** The CBA settings *Currency name* (e.g. *Euro*; empty: the accepted item's name) and *Currency decimals* (default 2) change how credit and prices read: a price of 3.5 reads *3.50*. A mission can override both with `cigs_vending_currency` (a string) and `cigs_vending_currencyDecimals` (a number). The default is 2.

### Global default

What machines with *Global Default* ticked sell, column by column. Column numbers are the same on every machine: column 3 is the third from the left everywhere, and a machine with fewer columns leaves the last ones out. For each column, the first of these that sets it wins:

| Priority | Source | Set by |
| -------- | ------ | ------ |
| 1 | `cigs_vending_fnc_setDefaultSlots` | a script or Zeus (the *Global Defaults* module), see [Scripting API](#scripting) |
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

### Coins

**The coin**, `cigs_vending_coin`, is a plain coin in the arsenal (misc items). Hand it out in loadouts or put it in crates.

<a id="coins-on-ai"></a>**Coins on AI.** AI units that carry cigarette packs (from AI Cigs, or their own) get 1-3 coins in their uniform 25% of the time, so players can loot coins for the machines. They get the item the CBA setting *Payment item* names (default the coin), nothing when the vending addon isn't loaded. Tune or turn it off with the AI Cigs CBA settings *Coin Probability* (0 = never) and *Max Coins* (see [Server Admins](server-admins.md#immersive-cigs---ai)).

### CBA settings

In *Immersive Cigs - Vending Machines*.

| Setting | Default | Scope | What it does |
| ------- | ------- | ----- | ------------ |
| Machines require an item | on | Server | Whether machines on *Payment* *Default* require an item. Off: they are free. |
| Payment item | the coin | Server | The item machines on *Payment* *Default* take for each insert: the coin, or an item another mod registered. |
| Currency name | empty | Server | The name shown with credit and prices, e.g. *Euro*. Empty: the payment item's name. |
| Currency decimals | 2 | Server | Digits after the decimal point: a pack reads *5.00*. |
| Free with each pack | matchbook | Server | Matches or a lighter on every pack that machines on *Complimentary item* *Default* drop. |
| ACE nodes on the machine | off | Client | With ACE, each player: on = ACE nodes on the coin slot, the knobs, the return knob and the cup; off = the close-up view. |
| *Global Default* subcategory: Global default: column 1-8 | not set | Server | The [global default](#global-default) per column. |

From a script (server):

```sqf
[_machine, ["cigs_matelot_cigpack", "cigs_camel_cigpack", "", "cigs_nil_cigpack"]] call cigs_vending_fnc_setSlots; // columns from the left, "" = empty
[_machine, 5] call cigs_vending_fnc_restock;                                                                       // 5 packs in every column
[_machine] call cigs_vending_fnc_randomLook;                                                                       // a random look, for a machine created at mission start
[["cigs_matelot_cigpack", "#regional"]] call cigs_vending_fnc_setDefaultSlots;                                         // global default: column 1 Matelot, column 2 Regional, the rest not set
```

More in [Scripting](#scripting).

## Scripting

### Functions

| Function | Where | What it does |
| -------- | ----- | ------------ |
| `[_machine, ["cigs_matelot_cigpack", ...]] call cigs_vending_fnc_setSlots` | server | Sets what each column sells, from the viewer's left: the slots, the packs behind the windows and the names on the tags, for everyone (JIP too). `""`, unknown classes and missing entries leave a column empty; extra entries are ignored. Instead of a class an entry can be `"#default"` (the [global default](#global-default) for the column, `cigs_vending_fnc_getDefaultSlots`), `"#regional"` (a random brand of the terrain, `"#international"` on a terrain without), `"#international"` (a random brand of the global list), `"#random"` (a random brand of all) or `"#keep"` (what the column has now). The random ones pick a brand no other column has, while there are some. A machine whose entries are all `"#default"` is on the global default (`cigs_vending_globalDefault`, the *Global Default* box in 3DEN and Zeus). Stock, credit and packs in the tray stay. Returns the slots set. |
| `[["cigs_matelot_cigpack", "#regional", "", "#default", "#random"]] call cigs_vending_fnc_setDefaultSlots` | any (runs on the server) | Sets the [global default](#global-default), its top level: entry N is what column N sells on every machine on Global Default, with the values of `setSlots` (`"#regional"`, `"#international"`, `"#random"`, `""` = empty, or a pack class). `"#builtin"` is the built-in default whatever the levels below say. `"#default"`, `nil` or a missing entry leaves the column to the *Global Defaults* module, the CBA settings and the built-in default. `[[]]` clears it. `[_slots, true]` overwrites: every column is set, `"#default"` and missing ones to `"#builtin"` (the Zeus module *Global Defaults* does this). Every machine on Global Default rolls its columns again. |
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
| `cigs_vending_cvoNext` | Raven cooldowns (easter egg, CVO members only): `[UID, CBA_missionTime it ends]` per player who had a free Voron pack from this machine. The length is the machine config's `cigs_vending_cvoCooldown` (600 s). |

What change a machine gives is a setting of its model, `cigs_vending_changeMode` in its config (0 coins only, 1 coins and notes, 2 none: the credit stays). A script can override it per machine with the public machine variable of the same name.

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

## Config

For modders.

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
