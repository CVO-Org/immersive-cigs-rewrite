// Lighter pools: the lighters and matches AI Cigs hands out when no preset defines cigs_lighters[] (see fn_addFireToUnit).
//
// - One class per era. The unit's era picks the pool (see fn_getLighterEra): the cigs_aiCigs_era API, the CBA setting
//   "AI lighter era", cigs_era of the unit class / faction / compat preset, era of the terrain (cigs_terrainPacks),
//   else "vietnam" while S.O.G. Prairie Fire is loaded and "modern" otherwise.
// - lighters[] lists { classname, weight } pairs. A plain classname counts as weight 1.
//   Classnames that aren't a loaded lighter (cigs_isLighter = 1) are dropped, so a pool can list optional items.
// - The refillable lighter (100 uses) is a player item: AI only get it now and then.
// - An era without a pool class here is ignored, the next level of fn_getLighterEra decides.
//
// Other addons can change the weights, add their own items or add an era of their own, no dependency needed:
// class cigs_ai_lighterPools {
//     class modern {
//         lighters[] = { { "cigs_lighter_disposable", 50 }, { "my_lighter", 10 } };
//     };
//     class scifi {                                // cigs_era = "scifi";
//         lighters[] = { { "my_plasma_lighter", 1 } };
//     };
// };
class GVAR(lighterPools) {
    // 1939-45: matches only. Storm matches now and then
    class ww2 {
        lighters[] = {
            { QPVAR(matches_standard),      80 },
            { QPVAR(matchbook),             15 },
            { QPVAR(matches_storm),          5 }
        };
    };
    // 1950s-80s: matches and the Cricket. The refillable lighter now and then
    class coldwar {
        lighters[] = {
            { QPVAR(matches_standard),      45 },
            { QPVAR(lighter_cricket),       35 },
            { QPVAR(matchbook),             15 },
            { QPVAR(matches_storm),          4 },
            { QPVAR(lighter_zippo),          1 }
        };
    };
    // Vietnam War: S.O.G. Prairie Fire's own lighter (dropped without S.O.G.), matches and the Cricket
    class vietnam {
        lighters[] = {
            { "vn_b_item_lighter_01",       35 },
            { QPVAR(matches_standard),      40 },
            { QPVAR(lighter_cricket),       25 }
        };
    };
    // 1990s onwards
    class modern {
        lighters[] = {
            { QPVAR(lighter_disposable),    45 },
            { QPVAR(lighter_cricket),       30 },
            { QPVAR(matches_standard),      14 },
            { QPVAR(matchbook),              9 },
            { QPVAR(matches_storm),          1 },
            { QPVAR(lighter_zippo),          1 }
        };
    };
};
