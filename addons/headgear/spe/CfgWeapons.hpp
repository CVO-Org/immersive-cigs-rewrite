// Spearhead 1944 headgear that covers the mouth (#429), from tools\headgear-faces.ps1 (run 2026-12-01, all modset) and a
// look at every picture. Each class sits under its own parent: a wrong parent makes the engine rebase the class.
// = 0: inherits from a flagged class, but its own model leaves the mouth free.
class CfgWeapons {
    class H_SPE_GER_LW_PilotHelmet_Mask_base;
    class H_SPE_GER_LW_PilotHelmet_Mask: H_SPE_GER_LW_PilotHelmet_Mask_base { PVAR(coversMouth) = 1; };
    class H_SPE_GER_LW_PilotHelmet_S_Mask: H_SPE_GER_LW_PilotHelmet_Mask_base { PVAR(coversMouth) = 1; };
    class H_SPE_US_Helmet_H15;
    class H_SPE_US_Helmet_H15_O2: H_SPE_US_Helmet_H15 { PVAR(coversMouth) = 1; };
    class H_SPE_US_Helmet_H15_B7_O2: H_SPE_US_Helmet_H15_O2 { PVAR(coversMouth) = 0; };
    class H_SPE_US_Helmet_H15_B7_low_O2: H_SPE_US_Helmet_H15_O2 { PVAR(coversMouth) = 1; };
    class H_SPE_US_Helmet_H15_SWDG_O2: H_SPE_US_Helmet_H15_O2 { PVAR(coversMouth) = 0; };
    class H_SPE_US_Helmet_H15_SWDG_low_O2: H_SPE_US_Helmet_H15_O2 { PVAR(coversMouth) = 1; };
    class H_SPE_US_Helmet_Pilot;
    class H_SPE_US_Helmet_Pilot_Respirator: H_SPE_US_Helmet_Pilot { PVAR(coversMouth) = 1; };
    class H_SPE_US_Helmet_Pilot_Respirator_Glasses_Down: H_SPE_US_Helmet_Pilot_Respirator { PVAR(coversMouth) = 1; };
    class H_SPE_US_Helmet_Pilot_Respirator_Glasses_Up: H_SPE_US_Helmet_Pilot_Respirator { PVAR(coversMouth) = 1; };
    class H_SPE_US_Helmet_Pilot_SWDG_low_Respirator: H_SPE_US_Helmet_Pilot { PVAR(coversMouth) = 1; };
};
