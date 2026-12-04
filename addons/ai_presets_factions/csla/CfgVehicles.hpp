// Unit class presets for the CSLA Iron Curtain explosive specialists, crews and pilots (see docs/modders.md, "Unit class presets").
// Explosive specialists, sappers and saboteurs get a cigar box on top of their faction's cigarettes (cigs_packsExtra[]);
// crews and pilots a lighter instead of their faction's lighters (cigs_lighters[]).
// CSLA's sappers are engineers in the game ("Engineer") and stay out, as everywhere else.
// Generated from an in-game class dump (the CDLC configs are encrypted): each class with its real parent, or the
// inheritance breaks. A parent is declared only once: later classes with the same parent use the _SAME_PARENT macros.

class CfgVehicles {
    // ------------------------------------------------------------------------ Special forces: their own packs (cigs_packs[]), see docs/modders.md
    class CSLA_ptBase;
    class CSLA_ptBaseB: CSLA_ptBase {
        PVAR(packs)[] = { QEGVAR(sparta,cigpack), QEGVAR(kosmos,cigpack) };
    };

    // ------------------------------------------------------------------------ Special forces: their own packs (cigs_packs[]), see docs/modders.md
    class US85_sfBaseH;
    class US85_sfAR: US85_sfBaseH {
        PVAR(packs)[] = { QEGVAR(camel,cigpack) };
    };
    class US85_sfBase;
    class US85_sfBaseDES: US85_sfBase {
        PVAR(packs)[] = { QEGVAR(camel,cigpack) };
    };
    class US85_sfGL: US85_sfBaseH {
        PVAR(packs)[] = { QEGVAR(camel,cigpack) };
    };
    class US85_sfLAW: US85_sfBaseH {
        PVAR(packs)[] = { QEGVAR(camel,cigpack) };
    };
    class US85_sfLTD: US85_sfBaseH {
        PVAR(packs)[] = { QEGVAR(camel,cigpack) };
    };
    class US85_sfMdc: US85_sfBaseH {
        PVAR(packs)[] = { QEGVAR(camel,cigpack) };
    };
    class US85_sfMG: US85_sfBaseH {
        PVAR(packs)[] = { QEGVAR(camel,cigpack) };
    };
    class US85_sfRTO: US85_sfBaseH {
        PVAR(packs)[] = { QEGVAR(camel,cigpack) };
    };

