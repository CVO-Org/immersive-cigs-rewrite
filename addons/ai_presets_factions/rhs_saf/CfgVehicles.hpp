// Unit class presets for the RHS: SAF officers, explosive specialists and crews (see docs/modders.md, "Unit class presets").
// Officers and explosive specialists get a cigar box on top of their faction's cigarettes (cigs_packsExtra[]); crews a
// lighter instead of their faction's lighters (cigs_lighters[]). Child classes inherit both: the army classes carry it
// for their OPFOR (_o_) variants. The air force pilots get their lighter from rhs_pilot_base (AFRF presets).
// Each class is declared with its real parent (rhssaf_c_troops), or the inheritance breaks. A parent is declared only
// once: later classes with the same parent use the _SAME_PARENT macros.

class CfgVehicles {
    // ------------------------------------------------------------------------ Special forces: their own packs (cigs_packs[]), see docs/modders.md
    class rhssaf_soldier_m10_base;
    class rhssaf_soldier_army_para_digital_base: rhssaf_soldier_m10_base {
        PVAR(packs)[] = { QEGVAR(drina,cigpack), QEGVAR(parliament,cigpack) };
    };

    // ------------------------------------------------------------------------ Snipers, spotters and divers: non-smokers (cigs_noCigs), generated - see docs/modders.md
    class rhssaf_soldier_army_digital_base;
    class rhssaf_army_m10_digital_sniper_m76: rhssaf_soldier_army_digital_base {
        PVAR(noCigs) = 1;
    };
    class rhssaf_army_m10_digital_rifleman_m21;
    class rhssaf_army_m10_digital_spotter: rhssaf_army_m10_digital_rifleman_m21 {
        PVAR(noCigs) = 1;
    };
    class rhssaf_army_m10_para_sniper_m76: rhssaf_soldier_army_para_digital_base {
        PVAR(noCigs) = 1;
    };
    class rhssaf_army_m10_para_sniper_scarH: rhssaf_soldier_army_para_digital_base {
        PVAR(noCigs) = 1;
    };
    class rhssaf_army_m10_para_rifleman_m21;
    class rhssaf_army_m10_para_spotter: rhssaf_army_m10_para_rifleman_m21 {
        PVAR(noCigs) = 1;
    };
    class rhssaf_soldier_army_oakleaf_summer_base;
    class rhssaf_army_m93_oakleaf_summer_sniper_m76: rhssaf_soldier_army_oakleaf_summer_base {
        PVAR(noCigs) = 1;
    };
    class rhssaf_army_m93_oakleaf_summer_rifleman_m21;
    class rhssaf_army_m93_oakleaf_summer_spotter: rhssaf_army_m93_oakleaf_summer_rifleman_m21 {
        PVAR(noCigs) = 1;
    };
    class rhssaf_soldier_un_desert_base;
    class rhssaf_un_m10_digital_desert_sniper_m76: rhssaf_soldier_un_desert_base {
        PVAR(noCigs) = 1;
    };
    class rhssaf_un_m10_digital_desert_rifleman_m21;
    class rhssaf_un_m10_digital_desert_spotter: rhssaf_un_m10_digital_desert_rifleman_m21 {
        PVAR(noCigs) = 1;
    };
    class rhssaf_soldier_un_digital_base;
    class rhssaf_un_m10_digital_sniper_m76: rhssaf_soldier_un_digital_base {
        PVAR(noCigs) = 1;
    };
    class rhssaf_un_m10_digital_rifleman_m21;
    class rhssaf_un_m10_digital_spotter: rhssaf_un_m10_digital_rifleman_m21 {
        PVAR(noCigs) = 1;
    };

    OFFICER_CIGARS_SAME_PARENT(rhssaf_army_m10_digital_officer,rhssaf_soldier_army_digital_base);                // Army, M10 digital
    OFFICER_CIGARS_SAME_PARENT(rhssaf_army_m10_para_officer,rhssaf_soldier_army_para_digital_base);              // Army, M10 para
    OFFICER_CIGARS_SAME_PARENT(rhssaf_army_m93_oakleaf_summer_officer,rhssaf_soldier_army_oakleaf_summer_base);  // Army, M93 oakleaf
    OFFICER_CIGARS_SAME_PARENT(rhssaf_un_m10_digital_officer,rhssaf_soldier_un_digital_base);                    // UN, M10 digital
    OFFICER_CIGARS_SAME_PARENT(rhssaf_un_m10_digital_desert_officer,rhssaf_soldier_un_desert_base);              // UN, M10 desert

    // Explosive specialists
    EOD_CIGARS_SAME_PARENT(rhssaf_army_m10_digital_exp,rhssaf_soldier_army_digital_base);
    EOD_CIGARS_SAME_PARENT(rhssaf_army_m10_para_exp,rhssaf_soldier_army_para_digital_base);
    EOD_CIGARS_SAME_PARENT(rhssaf_army_m93_oakleaf_summer_exp,rhssaf_soldier_army_oakleaf_summer_base);
    EOD_CIGARS_SAME_PARENT(rhssaf_un_m10_digital_exp,rhssaf_soldier_un_digital_base);
    EOD_CIGARS_SAME_PARENT(rhssaf_un_m10_digital_desert_exp,rhssaf_soldier_un_desert_base);

    // Crews
    CREW_LIGHTER_SAME_PARENT(rhssaf_army_m10_digital_crew,rhssaf_soldier_army_digital_base);
    CREW_LIGHTER_SAME_PARENT(rhssaf_army_m10_digital_crew_armored,rhssaf_soldier_army_digital_base);
    CREW_LIGHTER_SAME_PARENT(rhssaf_army_m10_digital_crew_armored_nco,rhssaf_soldier_army_digital_base);
    CREW_LIGHTER_SAME_PARENT(rhssaf_army_m10_para_crew,rhssaf_soldier_army_para_digital_base);
    CREW_LIGHTER_SAME_PARENT(rhssaf_army_m93_oakleaf_summer_crew,rhssaf_soldier_army_oakleaf_summer_base);
    CREW_LIGHTER_SAME_PARENT(rhssaf_un_m10_digital_crew,rhssaf_soldier_un_digital_base);
    CREW_LIGHTER_SAME_PARENT(rhssaf_un_m10_digital_desert_crew,rhssaf_soldier_un_desert_base);
};
