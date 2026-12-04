// Unit class presets for the vanilla officers, explosive specialists, crews, pilots, snipers and divers (see docs/modders.md, "Unit class presets").
// Officers and explosive specialists get a cigar box on top of their faction's cigarettes (cigs_packsExtra[]);
// crews and pilots a lighter instead of the faction's lighters (cigs_lighters[]).
// Child classes inherit it: B_officer_F covers the Pacific (B_T_), Woodland (B_W_) and parade officers,
// O_officer_F the Pacific (O_T_) and parade ones, I_G_officer_F the FIA officers of all three sides (B_G_, O_G_).
// Each class is declared with its real parent, or the inheritance breaks.

class CfgVehicles {
    // ------------------------------------------------------------------------ Special forces: their own packs (cigs_packs[]), see docs/modders.md
    class B_Soldier_base_F;
    class B_Soldier_recon_base: B_Soldier_base_F {
        PVAR(packs)[] = { QEGVAR(camel,cigpack), QEGVAR(nil,cigpack) };
    };
    class O_Soldier_base_F;
    class O_Soldier_recon_base: O_Soldier_base_F {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };

    class B_officer_F: B_Soldier_base_F {               // NATO
        PVAR(packsExtra)[] = { QEGVAR(cigars,cigarbox_5) };
    };

    class O_officer_F: O_Soldier_base_F {               // CSAT
        PVAR(packsExtra)[] = { QEGVAR(cigars,cigarbox_5) };
    };

    class I_Soldier_base_F;
    class I_officer_F: I_Soldier_base_F {               // AAF
        PVAR(packsExtra)[] = { QEGVAR(cigars,cigarbox_5) };
    };

    class I_E_Soldier_base_F;
    class I_E_Officer_F: I_E_Soldier_base_F {           // LDF
        PVAR(packsExtra)[] = { QEGVAR(cigars,cigarbox_5) };
    };

    class I_G_Soldier_base_F;
    class I_G_officer_F: I_G_Soldier_base_F {           // FIA
        PVAR(packsExtra)[] = { QEGVAR(cigars,cigarbox_5) };
    };

    // ------------------------------------------------------------------------ Explosive specialists: cigars
    // Child classes inherit it: B_soldier_exp_F covers the Pacific and Woodland ones, O_soldier_exp_F the Pacific one,
    // I_G_Soldier_exp_F the FIA of all three sides. Divers and engineers stay out.
    EOD_CIGARS_SAME_PARENT(B_soldier_exp_F,B_Soldier_base_F);               // NATO
    EOD_CIGARS_SAME_PARENT(B_recon_exp_F,B_Soldier_recon_base);                         // NATO recon
    EOD_CIGARS(B_CTRG_Soldier_Exp_tna_F,B_CTRG_Soldier_F);                  // CTRG
    EOD_CIGARS_SAME_PARENT(O_soldier_exp_F,O_Soldier_base_F);               // CSAT
    EOD_CIGARS_SAME_PARENT(O_recon_exp_F,O_Soldier_recon_base);                         // CSAT recon
    EOD_CIGARS(O_soldierU_exp_F,O_Soldier_Urban_base);                      // CSAT urban
    EOD_CIGARS(O_V_Soldier_Exp_hex_F,O_V_Soldier_base_F);                   // Viper
    EOD_CIGARS(O_R_soldier_exp_F,O_R_Soldier_Base_F);                       // Spetsnaz
    EOD_CIGARS(O_R_recon_exp_F,O_R_Soldier_recon_base);                     // Spetsnaz recon
    EOD_CIGARS(I_Soldier_exp_F,I_Soldier_02_F);                             // AAF
    EOD_CIGARS_SAME_PARENT(I_E_Soldier_Exp_F,I_E_Soldier_base_F);           // LDF
    EOD_CIGARS_SAME_PARENT(I_G_Soldier_exp_F,I_G_Soldier_base_F);           // FIA (all sides)
    EOD_CIGARS(I_C_Soldier_Bandit_8_F,I_C_Soldier_base_F);                  // Syndikat bandit
    EOD_CIGARS_SAME_PARENT(I_C_Soldier_Para_8_F,I_C_Soldier_base_F);        // Syndikat paramilitary

    // ------------------------------------------------------------------------ Crews and pilots: a lighter
    // B_crew_F covers the Pacific and Woodland crews, B_Helipilot_F the heli crew and the carrier deck crew,
    // O_helipilot_F the CSAT jet pilots and heli crews, I_helipilot_F / I_pilot_F their AAF children.
    CREW_LIGHTER(B_crew_F,B_Soldier_03_f);                                  // NATO crew
    CREW_LIGHTER(B_Helipilot_F,B_Soldier_04_f);                             // NATO heli pilot and crew
    CREW_LIGHTER(B_Pilot_F,B_Soldier_05_f);                                 // NATO jet pilot
    CREW_LIGHTER_SAME_PARENT(O_crew_F,O_Soldier_base_F);                    // CSAT crew
    CREW_LIGHTER(O_helipilot_F,O_Soldier_02_F);                             // CSAT pilots and heli crew
    CREW_LIGHTER_SAME_PARENT(I_crew_F,I_Soldier_base_F);                    // AAF crew
    CREW_LIGHTER(I_helipilot_F,I_Soldier_03_F);                             // AAF heli pilot and crew
    CREW_LIGHTER(I_pilot_F,I_Soldier_04_F);                                 // AAF jet pilot
    CREW_LIGHTER_SAME_PARENT(I_E_Crew_F,I_E_Soldier_base_F);                // LDF crew
    CREW_LIGHTER_SAME_PARENT(I_E_Helipilot_F,I_E_Soldier_base_F);           // LDF heli pilot
    CREW_LIGHTER_SAME_PARENT(I_E_Helicrew_F,I_E_Soldier_base_F);            // LDF heli crew
    CREW_LIGHTER_SAME_PARENT(I_C_Helipilot_F,I_C_Soldier_base_F);           // Syndikat heli pilot
    CREW_LIGHTER_SAME_PARENT(I_C_Pilot_F,I_C_Soldier_base_F);               // Syndikat pilot

    // ------------------------------------------------------------------------ Snipers, spotters and divers: non-smokers
    // No packs and no lighter (cigs_noCigs): a sniper's smoke gives him away, a diver's cigarettes don't survive the dive.
    // The base classes cover every sniper, spotter, ghillie and diver of the side, Pacific and Woodland included.
    NO_CIGS_SAME_PARENT(B_Soldier_sniper_base_F,B_Soldier_base_F);       // NATO
    NO_CIGS_SAME_PARENT(B_Soldier_diver_base_F,B_Soldier_base_F);
    NO_CIGS_SAME_PARENT(O_Soldier_sniper_base_F,O_Soldier_base_F);       // CSAT
    NO_CIGS_SAME_PARENT(O_Soldier_diver_base_F,O_Soldier_base_F);
    NO_CIGS_SAME_PARENT(I_Soldier_sniper_base_F,I_Soldier_base_F);       // AAF
    NO_CIGS_SAME_PARENT(I_Soldier_diver_base_F,I_Soldier_base_F);
};
