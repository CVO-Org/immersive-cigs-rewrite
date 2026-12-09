// Faction presets for the CSLA Iron Curtain factions: which packs AI of a faction get (see docs/modders.md, "Faction presets").
// None of these faction classes has a parent class, so they are extended without one.
//
// - Era preset (1985): Sparta for the Czechoslovaks, Soviet brands behind it, US brands for the Americans. No gag brands.
// - AFMC (Armed Forces of the Midland Coalition): Western-aligned states north of Chernarus with mixed Western kit,
//   so the three Chernarus brands plus US brands.
// - FIA_CIV has no units, so it has no entry.
// - Cigars are kept for officers (unit class level), never per faction.
// - the FIA get matches (cigs_lighters[]); everyone else the lighter pool of the Cold War era (cigs_era).
//   Crews and pilots get a lighter at unit class level (CfgVehicles.hpp).

class CfgFactionClasses {

    // ------------------------------------------------------------------------ Czechoslovakia
    class CSLA {            // CSLA
        PVAR(packs)[] = { QEGVAR(sparta,cigpack), QEGVAR(kosmos,cigpack), QEGVAR(apollo,cigpack) };
        PVAR(era) = "coldwar";
    };
    class CSLA_DES {        // CSLA (Desert)
        PVAR(packs)[] = { QEGVAR(sparta,cigpack), QEGVAR(kosmos,cigpack), QEGVAR(apollo,cigpack) };
        PVAR(era) = "coldwar";
    };
    class CSLA_CIV {        // Civilians [ČSLA]
        PVAR(packs)[] = { QEGVAR(sparta,cigpack), QEGVAR(kosmos,cigpack), QEGVAR(apollo,cigpack) };
        PVAR(era) = "coldwar";
    };

    // ------------------------------------------------------------------------ Resistance
    class FIA {             // FIA [CSLA]
        PVAR(packs)[] = { QEGVAR(sparta,cigpack), QEGVAR(kosmos,cigpack), QEGVAR(marlboro,cigpack) };
        PVAR(era) = "coldwar";
        IRREGULAR_MATCHES;
    };
    class FIA_DES {         // FIA [CSLA] (Desert)
        PVAR(packs)[] = { QEGVAR(sparta,cigpack), QEGVAR(kosmos,cigpack), QEGVAR(marlboro,cigpack) };
        PVAR(era) = "coldwar";
        IRREGULAR_MATCHES;
    };

    // ------------------------------------------------------------------------ Midland Coalition
    class AFMC {            // Armed Forces of the Midland Coalition
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(zamok,cigpack), QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack), QEGVAR(camel,cigpack) };
        PVAR(era) = "coldwar";
    };

    // ------------------------------------------------------------------------ US
    class US85 {            // US '85
        PVAR(packs)[] = { QEGVAR(marlboro,cigpack), QEGVAR(morley,cigpack), QEGVAR(camel,cigpack) };
        PVAR(era) = "coldwar";
    };
    class US85_DES {        // US '85 (Desert)
        PVAR(packs)[] = { QEGVAR(marlboro,cigpack), QEGVAR(morley,cigpack), QEGVAR(camel,cigpack) };
        PVAR(era) = "coldwar";
    };
};
