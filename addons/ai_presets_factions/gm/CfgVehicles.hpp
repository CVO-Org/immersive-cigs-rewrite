// Unit class presets for the Global Mobilization explosive specialists, crews and pilots (see docs/modders.md, "Unit class presets").
// Explosive specialists, sappers and saboteurs get a cigar box on top of their faction's cigarettes (cigs_packsExtra[]);
// crews and pilots a lighter instead of their faction's lighters (cigs_lighters[]).
// Generated from an in-game class dump (the CDLC configs are encrypted): each class with its real parent, or the
// inheritance breaks. A parent is declared only once: later classes with the same parent use the _SAME_PARENT macros.

class CfgVehicles {
    // ------------------------------------------------------------------------ Special forces: their own packs (cigs_packs[]), see docs/modders.md
    class gm_ge_army_rifleman_80_wdl;
    class gm_ge_army_sf_base_80_wdl: gm_ge_army_rifleman_80_wdl {
        PVAR(packs)[] = { QEGVAR(ernte_23,cigpack), QEGVAR(prince,cigpack) };
    };
    class gm_ge_army_rifleman_parka_80_win_base;
    class gm_ge_army_sf_parka_80_win_base: gm_ge_army_rifleman_parka_80_win_base {
        PVAR(packs)[] = { QEGVAR(ernte_23,cigpack), QEGVAR(prince,cigpack) };
    };
    // West Germany, 1990s winter (G36A1): FDGO Flecktarn first, see the 1990s block at the end. Its parent is the 1980s parka.
    class gm_ge_army_rifleman_90_win_base: gm_ge_army_rifleman_parka_80_win_base {
        PVAR(packs)[] = { QEGVAR(fdgo_flecktarn,cigpack), QEGVAR(ernte_23,cigpack), QEGVAR(marlboro,cigpack) };
    };

    // Explosive specialists, sappers and saboteurs: cigars
    EOD_CIGARS(gm_dk_army_demolition_g3a4_84_m84,gm_dk_army_rifleman_84_m84_base);                  // gm_fc_dk - Demolition
    EOD_CIGARS(gm_dk_army_demolition_g3a4_84_win,gm_dk_army_rifleman_84_win_base);                  // gm_fc_dk - Demolition
    EOD_CIGARS(gm_dk_army_demolition_gvm95_90_m84,gm_dk_army_rifleman_90_m84_base);                 // gm_fc_dk - Demolition
    EOD_CIGARS(gm_dk_army_demolition_gvm95_90_win,gm_dk_army_rifleman_90_win_base);                 // gm_fc_dk - Demolition
    EOD_CIGARS(gm_dk_army_sf_demolition_mp5a3_84_m84,gm_dk_army_sf_base_84_m84);                    // gm_fc_dk - Demolition
    EOD_CIGARS(gm_dk_army_sf_demolition_mp5a3_84_win,gm_dk_army_sf_base_84_win);                    // gm_fc_dk - Demolition
    EOD_CIGARS(gm_dk_army_sf_demolition_mpm85_90_m84,gm_dk_army_sf_base_90_m84);                    // gm_fc_dk - Demolition
    EOD_CIGARS(gm_dk_army_sf_demolition_mpm85_90_win,gm_dk_army_sf_base_90_win);                    // gm_fc_dk - Demolition
    EOD_CIGARS(gm_gc_army_demolition_mpiaks74n_80_str,gm_gc_army_rifleman_80_str_base);             // gm_fc_gc - Demolition
    EOD_CIGARS(gm_gc_army_demolition_mpiaks74n_80_win,gm_gc_army_rifleman_80_win);                  // gm_fc_gc - Demolition
    EOD_CIGARS(gm_gc_army_demolition_mpiaks74n_90_str,gm_gc_army_rifleman_90_str_base);             // gm_fc_gc - Demolition
    EOD_CIGARS_SAME_PARENT(gm_gc_army_demolition_mpiaks74n_90_win,gm_gc_army_rifleman_90_str_base); // gm_fc_gc - Demolition
    EOD_CIGARS(gm_gc_army_sf_demolition_pm63_80_str,gm_gc_army_sf_base_80_str);                     // gm_fc_gc - Demolition
    EOD_CIGARS(gm_gc_army_sf_demolition_pm63_80_win,gm_gc_army_sf_base_80_win);                     // gm_fc_gc - Demolition
    EOD_CIGARS(gm_gc_army_sf_demolition_pm63_90_str,gm_gc_army_sf_base_90_str);                     // gm_fc_gc - Demolition
    EOD_CIGARS(gm_gc_army_sf_demolition_pm63_90_win,gm_gc_army_sf_base_90_win);                     // gm_fc_gc - Demolition
    EOD_CIGARS(gm_gc_bgs_sf_demolition_pm63_80_str,gm_gc_bgs_sf_base_80_str);                       // gm_fc_gc_bgs - Demolition
    EOD_CIGARS(gm_ge_army_demolition_g36a1_90_flk,gm_ge_army_rifleman_90_flk_base);                 // gm_fc_ge - Demolition
    EOD_CIGARS_SAME_PARENT(gm_ge_army_demolition_g36a1_90_win,gm_ge_army_rifleman_90_win_base);     // gm_fc_ge - Demolition
    EOD_CIGARS(gm_ge_army_demolition_g3a4_80_ols,gm_ge_army_rifleman_80_ols_base);                  // gm_fc_ge - Demolition
    EOD_CIGARS(gm_ge_army_demolition_g3a4_parka_80_ols,gm_ge_army_rifleman_parka_80_ols_base);      // gm_fc_ge - Demolition
    EOD_CIGARS_SAME_PARENT(gm_ge_army_demolition_g3a4_parka_80_win,gm_ge_army_rifleman_parka_80_win_base);      // gm_fc_ge - Demolition
    EOD_CIGARS_SAME_PARENT(gm_ge_army_sf_demolition_mp5a2_80_wdl,gm_ge_army_sf_base_80_wdl);                    // gm_fc_ge - Demolition
    EOD_CIGARS_SAME_PARENT(gm_ge_army_sf_demolition_mp5a2_parka_80_win,gm_ge_army_sf_parka_80_win_base);        // gm_fc_ge - Demolition
    EOD_CIGARS(gm_ge_bgs_sf_demolition_mp5a2_80_blk,gm_ge_bgs_special_80_blk_base);                 // gm_fc_ge_bgs - Demolition
    EOD_CIGARS(gm_ge_bgs_sf_demolition_sig551_90_blk,gm_ge_bgs_special_rolled_80_blk_base);         // gm_fc_ge_bgs - Demolition
    EOD_CIGARS(gm_pl_army_demolition_akm_80_autumn_moro,gm_pl_army_rifleman_80_autumn_moro_base);   // gm_fc_pl - Demolition
    EOD_CIGARS(gm_pl_army_demolition_akm_80_moro,gm_pl_army_rifleman_80_rolled_moro_base);          // gm_fc_pl - Demolition
    EOD_CIGARS(gm_pl_army_demolition_akm_80_win,gm_pl_army_rifleman_80_win_base);                   // gm_fc_pl - Demolition
    EOD_CIGARS(gm_pl_army_sf_demolition_pm63_80_moro,gm_pl_army_sf_base_80_rolled_moro);            // gm_fc_pl - Demolition
    EOD_CIGARS(gm_pl_army_sf_demolition_pm63_80_win,gm_pl_army_sf_base_80_win);                     // gm_fc_pl - Demolition
    EOD_CIGARS(gm_xx_army_demolition_mp2a1_80_blk,gm_xx_army_fighter_03_blk_base);                  // gm_fc_xx - Demolition