    // ------------------------------------------------------------------------ Snipers, spotters and divers: non-smokers (cigs_noCigs), generated - see docs/modders.md
    class AFMC_infEnl;
    class AFMC_infM21: AFMC_infEnl {
        PVAR(noCigs) = 1;
    };
    class AFMC_ptEnl;
    class AFMC_ptM21: AFMC_ptEnl {
        PVAR(noCigs) = 1;
    };
    class AFMC_sfBaseH;
    class AFMC_sfM21: AFMC_sfBaseH {
        PVAR(noCigs) = 1;
    };
    class AFMC_sfBaseS;
    class AFMC_sfM21G: AFMC_sfBaseS {
        PVAR(noCigs) = 1;
    };
    class AFMC_sfSptG: AFMC_sfBaseS {
        PVAR(noCigs) = 1;
    };
    class CSLA_lrrBaseB;
    class CSLA_lrrSnp: CSLA_lrrBaseB {
        PVAR(noCigs) = 1;
    };
    class CSLA_lrrBaseBDes;
    class CSLA_lrrSnpDes: CSLA_lrrBaseBDes {
        PVAR(noCigs) = 1;
    };
    class CSLA_lrrBase;
    class CSLA_lrrSnpG: CSLA_lrrBase {
        PVAR(noCigs) = 1;
    };
    class CSLA_lrrSptDes: CSLA_lrrBaseBDes {
        PVAR(noCigs) = 1;
    };
    class CSLA_lrrSptG: CSLA_lrrBase {
        PVAR(noCigs) = 1;
    };
    class CSLA_mrEnl;
    class CSLA_mrOP63: CSLA_mrEnl {
        PVAR(noCigs) = 1;
    };
    class CSLA_mrEnlDes;
    class CSLA_mrOP63Des: CSLA_mrEnlDes {
        PVAR(noCigs) = 1;
    };
    class CSLA_ptOP63: CSLA_ptBaseB {
        PVAR(noCigs) = 1;
    };
    class FIA_enlCdBase;
    class FIA_cdOP54: FIA_enlCdBase {
        PVAR(noCigs) = 1;
    };
    class FIA_cdOP63: FIA_enlCdBase {
        PVAR(noCigs) = 1;
    };
    class FIA_enlCldsBase;
    class FIA_cldsOP54: FIA_enlCldsBase {
        PVAR(noCigs) = 1;
    };
    class FIA_cldsOP63: FIA_enlCldsBase {
        PVAR(noCigs) = 1;
    };
    class FIA_mcPu525457_base;
    class FIA_mcOP54: FIA_mcPu525457_base {
        PVAR(noCigs) = 1;
    };
    class FIA_enlBaseDES;
    class FIA_mcOP54DES: FIA_enlBaseDES {
        PVAR(noCigs) = 1;
    };
    class FIA_mcOP63DES: FIA_enlBaseDES {
        PVAR(noCigs) = 1;
    };
    class FIA_enlBase;
    class FIA_mcSnp: FIA_enlBase {
        PVAR(noCigs) = 1;
    };
    class US85_ptEnl;
    class US85_ptM21: US85_ptEnl {
        PVAR(noCigs) = 1;
    };
    class US85_sfM21: US85_sfBaseH {
        PVAR(noCigs) = 1;
    };
    class US85_sfBaseHDES;
    class US85_sfM21DES: US85_sfBaseHDES {
        PVAR(noCigs) = 1;
    };
    class US85_sfM21G: US85_sfBase {
        PVAR(noCigs) = 1;
    };
    class US85_sfSptDes: US85_sfBaseDES {
        PVAR(noCigs) = 1;
    };
    class US85_sfSptG: US85_sfBase {
        PVAR(noCigs) = 1;
    };
    class US85_sfSptH: US85_sfBase {
        PVAR(noCigs) = 1;
    };

    // Explosive specialists, sappers and saboteurs: cigars
    EOD_CIGARS_SAME_PARENT(AFMC_sfMPV,AFMC_sfBaseS);                                                            // AFMC - Saboteur
    EOD_CIGARS_SAME_PARENT(FIA_mcSa61,FIA_enlBase);                                                             // FIA - Saboteur
    EOD_CIGARS_SAME_PARENT(US85_sfMPV,US85_sfBase);                                                             // US85 - Saboteur
    EOD_CIGARS_SAME_PARENT(US85_sfMPVDES,US85_sfBaseDES);                                                       // US85_DES - Saboteur

