// Unit class presets for the Spearhead 1944 explosive specialists, crews and pilots (see docs/modders.md, "Unit class presets").
// Explosive specialists, sappers and saboteurs get a cigar box on top of their faction's cigarettes (cigs_packsExtra[]);
// crews and pilots a lighter instead of their faction's lighters (cigs_lighters[]).
// Generated from an in-game class dump (the CDLC configs are encrypted): each class with its real parent, or the
// inheritance breaks. A parent is declared only once: later classes with the same parent use the _SAME_PARENT macros.

class CfgVehicles {
    // ------------------------------------------------------------------------ Snipers, spotters and divers: non-smokers (cigs_noCigs), generated - see docs/modders.md
    class SPE_FFI_Fighter_base;
    class SPE_FFI_Sniper: SPE_FFI_Fighter_base {
        PVAR(noCigs) = 1;
    };
    class SPE_FR_Rifleman;
    class SPE_FR_Sniper: SPE_FR_Rifleman {
        PVAR(noCigs) = 1;
    };
    class SPE_FSJ_Soldier;
    class SPE_FSJ_Sniper: SPE_FSJ_Soldier {
        PVAR(noCigs) = 1;
    };
    class SPE_FSJ_Sniper_FG42: SPE_FSJ_Soldier {
        PVAR(noCigs) = 1;
    };
    class SPE_GER_soldier_camo_base;
    class SPE_GER_scout_sniper: SPE_GER_soldier_camo_base {
        PVAR(noCigs) = 1;
    };
    class SPE_OST_Soldier_base;
    class SPE_OST_CSK_sniper: SPE_OST_Soldier_base {
        PVAR(noCigs) = 1;
    };
    class SPE_US_101AB_Base;
    class SPE_US_101AB_Sniper: SPE_US_101AB_Base {
        PVAR(noCigs) = 1;
    };
    class SPE_US_82AB_Base;
    class SPE_US_82AB_Sniper: SPE_US_82AB_Base {
        PVAR(noCigs) = 1;
    };
    class SPE_US_Soldier_base;
    class SPE_US_Sniper: SPE_US_Soldier_base {
        PVAR(noCigs) = 1;
    };
    class SPE_US_Soldier_base_late;
    class SPE_US_Sniper_late: SPE_US_Soldier_base_late {
        PVAR(noCigs) = 1;
    };

    // Explosive specialists, sappers and saboteurs: cigars
    EOD_CIGARS_SAME_PARENT(SPE_FFI_Saboteur,SPE_FFI_Fighter_base);                                              // SPE_FFI - Saboteur (Suppressed Sten)
    EOD_CIGARS_SAME_PARENT(SPE_FFI_Saboteur_M3A1,SPE_FFI_Fighter_base);                             // SPE_FFI - Saboteur (Suppressed M3A1)
    EOD_CIGARS_SAME_PARENT(SPE_FFI_Sapper,SPE_FFI_Fighter_base);                                    // SPE_FFI - Sapper
    EOD_CIGARS_SAME_PARENT(SPE_FFI_Sapper_Mle208,SPE_FFI_Fighter_base);                             // SPE_FFI - Sapper (12g Sawed-Off)
    EOD_CIGARS(SPE_sturmtrooper_sapper,SPE_sturmtrooper_rifleman);                                  // SPE_STURM - Sapper
    EOD_CIGARS(SPE_sturmtrooper_sapper_gefr,SPE_sturmtrooper_sniper);                               // SPE_STURM - Sapper (Corporal)
    EOD_CIGARS_SAME_PARENT(SPE_FSJ_sapper,SPE_FSJ_Soldier);                                                     // SPE_WEHRMACHT - Sapper
    EOD_CIGARS(SPE_GER_sapper,SPE_GER_Soldier_base);                                                // SPE_WEHRMACHT - Sapper
    EOD_CIGARS_SAME_PARENT(SPE_GER_sapper_gefr,SPE_GER_Soldier_base);                               // SPE_WEHRMACHT - Sapper (Corporal)
    EOD_CIGARS_SAME_PARENT(SPE_OST_sapper,SPE_OST_Soldier_base);                                                // SPE_WEHRMACHT - Sapper
    EOD_CIGARS_SAME_PARENT(SPE_OST_sapper_gefr,SPE_OST_Soldier_base);                               // SPE_WEHRMACHT - Sapper (Corporal)

