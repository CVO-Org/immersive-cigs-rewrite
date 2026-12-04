// Unit class presets for the 3CB BAF officers, explosive specialists, crews and pilots (see docs/modders.md, "Unit class presets").
// Officers get a cigar box on top of their faction's cigarettes (cigs_packsExtra[]). Child classes inherit it:
// 3CB derives each Army officer from the Royal Marines officer of the same camo, and the MTP day patrol officer from the
// overnight one, so the Royal Marines officers carry it for all of them.
// Crews and pilots get a lighter instead of their faction's lighters (cigs_lighters[]), per camo:
// - the Royal Marines crewman, from which 3CB derives the Army crewman and the helicopter crew,
// - the RTR crew base class (the RTR tank crewman),
// - the helicopter pilot base class (the Royal Navy pilot, and the Army and RAF pilots derived from it).
// Each class is declared with its real parent (UK3CB_BAF_Units_<camo>), or the inheritance breaks. A parent is declared
// only once: later classes with the same parent use the _SAME_PARENT macros.

class CfgVehicles {
    // ------------------------------------------------------------------------ Special forces: their own packs (cigs_packs[]), see docs/modders.md
    class UK3CB_BAF_Explosive_MTP_BPT_RM_H;
    class UK3CB_BAF_Explosive_MTP_BPT_RM: UK3CB_BAF_Explosive_MTP_BPT_RM_H {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_FAC_Arctic_RM;
    class UK3CB_BAF_FAC_Arctic_BPT_RM: UK3CB_BAF_FAC_Arctic_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_FAC_DDPM_RM;
    class UK3CB_BAF_FAC_DDPM_BPT_RM: UK3CB_BAF_FAC_DDPM_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_FAC_DPMT_RM;
    class UK3CB_BAF_FAC_DPMT_BPT_RM: UK3CB_BAF_FAC_DPMT_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_FAC_DPMW_RM;
    class UK3CB_BAF_FAC_DPMW_BPT_RM: UK3CB_BAF_FAC_DPMW_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_FAC_MTP_BPT_RM_H;
    class UK3CB_BAF_FAC_MTP_BPT_RM: UK3CB_BAF_FAC_MTP_BPT_RM_H {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_FAC_Tropical_RM;
    class UK3CB_BAF_FAC_Tropical_BPT_RM: UK3CB_BAF_FAC_Tropical_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_Marksman_Arctic_RM;
    class UK3CB_BAF_Marksman_Arctic_BPT_RM: UK3CB_BAF_Marksman_Arctic_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_Marksman_DDPM_RM;
    class UK3CB_BAF_Marksman_DDPM_BPT_RM: UK3CB_BAF_Marksman_DDPM_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_Marksman_DPMT_RM;
    class UK3CB_BAF_Marksman_DPMT_BPT_RM: UK3CB_BAF_Marksman_DPMT_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_Marksman_DPMW_RM;
    class UK3CB_BAF_Marksman_DPMW_BPT_RM: UK3CB_BAF_Marksman_DPMW_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_Marksman_MTP_BPT_RM_H;
    class UK3CB_BAF_Marksman_MTP_BPT_RM: UK3CB_BAF_Marksman_MTP_BPT_RM_H {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_Marksman_Tropical_RM;
    class UK3CB_BAF_Marksman_Tropical_BPT_RM: UK3CB_BAF_Marksman_Tropical_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_Medic_Arctic_RM;
    class UK3CB_BAF_Medic_Arctic_BPT_RM: UK3CB_BAF_Medic_Arctic_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_Medic_DDPM_RM;
    class UK3CB_BAF_Medic_DDPM_BPT_RM: UK3CB_BAF_Medic_DDPM_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_Medic_DPMT_RM;
    class UK3CB_BAF_Medic_DPMT_BPT_RM: UK3CB_BAF_Medic_DPMT_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_Medic_DPMW_RM;
    class UK3CB_BAF_Medic_DPMW_BPT_RM: UK3CB_BAF_Medic_DPMW_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_Medic_MTP_BPT_RM_H;
    class UK3CB_BAF_Medic_MTP_BPT_RM: UK3CB_BAF_Medic_MTP_BPT_RM_H {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_Medic_Tropical_RM;
    class UK3CB_BAF_Medic_Tropical_BPT_RM: UK3CB_BAF_Medic_Tropical_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_Soldier_Arctic_RM_base;
    class UK3CB_BAF_MGLMG_Arctic_BPT_RM: UK3CB_BAF_Soldier_Arctic_RM_base {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_Soldier_DDPM_RM_base;
    class UK3CB_BAF_MGLMG_DDPM_BPT_RM: UK3CB_BAF_Soldier_DDPM_RM_base {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_Soldier_DPMT_RM_base;
    class UK3CB_BAF_MGLMG_DPMT_BPT_RM: UK3CB_BAF_Soldier_DPMT_RM_base {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_Soldier_DPMW_RM_base;
    class UK3CB_BAF_MGLMG_DPMW_BPT_RM: UK3CB_BAF_Soldier_DPMW_RM_base {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_MGLMG_MTP_BPT_RM_H;
    class UK3CB_BAF_MGLMG_MTP_BPT_RM: UK3CB_BAF_MGLMG_MTP_BPT_RM_H {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_Soldier_Tropical_RM_base;
    class UK3CB_BAF_MGLMG_Tropical_BPT_RM: UK3CB_BAF_Soldier_Tropical_RM_base {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_Pointman_Arctic_RM;
    class UK3CB_BAF_Pointman_Arctic_BPT_RM: UK3CB_BAF_Pointman_Arctic_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_Pointman_DDPM_RM;
    class UK3CB_BAF_Pointman_DDPM_BPT_RM: UK3CB_BAF_Pointman_DDPM_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_Pointman_DPMT_RM;
    class UK3CB_BAF_Pointman_DPMT_BPT_RM: UK3CB_BAF_Pointman_DPMT_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_Pointman_DPMW_RM;
    class UK3CB_BAF_Pointman_DPMW_BPT_RM: UK3CB_BAF_Pointman_DPMW_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_Pointman_MTP_BPT_RM_H;
    class UK3CB_BAF_Pointman_MTP_BPT_RM: UK3CB_BAF_Pointman_MTP_BPT_RM_H {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_Pointman_Tropical_RM;
    class UK3CB_BAF_Pointman_Tropical_BPT_RM: UK3CB_BAF_Pointman_Tropical_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_SC_Arctic_RM;
    class UK3CB_BAF_SC_Arctic_BPT_RM: UK3CB_BAF_SC_Arctic_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_SC_DDPM_RM;
    class UK3CB_BAF_SC_DDPM_BPT_RM: UK3CB_BAF_SC_DDPM_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_SC_DPMT_RM;
    class UK3CB_BAF_SC_DPMT_BPT_RM: UK3CB_BAF_SC_DPMT_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_SC_DPMW_RM;
    class UK3CB_BAF_SC_DPMW_BPT_RM: UK3CB_BAF_SC_DPMW_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_SC_MTP_BPT_RM_H;
    class UK3CB_BAF_SC_MTP_BPT_RM: UK3CB_BAF_SC_MTP_BPT_RM_H {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_SC_Tropical_RM;
    class UK3CB_BAF_SC_Tropical_BPT_RM: UK3CB_BAF_SC_Tropical_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };

