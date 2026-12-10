// The CVO Raven Zippos (tools/models/raven_zippo.py): the refillable lighter in brass with the CVO raven etched into
// its front, and in worn black paint with the raven inlaid in white enamel.
// scope 1: only handed out through the propaganda addon (CfgKits.hpp). Every list of lighters takes scope 2 only
// (cigs_core_fnc_getAllItems: AI fallback, arsenal tab, SP settings) and the AI pools name their classes, so they
// never end up there. Real lighters all the same: cigs_isLighter and the sounds come from the plain Zippo.
class CfgMagazines {
    class PVAR(lighter_zippo);
    class PVAR(lighter_zippo_raven_brass): PVAR(lighter_zippo) {
        author = ECSTRING(main,author);
        scope = 1;
        scopeArsenal = 0;
        scopeCurator = 0;

        count = 100;        // set here: the plain Zippo goes down to 50, the raven ones keep 100

        displayName = CSTRING(lighter_zippo_raven_brass);
        descriptionShort = CSTRING(lighter_zippo_raven_brass_desc);
        model = QPATHTOF(data\zippo_raven_brass\zippo_raven_brass.p3d);
        picture = QPATHTOF(data\ui\gear_zippo_raven_brass_x_ca.paa);
    };
    class PVAR(lighter_zippo_raven_black): PVAR(lighter_zippo_raven_brass) {
        displayName = CSTRING(lighter_zippo_raven_black);
        descriptionShort = CSTRING(lighter_zippo_raven_black_desc);
        model = QPATHTOF(data\zippo_raven_black\zippo_raven_black.p3d);
        picture = QPATHTOF(data\ui\gear_zippo_raven_black_x_ca.paa);
    };
};