    // Crews and pilots: a lighter
    CREW_LIGHTER(SPE_FR_Tank_Crew,SPE_FR_Soldier_base);                                             // SPE_FR_ARMY - Tanker (Private)
    CREW_LIGHTER_SAME_PARENT(SPE_ST_Driver,SPE_sturmtrooper_rifleman);                              // SPE_STURM - Driver
    CREW_LIGHTER_SAME_PARENT(SPE_ST_Driver_Lite,SPE_sturmtrooper_rifleman);                         // SPE_STURM - Driver (Light)
    CREW_LIGHTER_SAME_PARENT(SPE_ST_Halftrack_Driver,SPE_sturmtrooper_rifleman);                    // SPE_STURM - Half-Track Driver
    CREW_LIGHTER(SPE_ST_tank_crew,SPE_GER_tank_crew_base);                                          // SPE_STURM - Tank Crew
    CREW_LIGHTER(SPE_sturmtrooper_tank_crew,SPE_sturmtrooper_tank_crew_base);                       // SPE_STURM - Tank Crew Camo
    CREW_LIGHTER(SPE_US_Driver,SPE_US_Rifleman);                                                    // SPE_US_ARMY - Driver
    CREW_LIGHTER(SPE_US_Driver_late,SPE_US_Rifleman_late);                                          // SPE_US_ARMY - Driver
    CREW_LIGHTER_SAME_PARENT(SPE_US_Driver_Lite,SPE_US_Rifleman);                                   // SPE_US_ARMY - Driver (Light)
    CREW_LIGHTER_SAME_PARENT(SPE_US_Driver_lite_late,SPE_US_Rifleman_late);                         // SPE_US_ARMY - Driver (Light)
    CREW_LIGHTER_SAME_PARENT(SPE_US_Guncrew,SPE_US_Rifleman);                                       // SPE_US_ARMY - Gun Crew
    CREW_LIGHTER_SAME_PARENT(SPE_US_Pilot_Base,SPE_US_Soldier_base);                                            // SPE_US_ARMY - Pilot
    CREW_LIGHTER_SAME_PARENT(SPE_US_Tank_Crew,SPE_US_Soldier_base);                                 // SPE_US_ARMY - Tanker (Private)
    CREW_LIGHTER_SAME_PARENT(SPE_GER_Driver,SPE_GER_Soldier_base);                                  // SPE_WEHRMACHT - Driver
    CREW_LIGHTER_SAME_PARENT(SPE_GER_Driver_Lite,SPE_GER_Soldier_base);                             // SPE_WEHRMACHT - Driver (Light)
    CREW_LIGHTER_SAME_PARENT(SPE_GER_flak_gun_crew,SPE_GER_Soldier_base);                           // SPE_WEHRMACHT - Gun Crew
    CREW_LIGHTER_SAME_PARENT(SPE_GER_flak_gun_SquadLead,SPE_GER_Soldier_base);                      // SPE_WEHRMACHT - Gun Crew (Sergeant)
    CREW_LIGHTER(SPE_GER_gun_crew,SPE_GER_rifleman);                                                // SPE_WEHRMACHT - Gun Crew
    CREW_LIGHTER(SPE_GER_gun_SquadLead,SPE_GER_SquadLead);                                          // SPE_WEHRMACHT - Gun Crew (Sergeant)
    CREW_LIGHTER_SAME_PARENT(SPE_GER_pilot,SPE_GER_Soldier_base);                                   // SPE_WEHRMACHT - Pilot
    CREW_LIGHTER_SAME_PARENT(SPE_GER_scout_Halftrack_Driver,SPE_GER_soldier_camo_base);                         // SPE_WEHRMACHT - Half-Track Driver
    CREW_LIGHTER_SAME_PARENT(SPE_GER_tank_crew,SPE_GER_tank_crew_base);                             // SPE_WEHRMACHT - Tank Crew
};
