// Lighter pools: the lighters and matches AI Cigs hands out when no preset defines cigs_lighters[] (see fn_addFireToUnit).
//
// - lighters[] lists { classname, weight } pairs. A plain classname counts as weight 1.
//   Classnames that aren't a loaded lighter (cigs_isLighter = 1) are dropped, so a pool can list optional items.
// - The refillable lighter (100 uses) is a player item: AI only get it now and then.
// - "sog" is used while S.O.G. Prairie Fire is loaded, "modern" otherwise.
//
// Other addons can change the weights or add their own items, no dependency needed:
// class cigs_ai_lighterPools {
//     class modern {
//         lighters[] = { { "cigs_lighter_disposable", 50 }, { "my_lighter", 10 } };
//     };
// };
class GVAR(lighterPools) {
    class modern {
        lighters[] = {
            { QPVAR(lighter_disposable), 45 },
            { QPVAR(lighter_cricket),    30 },
            { QPVAR(matches_standard),   14 },
            { QPVAR(matchbook),           9 },
            { QPVAR(matches_storm),       1 },
            { QPVAR(lighter_zippo),       1 }
        };
    };
    class sog {
        lighters[] = {
            { "vn_b_item_lighter_01",    35 },
            { QPVAR(matches_standard),   40 },
            { QPVAR(lighter_cricket),    25 }
        };
    };
};
