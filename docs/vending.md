# Vending machines

[Back to the documentation overview](README.md)

Some missions have cigarette vending machines: put coins in, pull the knob under the pack you want, take the pack and your change. Setting them up in a mission or mod: [Vending machines: mission makers and modders](vending-mission-makers.md).

- [Using a machine](#using-a-machine)
- [Prices](#prices)
- [Change](#change)
- [Where to get coins](#where-to-get-coins)
- [Your settings](#your-settings)

## Using a machine

*Use vending machine* (ACE interaction, or scroll wheel without ACE) moves your view to a close-up of the machine. The mouse shows what each part does (*Matelot*), a click does it. Esc, walking away or taking damage ends the view.

With ACE, the machine instead has ACE interaction nodes on the coin slot, on each knob, on the return knob and on the coin return cup, and you use them directly. You can switch to the close-up view in [your settings](#your-settings).

1. **Insert a coin:** click the coin slot. One coin leaves your inventory and the machine's credit goes up by its value. With several kinds of coins, it takes the smallest you carry.
2. **Pull a knob:** works while the credit covers that column's [price](#prices). The pack drops into the tray below that column. When the knob can't give a pack (not enough credit, a sold-out or empty column, a pack still in the tray), it just clunks. The machine doesn't show how many packs are left, only when a column is sold out.
3. **Take the pack:** click it in the tray, or use its *Take* action. A match or lighter lying on it comes along.
4. **Take your change:** what credit is left after the purchase drops into the coin return cup below the coin slot. Click the cup, or use its ACE node (*Take change (2.00 + 1.00 Coin)*). See [Change](#change).

The **return knob** above the cup gives the credit back without buying anything.

Each step can be done by a different player: the credit belongs to the machine, not to you. A pack lying in the tray blocks its column's knob until someone takes it. On a free machine there is no coin step. Everybody sees the same machine: the same credit, the same packs left.

## Prices

The yellow sticker above each knob shows what that column costs, and so does the knob's tooltip (*Matelot · 5.00 Coin*). Ordinary cigarettes cost 5.00, premium brands 6.00 to 8.00, cigars 10.00 and up. A mission can set its own prices, or one price for the whole machine. A free machine and an empty column have no sticker.

## Change

After every purchase, the credit that's left drops into the coin return cup, in as few coins as possible: 3.00 left comes back as a 2 and a 1 if the machine has both. The return knob does the same without a purchase. The change waits in the cup, as coins you can see, until someone takes it, and taking it tells you what came out (*Change: 2.00 + 1.00 Coin*). What doesn't fit into your inventory stays in the cup.

Machines give change in coins only: banknotes stay in the machine. And a machine only has so many coins for change. When it runs short, it keeps the rest without saying so, like a real one. Count your change.

## Where to get coins

- From your loadout or a crate, if the mission hands them out.
- From AI: units that carry cigarettes sometimes have a few coins on them.

## Your settings

In **Options → Addon Options → Immersive Cigs - Vending Machines**:

| Setting | Default | What it does |
| ------- | ------- | ------------ |
| ACE nodes on the machine | on | With ACE: on = ACE interaction nodes on the machine's parts; off = the close-up view, where you click the parts. Without ACE always the close-up view. |
