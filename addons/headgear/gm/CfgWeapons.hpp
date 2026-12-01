// Global Mobilization headgear that covers the mouth (#429), from tools\headgear-faces.ps1 (run 2026-12-01, all modset) and a
// look at every picture. Each class sits under its own parent: a wrong parent makes the engine rebase the class.
// = 0: inherits from a flagged class, but its own model leaves the mouth free.
class CfgWeapons {
    class gm_ge_headgear_psh77_cover_base;
    class gm_ge_headgear_psh77_cover_down_base: gm_ge_headgear_psh77_cover_base { PVAR(coversMouth) = 1; };
    class gm_ge_bgs_headgear_psh77_cover_down_smp: gm_ge_headgear_psh77_cover_down_base { PVAR(coversMouth) = 1; };
    class gm_ge_bgs_headgear_psh77_cover_down_str: gm_ge_headgear_psh77_cover_down_base { PVAR(coversMouth) = 1; };
    class gm_ge_headgear_psh77_base;
    class gm_ge_headgear_psh77_down_base: gm_ge_headgear_psh77_base { PVAR(coversMouth) = 1; };
    class gm_ge_headgear_psh77_down_oli: gm_ge_headgear_psh77_down_base { PVAR(coversMouth) = 1; };
    class gm_headgear_unarmored_base;
    class gm_ge_headgear_sph4_base: gm_headgear_unarmored_base { PVAR(coversMouth) = 1; };
    class gm_ge_headgear_sph4_oli: gm_ge_headgear_sph4_base { PVAR(coversMouth) = 1; };
};
