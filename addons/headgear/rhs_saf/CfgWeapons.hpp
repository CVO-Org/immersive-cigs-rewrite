// RHS: Serbian Armed Forces headgear that covers the mouth (#429), from tools\headgear-faces.ps1 (run 2026-12-01, all modset) and a
// look at every picture. Each class sits under its own parent: a wrong parent makes the engine rebase the class.
// = 0: inherits from a flagged class, but its own model leaves the mouth free.
class CfgWeapons {
    class rhssaf_helmet_m97_veil_Base;
    class rhssaf_helmet_m97_veil_digital: rhssaf_helmet_m97_veil_Base { PVAR(coversMouth) = 1; };
    class rhssaf_helmet_m97_veil_md2camo: rhssaf_helmet_m97_veil_Base { PVAR(coversMouth) = 1; };
    class rhssaf_helmet_m97_veil_oakleaf: rhssaf_helmet_m97_veil_Base { PVAR(coversMouth) = 1; };
    class rhssaf_helmet_m97_veil_woodland: rhssaf_helmet_m97_veil_Base { PVAR(coversMouth) = 1; };
};
