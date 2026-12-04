// Unit class presets for the RHS: USAF officers, explosive specialists, crews and pilots (see docs/modders.md, "Unit class presets").
// Officers and explosive specialists get a cigar box on top of their faction's cigarettes (cigs_packsExtra[]); crews and
// pilots a lighter instead of their faction's lighters (cigs_lighters[]). Child classes inherit both:
// the OCP classes carry it for the UCP ones, the woodland USMC classes for the desert ones.
// The LAR crewman also covers the LAR combat crewmen and machinegunners, who ride in the LAV.
// Each class is declared with its real parent (rhsusf_c_troops), or the inheritance breaks. A parent is declared only once:
// later classes with the same parent use the _SAME_PARENT macros, and the SWCC crewman comes before its officer.

class CfgVehicles {
    // ------------------------------------------------------------------------ Special forces: their own packs (cigs_packs[]), see docs/modders.md
    class rhsusf_infantry_usmc_base;
    class rhsusf_infantry_usmc_recon_base: rhsusf_infantry_usmc_base {
        PVAR(packs)[] = { QEGVAR(camel,cigpack), QEGVAR(marlboro,cigpack) };
    };

    // ------------------------------------------------------------------------ Snipers, spotters and divers: non-smokers (cigs_noCigs), generated - see docs/modders.md
    class rhsusf_army_ocp_marksman;
    class rhsusf_army_ocp_sniper: rhsusf_army_ocp_marksman {
        PVAR(noCigs) = 1;
    };
    class rhsusf_infantry_socom_marsoc_base;
    class rhsusf_socom_marsoc_spotter: rhsusf_infantry_socom_marsoc_base {
        PVAR(noCigs) = 1;
    };
    class rhsusf_usmc_marpat_wd_marksman;
    class rhsusf_usmc_marpat_wd_sniper: rhsusf_usmc_marpat_wd_marksman {
        PVAR(noCigs) = 1;
    };
    class rhsusf_usmc_marpat_wd_spotter: rhsusf_usmc_marpat_wd_marksman {
        PVAR(noCigs) = 1;
    };
    class rhsusf_usmc_recon_marpat_wd_marksman;
    class rhsusf_usmc_recon_marpat_wd_sniper_M107: rhsusf_usmc_recon_marpat_wd_marksman {
        PVAR(noCigs) = 1;
    };

    OFFICER_CIGARS(rhsusf_army_ocp_officer,rhsusf_infantry_army_base);                  // US Army (OCP, UCP)
    OFFICER_CIGARS(rhsusf_usmc_marpat_wd_officer,rhsusf_usmc_marpat_wd_rifleman);       // USMC (woodland, desert)
    OFFICER_CIGARS_SAME_PARENT(rhsusf_usmc_recon_marpat_wd_officer,rhsusf_infantry_usmc_recon_base);// USMC recon (woodland, desert)

    CREW_LIGHTER_SAME_PARENT(rhsusf_socom_swcc_crewman,rhsusf_infantry_socom_marsoc_base);          // SOCOM SWCC boat crew
    OFFICER_CIGARS_SAME_PARENT(rhsusf_socom_swcc_officer,rhsusf_socom_swcc_crewman);    // SOCOM SWCC

    // Explosive specialists
    EOD_CIGARS(rhsusf_army_ocp_explosives,rhsusf_army_ocp_rifleman);                    // US Army (OCP, UCP)
    EOD_CIGARS_SAME_PARENT(rhsusf_usmc_marpat_wd_explosives,rhsusf_usmc_marpat_wd_rifleman); // USMC (woodland, desert)
    EOD_CIGARS_SAME_PARENT(rhsusf_socom_marsoc_cso_eod,rhsusf_infantry_socom_marsoc_base);   // MARSOC EOD

    // Crews and pilots
    CREW_LIGHTER_SAME_PARENT(rhsusf_army_ocp_crewman,rhsusf_infantry_army_base);        // US Army crews (OCP, UCP)
    CREW_LIGHTER_SAME_PARENT(rhsusf_usmc_marpat_wd_crewman,rhsusf_infantry_usmc_base);              // USMC crews (woodland, desert)
    CREW_LIGHTER_SAME_PARENT(rhsusf_usmc_lar_marpat_wd_crewman,rhsusf_infantry_usmc_base); // USMC LAR crews
    CREW_LIGHTER_SAME_PARENT(rhsusf_army_ocp_helipilot,rhsusf_infantry_army_base);      // US Army heli pilots and crews, AH-64 pilots
    CREW_LIGHTER_SAME_PARENT(rhsusf_usmc_marpat_wd_helipilot,rhsusf_infantry_usmc_base);// USMC heli pilots and crews
    CREW_LIGHTER(rhsusf_airforce_jetpilot,rhsusf_usmc_marpat_wd_rifleman_m4);           // USAF and USN pilots
};
