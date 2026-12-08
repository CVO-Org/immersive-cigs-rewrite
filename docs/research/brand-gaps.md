# Brand gaps (audit)

Audit of every brand against the faction, terrain and Antistasi presets, 2026-12-08. Sources: `addons/` (each brand addon), `addons/ai_presets_factions`, `addons/ai_presets_terrains/terrainPacks.hpp`, `addons/ai_presets_compats/a3a`, [Brands](../brands.md), issue #191 and [Antistasi template groups](antistasi-template-groups.md).

Brand candidates are from memory and not verified, like in #191. Each brand that gets picked gets its own issue and PR.

## Inventory

The brand addons in `addons/` and the rows in [Brands](../brands.md) match: 55 cigarette brands, 2 cigars (Vulcano, Papa Schultz), 2 other smokables (Crayons, Lollipop). No brand without a row, no row without an addon. FDGO (`feat/brand-fdgo`) is not on `main` yet and is not counted.

Brands that no preset uses, all by design: American Spirit, American Spirit Black, Death, Prism, Virginia Slims (arsenal and ZEN only), Papa Schultz (see below) and Työmies (no Finnish WW2 faction, see below).

## Used in: mismatches

Fixed in this PR (`docs/brands.md`, `docs/modders.md`, comments in the presets):

| Brand | Doc said | Presets do |
| --- | --- | --- |
| Belomorkanal | "planned" (Pack groups note, `modders.md` RHS, 3CB and Antistasi sections, comments in `3cb/CfgFactionClasses.hpp`, `a3a/templates_3cb.hpp`, `a3a/templates_rhs.hpp`, `terrainPacks.hpp`) | in the mod since #426. Now also in the Chernarus and Russia pack groups |
| Lambert & Butler | "planned" (`modders.md`, 3CB section) | in the mod |
| Sobranie Black Russian | no preset, arsenal only | CTRG and Viper (faction), 3CB BAF recce BPT and REC (unit class, Woodland Cold War included), since #444 |
| Shanhai, Alborz | used by Viper | Viper only gets Sobranie since #444 |
| Alborz | missing | CSAT recon, 3CB CSAT special forces (unit class) |
| Apollo Soyuz | missing | terrains Weferlingen and Stožec, CSAT (Pacific), VDV recon |
| Parliament | missing | CSAT recon, VDV recon, Serbian paratroopers, 3CB CSAT special forces (unit class) |
| Vulcano (cigars) | officers of vanilla, RHS, 3CB, 3CB BAF | also explosive specialists, and also GM, S.O.G., CSLA, Spearhead, EF and 3CB BAF Woodland Cold War |

Not fixed:

- **Papa Schultz:** `terrainPacks.hpp` (science fiction section) says officers get it at unit class level, but no preset gives it out. There are no OPTRE faction presets yet, so the comment describes a plan. Either add OPTRE officer presets or change the comment.
- **Antistasi templates** are not listed in the "Used in" column. They copy the faction preset of the same army, so the column stays as it is.

## Työmies (Finnish WW2)

No supported mod or CDLC has a Finnish WW2 faction. Spearhead 1944 has Germans, French and the US Army; the other CDLCs are Cold War or later; RHS and 3CB are modern or Cold War. The Antistasi families IFA, SPE, SPEX and SEP have no Finnish template either. So no preset gets Työmies for now, and its "Used in" stays empty. It gets a home when a mod with Finnish WW2 units is supported (Northern Fronts on IFA3, or Faces of War; neither is in a launch profile).

## Issue #191: status

### Terrain gaps

| Region | Status | Closed by |
| --- | --- | --- |
| Sahrani (Spanish/Atlantic) | closed | Ducados |
| Finland | closed | Klubi |
| Sweden, Norway | closed | John Silver |
| Switzerland | closed | Parisienne |
| Southeast Asia, modern | closed | Gudang Garam |
| South America | closed | Pielroja |
| Middle East / Arab world | closed | Cleopatra |
| UK, Balkans, sub-Saharan Africa, modern Russia | closed | Lambert & Butler, Drina, Sportsman, Parliament |

### Antistasi gaps