    // ------------------------------------------------------------------------ Snipers, spotters and divers: non-smokers (cigs_noCigs), generated - see docs/modders.md
    class UK3CB_BAF_Soldier_Arctic_Sniper_RM_base;
    class UK3CB_BAF_Sniper_Arctic_RM_base: UK3CB_BAF_Soldier_Arctic_Sniper_RM_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_BAF_Soldier_DDPM_Sniper_RM_base;
    class UK3CB_BAF_Sniper_DDPM_RM_base: UK3CB_BAF_Soldier_DDPM_Sniper_RM_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_BAF_Soldier_DPMT_Sniper_RM_base;
    class UK3CB_BAF_Sniper_DPMT_RM_base: UK3CB_BAF_Soldier_DPMT_Sniper_RM_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_BAF_Soldier_DPMW_Sniper_RM_base;
    class UK3CB_BAF_Sniper_DPMW_RM_base: UK3CB_BAF_Soldier_DPMW_Sniper_RM_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_BAF_Soldier_MTP_Sniper_RM_base;
    class UK3CB_BAF_Sniper_MTP_RM_base: UK3CB_BAF_Soldier_MTP_Sniper_RM_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_BAF_Sniper_Tropical_RM_base: UK3CB_BAF_Soldier_DPMW_Sniper_RM_base {
        PVAR(noCigs) = 1;
    };

    OFFICER_CIGARS(UK3CB_BAF_Officer_MTP_RM_H,UK3CB_BAF_Soldier_MTP_RM_base_H);         // MTP
    OFFICER_CIGARS_SAME_PARENT(UK3CB_BAF_Officer_DDPM_RM,UK3CB_BAF_Soldier_DDPM_RM_base);           // Desert DPM
    OFFICER_CIGARS_SAME_PARENT(UK3CB_BAF_Officer_DPMT_RM,UK3CB_BAF_Soldier_DPMT_RM_base);           // Temperate DPM
    OFFICER_CIGARS_SAME_PARENT(UK3CB_BAF_Officer_DPMW_RM,UK3CB_BAF_Soldier_DPMW_RM_base);           // Woodland DPM
    OFFICER_CIGARS_SAME_PARENT(UK3CB_BAF_Officer_Tropical_RM,UK3CB_BAF_Soldier_Tropical_RM_base);   // Tropical
    OFFICER_CIGARS_SAME_PARENT(UK3CB_BAF_Officer_Arctic_RM,UK3CB_BAF_Soldier_Arctic_RM_base);       // Arctic