    // Crews and pilots: a lighter
    CREW_LIGHTER(AFMC_crw,AFMC_crwBase);                                                            // AFMC - Crewman
    CREW_LIGHTER_SAME_PARENT(AFMC_infDrv,AFMC_infEnl);                                                          // AFMC - Driver
    CREW_LIGHTER(AFMC_plt,AFMC_pltBase);                                                            // AFMC - Pilot
    CREW_LIGHTER(AFMC_ptDrv,AFMC_ptBaseman);                                                        // AFMC - Driver
    CREW_LIGHTER(AFMC_sfDrv,AFMC_sfBaseman);                                                        // AFMC - Driver
    CREW_LIGHTER_SAME_PARENT(AFMC_uaCrw,AFMC_crwBase);                                              // AFMC - Crewman
    CREW_LIGHTER_SAME_PARENT(AFMC_uaPlt,AFMC_pltBase);                                              // AFMC - Pilot
    CREW_LIGHTER(CSLA_crw,CSLA_lgcBase);                                                            // CSLA - Crewman
    CREW_LIGHTER_SAME_PARENT(CSLA_lrrDrM,CSLA_lrrBaseB);                                                        // CSLA - Driver-Mechanic
    CREW_LIGHTER(CSLA_mrCrw,CSLA_crwBase);                                                          // CSLA - IFV Crewman
    CREW_LIGHTER(CSLA_pltBase,CSLA_soldierBase);                                                    // CSLA - Pilot
    CREW_LIGHTER(CSLA_PolicemanCrw,CSLA_PolicemanBase);                                             // CSLA - Police Crew
    CREW_LIGHTER(CSLA_ptDrv,CSLA_ptEnl);                                                            // CSLA - Driver-Mechanic
    CREW_LIGHTER_SAME_PARENT(CSLA_rcnCrw,CSLA_lrrBase);                                                         // CSLA - IFV Crewman
    CREW_LIGHTER_SAME_PARENT(CSLA_tnkEnl,CSLA_crwBase);                                             // CSLA - Tank Crew
    CREW_LIGHTER_SAME_PARENT(CSLA_crwDes,CSLA_lgcBase);                                             // CSLA_DES - Crewman
    CREW_LIGHTER_SAME_PARENT(CSLA_lrrDrMDes,CSLA_lrrBaseBDes);                                                  // CSLA_DES - Driver-Mechanic
    CREW_LIGHTER_SAME_PARENT(CSLA_mrCrwDes,CSLA_crwBase);                                           // CSLA_DES - IFV Crewman
    CREW_LIGHTER(CSLA_rcnCrwDes,CSLA_lrrBaseDES);                                                   // CSLA_DES - IFV Crewman
    CREW_LIGHTER_SAME_PARENT(FIA_cldsCrw,FIA_enlCldsBase);                                                      // FIA - Crewman
    CREW_LIGHTER(FIA_cldsDrM,FIA_cldsSa26_base);                                                    // FIA - Driver-Mechanic (Sa26)
    CREW_LIGHTER(FIA_mrDrM,FIA_mcSa58_base);                                                        // FIA - Driver-Mechanic (Sa-58V)
    CREW_LIGHTER(FIA_mrDrM_Sa26,FIA_mcSa24_base);                                                   // FIA - Driver-Mechanic (Sa26)
    CREW_LIGHTER_SAME_PARENT(FIA_uaDrM,FIA_enlBase);                                                // FIA - Driver-Mechanic
    CREW_LIGHTER_SAME_PARENT(FIA_crwDES,FIA_enlBaseDES);                                                        // FIA_DES - Crewman
    CREW_LIGHTER(FIA_mcDrMDES,FIA_mcSa26_baseDES);                                                  // FIA_DES - Driver-Mechanic (Sa26)
    CREW_LIGHTER(US85_crw,US85_crwBase);                                                            // US85 - Crewman
    CREW_LIGHTER(US85_mcDrv,US85_mcEnl);                                                            // US85 - Driver
    CREW_LIGHTER(US85_plt,US85_pltBase);                                                            // US85 - Pilot
    CREW_LIGHTER_SAME_PARENT(US85_pltCbt,US85_pltBase);                                             // US85 - Combat Pilot
    CREW_LIGHTER(US85_ptDrv,US85_ptBaseman);                                                        // US85 - Driver
    CREW_LIGHTER_SAME_PARENT(US85_sfDrv,US85_sfBaseH);                                                          // US85 - Driver
    CREW_LIGHTER_SAME_PARENT(US85_uaCrw,US85_crwBase);                                              // US85 - Crewman
    CREW_LIGHTER_SAME_PARENT(US85_uaPlt,US85_pltBase);                                              // US85 - Pilot
    CREW_LIGHTER_SAME_PARENT(US85_crwDES,US85_crwBase);                                             // US85_DES - Crewman
    CREW_LIGHTER(US85_mcDrvDES,US85_mcEnlDES);                                                      // US85_DES - Driver
    CREW_LIGHTER_SAME_PARENT(US85_pltCbtDES,US85_pltBase);                                          // US85_DES - Combat Pilot
    CREW_LIGHTER_SAME_PARENT(US85_pltDES,US85_pltBase);                                             // US85_DES - Pilot
    CREW_LIGHTER_SAME_PARENT(US85_sfDrvDES,US85_sfBaseHDES);                                                    // US85_DES - Driver
};
