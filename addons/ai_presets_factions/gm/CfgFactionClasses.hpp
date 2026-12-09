// Faction presets for the Global Mobilization factions: which packs AI of a faction get (see docs/modders.md, "Faction presets").
//
// - Only the countries with units get an entry: West Germany, East Germany, Poland, Denmark and the Revolutionaries.
//   The other GM countries only exist for flags and markings.
// - The border guards and civilians (gm_fc_xx_bgs, gm_fc_xx_civ) inherit from their country and get its packs through config inheritance.
// - Era preset (Cold War, 1970s-80s): each country's own brand first, then older brands of the same bloc. No gag brands.
// - Cigars are kept for officers (unit class level), never per faction.
// - the Revolutionaries get matches (cigs_lighters[]); everyone else the lighter pool of the Cold War era (cigs_era).
//   Crews and pilots get a lighter at unit class level (CfgVehicles.hpp).

class CfgFactionClasses {

    // ------------------------------------------------------------------------ WEST
    class gm_fc_ge {        // West Germany (+ Borderguards, Civilians). The 1990s units lead with FDGO Ultras (CfgVehicles.hpp)
        PVAR(packs)[] = { QEGVAR(ernte_23,cigpack), QEGVAR(fdgo_flecktarn,cigpack), QEGVAR(marlboro,cigpack), QEGVAR(morley,cigpack) };
        PVAR(era) = "coldwar";
    };
    class gm_fc_dk {        // Denmark
        PVAR(packs)[] = { QEGVAR(prince,cigpack), QEGVAR(morley,cigpack), QEGVAR(marlboro,cigpack), QEGVAR(camel,cigpack) };
        PVAR(era) = "coldwar";
    };

    // ------------------------------------------------------------------------ EAST
    class gm_fc_gc {        // East Germany (+ Borderguards, Civilians)
        PVAR(packs)[] = { QEGVAR(f6,cigpack), QEGVAR(kosmos,cigpack), QEGVAR(apollo,cigpack) };
        PVAR(era) = "coldwar";
    };
    class gm_fc_pl {        // Poland
        PVAR(packs)[] = { QEGVAR(popularne,cigpack), QEGVAR(kosmos,cigpack), QEGVAR(apollo,cigpack) };
        PVAR(era) = "coldwar";
    };

    // ------------------------------------------------------------------------ GUER
    class gm_fc_xx {        // Revolutionaries - whatever the Eastern Bloc smuggled in
        PVAR(packs)[] = { QEGVAR(popularne,cigpack), QEGVAR(f6,cigpack), QEGVAR(kosmos,cigpack) };
        PVAR(era) = "coldwar";
        IRREGULAR_MATCHES;
    };
};
