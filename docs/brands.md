# Brands

[Back to the documentation overview](README.md)

Every brand in the mod, with where it comes from, the era its pack look belongs to, and where it may be used. Check this page before you put a brand into a [faction or terrain preset](modders.md#faction-presets). For ready-made lists by region, faction and era, see [Pack groups](#pack-groups).

The pictures are the inventory icons (`data/UI/gear_*_ca.paa` of each brand), converted to PNG and scaled down.

## Rules for presets

- **Era first.** A preset only uses brands whose pack look fits its era. The WW2 looks (Craven "A", Eckstein, Egipskie Specjalne, Golden Bat, Hatamen, Juno, Lucky Strike, Player's Navy Cut, Troupes, Työmies) stay in the 1940s presets (Spearhead 1944, and the Antistasi IFA and SPEX templates); Golden Bat and Hatamen also in the 1930s ones (East Asia War). Post-war Western filler is Marlboro and Camel, sold worldwide and so the default filler wherever a region has no brand of its own; Morley, NIL and Matelot are timeless. Two exceptions by choice: the Chernarus brands (Gudok, Zamok, Sosna) are used for Chernarus factions of every era, and Kosmos and Apollo Soyuz also go to modern Russian factions.
- **Regional brand first.** A faction or terrain lists its own region's brand first, then brands of the same region and era, then international brands that fit the era.
- **Gag brands** (Crayons, Mtn Dew Baja Blast, Black Devil Pink, Death) only go to guerrillas, criminals and the NATO crayon joke (vanilla NATO, NATO (Desert), Expeditionary Forces). Never into terrain presets, as those reach everyone; the one exception is Baja Blast and Black Devil Pink on the science fiction terrains (OPTRE, Kuiper Engagements), where no real era applies.
- **Voron** is the brand of the author's unit. It only goes to Spetsnaz, the LDF and the Looters.
- **Cigars** are for officers, at unit class level. Never per faction or terrain.
- **Only real brands for real eras.** Historical settings use the real brand with its period pack look, not an invented stand-in.

## Cigarettes

| Pack | Name | Classname | Origin | Era | Notes and restrictions | Used in |
| :--: | ---- | --------- | ------ | --- | ---------------------- | ------- |
| ![](img/brands/alborz.png) | Alborz | `cigs_alborz_cigpack` | CSAT (Iran), named after the Alborz mountains | 2035 | Main CSAT brand | CSAT, CSAT (Pacific), CSAT recon, terrain Al Rayak, 3CB CSAT (special forces included), 3CB Middle East factions |
| ![](img/brands/almyra.png) | Almyra | `cigs_almyra_cigpack` | Altis | 2035 | Regional brand of Altis and Stratis | AAF, FIA, terrains Altis and Stratis, 3CB AAF, APD, FIA |
| ![](img/brands/american_spirit.png) | American Spirit | `cigs_american_spirit_cigpack` | USA, Santa Fe Natural Tobacco Company, Original Blue pack | 1982 onwards | Additive-free "natural" brand. Modern only, US pick next to Marlboro, Camel and Newport | – |
| ![](img/brands/american_spirit_black.png) | American Spirit Black | `cigs_american_spirit_black_cigpack` | USA, Santa Fe Natural Tobacco Company, black pack | 1982 onwards | Black variant of American Spirit. Modern only | – |
| ![](img/brands/apollo.png) | Apollo Soyuz | `cigs_apollo_cigpack` | Soviet Union, made for the 1975 Apollo–Soyuz mission | 1975 onwards | Not before 1975, so not in S.O.G. Prairie Fire. Also used for modern Russian factions | CSAT, CSAT (Pacific), Spetsnaz, East Germany, Poland, CSLA, terrains Weferlingen, Stožec, Chernarus, Utes, Namalsk, Kaska, the Ukrainian and Eastern European mod terrains, default EAST and CIV, RHS Russia (VDV recon included), 3CB CSAT, CW USSR Late |
| ![](img/brands/bagango.png) | Bagango | `cigs_bagango_cigpack` | Sahrani, the communist north (SLA), state tobacco trust in Bagango | 1970s–80s look | Filterless, cheap state brand. Regional brand of the SLA north; on the whole-island terrains after Ducados, never on the south-only ones | Terrains Sahrani and United Sahrani, Antistasi CUP SLA, PRACS SLA and SLA Guards |
| ![](img/brands/baja_blast.png) | Mtn Dew Baja Blast | `cigs_baja_blast_cigpack` | Gag brand, USA (the Mtn Dew Baja Blast drink, 2004) | any (pack text: since 2004) | Tinted smoke. Gag brand: guerrillas and criminals only, plus the science fiction terrains | Syndikat, Tura, science fiction terrains, default GUER and CIV, RHS TLA, 3CB TNM |
| ![](img/brands/belomorkanal.png) | Belomorkanal | `cigs_belomorkanal_cigpack` | Soviet Union / Russia, Uritsky factory, Leningrad | 1932 onwards | Papirosa on the papirosa models. The everyday smoke of Soviet and post-Soviet soldiers and workers, so it fits every era from WW2 on | RHS Russia, Eastern Militia, ChDKZ; 3CB Chernarus, Livonian separatists, Grozovia, Nogova, Kolgujev, Ardistan, CW USSR; the post-Soviet terrains (Chernarus, Utes, Namalsk, Kaska, the Ukrainian and Eastern European mod terrains) |
| ![](img/brands/black_devil.png) | Black Devil Pink | `cigs_black_devil_cigpack` | Netherlands, novelty pink cigarettes | modern | Gag brand: guerrillas and criminals only, plus the science fiction terrains | Syndikat, FIA, Looters, SFIA, Tura, science fiction terrains, default GUER and CIV, RHS TLA, 3CB FIA, TNM, ADG, ADM, PLM, WEI |
| ![](img/brands/bt.png) | BT | `cigs_bt_cigpack` | Bulgaria, Bulgartabac, the Export pack sold across the Eastern Bloc | 1970s–80s look, still sold | Filter. Regional brand of Bulgaria, and the Bulgarian export brand of the Eastern Bloc in the Cold War | Terrain Leskovets |
| ![](img/brands/camel.png) | Camel | `cigs_camel_cigpack` | USA | 1920s onwards | International Western filler, fits every era. Sold worldwide, so the default filler wherever a region has no brand, science fiction included | Many post-war Western factions and most terrains, US Army and French Liberation Army (SPE), RHS US, UN, Serbia, 3CB African factions, PLM, WEI, UN, ION, CW US |
| ![](img/brands/capstan.png) | Capstan | `cigs_capstan_cigpack` | Australia and New Zealand, W.D. &amp; H.O. Wills (Aust.) Ltd, Sydney; "Medium Cork" pack of 10 | Vietnam War (1960s pack) | Cork-tipped, without filter, 10 per pack. Regional brand of Australia and New Zealand | Australia and New Zealand (S.O.G.) |
| ![](img/brands/casa_sport.png) | Casa Sports | `cigs_casa_sport_cigpack` | Morocco | modern | Filterless. Regional brand of North Africa | SFIA, Tura, terrains Sefrou-Ramal, Kujari, Niakala and Green Valley, 3CB African factions |
| ![](img/brands/cleopatra.png) | Cleopatra | `cigs_cleopatra_cigpack` | Egypt, Eastern Company (Golden King pack) | 1961 onwards | Filter. Best-known cigarette of the Arab world and Africa. Second brand behind the regional one | SFIA, Tura, terrains Al Rayak, Sa'hatra, Green Valley, Sefrou-Ramal, Niakala and Isla Duala, 3CB Middle East and African Desert factions |
| ![](img/brands/craven.png) | Craven "A" | `cigs_craven_cigpack` | United Kingdom | WW2 | WW2 look: 1940s presets only | French Liberation Army, US Army (SPE), terrains Normandy and Mortain |
| ![](img/brands/drina.png) | Drina | `cigs_drina_cigpack` | Yugoslavia, Fabrika Duvana Sarajevo; later Bosnia and Serbia | 1970s–90s look | Regional brand of Serbia and the Yugoslav successor states. The Višegrad bridge over the Drina on the back | Terrain Drakovac, RHS Serbia (Army, Air Force, UN) |
| ![](img/brands/death.png) | Death | `cigs_death_cigpack` | United Kingdom, The Enlightened Tobacco Company's 1990s novelty brand, a black pack with a skull and crossbones | 1990s onwards | Black paper and filter. Gag brand: no preset of its own, arsenal and ZEN brand choice only; if ever added, guerrillas and criminals only | – |
| ![](img/brands/ducados.png) | Ducados | `cigs_ducados_cigpack` | Spain, Tabacalera | 1963 onwards | Filter. The dark "Negro" black-tobacco pack with the gold ducat. Regional brand of Spain and Sahrani | Terrains Sahrani, Southern Sahrani, United Sahrani, Porto, Rahmadi, Sehreno and Regero, 3CB WEI |
| ![](img/brands/eckstein.png) | Eckstein No. 5 | `cigs_eckstein_cigpack` | Germany | WW2 | WW2 look: 1940s presets only | Wehrmacht, Sturmtroopers, La Milice, 40s Civilians, terrains Normandy and Mortain |
| ![](img/brands/embassy.png) | Embassy | `cigs_embassy_cigpack` | United Kingdom, W.D. &amp; H.O. Wills (Bristol), the best-selling British cigarette of the 1960s–70s | 1970s–80s (Embassy Filter Virginia pack) | Filter. Cold War regional brand of the UK; modern British factions keep Lambert &amp; Butler | 3CB BAF Woodland Cold War |
| ![](img/brands/egipskie.png) | Egipskie Specjalne | `cigs_egipskie_cigpack` | Poland, Polski Monopol Tytoniowy, the 1930s tin (gazelle rider and pyramids) | 1930s, WW2 | Filterless. WW2 look: 1930s/40s presets only. The Polish brand of 1939-45 | Antistasi: IFA AK, SEP AK, IFA Polish civilians |
| ![](img/brands/ernte_23.png) | Ernte 23 | `cigs_ernte_23_cigpack` | West Germany | 1970s–80s | Regional brand of West Germany | West Germany (GM), terrains Weferlingen and Rosche |
| ![](img/brands/f6.png) | f6 | `cigs_f6_cigpack` | East Germany (GDR), VEB Kombinat Tabak Dresden | Cold War | Regional brand of East Germany | East Germany, Revolutionaries (GM), terrains Weferlingen and Stožec |
| ![](img/brands/fdgo_flecktarn.png) | FDGO Ultras (Flecktarn) | `cigs_fdgo_flecktarn_cigpack` | Fictional, after the Bundeswehr meme: FDGO is the *freiheitliche demokratische Grundordnung*, the core of the German Basic Law. Tactical symbol on a field stores label, Flecktarn | 1990 onwards (Flecktarn) | 20 per pack, for Art. 20 GG. Filter and pack camo in real Flecktarn, from public-domain photos (sources in the addon's license.md). Bundeswehr from 1990: second behind Ernte 23 for West Germany (GM) and the German terrains, first for the 1990s units | West Germany (GM; first for the 1990s units, at unit class level), terrains Weferlingen and Rosche |
| ![](img/brands/fdgo_tropentarn.png) | FDGO Ultras (Tropentarn) | `cigs_fdgo_tropentarn_cigpack` | Fictional, the deployment edition of FDGO Ultras, Tropentarn | 1993 onwards (Tropentarn) | 24 per pack, for Art. 24 GG, the basis of deployments abroad. Filter and pack camo in real Tropentarn, from public-domain photos (sources in the addon's license.md). Only for desert Bundeswehr units | West Germany (GM): the 1990s Tropentarn units, at unit class level |
| ![](img/brands/golden_bat.png) | Golden Bat | `cigs_golden_bat_cigpack` | Japan, Monopoly Bureau of the Ministry of Finance (today Japan Tobacco), the cheap everyday cigarette | 1906 onwards, 1930s pack (moss green, golden bats, 9 sen) | Filterless, 10 per pack. WW2 look: 1930s and 1940s presets only. Sold as Kinshi from 1940 to 1949; Golden Bat stands in for it | Antistasi EAW IJA |
| ![](img/brands/gudang_garam.png) | Gudang Garam International | `cigs_gudang_garam_cigpack` | Indonesia | 1958 onwards, modern pack look | Kretek with filter; the clove is not modelled. Regional brand of Southeast Asia | Terrains Pulau, Tembelan and Prei Khmaoch Luong |
| ![](img/brands/gudok.png) | Gudok | `cigs_gudok_cigpack` | Chernarus | 1980s look, used for every era | Filterless, cheap domestic. The Chernarus brands are used for Chernarus factions of any era | AFMC, terrains Chernarus, Chernarus 2020, Utes, Namalsk, Ivanivkova, Korsac, Lesser Swamp, Project Raid, Vereskovo, Yulakia, Lybor, Leskovets, RHS Eastern Militia, CDF, NAPA, ChDKZ, 3CB Chernarus factions |
| ![](img/brands/hatamen.png) | Hatamen | `cigs_hatamen_cigpack` | China, British-American Tobacco through British Cigarette Co. (Shanghai, Tianjin, Qingdao), named after Beijing's Hatamen gate; red 10-pack of the Republican era | 1919 onwards, 1930s pack | Filterless, 10 per pack. WW2 look: 1930s/40s presets only. For Chinese factions and civilians of the Second Sino-Japanese War | Antistasi EAW NRA, PLA, Rebels and Civilians |
| ![](img/brands/hwarang.png) | Hwarang | `cigs_hwarang_cigpack` | South Korea, army issue | Vietnam War | Filterless | Republic of Korea (S.O.G.) |
| ![](img/brands/jaffudi.png) | Jaffudi | `cigs_jaffudi_cigpack` | Takistan, royal brand | Kingdom era, 1960s–80s | Regional brand of Takistan and Central Asia. Also stands in for Afghanistan and the Middle East | Terrains Takistan, Zargabad, Takistan Mountains, Desert, Shapur, Proving Grounds, Lythium, Kunduz River, Kunduz, Anizay, Uzbin Valley, North Takistan, Al Rayak and Sa'hatra, 3CB TKA, TKC, TKP, KRG, MEC |
| ![](img/brands/john_silver.png) | John Silver | `cigs_john_silver_cigpack` | Sweden, Svenska Tobaks | 1947 onwards, modern pack look | Regional brand of Sweden and Norway. The health warning on the pack is replaced by a joke text | Terrains Ruha, Virolahti, Maksniemi, Stubbhult, Archie, Mehland and Tria |
| ![](img/brands/juno.png) | Juno | `cigs_juno_cigpack` | Germany | WW2 | Round, filterless. WW2 look: 1940s presets only | Wehrmacht, Sturmtroopers, La Milice, terrains Normandy and Mortain, Antistasi IFA AK, SEP AK, IFA Polish civilians |
| ![](img/brands/klubi.png) | Klubi | `cigs_klubi_cigpack` | Finland, Rettig | 1901 to the mid-2000s | Filter. Regional brand of Finland | Terrains Ruha, Virolahti and Maksniemi |
| ![](img/brands/kosmos.png) | Kosmos | `cigs_kosmos_cigpack` | Soviet Union | Cold War | The Eastern Bloc filler of the 1960s–80s. Also used for modern Russian factions | CSAT, Spetsnaz, GM East, CSLA, PAVN and other communist S.O.G. factions, terrains Weferlingen, Vietnam (S.O.G. and mod), Stožec, Kaska, default EAST and CIV, RHS Russia, Eastern Militia, ChDKZ, 3CB LSM, Chernarus communists, KDF, Takistan, CSAT, CW USSR |
| ![](img/brands/lambert_butler.png) | Lambert & Butler | `cigs_lambert_butler_cigpack` | United Kingdom, London (est. 1834), the cheap everyday British cigarette | modern (silver pack, 1990s onwards) | Regional brand of the UK and British-flavoured factions | CTRG, terrains Mull of Kintyre and Djalka, 3CB BAF, WEI |
| ![](img/brands/lipa.png) | Lipa | `cigs_lipa_cigpack` | Livonia | 2035 | Filterless. Regional brand of Livonia | NATO (Woodland), LDF, Looters, terrain Livonia, 3CB LDF, LFR, LNM, LSM |
| ![](img/brands/lipa_dzwonek.png) | Lipa Dzwonek | `cigs_lipa_dzwonek_cigpack` | Livonia | 2035 | Filterless, blue "Bluebells" edition of Lipa | LDF, terrain Livonia, 3CB LDF, LFR |
| ![](img/brands/lucky_strike.png) | Lucky Strike | `cigs_lucky_strike_cigpack` | USA | WW2 | WW2 look: 1940s presets only | French Interior Forces, French Liberation Army, US Army (SPE), terrains Normandy and Mortain |
| ![](img/brands/marlboro.png) | Marlboro | `cigs_marlboro_cigpack` | USA | 1960s onwards | International Western filler for post-war presets. Sold worldwide, so the default filler wherever a region has no brand, science fiction included | Most post-war Western factions and most terrains, RHS Russia, US, CDF, NAPA, HIDF, Serbia, most 3CB factions, 3CB BAF |
| ![](img/brands/matelot.png) | Matelot | `cigs_matelot_cigpack` | France / Tanoa, sailors' brand, made in Lijnhaven | timeless (in-world: since 1923) | Filterless. Regional brand of Tanoa and of French settings in any era, 1944 included | NATO (Pacific), Gendarmerie, Syndikat, MJTF, French Interior Forces, 40s Civilians, terrains Tanoa, Malden, Normandy and Mortain, RHS HIDF, TLA, 3CB MDF, TNM, TPD, WEI |
| ![](img/brands/morley.png) | Morley | `cigs_morley_cigpack` | Fictional, the mod's original pack; the film prop brand, seen in motion pictures since *Psycho* (1960) | timeless (pack text: since 1960) | Filler for any era. Was `murshun_cigs_cigpack` in the original mod | Most Western factions, most mod terrains, default WEST and CIV, RHS US, UN, HIDF, 3CB AAF, APD, FIA, MDF, TPD, NPD, UN, ION, CW US, BAF |
| ![](img/brands/newport.png) | Newport | `cigs_newport_cigpack` | USA, menthol | 1957 onwards, modern pack look | Menthol. US pop-culture pick for post-war presets | NATO, ION Services (WS), RHS US, default CIV, 3CB ION |
| ![](img/brands/nil.png) | NIL | `cigs_nil_cigpack` | Austria, k.k. Tabak-Regie / Austria Tabak, launched 1901 as an Orient cigarette | timeless (real brand: 1901 onwards) | Filler for any modern preset | Many vanilla factions, vanilla terrains, most mod terrains, default CIV, 3CB AAF, APD, FIA, TPD, LDF, LFR, LNM, WEI |
| ![](img/brands/parliament.png) | Parliament | `cigs_parliament_cigpack` | Russia (US brand by Philip Morris), the status cigarette of Russia and the CIS | modern | Recessed filter. Premium pick for modern Russian factions, officers included, and for Eastern special forces | Spetsnaz, CSAT recon, RHS Russia (VDV recon included), Serbian paratroopers (RHS), 3CB CSAT special forces, terrains Chernarus 2020, Ivanivkova, Korsac, Lesser Swamp, Project Raid, Vereskovo, Yulakia, Lybor and Kaska, 3CB LSM, KDF |
| ![](img/brands/parisienne.png) | Parisienne | `cigs_parisienne_cigpack` | Switzerland (Burrus, Boncourt; now BAT), the Swiss national brand | 1947 onwards (filtered; the brand dates from 1887) | "Jaune" pack. The bottom panel carries a joke instead of a health warning. Regional brand of Switzerland | Terrains Napf and NapfWinter |
| ![](img/brands/pielroja.png) | Pielroja | `cigs_pielroja_cigpack` | Colombia | 1924 to 2019 | Filterless. Regional brand of Colombia, stands in for South America | Terrains Colombia, Lingor, Dingor and Regero |
| ![](img/brands/navy_cut.png) | Player's Navy Cut | `cigs_navy_cut_cigpack` | United Kingdom, John Player &amp; Sons, Nottingham (Imperial Tobacco), the bearded "Hero" sailor in a lifebuoy | WW2 (1940s Medium pack) | Filterless. WW2 look: 1940s presets only. The British and Commonwealth brand of WW2, Craven "A" second. No faction or terrain preset (no supported mod or CDLC has a British WW2 faction); Antistasi templates IFA UK, IFA ALLIES, SPEX Commonwealth and SPEX CW NAC | – |
| ![](img/brands/popularne.png) | Popularne | `cigs_popularne_cigpack` | Poland | Cold War | Filterless | Poland, Revolutionaries (GM), terrains Livonia and Stožec, 3CB LNM |
| ![](img/brands/prima.png) | Prima | `cigs_prima_cigpack` | Soviet Union, made at many factories (Moscow Yava, Sverdlovsk, Kyiv and others), still made in Russia and Ukraine. 1980s pack, GOST 3935-81 | Cold War, 1980s look, used for every era from the 1950s on | Filterless, 20 per pack. The cheap everyday "soldier's cigarette". Goes after the Chernarus brands, never in place of Kosmos or Belomorkanal | Terrains Ivanivkova, Korsac, Lesser Swamp, Project Raid, Vereskovo, Yulakia and Lybor, 3CB CW USSR |
| ![](img/brands/prince.png) | Prince | `cigs_prince_cigpack` | Denmark | 1957 onwards | Danish, so also for Nordic peacekeepers and the Nordic terrains | Denmark (GM), UNA (WS), terrains Stubbhult, Archie, Mehland and Tria, RHS UN, Serbian UN, 3CB UN |
| ![](img/brands/prism.png) | Prism | `cigs_prism_cigpack` | Pride brand: a white pack, a prism splits a beam into the six-stripe rainbow (the six-stripe flag dates from 1979) | modern (pack text: since 1979) | Filter. Arsenal brand: no faction or terrain preset | – |
| ![](img/brands/pryluky.png) | Pryluky Osoblyvi (Прилуки Особливі) | `cigs_pryluky_cigpack` | Ukraine, Pryluky tobacco factory (BAT Ukraine), the national brand | 2000s–2010s pack look | Filter. Regional brand of modern Ukraine, after the Chernarus brands on the Ukrainian terrains | Terrains Ivanivkova, Korsac, Lesser Swamp, Project Raid, Vereskovo |
| ![](img/brands/ruby_queen.png) | Ruby Queen | `cigs_ruby_queen_cigpack` | South Vietnam, Cholon (Saigon) | Vietnam War | Filterless. Stands in for the whole theatre, communist side included | ARVN, Laos, Cambodia, Vietnamese civilians, PAVN, VC, Pathet Lao, Khmer Rouge, terrains Vietnam (S.O.G. and mod) |
| ![](img/brands/samsun.png) | Samsun | `cigs_samsun_cigpack` | Turkey, Tekel state monopoly (now BAT), named after the Black Sea tobacco port | 1960s onwards (leaf emblem; white-and-red soft pack of the 1970s–90s) | Filter. The everyday Turkish cigarette. Regional brand of Turkey | Antistasi TMT Turkish Army |
| – | Savage Wild Tiger | `cigs_savage_cigpack` | S.O.G. Prairie Fire's own cigarettes, made by Savage Studio | Vietnam War | Only exists with S.O.G. Prairie Fire loaded. Its pack picture comes from the CDLC | All S.O.G. factions, terrains Vietnam (S.O.G. and mod) |
| ![](img/brands/shanhai.png) | Shanhai | `cigs_shanhai_cigpack` | CSAT (China) | 2035 | Regional brand of the Pacific CSAT | CSAT (Pacific), terrain Tanoa, 3CB CSAT Pacific |
| ![](img/brands/sharig.png) | Sharig | `cigs_sharig_cigpack` | Takistan, Sharig Plateau | 1970s oil boom | Regional brand of Takistan and Central Asia. Also stands in for Afghanistan and the Middle East | Terrains Takistan, Zargabad, Takistan Mountains, Desert, Shapur, Proving Grounds, Lythium, Kunduz River, Kunduz, Anizay, Uzbin Valley, North Takistan, Al Rayak and Sa'hatra, 3CB Takistan, Afghan, Ardistan, Karzeghistan and Middle East factions |
| ![](img/brands/sobranie.png) | Sobranie Black Russian | `cigs_sobranie_cigpack` | United Kingdom, Sobranie of London, luxury | post-war onwards | Black paper, gold foil filter. Luxury pick for special forces only: no terrain preset, no regular faction | CTRG, Viper, 3CB BAF recce (BPT, REC; Woodland Cold War included) |
| ![](img/brands/sosna.png) | Sosna | `cigs_sosna_cigpack` | Chernarus (Green Mountain) | 1980s look, used for every era | Menthol. The Chernarus brands are used for Chernarus factions of any era | AFMC, terrains Chernarus, Chernarus 2020, Utes, Namalsk, Ivanivkova, Korsac, Lesser Swamp, Project Raid, Vereskovo, Yulakia, Lybor, Leskovets, RHS CDF, NAPA, 3CB Chernarus factions |
| ![](img/brands/sparta.png) | Sparta | `cigs_sparta_cigpack` | Czechoslovakia, Kutná Hora | 1964 onwards | Regional brand of Czechoslovakia | CSLA, FIA (CSLA), terrains Stožec, Bystrica, Bukovina and Šumava, 3CB NFA, NPD |
| ![](img/brands/sportsman.png) | Sportsman | `cigs_sportsman_cigpack` | Kenya, East Africa | 1950s onwards | Regional brand of sub-Saharan Africa, cork-tipped. Kneeling-rifleman emblem, red, white and navy pack | Terrains Kujari, Niakala and Isla Duala, 3CB African factions, CSAT Africa |
| ![](img/brands/sumer.png) | Sumer | `cigs_sumer_cigpack` | Iraq, Iraqi Tobacco State Enterprise (Baghdad), the state monopoly's best-selling cigarette | 1980s to 2003 (navy King Size box of the 1990s and 2003) | Filter. The gold Lyre of Ur on a navy pack. Regional brand of Iraq | Terrain Sa'hatra |
| ![](img/brands/troupes.png) | Troupes | `cigs_troupes_cigpack` | France, army issue | WW2 | Filterless. WW2 look: 1940s presets only | La Milice, French Interior Forces, French Liberation Army, 40s Civilians, terrains Normandy and Mortain |
| ![](img/brands/tyomies.png) | Työmies | `cigs_tyomies_cigpack` | Finland, Tupakkatehdas Fennia (Helsinki), wartime issue sold through the army | WW2 (1942 pack) | Filterless, 25 per pack. WW2 look: 1940s presets only. For Finnish factions of the Winter and Continuation Wars | – |
| ![](img/brands/virginia_slims.png) | Virginia Slims | `cigs_virginia_slims_cigpack` | USA, Philip Morris (Landor's 1968 pack, Benson &amp; Hedges line of 1968–78) | 1968 onwards | Slim 100 mm cigarette on the slim models. Pop-culture pick: no preset, arsenal and ZEN brand choice only | – |
| ![](img/brands/voron.png) | Voron | `cigs_voron_cigpack` | The author's unit: from the murder of ravens, since the fall of the Union (alt-history, 1980s) | 2035 | 24 per pack. Only Spetsnaz, LDF and Looters | Spetsnaz, LDF, Looters, 3CB LDF |
| ![](img/brands/zamok.png) | Zamok | `cigs_zamok_cigpack` | Chernarus | 1980s look, used for every era | Premium domestic filter. The Chernarus brands are used for Chernarus factions of any era | AFMC, terrains Chernarus, Chernarus 2020, Utes, Namalsk, Ivanivkova, Korsac, Lesser Swamp, Project Raid, Vereskovo, Yulakia, Lybor, Leskovets, RHS Eastern Militia, CDF, 3CB Chernarus factions, GAF |
| ![](img/brands/zargabad.png) | Zargabad | `cigs_zargabad_cigpack` | Takistan, everyday bazaar brand | Kingdom era, 1960s–80s | Regional brand of Takistan and Central Asia. Also stands in for Afghanistan and the Middle East | Terrains Takistan, Zargabad, Takistan Mountains, Desert, Shapur, Proving Grounds, Lythium, Kunduz River, Kunduz, Anizay, Uzbin Valley, North Takistan, Al Rayak and Sa'hatra, 3CB Takistan, Afghan, Ardistan and Middle East factions |

## Planned brands

Brands with an open issue that faction presets already list. Their classnames are fixed on the issue; until a brand is in the mod, presets drop its pack.

None at the moment.

## Cigars

| Pack | Name | Classname | Origin | Era | Notes and restrictions | Used in |
| :--: | ---- | --------- | ------ | --- | ---------------------- | ------- |
| ![](img/brands/cigars.png) | Vulcano | `cigs_cigars_cigarbox_5` | Altis | timeless (in-world: since 1891) | 5 per box. Officers and explosive specialists only, at unit class level | Officers and explosive specialists: vanilla, RHS, 3CB Factions, 3CB BAF (Woodland Cold War included), Global Mobilization, S.O.G. Prairie Fire, CSLA Iron Curtain, Spearhead 1944, Expeditionary Forces |
| ![](img/brands/papa_schultz.png) | Papa Schultz | `cigs_papa_schultz_cigarbox_5` | Halo, the Sergeant's second favourite, made with love, Halo wars | sci-fi | 5 per box. Officers only, at unit class level | – |

## Other smokables

| Pack | Name | Classname | Origin | Era | Notes and restrictions | Used in |
| :--: | ---- | --------- | ------ | --- | ---------------------- | ------- |
| ![](img/brands/crayons.png) | Crayons | `cigs_crayons_crayonpack` | Gag brand, a Marine's C-Ration, enjoyed by grunts worldwide (boxed wax crayons since 1903) | any (pack text: since 1903) | Suckable, no smoke. Only for the NATO crayon joke | NATO, NATO (Pacific), NATO (Woodland), NATO (Desert), MJTF (Desert and Woodland), default WEST and CIV |
| ![](img/brands/pops.png) | Lollipop | `cigs_pops_poppack` | Worldwide (the stick lollipop, 1908) | any (pack text: since 1908) | Suckable, no smoke. For aid workers and civilians | IDAP, default CIV |

## Pack groups

Ready-made pack lists by region, faction and era, following the rules above: the regional brand first, then brands of the same region and era, then international filler. Copy one into `cigs_aiCigs_api` (see [Scripting API](api.md#ai-cigs-packs-per-side)) or a [compat preset](modders.md#compat-presets), tick the same packs in the *Configure AI Cigs* module, or use it as the start of a new preset.

```sqf
// initServer.sqf - a mission on Takistan with US troops against the Takistani army
cigs_aiCigs_api = createHashMapFromArray [
    ["WEST", ["cigs_marlboro_cigpack", "cigs_camel_cigpack", "cigs_newport_cigpack", "cigs_morley_cigpack"]],
    ["EAST", ["cigs_jaffudi_cigpack", "cigs_zargabad_cigpack", "cigs_sharig_cigpack", "cigs_marlboro_cigpack"]],
    ["CIV",  ["cigs_zargabad_cigpack", "cigs_jaffudi_cigpack", "cigs_sharig_cigpack"]]
];
```

- Unlike the presets, the API does not drop packs that aren't loaded. Every brand in the groups is part of this mod, except Savage, which only exists with S.O.G. Prairie Fire: leave it out when that CDLC isn't loaded.
- AI pick 1 to 3 packs from a list, so a short list keeps a faction recognisable and a long one makes it varied.
- Cigars are not in any group: give them to officers at unit class level (`cigs_packsExtra[]`). Sobranie Black Russian only goes to special forces (see [Modders: unit class presets](modders.md#unit-class-presets)). Prism and Death are arsenal-only brands. None of the three is in a group.

### Europe

```sqf
// Altis, Stratis - Mediterranean, 2035
["cigs_almyra_cigpack", "cigs_morley_cigpack", "cigs_marlboro_cigpack", "cigs_camel_cigpack", "cigs_nil_cigpack"]

// Livonia - Eastern Europe, 2035
["cigs_lipa_cigpack", "cigs_lipa_dzwonek_cigpack", "cigs_popularne_cigpack", "cigs_marlboro_cigpack", "cigs_camel_cigpack", "cigs_nil_cigpack"]

// Chernarus and the post-Soviet terrains - any era (Apollo Soyuz from 1975)
["cigs_gudok_cigpack", "cigs_zamok_cigpack", "cigs_sosna_cigpack", "cigs_belomorkanal_cigpack", "cigs_apollo_cigpack", "cigs_marlboro_cigpack", "cigs_camel_cigpack"]

// Russia - modern
["cigs_belomorkanal_cigpack", "cigs_parliament_cigpack", "cigs_kosmos_cigpack", "cigs_apollo_cigpack", "cigs_marlboro_cigpack"]

// Czechoslovakia, Czech Republic
["cigs_sparta_cigpack", "cigs_marlboro_cigpack", "cigs_camel_cigpack", "cigs_morley_cigpack", "cigs_nil_cigpack"]

// Yugoslavia, Serbia, the Balkans
["cigs_drina_cigpack", "cigs_marlboro_cigpack", "cigs_camel_cigpack", "cigs_morley_cigpack"]

// Bulgaria - Cold War and after (Apollo Soyuz from 1975)
["cigs_bt_cigpack", "cigs_apollo_cigpack", "cigs_kosmos_cigpack", "cigs_marlboro_cigpack", "cigs_camel_cigpack"]

// Germany - West Germany in the Cold War
["cigs_ernte_23_cigpack", "cigs_fdgo_flecktarn_cigpack", "cigs_marlboro_cigpack", "cigs_camel_cigpack", "cigs_morley_cigpack"]

// Germany - the Bundeswehr from 1990 (Flecktarn) and modern Germany
["cigs_fdgo_flecktarn_cigpack", "cigs_ernte_23_cigpack", "cigs_marlboro_cigpack", "cigs_camel_cigpack", "cigs_nil_cigpack"]

// Germany - the Bundeswehr on deployments abroad (Tropentarn)
["cigs_fdgo_tropentarn_cigpack", "cigs_fdgo_flecktarn_cigpack", "cigs_ernte_23_cigpack", "cigs_marlboro_cigpack"]

// Austria, Switzerland - the Alps
["cigs_parisienne_cigpack", "cigs_nil_cigpack", "cigs_marlboro_cigpack", "cigs_camel_cigpack", "cigs_morley_cigpack"]

// France, Malden - any era
["cigs_matelot_cigpack", "cigs_morley_cigpack", "cigs_marlboro_cigpack", "cigs_camel_cigpack", "cigs_nil_cigpack"]

// Spain, Sahrani
["cigs_ducados_cigpack", "cigs_morley_cigpack", "cigs_marlboro_cigpack", "cigs_camel_cigpack", "cigs_nil_cigpack"]

// Sahrani north, the SLA - 1970s-80s look
["cigs_bagango_cigpack", "cigs_kosmos_cigpack", "cigs_apollo_cigpack"]

// United Kingdom
["cigs_lambert_butler_cigpack", "cigs_marlboro_cigpack", "cigs_morley_cigpack", "cigs_nil_cigpack"]

// Western Europe, mixed
["cigs_matelot_cigpack", "cigs_ducados_cigpack", "cigs_lambert_butler_cigpack", "cigs_ernte_23_cigpack", "cigs_marlboro_cigpack", "cigs_camel_cigpack", "cigs_nil_cigpack"]

// Finland
["cigs_klubi_cigpack", "cigs_john_silver_cigpack", "cigs_marlboro_cigpack", "cigs_camel_cigpack", "cigs_morley_cigpack"]

// Sweden, Norway, Denmark
["cigs_john_silver_cigpack", "cigs_prince_cigpack", "cigs_marlboro_cigpack", "cigs_camel_cigpack", "cigs_morley_cigpack"]
```

### Middle East, Africa, Asia, Americas

```sqf
// Turkey - any era from the 1960s
["cigs_samsun_cigpack", "cigs_marlboro_cigpack", "cigs_camel_cigpack"]

// Takistan, Afghanistan, Central Asia
["cigs_jaffudi_cigpack", "cigs_zargabad_cigpack", "cigs_sharig_cigpack", "cigs_marlboro_cigpack", "cigs_camel_cigpack"]

// Middle East, Arab world
["cigs_cleopatra_cigpack", "cigs_alborz_cigpack", "cigs_zargabad_cigpack", "cigs_jaffudi_cigpack", "cigs_marlboro_cigpack", "cigs_camel_cigpack"]

// Iraq - 1980s to 2003
["cigs_sumer_cigpack", "cigs_cleopatra_cigpack", "cigs_zargabad_cigpack", "cigs_marlboro_cigpack", "cigs_camel_cigpack"]

// North Africa, Western Sahara (Argana)
["cigs_casa_sport_cigpack", "cigs_cleopatra_cigpack", "cigs_camel_cigpack", "cigs_marlboro_cigpack", "cigs_morley_cigpack"]

// Sub-Saharan Africa, the Sahel
["cigs_sportsman_cigpack", "cigs_casa_sport_cigpack", "cigs_cleopatra_cigpack", "cigs_marlboro_cigpack", "cigs_camel_cigpack"]

// Tanoa, the South Pacific
["cigs_matelot_cigpack", "cigs_shanhai_cigpack", "cigs_morley_cigpack", "cigs_marlboro_cigpack", "cigs_camel_cigpack", "cigs_nil_cigpack"]

// Southeast Asia - modern
["cigs_gudang_garam_cigpack", "cigs_marlboro_cigpack", "cigs_camel_cigpack", "cigs_morley_cigpack", "cigs_nil_cigpack"]

// South America
["cigs_pielroja_cigpack", "cigs_marlboro_cigpack", "cigs_camel_cigpack", "cigs_morley_cigpack", "cigs_nil_cigpack"]

// USA - post-war and modern
["cigs_marlboro_cigpack", "cigs_camel_cigpack", "cigs_newport_cigpack", "cigs_morley_cigpack"]
```

### Factions

```sqf
// NATO, 2035 - with the crayon joke
["cigs_morley_cigpack", "cigs_marlboro_cigpack", "cigs_newport_cigpack", "cigs_camel_cigpack", "cigs_crayons_crayonpack"]

// CSAT, 2035
["cigs_alborz_cigpack", "cigs_apollo_cigpack", "cigs_kosmos_cigpack"]

// CSAT (Pacific), Viper
["cigs_shanhai_cigpack", "cigs_alborz_cigpack", "cigs_apollo_cigpack"]

// Spetsnaz
["cigs_kosmos_cigpack", "cigs_apollo_cigpack", "cigs_parliament_cigpack", "cigs_voron_cigpack"]

// UN peacekeepers
["cigs_camel_cigpack", "cigs_morley_cigpack", "cigs_prince_cigpack"]

// Private military contractors (ION and the like)
["cigs_camel_cigpack", "cigs_morley_cigpack", "cigs_marlboro_cigpack", "cigs_newport_cigpack"]

// Guerrillas, criminals - the gag brands; add the region's brand in front
["cigs_black_devil_cigpack", "cigs_baja_blast_cigpack"]

// Aid workers
["cigs_pops_poppack", "cigs_morley_cigpack", "cigs_nil_cigpack"]
```

### Eras

```sqf
// 1944 - Germany
["cigs_eckstein_cigpack", "cigs_juno_cigpack"]

// 1944 - France, resistance and civilians
["cigs_troupes_cigpack", "cigs_matelot_cigpack", "cigs_lucky_strike_cigpack"]

// 1939-44 - Poland, Home Army and civilians
["cigs_egipskie_cigpack", "cigs_juno_cigpack"]

// 1939-44 - Finland
["cigs_tyomies_cigpack"]

// 1939-45 - Britain and the Commonwealth
["cigs_navy_cut_cigpack", "cigs_craven_cigpack"]
// 1930s-40s - Japan, Imperial Japanese Army
["cigs_golden_bat_cigpack"]

// 1944 - US Army and the Allies
["cigs_lucky_strike_cigpack", "cigs_camel_cigpack", "cigs_craven_cigpack", "cigs_morley_cigpack"]

// Cold War - Eastern Bloc (Apollo Soyuz from 1975)
["cigs_kosmos_cigpack", "cigs_apollo_cigpack", "cigs_f6_cigpack", "cigs_popularne_cigpack", "cigs_sparta_cigpack", "cigs_bt_cigpack"]

// Cold War - Soviet Army
["cigs_kosmos_cigpack", "cigs_apollo_cigpack", "cigs_prima_cigpack"]

// Cold War - East Germany
["cigs_f6_cigpack", "cigs_kosmos_cigpack", "cigs_apollo_cigpack"]

// Cold War - Poland
["cigs_popularne_cigpack", "cigs_kosmos_cigpack", "cigs_apollo_cigpack"]

// Cold War - United Kingdom
["cigs_embassy_cigpack", "cigs_marlboro_cigpack", "cigs_morley_cigpack"]

// Cold War - West (US, West Germany)
["cigs_marlboro_cigpack", "cigs_camel_cigpack", "cigs_ernte_23_cigpack", "cigs_morley_cigpack"]

// Vietnam War - US and allies (Savage needs S.O.G. Prairie Fire)
["cigs_marlboro_cigpack", "cigs_camel_cigpack", "cigs_savage_cigpack", "cigs_morley_cigpack"]

// Vietnam War - South Vietnam, Laos, Cambodia, the communist side
["cigs_ruby_queen_cigpack", "cigs_kosmos_cigpack", "cigs_savage_cigpack"]

// Vietnam War - Australia and New Zealand
["cigs_capstan_cigpack", "cigs_savage_cigpack", "cigs_camel_cigpack"]

// Vietnam War - South Korea
["cigs_hwarang_cigpack", "cigs_marlboro_cigpack", "cigs_savage_cigpack"]

// Science fiction - no real era, so the gag brands are fine
["cigs_morley_cigpack", "cigs_nil_cigpack", "cigs_marlboro_cigpack", "cigs_camel_cigpack", "cigs_baja_blast_cigpack", "cigs_black_devil_cigpack"]
```
