# Players

[Back to the documentation overview](README.md)

## How to smoke

1. Have a **cigarette pack** and **matches or a lighter** in your inventory.
2. **Take a cigarette from the pack.** It goes into your facewear slot. If that slot is taken, it goes into the NVG slot, and only if both are taken into your inventory. You wear one at a time: while one is in either slot (or you smoke it), the new one goes into your inventory. You can convert it between facewear and NVG item yourself (see below).
3. **Light it up.** You need matches or a lighter in your inventory.
4. **Put it out** whenever you want, or smoke it until it's gone.

Each lighter or box of matches lights a given number of cigarettes:

| Item | Lights |
| ---- | ------ |
| Lighter (refillable) | 50 |
| Cricket Lighter | 25 |
| Disposable Lighter | 15 |
| Matches | 10 |
| Storm Matches | 6, burn in wind and water |
| Matchbook | 6 |

No lighter? Light your cigarette at a burning campfire, at the barrel of your own weapon once you've fired it hot (ACE Overheating), from someone else's burning one, or light the next one from your own: while smoking, double-click the burning cigarette in your inventory and pick *Light the next one from this cigarette*. The next one is a loose cigarette from your inventory, otherwise one from a pack; it takes the place of the one you put out.

Lollipops and crayons work the same way, except you *suck* them instead of lighting them.

## Where to find the actions

You can use every action in two ways:

- **Inventory:** double-click the item in your inventory (CBA context menu).
- **ACE Interaction Menu** (with ACE loaded): self-interaction → *Equipment*.

