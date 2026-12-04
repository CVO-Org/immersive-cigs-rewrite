// Unit class presets for the 3CB BAF Woodland Cold War officer, crews and pilots (see docs/modders.md, "Unit class presets").
// The Army officer (UK3CB_BAF_Officer_Smock_DPMW) derives from the Royal Marines one, so it carries the cigars too.
// Crews and pilots get a lighter instead of their faction's lighters (cigs_lighters[]): the Royal Marines crewman covers
// the Army crewman and the helicopter crew, the RTR crew base the RTR crewman, the helicopter pilot base the Royal Navy,
// Army and RAF pilots. A parent is declared only once: later classes with the same parent use the _SAME_PARENT macros.

class CfgVehicles {
    // ------------------------------------------------------------------------ Special forces: their own packs (cigs_packs[]), see docs/modders.md
    class UK3CB_BAF_FAC_Smock_DPMW_RM;
    class UK3CB_BAF_FAC_Smock_DPMW_BPT: UK3CB_BAF_FAC_Smock_DPMW_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_Marksman_Smock_DPMW_RM;
    class UK3CB_BAF_Marksman_Smock_DPMW_BPT: UK3CB_BAF_Marksman_Smock_DPMW_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_Medic_Smock_DPMW_RM;
    class UK3CB_BAF_Medic_Smock_DPMW_BPT: UK3CB_BAF_Medic_Smock_DPMW_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_Pointman_Smock_DPMW_RM;
    class UK3CB_BAF_Pointman_Smock_DPMW_BPT: UK3CB_BAF_Pointman_Smock_DPMW_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };
    class UK3CB_BAF_SC_Smock_DPMW_RM;
    class UK3CB_BAF_SC_Smock_DPMW_BPT: UK3CB_BAF_SC_Smock_DPMW_RM {
        PVAR(packs)[] = { QEGVAR(lambert_butler,cigpack), QEGVAR(sobranie,cigpack) };
    };

    // ------------------------------------------------------------------------ Snipers, spotters and divers: non-smokers (cigs_noCigs), generated - see docs/modders.md
    class UK3CB_BAF_Soldier_DPMW_Sniper_RM_base;
    class UK3CB_BAF_Sniper_Smock_DPMW_RM_base: UK3CB_BAF_Soldier_DPMW_Sniper_RM_base {
        PVAR(noCigs) = 1;
    };

    OFFICER_CIGARS(UK3CB_BAF_Officer_Smock_DPMW_RM,UK3CB_BAF_Soldier_Smock_DPMW_RM_base);

    EOD_CIGARS_SAME_PARENT(UK3CB_BAF_Explosive_Smock_DPMW_RM,UK3CB_BAF_Soldier_Smock_DPMW_RM_base);
    CREW_LIGHTER_SAME_PARENT(UK3CB_BAF_Crewman_Smock_DPMW_RM,UK3CB_BAF_Soldier_Smock_DPMW_RM_base);
    CREW_LIGHTER(UK3CB_BAF_Crew_RTR_Smock_DPMW_base,UK3CB_BAF_Crew_RTR_base);
    CREW_LIGHTER(UK3CB_BAF_HeliPilot_Smock_DPMW_base,UK3CB_BAF_HeliPilot_RN_base);
};
