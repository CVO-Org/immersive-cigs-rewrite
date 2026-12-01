// S.O.G. Prairie Fire headgear that covers the mouth (#429), from tools\headgear-faces.ps1 (run 2026-12-01, all modset) and a
// look at every picture. Each class sits under its own parent: a wrong parent makes the engine rebase the class.
// = 0: inherits from a flagged class, but its own model leaves the mouth free.
class CfgWeapons {
    class vn_b_helmet_m1_01_01;
    class vn_default_helmetbase_09: vn_b_helmet_m1_01_01 { PVAR(coversMouth) = 1; };
};