    // Explosive specialists (Royal Marines, and the Army, recce and BPT variants derived from them)
    EOD_CIGARS_SAME_PARENT(UK3CB_BAF_Explosive_MTP_RM_H,UK3CB_BAF_Soldier_MTP_RM_base_H);       // MTP
    EOD_CIGARS_SAME_PARENT(UK3CB_BAF_Explosive_DDPM_RM,UK3CB_BAF_Soldier_DDPM_RM_base);         // Desert DPM
    EOD_CIGARS_SAME_PARENT(UK3CB_BAF_Explosive_DPMT_RM,UK3CB_BAF_Soldier_DPMT_RM_base);         // Temperate DPM
    EOD_CIGARS_SAME_PARENT(UK3CB_BAF_Explosive_DPMW_RM,UK3CB_BAF_Soldier_DPMW_RM_base);         // Woodland DPM
    EOD_CIGARS_SAME_PARENT(UK3CB_BAF_Explosive_Tropical_RM,UK3CB_BAF_Soldier_Tropical_RM_base); // Tropical
    EOD_CIGARS_SAME_PARENT(UK3CB_BAF_Explosive_Arctic_RM,UK3CB_BAF_Soldier_Arctic_RM_base);     // Arctic

    // Crewmen (Royal Marines, Army) and helicopter crews
    CREW_LIGHTER(UK3CB_BAF_Crewman_MTP_RM,UK3CB_BAF_Soldier_MTP_RM_base);                       // MTP
    CREW_LIGHTER_SAME_PARENT(UK3CB_BAF_Crewman_DDPM_RM,UK3CB_BAF_Soldier_DDPM_RM_base);         // Desert DPM
    CREW_LIGHTER_SAME_PARENT(UK3CB_BAF_Crewman_DPMT_RM,UK3CB_BAF_Soldier_DPMT_RM_base);         // Temperate DPM
    CREW_LIGHTER_SAME_PARENT(UK3CB_BAF_Crewman_DPMW_RM,UK3CB_BAF_Soldier_DPMW_RM_base);         // Woodland DPM
    CREW_LIGHTER_SAME_PARENT(UK3CB_BAF_Crewman_Tropical_RM,UK3CB_BAF_Soldier_Tropical_RM_base); // Tropical
    CREW_LIGHTER_SAME_PARENT(UK3CB_BAF_Crewman_Arctic_RM,UK3CB_BAF_Soldier_Arctic_RM_base);     // Arctic

    // RTR tank crews
    CREW_LIGHTER(UK3CB_BAF_Crew_RTR_MTP_base,UK3CB_BAF_Crew_RTR_base);                          // MTP
    CREW_LIGHTER_SAME_PARENT(UK3CB_BAF_Crew_RTR_DDPM_base,UK3CB_BAF_Crew_RTR_base);             // Desert DPM
    CREW_LIGHTER_SAME_PARENT(UK3CB_BAF_Crew_RTR_DPMT_base,UK3CB_BAF_Crew_RTR_base);             // Temperate DPM
    CREW_LIGHTER_SAME_PARENT(UK3CB_BAF_Crew_RTR_DPMW_base,UK3CB_BAF_Crew_RTR_base);             // Woodland DPM
    CREW_LIGHTER_SAME_PARENT(UK3CB_BAF_Crew_RTR_Tropical_base,UK3CB_BAF_Crew_RTR_base);         // Tropical
    CREW_LIGHTER_SAME_PARENT(UK3CB_BAF_Crew_RTR_Arctic_base,UK3CB_BAF_Crew_RTR_base);           // Arctic

    // Helicopter pilots (Royal Navy, Army, RAF)
    CREW_LIGHTER(UK3CB_BAF_HeliPilot_MTP_base,UK3CB_BAF_HeliPilot_RN_base);                     // MTP
    CREW_LIGHTER_SAME_PARENT(UK3CB_BAF_HeliPilot_DDPM_base,UK3CB_BAF_HeliPilot_RN_base);        // Desert DPM
    CREW_LIGHTER_SAME_PARENT(UK3CB_BAF_HeliPilot_DPMT_base,UK3CB_BAF_HeliPilot_RN_base);        // Temperate DPM
    CREW_LIGHTER_SAME_PARENT(UK3CB_BAF_HeliPilot_DPMW_base,UK3CB_BAF_HeliPilot_RN_base);        // Woodland DPM
    CREW_LIGHTER_SAME_PARENT(UK3CB_BAF_HeliPilot_Tropical_base,UK3CB_BAF_HeliPilot_RN_base);    // Tropical
    CREW_LIGHTER_SAME_PARENT(UK3CB_BAF_HeliPilot_Arctic_base,UK3CB_BAF_HeliPilot_RN_base);      // Arctic
};
