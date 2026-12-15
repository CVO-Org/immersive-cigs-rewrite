# Immersive Cigs - Rewrite
[![Steam Subscriptions](https://img.shields.io/steam/subscriptions/3375788189?style=for-the-badge&logo=steam&label=Steam%20Workshop%20-%20Stable%20&color=%23690000&link=https%3A%2F%2Fsteamcommunity.com%2Fsharedfiles%2Ffiledetails%2F%3Fid%3D3375788189)](https://steamcommunity.com/sharedfiles/filedetails/?id=3375788189) [![Steam Subscriptions Dev Version](https://img.shields.io/steam/subscriptions/3518473416?style=for-the-badge&logo=steam&label=Steam%20Workshop%20-%20DEV&color=%23690000&link=https%3A%2F%2Fsteamcommunity.com%2Fsharedfiles%2Ffiledetails%2F%3Fid%3518473416)](https://steamcommunity.com/sharedfiles/filedetails/?id=3518473416)


# Discord
We now have a Discord for multiple Modding Projects, including the Immersive Cigs - Rewrite

[![Discord Invite](https://img.shields.io/discord/1422294842897203200?label=Discord&logo=discord&logoColor=white&style=for-the-badge&color=darkgreen "Join Andx & Zorns Mods Discord")](https://discord.gg/ag4v6kxYAa)


## Links
- [Documentation](docs/README.md)
- [GitHub Repository](https://github.com/CVO-Org/immersive-cigs-rewrite)
- [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3375788189)


## Overview

Smoke cigarettes, cigars and papirosy, suck a lollipop or chew a crayon.
A cigarette burns down over about five minutes, and everything is synchronised in multiplayer: other players see your smoke and hear your matches.

### Features
- Multiplayer-synchronised smoke, sounds and glow in the dark
- Dozens of brands from all over the world and every era, from WW2 to Altis
- Light up with a lighter, matches, a hot barrel or your buddy's cigarette, or light up someone else's
- AI carry cigarettes that fit their side, faction, terrain and role, and smoke them on their own
- Vending machines, and packs and lighters you can place in Eden and Zeus and pick up with Take
- Every cigarette leaves its butt behind. Field-strip it, or don't
- No smoking through a mask: cigarettes come off under mouth-covering headgear
- ACE Advanced Fatigue: chain-smokers cough, and coughing can alert enemies
- Spontaneous combustion when smoking next to fuel (ACE Fire)
- Pay respect to your fallen comrades with a last cigarette

All features and how to use them: [Players](docs/players.md).

We do not encourage anyone to smoke in real life. We don't smoke either, it's just a small addition for some extra immersion.

### Usage
- Left-click cigarette packs and cigarettes in your inventory.
- With ACE loaded: ACE Interaction Menu.

### Updating from v3?
The lighters and matches have new classnames (`cigs_lighter` is now `cigs_lighter_zippo`, and so on). Old loadouts keep working, the items just show as DEPRECATED. Turn on *Update Personal/Missions Arsenal Loadouts* in the CBA settings to convert them. Full list in the [legacy classnames](docs/classnames.md#legacy-classnames).

Single cigarettes, cigars and crayons are hidden from the arsenal unless ACE Arsenal Extended is loaded. Take them out of a pack.

### Documentation

Start at the [documentation overview](docs/README.md), or jump straight to your page:

| Page | For |
| ---- | --- |
| [Players](docs/players.md) | How to smoke, features, your own settings |
| [Server Admins](docs/server-admins.md) | Installation, all CBA settings, legacy classnames |
| [Mission Makers](docs/mission-makers.md) | Cigarettes on AI, the *Configure AI Cigs* module, unit attributes, Zeus modules |
| [Scripting API](docs/api.md) | Events, unit variables, functions |
| [Vending machines](docs/vending.md) | Buying packs at the cigarette vending machines |
| [Vending machines: mission makers and modders](docs/vending-mission-makers.md) | Setting up the machines: prices, coins and change, Zeus, scripting, config |
| [Modders](docs/modders.md) | Your own cigarette brand ([extension template](https://github.com/OverlordZorn/immersion-cigs-extension-template)), config properties, default pack presets |
| [LLM instructions](tools/llm/README.md) | Having an AI coding assistant build a new brand for you |
| [Classnames](docs/classnames.md) | All packs and lighters, legacy classnames |
| [History](docs/history.md) | What the rewrite changed compared to the original mod |

### Dependencies
- Latest Arma 3
- [CBA - Community Based Addons](https://steamcommunity.com/sharedfiles/filedetails/?id=450814997)

### Optionals
- [ACE3](https://steamcommunity.com/sharedfiles/filedetails/?id=463939057)
- [ZEN - Zeus Enhanced](https://steamcommunity.com/sharedfiles/filedetails/?id=1779063631): Zeus modules to make units smoke
- [ACE3 Arsenal Extended](https://steamcommunity.com/sharedfiles/filedetails/?id=2522638637): one arsenal entry per kind, with a brand and burn stage selector

### Supported
- Creator DLCs: S.O.G. Prairie Fire, Global Mobilization, CSLA Iron Curtain, Spearhead 1944, Western Sahara, Expeditionary Forces (AI presets, masks), Reaction Forces (masks)
- RHS, 3CB Factions and 3CB BAF (AI presets, masks)
- [Antistasi - The Mod](https://steamcommunity.com/sharedfiles/filedetails/?id=2867537125) (AI presets per template, Community version only)
- [KJW's Imposters](https://steamcommunity.com/sharedfiles/filedetails/?id=2917554904)
- [Helmet on Ass - Helmet Slinging](https://steamcommunity.com/sharedfiles/filedetails/?id=3487820370)

### Extensions
Brands made by the community: [Immersive Cigs: Extensions](https://steamcommunity.com/sharedfiles/filedetails/?id=3552089026) collection on the Workshop.
Want to make your own? Start with the [extension template](https://github.com/OverlordZorn/immersion-cigs-extension-template).

### For Server Admins
- This mod has to be loaded on both, server and client. See [Server Admins](docs/server-admins.md).
- Do not load the rewrite together with any of the mods it integrated or merged. The mod warns you in game when it finds one.

### Found an issue?
Report it on the [issue tracker](https://github.com/CVO-Org/immersive-cigs-rewrite/issues).

### Credits
Based on the original Immersion Cigs by Rebel, Facel and Panimala. See the [list of all contributors](CONTRIBUTORS.md).