| Group | Status | Note |
| --- | --- | --- |
| WW2 Soviet | closed | Belomorkanal |
| WW2 Polish resistance | closed | Egipskie Specjalne (#485, PR #498) |
| 1930s China | closed | Golden Bat (#478, PR #495), Hatamen (#484, PR #497) |
| Modern Germany | closed | FDGO Ultras (PR #472), user decision |
| Cold War UK | closed | Embassy (#474, PR #487) |
| Turkey | closed | Samsun (#483, PR #494) |
| Croatia | closed by choice | Drina stays as the stand-in, owner's decision (gap 5) |
| SF tier | closed | #444 |
| WW2 Commonwealth | closed | Player's Navy Cut (#480, PR #491) |
| Vietnam ANZAC | closed | Capstan (#476, PR #492) |
| Sahrani SLA | closed | Bagango (#482, PR #493) |
| Antistasi maps without a terrain preset (Kunduz, Anizay, Tembelan, Isla Duala, Regero) | closed | all five have a terrain preset now |

## Gap list

All twelve gaps are closed (brand batch of 2026-12-08, build 806). The entries below keep the research that led to each pick.

Sorted by how many shipped presets (faction or terrain) are affected now. Gaps that only affect Antistasi template families without presets yet come last.

### 1. Cold War UK (closed: Embassy, PR #487)

- **Affected:** 3CB BAF Woodland Cold War: Army, Navy, Air Force (`ai_presets_factions/3cb_baf_cw`, 3 factions) and its recce (5 unit classes). Later also the Antistasi template CWR BAF.
- **Now:** Lambert & Butler, Marlboro, Morley; the recce Lambert & Butler and Sobranie. Lambert & Butler is the 1990s silver pack, so it breaks the era rule.
- **Candidates:** Embassy (Wills, 1962 on), Rothmans King Size, John Player Special (black and gold pack, 1972 on), Benson & Hedges (gold pack), Player's No. 6.
- **Unclear:** which decade the 3CB Woodland Cold War kit means (1980s?). Until the brand exists, Lambert & Butler could be swapped for Marlboro and Morley in the Cold War list; that is a preset change and not part of this PR.

### 2. Ukraine and the Black Sea coast (closed: Pryluky Osoblyvi, PR #488, and Prima, PR #496)

- **Affected:** 6 terrains: Ivanivkova, Korsac, Korsac Winter, Lesser Swamp, Project Raid, Vereskovo. Related: Yulakia, Lybor and Lybor Winter (fictional Eastern Europe), 3 more.
- **Now:** the Chernarus brands (Gudok, Zamok, Sosna), Belomorkanal, Parliament, Apollo Soyuz, Marlboro, Camel. A stand-in by choice: the Chernarus brands are fictional and the brand rules tie them to Chernarus.
- **Candidates:** Prima (the cheap Soviet filterless brand, also made in Ukraine), a modern Ukrainian brand (needs research).
- **Unclear:** whether the owner wants a real Ukrainian brand here at all, or keeps the Chernarus brands for every post-Soviet map.

### 3. Vietnam War, Australia and New Zealand (closed: Capstan, PR #492)

- **Affected:** 2 S.O.G. factions: Australia (`B_AUS`), New Zealand (`B_NZ`). Later also the Antistasi template VN ANZAC.
- **Now:** Camel, Marlboro, Savage, Morley: the US list.
- **Candidates:** Capstan (Wills, Australia and New Zealand), Rothmans, Viscount, Escort.
- **Unclear:** which brand Australian ration packs and canteens carried in Vietnam; one brand for both armies or one each.

### 4. Bulgaria (closed: BT, PR #490)

- **Affected:** 1 terrain: G.O.S Leskovets (`pja314`).
- **Now:** Apollo Soyuz, the Chernarus brands, Belomorkanal, Marlboro, Camel, NIL.
- **Candidates:** BT, Stewardess, Arda (Bulgartabac).
- **Unclear:** the era of the map (the preset treats it as post-Soviet, without Parliament).

### 5. Croatia (closed by choice: Drina stays)

- **Affected:** 1 terrain: Drakovac. Later also the Antistasi template CRO (Croatian Army).
- **Now:** Drina (Sarajevo, Yugoslav look), Marlboro, Camel, Morley, NIL. Partly closed: Drina is from the right region but the wrong state.
- **Candidates:** Ronhill, Filter 160, Croatia (all TDR Rovinj).
- **Unclear:** whether a Croatian brand is worth it for one terrain and one template.

### 6. Iraq (closed: Sumer, PR #489)

- **Affected:** 1 terrain: Sa'hatra (Iraq and Kuwait, 2003). Later Fallujah, once it has a terrain preset (see below).
- **Now:** Cleopatra, the Takistan brands, Marlboro, Camel.
- **Candidates:** Sumer (Iraqi state tobacco company).
- **Unclear:** whether a real Iraqi pack look can be found; the Takistan brands are fictional, so Cleopatra may be enough.

### 7. Kaska (closed)

- **Affected:** 1 terrain: Kaska.
- **Region:** a remake of Skira from *Operation Flashpoint: Dragon Rising* (2011): a Russian island in the Far East, modelled on Kiska in the Aleutians, with Russian village names ([workshop page](https://steamcommunity.com/sharedfiles/filedetails/?id=2846963826)).
- **Now:** the modern Russia pack group (Belomorkanal, Parliament, Kosmos, Apollo Soyuz, Marlboro), owner's decision. No new brand.
- **Later, if wanted:** Yava Zolotaya (BAT-Yava Moscow, 1997 on, gold hard pack) as a second modern Russian brand.

### 8. WW2 Polish resistance (closed: Egipskie Specjalne, PR #498)

- **Affected:** no shipped preset. Antistasi templates IFA AK, SEP AK, IFA Polish civilians (3). Spearhead has no Polish faction.
- **Now:** these families have no template preset, so they get the terrain preset of the map.
- **Candidates:** a brand of the Polish Tobacco Monopoly of the 1930s (Egipskie, Mewa, Płaskie); needs research. Popularne is a Cold War look.

### 9. China in the 1930s (closed: Golden Bat, PR #495, and Hatamen, PR #497)

- **Affected:** no shipped preset. Antistasi templates EAW IJA, NRA, PLA, Rebels, Civilians (5).
- **Now:** terrain preset of the map. Shanhai is the fictional 2035 CSAT brand.
- **Candidates:** Golden Bat (Japan, 1906 on) for the IJA; a 1930s Chinese brand (Hatamen, or the pre-war BAT brands sold in China).

### 10. Turkey (closed: Samsun, PR #494)

- **Affected:** no shipped preset. Antistasi template TMT (1).
- **Candidates:** Samsun, Maltepe, Tekel 2000 (all Tekel).

### 11. WW2 Commonwealth (closed: Player's Navy Cut, PR #491)

- **Affected:** no shipped preset (Spearhead has no British faction; its US Army and French Liberation Army already have Craven "A"). Antistasi templates IFA UK, IFA ALLIES, SPEX Commonwealth, SPEX CW NAC (4).
- **Candidates:** Player's Navy Cut, Woodbine.

### 12. Sahrani SLA (closed: Bagango, PR #493)

- **Affected:** no shipped preset (no CUP or PRACS faction presets). Antistasi templates CUP SLA, PRACS SLA (2), PRACS SLA Guards (2).
- **Now:** the Sahrani terrains give Ducados, the brand of the Spanish-flavoured south.
- **Closed:** a brand of its own, the invented state brand Bagango (#482). CUP SLA, PRACS SLA and PRACS SLA Guards get Bagango, Kosmos and Apollo Soyuz; the whole-island terrains Sahrani and United Sahrani list Bagango after Ducados.

### Covered elsewhere

- **Modern Germany** (CUP BW, BWA3, the Rosche terrain and West Germany after the Cold War): FDGO Ultras, PR #472.
- **Finland in WW2:** Työmies exists, no faction yet (see above).
- **Cold War China** (3CB PLM in Antistasi lore): owner's decision, Kosmos.

## Not brand gaps, but found on the way

### Terrains without a preset, though the brand exists

The `terrains` launch profile loads these as candidates, but `terrainPacks.hpp` has no entry. Their worldNames have to be read in game (`.\tools\autotest.ps1 terrains -Grep '[cigs][terrains]'`).

| Terrain | Region | Brands |
| --- | --- | --- |
| Gabreta (CSLA Iron Curtain CDLC) | Czechoslovak-Bavarian border, 1980s | Sparta, Ernte 23, Kosmos |
| Hellanmaa (+ Winter) | Finland | Klubi, John Silver |
| Bornholm | Denmark | Prince |
| New Esseker | Balkans | Drina |
| CLAfghan | Afghanistan | Takistan brands |
| Fallujah 1.2 | Iraq | Cleopatra (see gap 6) |

### Antistasi families without template presets

Only the vanilla, RHS and 3CB templates have presets. CUP, Aegis, WS, EF, GM, CSLA, CWR, VN, Unsung, IFA, SPE, SPEX, SEP, EAW, BWA3, AMF, TMT, CRO, SFP and PRACS fall to the terrain preset of the map. Most of them only need the packs of an existing faction preset; the era families (IFA, SPE, SPEX, SEP, VN, Unsung, GM, CWR, CSLA, EAW) matter most, as a modern terrain preset hands out the wrong era.
