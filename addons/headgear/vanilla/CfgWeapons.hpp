// Vanilla headgear that covers the mouth (#429), from tools\headgear-faces.ps1 (run 2026-12-01, vanilla + ACE) and a
// look at every picture. Each class sits under its own parent: a wrong parent makes the engine rebase the class.
// = 0: inherits from a flagged class, but its own model leaves the mouth free.
class CfgWeapons {
    class H_HelmetB;
    class H_HelmetB_camo;
    class HelmetBase;

    // Heli crew helmets, visor down
    class H_CrewHelmetHeli_B: H_HelmetB { PVAR(coversMouth) = 1; };
    class H_CrewHelmetHeli_I: H_CrewHelmetHeli_B { PVAR(coversMouth) = 1; };
    class H_CrewHelmetHeli_O: H_CrewHelmetHeli_B { PVAR(coversMouth) = 1; };
    class H_CrewHelmetHeli_I_E: H_CrewHelmetHeli_O { PVAR(coversMouth) = 1; };

    // Stealth combat helmet (Apex), face mask
    class H_HelmetB_TI_tna_F: H_HelmetB { PVAR(coversMouth) = 1; };
    class H_HelmetB_TI_arid_F: H_HelmetB_TI_tna_F { PVAR(coversMouth) = 1; };

    // Crew helmets: the NATO and CSAT ones have a mic in front of the mouth, the AAF one doesn't
    class H_HelmetCrew_B: H_HelmetB { PVAR(coversMouth) = 1; };
    class H_HelmetCrew_O: H_HelmetCrew_B { PVAR(coversMouth) = 1; };
    class H_HelmetCrew_O_ghex_F: H_HelmetCrew_O { PVAR(coversMouth) = 1; };
    class H_HelmetCrew_I: H_HelmetCrew_B { PVAR(coversMouth) = 0; };
    class H_HelmetCrew_I_E: H_HelmetCrew_I { PVAR(coversMouth) = 0; };

    // Viper helmets (Apex), full face
    class H_HelmetO_ViperSP_hex_F: H_HelmetB { PVAR(coversMouth) = 1; };
    class H_HelmetO_ViperSP_ghex_F: H_HelmetO_ViperSP_hex_F { PVAR(coversMouth) = 1; };

    // Fighter pilot helmets, oxygen mask
    class H_PilotHelmetFighter_B: H_HelmetB { PVAR(coversMouth) = 1; };
    class H_PilotHelmetFighter_I: H_PilotHelmetFighter_B { PVAR(coversMouth) = 1; };
    class H_PilotHelmetFighter_O: H_PilotHelmetFighter_B { PVAR(coversMouth) = 1; };
    class H_PilotHelmetFighter_I_E: H_PilotHelmetFighter_O { PVAR(coversMouth) = 1; };

    // Racing helmets, full face
    class H_RacingHelmet_1_F: H_HelmetB_camo { PVAR(coversMouth) = 1; };
    class H_RacingHelmet_1_black_F: H_RacingHelmet_1_F { PVAR(coversMouth) = 1; };
    class H_RacingHelmet_1_blue_F: H_RacingHelmet_1_black_F { PVAR(coversMouth) = 1; };
    class H_RacingHelmet_1_green_F: H_RacingHelmet_1_black_F { PVAR(coversMouth) = 1; };
    class H_RacingHelmet_1_orange_F: H_RacingHelmet_1_black_F { PVAR(coversMouth) = 1; };
    class H_RacingHelmet_1_red_F: H_RacingHelmet_1_black_F { PVAR(coversMouth) = 1; };
    class H_RacingHelmet_1_white_F: H_RacingHelmet_1_black_F { PVAR(coversMouth) = 1; };
    class H_RacingHelmet_1_yellow_F: H_RacingHelmet_1_black_F { PVAR(coversMouth) = 1; };
    class H_RacingHelmet_2_F: H_RacingHelmet_1_F { PVAR(coversMouth) = 1; };
    class H_RacingHelmet_3_F: H_RacingHelmet_1_F { PVAR(coversMouth) = 1; };
    class H_RacingHelmet_4_F: H_RacingHelmet_1_F { PVAR(coversMouth) = 1; };

    // Shemags, over the mouth (the open ones share the model)
    class H_Shemag_khk: HelmetBase { PVAR(coversMouth) = 1; };
    class H_Shemag_olive: H_Shemag_khk { PVAR(coversMouth) = 1; };
    class H_Shemag_olive_hs: H_Shemag_olive { PVAR(coversMouth) = 1; };
    class H_Shemag_tan: H_Shemag_khk { PVAR(coversMouth) = 1; };
    class H_ShemagOpen_khk: HelmetBase { PVAR(coversMouth) = 1; };
    class H_ShemagOpen_tan: H_ShemagOpen_khk { PVAR(coversMouth) = 1; };
};