| Action | Inventory: double-click on | ACE |
| ------ | ------------------------ | --- |
| Take from pack | the pack | Self → Equipment → Take from pack → *the pack*. Hover *Light it up* to take one and light it straight away. |
| Light up your cigarette | the cigarette in the facewear/NVG slot | Self → Equipment. Click: lights it with the first thing you have (see below). Hover: pick a lighter, matches, a fire within reach or your hot barrel. |
| Put cigarette out | the burning cigarette | Self → Equipment |
| Start / stop sucking | the lollipop or crayon in the facewear/NVG slot | Self → Equipment |
| Eat | the cigarette, lollipop or crayon in the facewear/NVG slot | - |
| Convert to NVG / facewear item | a cigarette, lollipop or crayon - worn or in your inventory. It goes into the matching slot if that's free (from your inventory only if you don't already wear one in the other slot). Not while smoking or sucking. | - |
| Light up *their* cigarette | - | Interact with another unit → Head (needs a lighter, or a burning cigarette of your own). Click: your first lighter or matches, otherwise your cigarette. Hover: pick a lighter, or *With your cigarette* while you smoke. |
| Light your cigarette from theirs | - | Interact with a smoking unit → Head |
| Light up at the fire | - | Interact with a burning campfire/fireplace |
| Light up on the burning body | - | With ACE Fire: interact with a burning unit → Head |
| Light up at the hot barrel | your rifle or pistol in hand, its barrel at least 75% hot on the ACE Overheating bar | Self → Equipment → Light up your cigarette → *At the hot barrel* |
| Light the next one from this cigarette | the burning cigarette, with a loose cigarette or a pack in your inventory | Inventory only: double-click the burning cigarette (CBA context menu, the tooltip explains it). Not in the ACE menu. |
| Inspect | any pack, lighter, matches, cigarette, butt or other item of the mod, see [below](#a-closer-look) | - |
| Pay respect to the fallen | - | While smoking: interact with a dead or unconscious unit → Head |

Clicking *Light up your cigarette* (or *Light it up* under a pack) picks for you: your lighters and matches first, in inventory order, then a fire within reach, then your hot barrel. The icon shows which. Hover it to choose yourself: each kind of lighter or matches you carry is listed once. With only one way to light up there is nothing to choose, and the list stays closed. It never chain lights: that only happens while you smoke.

Using a lighter or matches holsters your weapon first, unless the server has turned that off.

## Features

### Synchronised in multiplayer
When you light up or take a drag, players nearby hear it and see the smoke.

### A closer look
*Inspect* in an item's context menu (double-click it in your inventory) opens a window that shows it up close: every brand's pack, the lighters and matches, single cigarettes, cigars, lollipops and crayons, butts, and the coin for the vending machines. Hold the left mouse button to turn it, the right one to move it, and use the wheel to zoom. Esc closes the window and takes you back to the inventory. It also closes, without the inventory, after getting hit. The game goes on around it, so pick your moment. With *Picture-in-Picture* off in the video options, single cigarettes, cigars, lollipops, crayons and butts take the whole screen instead of a window.

### Glow in the dark
Taking a drag creates a faint light, visible at night. Lighters and matches light up a bit more. NVG users nearby may not thank you.

### Puff-based cigarettes
A cigarette doesn't burn for a fixed time. Each one has a budget of puffs, and every drag uses up a random amount of it. How long and how often you draw is up to your own settings (see below).

### Flavours
Lollipops and some cigarettes come in flavours, which you are told about after a while (unless you turn off *Show flavour hints* in your settings). Some rumours say that Baja Blast even changes the colour of the smoke.

### ACE Advanced Fatigue
With ACE Advanced Fatigue enabled, smoking a lot affects your stamina, and heavy smokers start to cough. Coughing can alert nearby enemies.

### Spontaneous combustion
With ACE Fire enabled, lighting up next to fuel sources, smoking while refuelling, or lighting up at a campfire or a hot barrel can set you on fire.

### Smoking AI
AI units can carry cigarettes and smoke them on their own. See [Mission Makers](mission-makers.md#cigarettes-on-ai).

### Masks and visors
A full-face helmet, a pilot's oxygen mask or a visor over the mouth leaves no room for a cigarette. With one on you can't light up, a cigarette from the pack goes into your inventory, and putting one on while smoking stops it.

### What's left: butts
A cigarette or cigar you smoke to the end leaves a butt with its brand still on it, so whoever finds it knows what you smoke. One you put out earlier stays a half-smoked cigarette you can light again later. Your settings (*What's Left*, under your own settings) decide where each goes: on the ground, or into your pocket. If your pocket is full, it goes on the ground. AI drop theirs on the ground, except special forces, who pocket them. If you catch fire while smoking, the cigarette or cigar burns up: a charred one stays in your mouth until you take it off. A butt on the ground lies where it fell, bent or stubbed out, and anyone can pick it up again (*Take*, with ACE or the scroll wheel). It doesn't stay forever: the server sets how many butts lie on the map and for how long ([server settings](server-admins.md#immersive-cigs---common)).

To leave no trace, **field-strip** your butts: in the inventory, double-click a butt and pick *Field-strip*. You tear it open and scatter the tobacco and paper, which takes a few seconds per butt and goes on with the next one until none is left or you stop (ESC). A filter cigarette leaves its filter and a papirosa its cardboard tube, which go into your pocket; a filterless one leaves nothing. Cigar butts can't be field-stripped.

### Paying respect
Give a fallen comrade their last cigarette.

### Don't like smoking? Eat them
Yes, you can eat cigarettes. Don't eat a lit one, though, unless you enjoy burns (with ACE Medical).

### Vending machines
Missions can have cigarette vending machines: insert coins, pull the knob under the pack you want, take it out of the tray and your change out of the coin return cup. AI that carry cigarettes sometimes have a few coins on them. How they work: [Vending machines](vending.md).

## Your own settings

You find these under **Options → Addon Options → Immersive Cigs - Player Preferences**. They only affect you.

| Setting | Default | What it does |
| ------- | ------- | ------------ |
| Smoking Intensity | Normal | How long you draw on a cigarette: Less Intensive, Normal, More Intensive or Thomas. |
| Smoking Frequency | Normal | How often you draw: Less Often, Normal, More Often or Thomas. |
| Amount of smoke particles | 100% | How much smoke you see from smokers around you. Lower it if smoke costs you frames. |
| Show flavour hints | on | Tells you what your cigarette or lollipop tastes like, a while after you start. Turn it off to skip these hints. |
| Enable Custom Category Tab in ACE Arsenal | on | Adds an Immersive Cigs tab to the ACE Arsenal. *(ACE only)* |

The vending machines have one setting of yours too, in their own category: see [Vending machines](vending.md#your-settings).

### Singleplayer
In singleplayer missions you can start with cigarettes and a lighter. These settings are under the same category, sub-category *Singleplayer*:

| Setting | Default | What it does |
| ------- | ------- | ------------ |
| Add Items to Player in SP | off | Turns the two items below on. |
| Start with a Lighter / Type of Lighter | on / first lighter | Which lighter you get. |
| Start with a CigPack / Type of Pack | on / Default | Which pack you get. *Default* gives you a pack that AI of your unit would carry: from your faction, the terrain or your side's default packs. *Random* picks any pack from the list. |