    // Crews and pilots: a lighter
    CREW_LIGHTER(gm_dk_army_crew_84_oli,gm_dk_army_rifleman_84_oli_base);                           // gm_fc_dk - Crew
    CREW_LIGHTER(gm_gc_airforce_pilot_80_base,gm_gc_army_man_base);                                 // gm_fc_gc - Pilot
    CREW_LIGHTER(gm_gc_army_crew_mpiaks74nk_80_blk,gm_gc_army_rifleman_80_blk);                     // gm_fc_gc - Crew
    CREW_LIGHTER(gm_ge_army_crew_base,gm_ge_army_man_base);                                         // gm_fc_ge - Crew
    CREW_LIGHTER_SAME_PARENT(gm_ge_army_pilot_base,gm_ge_army_man_base);                            // gm_fc_ge - Pilot
    CREW_LIGHTER(gm_ge_bgs_crew_80_grn,gm_ge_bgs_special_80_grn_base);                              // gm_fc_ge_bgs - Crew
    CREW_LIGHTER(gm_pl_army_crew_pm63_80_moro,gm_pl_army_rifleman_80_moro_base);                    // gm_fc_pl - Crew

    // ------------------------------------------------------------------------ West Germany, 1990s: FDGO Ultras first (cigs_packs[])
    // The 1990s Bundeswehr wears Flecktarn (G36A1 units), so FDGO Flecktarn leads; the Tropentarn units get the deployment
    // pack. Parents from an in-game dump: the Flecktarn, rolled-sleeve and T-shirt bases all inherit from rifleman_90_base,
    // the winter base sits under the 1980s parka. gm_ge_army_man_base is declared by CREW_LIGHTER above.
    class gm_ge_army_rifleman_90_base: gm_ge_army_man_base {
        PVAR(packs)[] = { QEGVAR(fdgo_flecktarn,cigpack), QEGVAR(ernte_23,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class gm_ge_army_rifleman_90_trp_base: gm_ge_army_rifleman_90_base {
        PVAR(packs)[] = { QEGVAR(fdgo_tropentarn,cigpack), QEGVAR(fdgo_flecktarn,cigpack), QEGVAR(ernte_23,cigpack) };
    };
    class gm_ge_army_soldier_rolled_90_base;
    class gm_ge_army_soldier_rolled_90_trp_base: gm_ge_army_soldier_rolled_90_base {
        PVAR(packs)[] = { QEGVAR(fdgo_tropentarn,cigpack), QEGVAR(fdgo_flecktarn,cigpack), QEGVAR(ernte_23,cigpack) };
    };
    class gm_ge_army_soldier_tshirt_90_base;
    class gm_ge_army_soldier_tshirt_90_trp_base: gm_ge_army_soldier_tshirt_90_base {
        PVAR(packs)[] = { QEGVAR(fdgo_tropentarn,cigpack), QEGVAR(fdgo_flecktarn,cigpack), QEGVAR(ernte_23,cigpack) };
    };
};
