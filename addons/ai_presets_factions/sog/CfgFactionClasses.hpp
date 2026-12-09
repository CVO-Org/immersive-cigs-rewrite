// Faction presets for the S.O.G. Prairie Fire factions: which packs AI of a faction get (see docs/modders.md, "Faction presets").
// None of these faction classes has a parent class, so they are extended without one.
//
// - Era preset (Vietnam War): Savage, Marlboro, Camel, Morley and Kosmos, plus the regional brands of the era,
//   Ruby Queen (South Vietnam), Hwarang (South Korea) and Capstan (Australia and New Zealand). No gag brands, no modern regional brands, no Apollo Soyuz (1975).
// - Ruby Queen is the local cigarette of the whole theatre, so it also stands in for Laos, Cambodia and the communist side.
// - Cigars are kept for officers (unit class level), never per faction.
// - cigs_lighters[] is left out everywhere, so the lighter pool of the Vietnam era (cigs_era) is used: S.O.G.'s own lighter, matches, Crickets.

class CfgFactionClasses {

    // ------------------------------------------------------------------------ US
    class B_MACV {          // MACV
        PVAR(packs)[] = { QEGVAR(marlboro,cigpack), QEGVAR(camel,cigpack), QEGVAR(savage,cigpack), QEGVAR(morley,cigpack) };
        PVAR(era) = "vietnam";
    };
    class B_CIA {           // US CIA
        PVAR(packs)[] = { QEGVAR(marlboro,cigpack), QEGVAR(camel,cigpack), QEGVAR(savage,cigpack), QEGVAR(morley,cigpack) };
        PVAR(era) = "vietnam";
    };
    class B_MEDT {          // US MEDT
        PVAR(packs)[] = { QEGVAR(marlboro,cigpack), QEGVAR(camel,cigpack), QEGVAR(savage,cigpack), QEGVAR(morley,cigpack) };
        PVAR(era) = "vietnam";
    };

    // ------------------------------------------------------------------------ Allies
    class B_AUS {           // Australia
        PVAR(packs)[] = { QEGVAR(capstan,cigpack), QEGVAR(savage,cigpack), QEGVAR(camel,cigpack) };
        PVAR(era) = "vietnam";
    };
    class B_NZ {            // New Zealand
        PVAR(packs)[] = { QEGVAR(capstan,cigpack), QEGVAR(savage,cigpack), QEGVAR(camel,cigpack) };
        PVAR(era) = "vietnam";
    };
    class B_ROK {           // Republic Of Korea
        PVAR(packs)[] = { QEGVAR(hwarang,cigpack), QEGVAR(marlboro,cigpack), QEGVAR(savage,cigpack) };
        PVAR(era) = "vietnam";
    };

    // ------------------------------------------------------------------------ South Vietnam, Laos, Cambodia
    class I_ARVN {          // ARVN
        PVAR(packs)[] = { QEGVAR(ruby_queen,cigpack), QEGVAR(marlboro,cigpack), QEGVAR(savage,cigpack) };
        PVAR(era) = "vietnam";
    };
    class I_LAO {           // Royal Lao Army
        PVAR(packs)[] = { QEGVAR(ruby_queen,cigpack), QEGVAR(savage,cigpack), QEGVAR(morley,cigpack) };
        PVAR(era) = "vietnam";
    };
    class I_CAM {           // FANK
        PVAR(packs)[] = { QEGVAR(ruby_queen,cigpack), QEGVAR(savage,cigpack), QEGVAR(morley,cigpack) };
        PVAR(era) = "vietnam";
    };
    class C_VIET {          // Vietnamese
        PVAR(packs)[] = { QEGVAR(ruby_queen,cigpack), QEGVAR(savage,cigpack), QEGVAR(morley,cigpack) };
        PVAR(era) = "vietnam";
    };

    // ------------------------------------------------------------------------ Communist forces
    class O_PAVN {          // PAVN
        PVAR(packs)[] = { QEGVAR(ruby_queen,cigpack), QEGVAR(kosmos,cigpack), QEGVAR(savage,cigpack) };
        PVAR(era) = "vietnam";
    };
    class O_VC {            // Viet Cong
        PVAR(packs)[] = { QEGVAR(ruby_queen,cigpack), QEGVAR(kosmos,cigpack), QEGVAR(savage,cigpack) };
        PVAR(era) = "vietnam";
    };
    class O_PL {            // Pathet Lao
        PVAR(packs)[] = { QEGVAR(ruby_queen,cigpack), QEGVAR(kosmos,cigpack), QEGVAR(savage,cigpack) };
        PVAR(era) = "vietnam";
    };
    class O_CAM {           // Khmer Rouge
        PVAR(packs)[] = { QEGVAR(ruby_queen,cigpack), QEGVAR(kosmos,cigpack), QEGVAR(savage,cigpack) };
        PVAR(era) = "vietnam";
    };
};
