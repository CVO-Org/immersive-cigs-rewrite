// Unit class presets for the S.O.G. Prairie Fire explosive specialists (see docs/modders.md, "Unit class presets").
// Explosive specialists, sappers and saboteurs get a cigar box on top of their faction's cigarettes (cigs_packsExtra[]).
// No crew lighters here: S.O.G. units keep S.O.G.'s own lighter (cigs_lighters[] would replace it).
// Generated from an in-game class dump (the CDLC configs are encrypted): each class with its real parent, or the
// inheritance breaks. A parent is declared only once: later classes with the same parent use the _SAME_PARENT macros.

class CfgVehicles {
    // ------------------------------------------------------------------------ Snipers, spotters and divers: non-smokers (cigs_noCigs), generated - see docs/modders.md
    class vn_b_men_army_base;
    class vn_b_men_army_11: vn_b_men_army_base {
        PVAR(noCigs) = 1;
    };
    class vn_b_men_aus_sas_66_base;
    class vn_b_men_aus_sas_66_03: vn_b_men_aus_sas_66_base {
        PVAR(noCigs) = 1;
    };
    class vn_b_men_aus_sas_66_04: vn_b_men_aus_sas_66_base {
        PVAR(noCigs) = 1;
    };
    class vn_b_men_aus_sas_70_base;
    class vn_b_men_aus_sas_70_03: vn_b_men_aus_sas_70_base {
        PVAR(noCigs) = 1;
    };
    class vn_b_men_aus_sas_70_04: vn_b_men_aus_sas_70_base {
        PVAR(noCigs) = 1;
    };
    class vn_b_men_cidg_indig_base;
    class vn_b_men_cidg_13: vn_b_men_cidg_indig_base {
        PVAR(noCigs) = 1;
    };
    class vn_b_men_cidg_viet_base;
    class vn_b_men_cidg_21: vn_b_men_cidg_viet_base {
        PVAR(noCigs) = 1;
    };
    class vn_b_men_nz_sas_66_base;
    class vn_b_men_nz_sas_66_03: vn_b_men_nz_sas_66_base {
        PVAR(noCigs) = 1;
    };
    class vn_b_men_nz_sas_66_04: vn_b_men_nz_sas_66_base {
        PVAR(noCigs) = 1;
    };
    class vn_b_men_nz_sas_70_base;
    class vn_b_men_nz_sas_70_03: vn_b_men_nz_sas_70_base {
        PVAR(noCigs) = 1;
    };
    class vn_b_men_nz_sas_70_04: vn_b_men_nz_sas_70_base {
        PVAR(noCigs) = 1;
    };
    class vn_b_men_rok_army_65_base;
    class vn_b_men_rok_army_65_11: vn_b_men_rok_army_65_base {
        PVAR(noCigs) = 1;
    };
    class vn_b_men_rok_army_68_base;
    class vn_b_men_rok_army_68_11: vn_b_men_rok_army_68_base {
        PVAR(noCigs) = 1;
    };
    class vn_b_men_rok_marine_65_base;
    class vn_b_men_rok_marine_65_11: vn_b_men_rok_marine_65_base {
        PVAR(noCigs) = 1;
    };
    class vn_b_men_seal_base;
    class vn_b_men_seal_diver_base: vn_b_men_seal_base {
        PVAR(noCigs) = 1;
    };
    class vn_b_men_usmc_66_base;
    class vn_b_men_usmc_66_10: vn_b_men_usmc_66_base {
        PVAR(noCigs) = 1;
    };
    class vn_b_men_usmc_66_11: vn_b_men_usmc_66_base {
        PVAR(noCigs) = 1;
    };
    class vn_b_men_usmc_68_base;
    class vn_b_men_usmc_68_10: vn_b_men_usmc_68_base {
        PVAR(noCigs) = 1;
    };
    class vn_b_men_usmc_68_11: vn_b_men_usmc_68_base {
        PVAR(noCigs) = 1;
    };
    class vn_b_men_usmc_70_base;
    class vn_b_men_usmc_70_10: vn_b_men_usmc_70_base {
        PVAR(noCigs) = 1;
    };
    class vn_b_men_usmc_70_11: vn_b_men_usmc_70_base {
        PVAR(noCigs) = 1;
    };

