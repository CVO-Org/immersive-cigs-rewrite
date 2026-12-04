// Unit class presets for the Expeditionary Forces explosive specialists, crews and pilots (see docs/modders.md, "Unit class presets").
// Explosive specialists, sappers and saboteurs get a cigar box on top of their faction's cigarettes (cigs_packsExtra[]);
// crews and pilots a lighter instead of their faction's lighters (cigs_lighters[]).
// The flight deck crew inherits the lighter from B_Helipilot_F (vanilla presets).
// Generated from an in-game class dump (the CDLC configs are encrypted): each class with its real parent, or the
// inheritance breaks. A parent is declared only once: later classes with the same parent use the _SAME_PARENT macros.

class CfgVehicles {
    // ------------------------------------------------------------------------ Snipers, spotters and divers: non-smokers (cigs_noCigs), generated - see docs/modders.md
    class EF_B_Marine_Des_Base_1;
    class EF_B_Marine_Diver_Des_Base: EF_B_Marine_Des_Base_1 {
        PVAR(noCigs) = 1;
    };

    // Explosive specialists, sappers and saboteurs: cigars
    EOD_CIGARS_SAME_PARENT(EF_B_Marine_Exp_Des,EF_B_Marine_Des_Base_1);                                         // EF_B_MJTF_Des - Explosive Specialist
    EOD_CIGARS(EF_B_Marine_Recon_Exp_Des,EF_B_Marine_Recon_Des_base);                               // EF_B_MJTF_Des - Recon Demo Specialist
    EOD_CIGARS(EF_B_Marine_Exp_Wdl,EF_B_Marine_Wdl_Base_1);                                         // EF_B_MJTF_Wdl - Explosive Specialist
    EOD_CIGARS(EF_B_Marine_Recon_Exp_Wdl,EF_B_Marine_Recon_Wdl_base);                               // EF_B_MJTF_Wdl - Recon Demo Specialist

    // Crews and pilots: a lighter
    CREW_LIGHTER(EF_B_Marine_BoatCrew_Des,EF_B_Marine_Des_Base_3);                                  // EF_B_MJTF_Des - Boat Crewman
    CREW_LIGHTER_SAME_PARENT(EF_B_Marine_Crew_Des,EF_B_Marine_Des_Base_3);                          // EF_B_MJTF_Des - Crewman
    CREW_LIGHTER(EF_B_Marine_BoatCrew_Wdl,EF_B_Marine_Wdl_Base_3);                                  // EF_B_MJTF_Wdl - Boat Crewman
    CREW_LIGHTER_SAME_PARENT(EF_B_Marine_Crew_Wdl,EF_B_Marine_Wdl_Base_3);                          // EF_B_MJTF_Wdl - Crewman
    CREW_LIGHTER(EF_O_crewU_F,O_Soldier_Urban_base);                                                // OPF_F - Crewman
};
