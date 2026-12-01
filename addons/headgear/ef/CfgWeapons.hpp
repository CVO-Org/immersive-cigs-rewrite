// Expeditionary Forces headgear that covers the mouth (#429), from tools\headgear-faces.ps1 (run 2026-12-01, all modset) and a
// look at every picture. Each class sits under its own parent: a wrong parent makes the engine rebase the class.
// = 0: inherits from a flagged class, but its own model leaves the mouth free.
class CfgWeapons {
    class H_HelmetCrew_B;
    class EF_H_HelmetCrew_Coy: H_HelmetCrew_B { PVAR(coversMouth) = 1; };
    class H_HelmetCrew_O;
    class EF_H_HelmetCrew_O_Urban: H_HelmetCrew_O { PVAR(coversMouth) = 1; };
    class EF_H_HelmetCrew_White: H_HelmetCrew_B { PVAR(coversMouth) = 1; };
    class EF_H_HelmetCrew_Yellow: H_HelmetCrew_B { PVAR(coversMouth) = 1; };
};