    // Explosive specialists, sappers and saboteurs: cigars
    EOD_CIGARS(vn_b_men_aus_army_66_04,vn_b_men_aus_army_66_base);                                  // B_AUS - Sapper
    EOD_CIGARS_SAME_PARENT(vn_b_men_aus_army_66_05,vn_b_men_aus_army_66_base);                      // B_AUS - Demolitions
    EOD_CIGARS(vn_b_men_aus_army_68_04,vn_b_men_aus_army_68_base);                                  // B_AUS - Sapper
    EOD_CIGARS_SAME_PARENT(vn_b_men_aus_army_68_05,vn_b_men_aus_army_68_base);                      // B_AUS - Demolitions
    EOD_CIGARS(vn_b_men_aus_army_70_04,vn_b_men_aus_army_70_base);                                  // B_AUS - Sapper
    EOD_CIGARS_SAME_PARENT(vn_b_men_aus_army_70_05,vn_b_men_aus_army_70_base);                      // B_AUS - Demolitions
    EOD_CIGARS_SAME_PARENT(vn_b_men_aus_sas_66_08,vn_b_men_aus_sas_66_base);                                    // B_AUS - Sapper
    EOD_CIGARS_SAME_PARENT(vn_b_men_aus_sas_70_08,vn_b_men_aus_sas_70_base);                                    // B_AUS - Sapper
    EOD_CIGARS_SAME_PARENT(vn_b_men_army_05,vn_b_men_army_base);                                                // B_MACV - Demolitions
    EOD_CIGARS(vn_b_men_cidg_03,vn_b_men_cidg_base);                                                // B_MACV - Demolitions
    EOD_CIGARS_SAME_PARENT(vn_b_men_cidg_08,vn_b_men_cidg_indig_base);                                          // B_MACV - Demolitions 2
    EOD_CIGARS(vn_b_men_lrrp_03,vn_b_men_lrrp_base);                                                // B_MACV - Demolitions
    EOD_CIGARS_SAME_PARENT(vn_b_men_seal_03,vn_b_men_seal_base);                                                // B_MACV - Demolitions
    EOD_CIGARS_SAME_PARENT(vn_b_men_seal_09,vn_b_men_seal_base);                                    // B_MACV - Demolitions 2
    EOD_CIGARS(vn_b_men_seal_22,vn_b_men_seal_18);                                                  // B_MACV - Demolitions
    EOD_CIGARS(vn_b_men_seal_25,vn_b_men_seal_23);                                                  // B_MACV - Demolitions
    EOD_CIGARS(vn_b_men_sf_03,vn_b_men_sf_base);                                                    // B_MACV - Demolitions
    EOD_CIGARS(vn_b_men_sf_08,vn_b_men_sf_indig_base);                                              // B_MACV - Demolitions 2
    EOD_CIGARS(vn_b_men_sog_08,vn_b_men_sog_indig_base);                                            // B_MACV - Demolitions
    EOD_CIGARS_SAME_PARENT(vn_b_men_usmc_66_05,vn_b_men_usmc_66_base);                                          // B_MACV - Demolitions
    EOD_CIGARS_SAME_PARENT(vn_b_men_usmc_68_05,vn_b_men_usmc_68_base);                                          // B_MACV - Demolitions
    EOD_CIGARS_SAME_PARENT(vn_b_men_usmc_70_05,vn_b_men_usmc_70_base);                                          // B_MACV - Demolitions
    EOD_CIGARS(vn_b_men_usmc_recon_66_03,vn_b_men_usmc_recon_66_base);                              // B_MACV - Demolitions
    EOD_CIGARS(vn_b_men_usmc_recon_68_03,vn_b_men_usmc_recon_68_base);                              // B_MACV - Demolitions
    EOD_CIGARS(vn_b_men_usmc_recon_70_03,vn_b_men_usmc_recon_70_base);                              // B_MACV - Demolitions
    EOD_CIGARS(vn_b_men_medt_03,vn_b_men_medt_base);                                                // B_MEDT - Demolitions
    EOD_CIGARS(vn_b_men_nz_army_66_04,vn_b_men_nz_army_66_base);                                    // B_NZ - Sapper
    EOD_CIGARS_SAME_PARENT(vn_b_men_nz_army_66_05,vn_b_men_nz_army_66_base);                        // B_NZ - Demolitions
    EOD_CIGARS(vn_b_men_nz_army_68_04,vn_b_men_nz_army_68_base);                                    // B_NZ - Sapper
    EOD_CIGARS_SAME_PARENT(vn_b_men_nz_army_68_05,vn_b_men_nz_army_68_base);                        // B_NZ - Demolitions
    EOD_CIGARS(vn_b_men_nz_army_70_04,vn_b_men_nz_army_70_base);                                    // B_NZ - Sapper
    EOD_CIGARS_SAME_PARENT(vn_b_men_nz_army_70_05,vn_b_men_nz_army_70_base);                        // B_NZ - Demolitions
    EOD_CIGARS_SAME_PARENT(vn_b_men_nz_sas_66_08,vn_b_men_nz_sas_66_base);                                      // B_NZ - Sapper
    EOD_CIGARS_SAME_PARENT(vn_b_men_nz_sas_70_08,vn_b_men_nz_sas_70_base);                                      // B_NZ - Sapper
    EOD_CIGARS_SAME_PARENT(vn_b_men_rok_army_65_05,vn_b_men_rok_army_65_base);                                  // B_ROK - Demolitions
    EOD_CIGARS_SAME_PARENT(vn_b_men_rok_army_68_05,vn_b_men_rok_army_68_base);                                  // B_ROK - Demolitions
    EOD_CIGARS_SAME_PARENT(vn_b_men_rok_marine_65_05,vn_b_men_rok_marine_65_base);                              // B_ROK - Demolitions
    EOD_CIGARS(vn_b_men_rok_marine_68_05,vn_b_men_rok_marine_68_base);                              // B_ROK - Demolitions
    EOD_CIGARS(vn_i_men_army_05,vn_i_men_army_base);                                                // I_ARVN - Demolitions
    EOD_CIGARS(vn_i_men_marine_05,vn_i_men_marine_base);                                            // I_ARVN - Demolitions
    EOD_CIGARS(vn_i_men_ranger_05,vn_i_men_ranger_base);                                            // I_ARVN - Demolitions
    EOD_CIGARS(vn_i_men_sf_05,vn_i_men_sf_base);                                                    // I_ARVN - Demolitions
    EOD_CIGARS(vn_i_men_fank_70_05,vn_i_men_fank_70_base);                                          // I_CAM - Demolitions
    EOD_CIGARS(vn_i_men_fank_71_05,vn_i_men_fank_71_base);                                          // I_CAM - Demolitions
    EOD_CIGARS(vn_i_men_rla_05,vn_i_men_rla_base);                                                  // I_LAO - Demolitions
    EOD_CIGARS(vn_o_men_kr_70_09,vn_o_men_kr_70_base);                                              // O_CAM - Sapper (AK)
    EOD_CIGARS(vn_o_men_kr_75_09,vn_o_men_kr_75_base);                                              // O_CAM - Sapper (AK)
    EOD_CIGARS(vn_o_men_nva_09,vn_o_men_nva_base);                                                  // O_PAVN - Sapper (PPSh-41)
    EOD_CIGARS(vn_o_men_nva_65_09,vn_o_men_nva_65_base);                                            // O_PAVN - Sapper (PPSh-41)
    EOD_CIGARS(vn_o_men_nva_dc_09,vn_o_men_nva_dc_base);                                            // O_PAVN - Sapper (PPS-43)
    EOD_CIGARS(vn_o_men_nva_marine_09,vn_o_men_nva_marine_base);                                    // O_PAVN - Sapper (PPSh-41)
    EOD_CIGARS(vn_o_men_nva_navy_09,vn_o_men_nva_navy_base);                                        // O_PAVN - Sapper (SKS)
    EOD_CIGARS(vn_o_men_pl_09,vn_o_men_pl_base);                                                    // O_PL - Sapper (Type 56)
    EOD_CIGARS_SAME_PARENT(vn_o_men_pl_29,vn_o_men_pl_base);                                        // O_PL - Sapper (PPSh-41)
    EOD_CIGARS(vn_o_men_vc_09,vn_o_men_vc_base);                                                    // O_VC - Sapper (K-50M)
    EOD_CIGARS(vn_o_men_vc_local_09,vn_o_men_vc_local_base);                                        // O_VC - Sapper 1 (M3A1)
    EOD_CIGARS_SAME_PARENT(vn_o_men_vc_local_23,vn_o_men_vc_local_base);                            // O_VC - Sapper 2 (M3A1)
    EOD_CIGARS_SAME_PARENT(vn_o_men_vc_local_30,vn_o_men_vc_local_base);                            // O_VC - Sapper 3 (M3A1)
    EOD_CIGARS(vn_o_men_vc_regional_09,vn_o_men_vc_regional_base);                                  // O_VC - Sapper (M3A1)
};
